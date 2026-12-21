#!/usr/bin/env bash
# Build, Developer ID–sign, notarize, and package Paste It! as DMGs.
# Produces two artifacts:
#   PasteIt-{ver}-arm64.dmg      — Apple Silicon only
#   PasteIt-{ver}-universal.dmg  — arm64 + x86_64 (Intel + Apple Silicon)
# Prerequisites: docs/mac-packaging.md
#
# PasteIt.entitlements is intentionally an empty dict:
#   - Direct distribution (not Mac App Store) → no App Sandbox entitlements needed.
#   - Hardened Runtime is enabled via `codesign --options runtime` below, not via entitlements.
#   - Sparkle 2 works without sandbox XPC entitlements when the app is not sandboxed.
# NOTE: do not add XML comments inside PasteIt.entitlements itself — the kernel's
# AMFI entitlements parser (AMFIUnserializeXML) rejects <!-- --> comments with a
# syntax error, even though it's valid plist XML that Xcode/plutil accept fine.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# shellcheck source=lib/posthog-secrets.sh
source "$ROOT/scripts/lib/posthog-secrets.sh"

SKIP_NOTARIZE=0
SKIP_DMG=0
REPACK_DMG=0
LOCAL_VERIFY=0
VARIANT_EXPLICIT=0
CONFIGURATION=release
# both | arm64 | universal
VARIANT=both

usage() {
  cat <<'EOF'
Usage: package-release.sh [options]

  --local-verify    Fast local Developer ID build (incremental debug arm64; skips notarization, DMG, dSYM/strip, and TSA timestamp)
  --skip-notarize   Sign only (no notarytool / stapler)
  --skip-dmg        Stop after signed (and optionally notarized) .app
  --repack-dmg      Reuse existing signed, notarized apps; rebuild only DMGs
  --variant NAME    both (default) | arm64 | universal
  -h, --help        Show this help

Env:
  PASTEIT_CODESIGN_IDENTITY   Full "Developer ID Application: …" string
  PASTEIT_NOTARY_PROFILE      notarytool keychain profile (default: paste-it-notary)
  POSTHOG_PROJECT_TOKEN       Optional; or put in Secrets/posthog.env (gitignored)
  POSTHOG_HOST                Optional; default https://us.i.posthog.com
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --local-verify)
      LOCAL_VERIFY=1
      CONFIGURATION=debug
      SKIP_NOTARIZE=1
      SKIP_DMG=1
      shift
      ;;
    --skip-notarize) SKIP_NOTARIZE=1; shift ;;
    --skip-dmg) SKIP_DMG=1; shift ;;
    --repack-dmg) REPACK_DMG=1; shift ;;
    --variant)
      VARIANT="${2:-}"
      VARIANT_EXPLICIT=1
      [[ "$VARIANT" == "both" || "$VARIANT" == "arm64" || "$VARIANT" == "universal" ]] \
        || { echo "Invalid --variant: $VARIANT (use both|arm64|universal)" >&2; exit 1; }
      shift 2
      ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

if [[ "$LOCAL_VERIFY" -eq 1 ]]; then
  if [[ "$VARIANT_EXPLICIT" -eq 0 ]]; then
    VARIANT=arm64
  fi
  if [[ "$REPACK_DMG" -eq 1 ]]; then
    echo "--local-verify cannot be combined with --repack-dmg" >&2
    exit 1
  fi
  if [[ "$VARIANT" != "arm64" ]]; then
    echo "--local-verify only supports --variant arm64 (got: $VARIANT)" >&2
    exit 1
  fi
fi

ENTITLEMENTS="$ROOT/PasteIt.entitlements"
DIST="$ROOT/dist"
APP_NAME="Paste It.app"
ICON="$ROOT/Resources/AppIcon.icns"
ASSETS_CAR="$ROOT/Resources/Assets.car"
NOTARY_PROFILE="${PASTEIT_NOTARY_PROFILE:-paste-it-notary}"

plist_version() {
  /usr/libexec/PlistBuddy -c "Print :$1" "$ROOT/Info.plist"
}

SHORT_VERSION="$(plist_version CFBundleShortVersionString)"
BUILD_VERSION="$(plist_version CFBundleVersion)"

resolve_identity() {
  if [[ -n "${PASTEIT_CODESIGN_IDENTITY:-}" ]]; then
    printf '%s\n' "$PASTEIT_CODESIGN_IDENTITY"
    return 0
  fi
  local found
  found="$(security find-identity -v -p codesigning 2>/dev/null | sed -n 's/.*"\(Developer ID Application: .*\)"/\1/p' | head -1 || true)"
  if [[ -z "$found" ]]; then
    echo "No Developer ID Application identity found." >&2
    echo "Create one in Apple Developer → Certificates, then either:" >&2
    echo "  export PASTEIT_CODESIGN_IDENTITY=\"Developer ID Application: Your Name (TEAMID)\"" >&2
    echo "or see docs/mac-packaging.md" >&2
    echo "" >&2
    echo "Current identities:" >&2
    security find-identity -v -p codesigning >&2 || true
    return 1
  fi
  printf '%s\n' "$found"
  return 0
}

IDENTITY="$(resolve_identity)" || exit 1
echo "Signing identity: $IDENTITY"
echo "Version: $SHORT_VERSION ($BUILD_VERSION)"
echo "Variant: $VARIANT"
echo "Configuration: $CONFIGURATION"
if [[ "$LOCAL_VERIFY" -eq 1 ]]; then
  echo "Mode: local-verify (incremental debug; not for distribution)"
fi

# Hardening build flags (release only):
#   -file-prefix-map  strips the local checkout path (username!) from paths
#                     embedded in fatalError/assert messages and debug info.
#   -dead_strip       drops unreachable code from the final binary.
# In --local-verify mode, omit extra flags so SwiftPM shares the incremental
# debug cache with `swift build` and `swift test`.
REPO_ROOT="$ROOT"
if [[ "$LOCAL_VERIFY" -eq 1 ]]; then
  BUILD_FLAGS=()
else
  BUILD_FLAGS=(
    -Xswiftc -file-prefix-map -Xswiftc "$REPO_ROOT=/pasteit"
    -Xlinker -dead_strip
  )
fi

HOST_ARCH="$(uname -m)"

swift_build_args_for_arch() {
  local arch="$1"
  SWIFT_BUILD_ARGS=(-c "$CONFIGURATION")
  # Omit --arch when building native arch in --local-verify so SwiftPM reuses
  # the exact build plan created by `swift build` / `swift test`.
  if [[ "$LOCAL_VERIFY" -eq 0 || "$arch" != "$HOST_ARCH" ]]; then
    SWIFT_BUILD_ARGS+=(--arch "$arch")
  fi
  if [[ "${#BUILD_FLAGS[@]}" -gt 0 ]]; then
    SWIFT_BUILD_ARGS+=("${BUILD_FLAGS[@]}")
  fi
}

bin_path_for_arch() {
  local arch="$1"
  swift_build_args_for_arch "$arch"
  swift build "${SWIFT_BUILD_ARGS[@]}" --show-bin-path
}

build_arch() {
  local arch="$1"
  local bin_dir="$2"
  swift_build_args_for_arch "$arch"
  # SwiftPM can leave removed/excluded resources in an incremental build bundle.
  rm -rf "$bin_dir/PasteIt_PasteIt.bundle"
  if [[ "$LOCAL_VERIFY" -eq 1 ]]; then
    echo "==> swift build ${SWIFT_BUILD_ARGS[*]} (incremental)"
  else
    echo "==> swift build ${SWIFT_BUILD_ARGS[*]} (hardened)"
  fi
  swift build "${SWIFT_BUILD_ARGS[@]}"
  [[ -x "$bin_dir/PasteIt" ]] || { echo "Missing binary: $bin_dir/PasteIt" >&2; exit 1; }
  [[ -d "$bin_dir/Sparkle.framework" ]] \
    || { echo "Missing Sparkle.framework next to binary (SPM copy step failed?)" >&2; exit 1; }
}

sign() {
  if [[ "$LOCAL_VERIFY" -eq 1 ]]; then
    codesign --force --timestamp=none --options runtime --sign "$IDENTITY" "$@"
  else
    codesign --force --timestamp --options runtime --sign "$IDENTITY" "$@"
  fi
}

sign_app_bundle() {
  local app="$1"
  local sparkle="$app/Contents/Frameworks/Sparkle.framework"
  local sparkle_b="$sparkle/Versions/B"

  echo "==> Sign Sparkle (inside-out, no --deep) — $(basename "$(dirname "$app")")"
  if [[ -d "$sparkle_b/XPCServices/Installer.xpc" ]]; then
    sign "$sparkle_b/XPCServices/Installer.xpc"
  fi
  if [[ -d "$sparkle_b/XPCServices/Downloader.xpc" ]]; then
    sign --preserve-metadata=entitlements "$sparkle_b/XPCServices/Downloader.xpc"
  fi
  if [[ -f "$sparkle_b/Autoupdate" ]]; then
    sign "$sparkle_b/Autoupdate"
  fi
  if [[ -d "$sparkle_b/Updater.app" ]]; then
    sign "$sparkle_b/Updater.app"
  fi
  sign "$sparkle"

  echo "==> Sign app — $(basename "$(dirname "$app")")"
  sign --entitlements "$ENTITLEMENTS" "$app"

  echo "==> Verify signature"
  codesign --verify --deep --strict --verbose=2 "$app"
  codesign -dv --verbose=4 "$app" 2>&1 | grep -E 'Authority|Runtime|Identifier|Format' || true
}

notarize_app() {
  local app="$1"
  local label="$2"
  if [[ "$SKIP_NOTARIZE" -ne 0 ]]; then
    echo "==> Skipping notarization (--skip-notarize) — $label"
    return 0
  fi
  local zip="$DIST/PasteIt-${SHORT_VERSION}-${label}-notarize.zip"
  echo "==> Zip for notarization → $zip"
  rm -f "$zip"
  ditto -c -k --keepParent "$app" "$zip"

  echo "==> notarytool submit (profile: $NOTARY_PROFILE) — $label"
  xcrun notarytool submit "$zip" --keychain-profile "$NOTARY_PROFILE" --wait

  echo "==> stapler staple — $label"
  xcrun stapler staple "$app"
  xcrun stapler validate "$app"
  rm -f "$zip"
}

create_dmg() {
  local app="$1"
  local dmg_path="$2"
  local dmg_tools="$ROOT/.tools/dmg-layout"
  if [[ ! -x "$dmg_tools/bin/dmgbuild" ]]; then
    python3 -m venv "$dmg_tools"
    "$dmg_tools/bin/python" -m pip install -r "$ROOT/scripts/dmg-layout-requirements.txt"
  fi

  echo "==> Create compact drag-install DMG → $dmg_path"
  # Generate Finder metadata directly with dmgbuild. Keep the two-icon layout
  # while omitting background artwork and live Finder automation.
  rm -f "$dmg_path"
  "$dmg_tools/bin/dmgbuild" -s "$ROOT/scripts/dmg-settings.py" \
    -D app="$app" "Paste It" "$dmg_path"
  sign "$dmg_path"
}

# Assemble .app at $app_dir/$APP_NAME from a single binary path (may already be lipo'd).
# sparkle_src: directory containing Sparkle.framework (and optional resource bundle).
assemble_app() {
  local app_dir="$1"
  local binary="$2"
  local sparkle_src="$3"
  local label="$4"
  local app="$app_dir/$APP_NAME"

  echo "==> Assemble $app ($label)"
  rm -rf "$app_dir"
  mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$app/Contents/Frameworks"
  cp "$binary" "$app/Contents/MacOS/PasteIt"
  cp "$ROOT/Info.plist" "$app/Contents/Info.plist"
  inject_posthog_token "$app/Contents/Info.plist"
  if [[ -f "$ICON" ]]; then
    cp "$ICON" "$app/Contents/Resources/AppIcon.icns"
  fi
  if [[ -f "$ASSETS_CAR" ]]; then
    cp "$ASSETS_CAR" "$app/Contents/Resources/Assets.car"
  fi
  cp -R "$sparkle_src/Sparkle.framework" "$app/Contents/Frameworks/"
  if [[ -d "$sparkle_src/PasteIt_PasteIt.bundle" ]]; then
    cp -R "$sparkle_src/PasteIt_PasteIt.bundle" "$app/Contents/Resources/"
  fi

  install_name_tool -add_rpath @executable_path/../Frameworks "$app/Contents/MacOS/PasteIt" 2>/dev/null || true

  if [[ "$LOCAL_VERIFY" -eq 1 ]]; then
    echo "==> Skipping dsymutil/strip (--local-verify)"
  else
    local dsym="$DIST/PasteIt-${SHORT_VERSION}-${label}.dSYM"
    echo "==> dsymutil → $dsym"
    dsymutil "$app/Contents/MacOS/PasteIt" -o "$dsym"
    echo "==> strip binary ($label)"
    strip -rSTx "$app/Contents/MacOS/PasteIt"
  fi

  echo "  arches: $(lipo -archs "$app/Contents/MacOS/PasteIt")"
}

package_variant() {
  local label="$1"   # arm64 | universal
  local binary="$2"
  local sparkle_src="$3"
  local app_dir="$DIST/$label"
  local app="$app_dir/$APP_NAME"
  local dmg="$DIST/PasteIt-${SHORT_VERSION}-${label}.dmg"

  assemble_app "$app_dir" "$binary" "$sparkle_src" "$label"
  sign_app_bundle "$app"
  notarize_app "$app" "$label"

  if [[ "$SKIP_DMG" -eq 1 ]]; then
    echo "Done (no DMG): $app"
    return 0
  fi
  create_dmg "$app" "$dmg"
}

# A layout-only reissue preserves the released application version and signature.
if [[ "$REPACK_DMG" -eq 1 ]]; then
  [[ "$SKIP_DMG" -eq 0 && "$SKIP_NOTARIZE" -eq 0 ]] || { echo "--repack-dmg requires notarized apps and DMG output" >&2; exit 1; }
  variants=(arm64 universal)
  [[ "$VARIANT" == "both" ]] || variants=("$VARIANT")
  # Validate every input before replacing any archive.
  for label in "${variants[@]}"; do
    app="$DIST/$label/$APP_NAME"
    [[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")" == "$SHORT_VERSION" ]]
    [[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app/Contents/Info.plist")" == "$BUILD_VERSION" ]]
    codesign --verify --deep --strict "$app"
    codesign -dv --verbose=4 "$app" 2>&1 | grep 'Authority=Developer ID Application:' >/dev/null
    xcrun stapler validate "$app"
  done
  for label in "${variants[@]}"; do
    create_dmg "$DIST/$label/$APP_NAME" "$DIST/PasteIt-$SHORT_VERSION-$label.dmg"
  done
  exit 0
fi

# --- build ---
rm -rf "$DIST"
mkdir -p "$DIST"

NEED_ARM64=0
NEED_X86=0
[[ "$VARIANT" == "both" || "$VARIANT" == "arm64" || "$VARIANT" == "universal" ]] && NEED_ARM64=1
[[ "$VARIANT" == "both" || "$VARIANT" == "universal" ]] && NEED_X86=1

ARM64_BIN_DIR=""
if [[ "$NEED_ARM64" -eq 1 ]]; then
  ARM64_BIN_DIR="$(bin_path_for_arch arm64)"
  build_arch arm64 "$ARM64_BIN_DIR"
fi
X86_BIN_DIR=""
if [[ "$NEED_X86" -eq 1 ]]; then
  X86_BIN_DIR="$(bin_path_for_arch x86_64)"
  build_arch x86_64 "$X86_BIN_DIR"
fi

UNIVERSAL_BIN=""
if [[ "$NEED_X86" -eq 1 ]]; then
  UNIVERSAL_BIN="$DIST/PasteIt-universal-bin"
  echo "==> lipo → $UNIVERSAL_BIN"
  lipo -create \
    "$ARM64_BIN_DIR/PasteIt" \
    "$X86_BIN_DIR/PasteIt" \
    -output "$UNIVERSAL_BIN"
  chmod +x "$UNIVERSAL_BIN"
fi

if [[ "$VARIANT" == "both" || "$VARIANT" == "arm64" ]]; then
  package_variant arm64 "$ARM64_BIN_DIR/PasteIt" "$ARM64_BIN_DIR"
fi
if [[ "$VARIANT" == "both" || "$VARIANT" == "universal" ]]; then
  # Sparkle.framework from either build dir is already fat (macos-arm64_x86_64).
  package_variant universal "$UNIVERSAL_BIN" "$ARM64_BIN_DIR"
fi

echo ""
echo "Release artifacts:"
if [[ "$VARIANT" == "both" || "$VARIANT" == "arm64" ]]; then
  echo "  App (arm64):     $DIST/arm64/$APP_NAME"
  [[ "$SKIP_DMG" -eq 0 ]] && echo "  DMG (arm64):     $DIST/PasteIt-${SHORT_VERSION}-arm64.dmg"
fi
if [[ "$VARIANT" == "both" || "$VARIANT" == "universal" ]]; then
  echo "  App (universal): $DIST/universal/$APP_NAME"
  [[ "$SKIP_DMG" -eq 0 ]] && echo "  DMG (universal): $DIST/PasteIt-${SHORT_VERSION}-universal.dmg"
fi
echo ""
echo "Next: copy DMGs to updates/, run generate-appcast.sh, upload GitHub Release mac-v${SHORT_VERSION}."
echo "See docs/mac-packaging.md and docs/mac-updates.md"
