# Mac packaging (Developer ID + notarization)

Direct distribution (GitHub Releases + Sparkle)，**不是** Mac App Store。产物：签名并公证的 `Paste It.app`，再打成 `PasteIt-{version}.dmg`。

一键脚本：[`scripts/package-release.sh`](../scripts/package-release.sh)  
更新发版：[`mac-updates.md`](mac-updates.md)

## 前置条件

本机 Keychain 需具备：

| 项 | 用途 |
| --- | --- |
| **Developer ID Application** 证书 | 签名 `.app` / Sparkle / DMG 内应用 |
| **notarytool** 凭据（Apple ID + App-specific password + Team ID） | 公证 |
| Sparkle EdDSA 私钥（Keychain） | `generate_appcast` 给更新签名 |

确认本机身份：

```sh
security find-identity -v -p codesigning | grep "Developer ID Application"
```

## 公证凭据（一次）

```sh
xcrun notarytool store-credentials "paste-it-notary" \
  --apple-id "your-apple-id@example.com" \
  --team-id "YOURTEAMID" \
  --password "xxxx-xxxx-xxxx-xxxx"
```

可选环境变量：

```sh
export PASTEIT_CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"
export PASTEIT_NOTARY_PROFILE="paste-it-notary"
```

## 打包

```sh
./scripts/package-release.sh
```

默认产出两份 DMG：`dist/PasteIt-{ver}-arm64.dmg` 与 `dist/PasteIt-{ver}-universal.dmg`。

DMG 使用 UDZO（zlib）压缩，显式设置 `compression_level = 9`，避免使用系统默认的低压缩等级。应用图标 `Assets.car` 和 `AppIcon.icns` 仅放在主应用的 `Contents/Resources/`；SwiftPM 资源包仅声明各语言的 `.lproj` 目录，不打入重复图标、宣传 PNG 或 `Localizable.xcstrings` 源表。新增语言时同步 `Package.swift` 的资源列表。打包和调试脚本在构建前清理旧的 SwiftPM 资源包，避免增量构建残留已删除的安装盘背景等资源。运行时由 `ModuleResourceBundle` 从 `Contents/Resources/PasteIt_PasteIt.bundle` 加载文案，不使用 SwiftPM 生成的 `Bundle.module`。那个访问器只查找 `.app` 根目录和编译机上的 `.build` 路径，正式安装后会在启动时崩溃。

常用选项：

```sh
./scripts/package-release.sh --local-verify
./scripts/package-release.sh --skip-notarize
./scripts/package-release.sh --skip-dmg
./scripts/package-release.sh --variant arm64
```

`--local-verify` 仅供本地快速签名验收：复用 `swift build` / `swift test` 的 debug 增量缓存构建 `arm64` 的 `dist/arm64/Paste It.app`，保留 Developer ID Application 签名与 Hardened Runtime（`--timestamp=none`），跳过公证、DMG、`dsymutil`/`strip` 和时间戳服务器请求，**不可用于对外分发**。

DMG 使用紧凑的左右拖拽安装布局：应用在左、Applications 快捷方式在右，540 × 320 pt 窗口、96 pt 图标，隐藏侧栏和工具栏。不嵌入背景图或箭头。使用固定版本的 `dmgbuild` 直接生成 Finder 布局元数据；配置见 `scripts/dmg-settings.py`，工具安装在忽略的 `.tools/dmg-layout/`。

布局参考 [VLC 的公开配置](https://github.com/videolan/vlc/blob/master/extras/package/macosx/dmg/dmg_settings.py) 与 [IINA 的打包脚本](https://github.com/iina/iina/blob/develop/other/generate_dmg.sh)：保留固定窗口和同高的左右图标，去掉项目自己的装饰背景。540 × 320 是本项目选择的尺寸。

仅重新封装现有版本的安装盘时，可运行 `./scripts/package-release.sh --repack-dmg`。它会先验证 `dist/arm64` 和 `dist/universal` 中应用的版本、Developer ID 签名及公证票据，再重新生成并签名 DMG；应用本体与版本号保持不变。替换已发布附件时必须重新签署 Sparkle 更新并同步更新源的签名和大小。

## 发版衔接

```sh
./scripts/release.sh 0.2.0
```

细节见 [`mac-updates.md`](mac-updates.md)。Sparkle 工具链由 `generate-appcast.sh` 下载到 `.tools/sparkle/`（已 gitignore）。

## 常见问题

| 现象 | 处理 |
| --- | --- |
| 找不到 Developer ID Application | 证书未下到本机 |
| `notarytool` 认证失败 | App 专用密码过期或 Team ID 错 |
| 公证被拒 Invalid signature | Sparkle 内层组件需按官方顺序重签；勿盲目 `--deep` |
| Gatekeeper 仍拦 | 检查 staple；`spctl -a -vv` / `stapler validate` |
| `codesign` 报 entitlements XML 语法错 | `PasteIt.entitlements` 禁止 XML 注释 |

## 检查命令

```sh
security find-identity -v -p codesigning
codesign -dv --verbose=4 "dist/Paste It.app"
codesign --verify --deep --strict --verbose=2 "dist/Paste It.app"
xcrun stapler validate "dist/Paste It.app"
spctl -a -vv "dist/Paste It.app"
```
