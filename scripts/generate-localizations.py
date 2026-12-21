#!/usr/bin/env python3
"""Generate Resources/Localization/Localizable.xcstrings from the translation table."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from localization_batch2 import BATCH2_LANGS, merge_batch2
from localization_batch_cjk import merge_batch_cjk
from localization_batch_ru import BATCH_RU_LANGS, merge_batch_ru

OUT = ROOT / "Resources" / "Localization" / "Localizable.xcstrings"
LPROJ_ROOT = ROOT / "Resources"

SUPPORTED_LANGS = ("en", "zh-Hans", "zh-Hant", "ja", "ko", *BATCH2_LANGS, *BATCH_RU_LANGS)

# key -> { en, zh-Hans, ja, ... }
STRINGS: dict[str, dict[str, str]] = {
    # Filter categories
    "filter.all": {"en": "All types", "zh-Hans": "全部类型", "ja": "すべての種類"},
    "filter.text": {"en": "Text", "zh-Hans": "文本", "ja": "テキスト"},
    "filter.number": {"en": "Number", "zh-Hans": "数字", "ja": "数値"},
    "filter.link": {"en": "Link", "zh-Hans": "链接", "ja": "リンク"},
    "filter.image": {"en": "Image", "zh-Hans": "图片", "ja": "画像"},
    "filter.file": {"en": "File", "zh-Hans": "文件", "ja": "ファイル"},
    "filter.byType": {"en": "Filter by type", "zh-Hans": "按类型筛选", "ja": "種類で絞り込み"},
    "filter.clear": {"en": "Clear type filter", "zh-Hans": "清除类型筛选", "ja": "種類フィルタを解除"},
    # Timeline tabs
    "tab.default": {"en": "Default", "zh-Hans": "默认", "ja": "デフォルト"},
    "tab.pinned": {"en": "Pinned", "zh-Hans": "已固定", "ja": "ピン留め"},
    "tab.folder": {"en": "Folder", "zh-Hans": "文件夹", "ja": "フォルダ"},
    # Clip types
    "clipType.text": {"en": "Text", "zh-Hans": "文本", "ja": "テキスト"},
    "clipType.richText": {"en": "Rich Text", "zh-Hans": "富文本", "ja": "リッチテキスト"},
    "clipType.html": {"en": "HTML", "zh-Hans": "HTML", "ja": "HTML"},
    "clipType.image": {"en": "Image", "zh-Hans": "图片", "ja": "画像"},
    "clipType.file": {"en": "File", "zh-Hans": "文件", "ja": "ファイル"},
    "clipType.url": {"en": "Link", "zh-Hans": "链接", "ja": "リンク"},
    "clipType.mixed": {"en": "Mixed", "zh-Hans": "混合", "ja": "混合"},
    "clipType.folder": {"en": "Folder", "zh-Hans": "文件夹", "ja": "フォルダ"},
    "clipType.empty": {"en": "Empty", "zh-Hans": "空", "ja": "空"},
    "clipPreview.oneCharacter": {"en": "1 character", "zh-Hans": "1 个字符", "ja": "1 文字"},
    "clipPreview.characters": {"en": "%lld characters", "zh-Hans": "%lld 个字符", "ja": "%lld 文字"},
    # Keep history
    "keepHistory.oneDay": {"en": "1 Day", "zh-Hans": "1 天", "ja": "1 日"},
    "keepHistory.oneWeek": {"en": "1 Week", "zh-Hans": "1 周", "ja": "1 週間"},
    "keepHistory.oneMonth": {"en": "1 Month", "zh-Hans": "1 个月", "ja": "1 か月"},
    "keepHistory.forever": {"en": "Forever", "zh-Hans": "永久", "ja": "無期限"},
    # Paste stack
    "stack.fifo": {"en": "First in, first out", "zh-Hans": "先进先出", "ja": "先入れ先出し"},
    "stack.lifo": {"en": "Last in, first out", "zh-Hans": "后进先出", "ja": "後入れ先出し"},
    "stack.fifoHelp": {
        "en": "Copy order. Click to reverse.",
        "zh-Hans": "按复制顺序。点击切换方向。",
        "ja": "コピー順。クリックで反転。",
    },
    "stack.lifoHelp": {
        "en": "Newest first. Click for copy order.",
        "zh-Hans": "最新优先。点击切换为复制顺序。",
        "ja": "新しい順。クリックでコピー順に。",
    },
    "stack.paste": {"en": "Paste", "zh-Hans": "粘贴", "ja": "ペースト"},
    "stack.open": {"en": "Open Paste Stack", "zh-Hans": "打开粘贴堆栈", "ja": "ペーストスタックを開く"},
    "stack.close": {"en": "Close Paste Stack", "zh-Hans": "关闭粘贴堆栈", "ja": "ペーストスタックを閉じる"},
    "stack.title": {"en": "Stack", "zh-Hans": "堆栈", "ja": "スタック"},
    "stack.statusWithCount": {"en": "Stack · %lld", "zh-Hans": "堆栈 · %lld", "ja": "スタック · %lld"},
    "stack.collecting": {"en": "Collecting", "zh-Hans": "收集中", "ja": "収集中"},
    "stack.closeHelp": {"en": "Close Paste Stack (⇧⌘C)", "zh-Hans": "关闭粘贴堆栈 (⇧⌘C)", "ja": "ペーストスタックを閉じる (⇧⌘C)"},
    "stack.pasteNext": {"en": "⌘V pastes next", "zh-Hans": "⌘V 粘贴下一项", "ja": "⌘V で次をペースト"},
    "stack.emptyTitle": {"en": "Copy to fill the stack", "zh-Hans": "复制内容以填充栈", "ja": "コピーしてスタックを埋める"},
    "stack.emptySubtitle": {"en": "Then ⌘V in any app", "zh-Hans": "然后在任意应用中按 ⌘V", "ja": "その後、任意のアプリで ⌘V"},
    "stack.accessibilityHint": {
        "en": "Grant Accessibility so ⌘V can advance the stack",
        "zh-Hans": "请允许辅助功能权限，以便 ⌘V 可推进堆栈",
        "ja": "⌘V でスタックを進めるにはアクセシビリティを許可してください",
    },
    "stack.resizeHelp": {"en": "Drag to resize height", "zh-Hans": "拖动以调整高度", "ja": "ドラッグで高さを変更"},
    "stack.moveToNext": {"en": "Move to Next", "zh-Hans": "移到下一项", "ja": "次へ移動"},
    "stack.delete": {"en": "Delete", "zh-Hans": "删除", "ja": "削除"},
    # Menu bar
    "menu.openPaste": {"en": "Open Paste", "zh-Hans": "打开剪贴板", "ja": "クリップボードを開く"},
    "menu.clearStack": {"en": "Clear Paste Stack", "zh-Hans": "清空粘贴堆栈", "ja": "ペーストスタックをクリア"},
    "menu.pastePlain": {"en": "Paste Without Formatting", "zh-Hans": "粘贴为纯文本", "ja": "書式なしでペースト"},
    "menu.pauseCapture": {"en": "Pause Capture", "zh-Hans": "暂停捕获", "ja": "キャプチャを一時停止"},
    "menu.resumeCapture": {"en": "Resume Capture", "zh-Hans": "恢复捕获", "ja": "キャプチャを再開"},
    "menu.mcp": {"en": "MCP", "zh-Hans": "MCP", "ja": "MCP"},
    "menu.copyMcpURL": {"en": "Copy MCP URL", "zh-Hans": "复制 MCP 地址", "ja": "MCP URL をコピー"},
    "menu.preferences": {"en": "Preferences…", "zh-Hans": "偏好设置…", "ja": "環境設定…"},
    "menu.checkUpdates": {"en": "Check for Updates…", "zh-Hans": "检查更新…", "ja": "アップデートを確認…"},
    "menu.quit": {"en": "Quit Paste It", "zh-Hans": "退出 Paste It", "ja": "Paste It を終了"},
    "menu.more": {"en": "More", "zh-Hans": "更多", "ja": "その他"},
    "menu.statusTooltip": {
        "en": "Paste It — hold ⌘C / ⌘V to press the keys",
        "zh-Hans": "Paste It — 按住 ⌘C / ⌘V 查看按键",
        "ja": "Paste It — ⌘C / ⌘V を押し続けてキーを表示",
    },
    "menu.statusClickHint": {
        "en": "Left-click: timeline · Right-click: menu",
        "zh-Hans": "左键：时间线 · 右键：菜单",
        "ja": "左クリック：タイムライン · 右クリック：メニュー",
    },
    # Timeline
    "timeline.clearFilter": {"en": "Clear filter", "zh-Hans": "清除筛选", "ja": "フィルタを解除"},
    "timeline.selectedCount": {
        "en": "%lld selected — Return to paste",
        "zh-Hans": "已选 %lld 项 — 按 Return 键粘贴",
        "ja": "%lld 件選択 — Return でペースト",
    },
    "timeline.newFolder": {"en": "New Folder", "zh-Hans": "新建文件夹", "ja": "新規フォルダ"},
    "timeline.newFolderHelp": {"en": "New Folder", "zh-Hans": "新建文件夹", "ja": "新規フォルダ"},
    "timeline.search": {"en": "Search (⌘F)", "zh-Hans": "搜索 (⌘F)", "ja": "検索 (⌘F)"},
    "timeline.typeToSearch": {"en": "Type to search…", "zh-Hans": "直接输入以搜索…", "ja": "入力して検索…"},
    "timeline.searchHistory": {"en": "Search history", "zh-Hans": "搜索历史", "ja": "履歴を検索"},
    "timeline.searchAllHistory": {"en": "Search All History", "zh-Hans": "在全部历史中搜索", "ja": "すべての履歴を検索"},
    "timeline.clearFilters": {"en": "Clear Filters", "zh-Hans": "清除筛选条件", "ja": "フィルタをすべて解除"},
    "timeline.clearSearch": {"en": "Clear Search", "zh-Hans": "清除搜索", "ja": "検索をクリア"},
    "timeline.noMatch": {"en": "No matching clips", "zh-Hans": "没有匹配的剪贴项", "ja": "一致する項目がありません"},
    "timeline.noMatchesInScope": {
        "en": "No matches in %@",
        "zh-Hans": "在「%@」中未找到匹配项",
        "ja": "「%@」に一致する項目がありません",
    },
    "filter.date.header": {"en": "Filter by date", "zh-Hans": "按日期筛选", "ja": "日付でフィルタ"},
    "filter.date.all": {"en": "Any time", "zh-Hans": "不限时间", "ja": "すべての期間"},
    "filter.date.today": {"en": "Today", "zh-Hans": "今天", "ja": "今日"},
    "filter.date.week": {"en": "Past 7 days", "zh-Hans": "最近 7 天", "ja": "過去 7 日間"},
    "filter.date.month": {"en": "Past 30 days", "zh-Hans": "最近 30 天", "ja": "過去 30 日間"},
    "filter.source.header": {"en": "Filter by app", "zh-Hans": "按应用筛选", "ja": "アプリでフィルタ"},
    "filter.source.all": {"en": "All apps", "zh-Hans": "所有应用", "ja": "すべてのアプリ"},
    "filter.clearAll": {"en": "Clear all filters", "zh-Hans": "清除所有筛选", "ja": "すべてのフィルタを解除"},
    "filter.clearDate": {"en": "Clear date filter", "zh-Hans": "清除日期筛选", "ja": "日付フィルタを解除"},
    "filter.clearSource": {"en": "Clear app filter", "zh-Hans": "清除应用筛选", "ja": "アプリフィルタを解除"},
    "timeline.noTypeInPinned": {
        "en": "No %@ clips in Pinned",
        "zh-Hans": "已固定中没有 %@ 类型的剪贴项",
        "ja": "ピン留めに %@ の項目はありません",
    },
    "timeline.noTypeInFolder": {
        "en": "No %@ clips in this folder",
        "zh-Hans": "此文件夹中没有 %@ 类型的剪贴项",
        "ja": "このフォルダに %@ の項目はありません",
    },
    "timeline.noType": {
        "en": "No %@ clips",
        "zh-Hans": "没有 %@ 类型的剪贴项",
        "ja": "%@ の項目はありません",
    },
    "timeline.emptyDefault": {
        "en": "Copy something to build your clipboard history",
        "zh-Hans": "复制一些内容以建立剪贴板历史",
        "ja": "コピーしてクリップボード履歴を作成",
    },
    "timeline.emptyPinned": {
        "en": "Pin clips to keep them here permanently",
        "zh-Hans": "固定剪贴项以永久保留在此",
        "ja": "ピン留めしてここに常に表示",
    },
    "timeline.emptyFolder": {
        "en": "Add clips to this folder from the context menu",
        "zh-Hans": "从右键菜单将剪贴项添加到此文件夹",
        "ja": "コンテキストメニューからこのフォルダに追加",
    },
    "timeline.unpin": {"en": "Unpin", "zh-Hans": "取消固定", "ja": "ピン留めを解除"},
    "timeline.pin": {"en": "Pin", "zh-Hans": "固定", "ja": "ピン留め"},
    "timeline.addToFolder": {"en": "Add to Folder", "zh-Hans": "添加到文件夹", "ja": "フォルダに追加"},
    "timeline.removeFromFolder": {"en": "Remove from Folder", "zh-Hans": "从文件夹移除", "ja": "フォルダから削除"},
    "timeline.delete": {"en": "Delete", "zh-Hans": "删除", "ja": "削除"},
    "timeline.removeFromFolderAction": {"en": "Remove from Folder", "zh-Hans": "从文件夹移除", "ja": "フォルダから削除"},
    "timeline.copy": {"en": "Copy to Clipboard", "zh-Hans": "复制到剪贴板", "ja": "クリップボードにコピー"},
    "timeline.copyPlain": {"en": "Copy as Plain Text", "zh-Hans": "复制为纯文本", "ja": "プレーンテキストでコピー"},
    "timeline.edit": {"en": "Edit", "zh-Hans": "编辑", "ja": "編集"},
    "timeline.cancel": {"en": "Cancel", "zh-Hans": "取消", "ja": "キャンセル"},
    "timeline.create": {"en": "Create", "zh-Hans": "创建", "ja": "作成"},
    # Settings tabs
    "settings.tab.about": {"en": "About", "zh-Hans": "关于", "ja": "このアプリについて"},
    "settings.tab.general": {"en": "General", "zh-Hans": "通用", "ja": "一般"},
    "settings.tab.privacy": {"en": "Privacy", "zh-Hans": "隐私", "ja": "プライバシー"},
    "settings.tab.folders": {"en": "Folders", "zh-Hans": "文件夹", "ja": "フォルダ"},
    "settings.tab.stack": {"en": "Stack", "zh-Hans": "粘贴堆栈", "ja": "スタック"},
    "settings.tab.storage": {"en": "Storage", "zh-Hans": "存储", "ja": "ストレージ"},
    "settings.version": {"en": "Paste It %@ (%@)", "zh-Hans": "Paste It %@ (%@)", "ja": "Paste It %@ (%@)"},
    "settings.aboutBlurb": {
        "en": "Paste It is a local-first clipboard manager. History stays on this Mac.",
        "zh-Hans": "Paste It 是一款本地优先的剪贴板管理器。历史记录仅保存在本 Mac。",
        "ja": "Paste It はローカル優先のクリップボードマネージャーです。履歴はこの Mac にのみ保存されます。",
    },
    "settings.versionLabel": {"en": "Version", "zh-Hans": "版本", "ja": "バージョン"},
    "settings.showTutorial": {"en": "Show Tutorial…", "zh-Hans": "显示教程…", "ja": "チュートリアルを表示…"},
    "settings.whatsNew": {"en": "What's New…", "zh-Hans": "新功能…", "ja": "新機能…"},
    "settings.checkingUpdates": {"en": "Checking for updates…", "zh-Hans": "正在检查更新…", "ja": "アップデートを確認中…"},
    "settings.pauseCapture": {"en": "Pause clipboard capture", "zh-Hans": "暂停剪贴板捕获", "ja": "クリップボードのキャプチャを一時停止"},
    "settings.pastePlainDefault": {
        "en": "Paste as plain text by default",
        "zh-Hans": "默认粘贴为纯文本",
        "ja": "デフォルトでプレーンテキストとしてペースト",
    },
    "settings.plainTextFootnote": {
        "en": "⌃⌘V pastes once as plain text, then restores the original clipboard (Accessibility required to auto-paste). In the timeline, ⇧↩ pastes the selection as plain text.",
        "zh-Hans": "⌃⌘V 会粘贴一次纯文本，然后恢复原来的剪贴板内容（自动粘贴需要辅助功能权限）。在时间轴中，⇧↩ 会将所选内容粘贴为纯文本。",
        "ja": "⌃⌘V で一度プレーンテキストをペーストし、元のクリップボードを復元します（自動ペーストにはアクセシビリティが必要）。タイムラインでは ⇧↩ で選択項目をプレーンテキストとしてペーストします。",
    },
    "settings.launchAtLogin": {"en": "Launch at login", "zh-Hans": "登录时启动", "ja": "ログイン時に起動"},
    "settings.keepHistory": {"en": "Keep history", "zh-Hans": "保留历史", "ja": "履歴の保持"},
    "settings.maxHistoryItems": {"en": "Max history items", "zh-Hans": "最大历史条数", "ja": "履歴の最大件数"},
    "settings.clipboardPolling": {"en": "Clipboard polling", "zh-Hans": "剪贴板轮询", "ja": "クリップボードのポーリング"},
    "settings.seconds": {"en": "s", "zh-Hans": "秒", "ja": "秒"},
    "settings.stackDirection": {"en": "Default paste direction", "zh-Hans": "默认粘贴方向", "ja": "デフォルトのペースト方向"},
    "settings.stackFootnote": {
        "en": "⇧⌘C opens or closes Paste Stack. While the stack has items, ⌘V in any app pastes the next one (Accessibility required). Runtime controls live in the Stack panel and the ⋯ menu.",
        "zh-Hans": "⇧⌘C 可打开或关闭粘贴堆栈。堆栈中有内容时，在任意应用中按 ⌘V 可粘贴下一项（需辅助功能权限）。运行时控制位于堆栈面板和 ⋯ 菜单。",
        "ja": "⇧⌘C でペーストスタックを開閉。スタックに項目がある間、任意のアプリで ⌘V が次をペーストします（アクセシビリティが必要）。実行時の操作はスタックパネルと ⋯ メニューにあります。",
    },
    "settings.maxBinaryStorage": {
        "en": "Max binary storage: %lld MB",
        "zh-Hans": "最大二进制存储：%lld MB",
        "ja": "最大バイナリ容量：%lld MB",
    },
    "settings.pruneNow": {"en": "Prune Now", "zh-Hans": "立即清理", "ja": "今すぐ整理"},
    "settings.clearKeepPinned": {
        "en": "Clear History, Keep Pinned",
        "zh-Hans": "清除历史，保留已固定",
        "ja": "履歴を消去（ピン留めは保持）",
    },
    "settings.clearAllHistory": {"en": "Clear All History", "zh-Hans": "清除全部历史", "ja": "履歴をすべて消去"},
    # Folders settings
    "folders.pinnedFooter": {
        "en": "The Pinned tab cannot be renamed or deleted. Use Pin / Unpin on clips to manage its contents.",
        "zh-Hans": "「已固定」标签无法重命名或删除。在剪贴项上使用固定/取消固定来管理内容。",
        "ja": "「ピン留め」タブは名前変更・削除できません。項目のピン留め/解除で内容を管理します。",
    },
    "folders.noCustom": {"en": "No custom folders", "zh-Hans": "没有自定义文件夹", "ja": "カスタムフォルダはありません"},
    "folders.rename": {"en": "Rename…", "zh-Hans": "重命名…", "ja": "名前を変更…"},
    "folders.addHelp": {"en": "Add Folder", "zh-Hans": "添加文件夹", "ja": "フォルダを追加"},
    "folders.renameHelp": {"en": "Rename Folder", "zh-Hans": "重命名文件夹", "ja": "フォルダ名を変更"},
    "folders.deleteHelp": {"en": "Delete Folder", "zh-Hans": "删除文件夹", "ja": "フォルダを削除"},
    "folders.footer": {
        "en": "Create up to %lld custom folders. They appear as tabs next to Default and Pinned. Clips in folders are kept when history is pruned.",
        "zh-Hans": "最多创建 %lld 个自定义文件夹。它们会显示在「默认」和「已固定」旁的标签中。清理历史时文件夹中的剪贴项会保留。",
        "ja": "カスタムフォルダは最大 %lld 個。デフォルトとピン留めの隣のタブに表示されます。履歴整理時もフォルダ内の項目は保持されます。",
    },
    "folders.renameTitle": {"en": "Rename Folder", "zh-Hans": "重命名文件夹", "ja": "フォルダ名を変更"},
    "folders.namePlaceholder": {"en": "Folder name", "zh-Hans": "文件夹名称", "ja": "フォルダ名"},
    "folders.renameConfirm": {"en": "Rename", "zh-Hans": "重命名", "ja": "名前を変更"},
    # Privacy
    "privacy.analytics": {"en": "Analytics", "zh-Hans": "分析", "ja": "アナリティクス"},
    "privacy.shareAnalytics": {
        "en": "Share anonymous usage analytics",
        "zh-Hans": "分享匿名使用分析",
        "ja": "匿名の利用状況分析を共有",
    },
    "privacy.whatWeCollect": {"en": "What we collect", "zh-Hans": "我们收集的内容", "ja": "収集するデータ"},
    "privacy.eventsBlurb": {
        "en": "Events help improve Paste It (activation, panel use, updates). Data is anonymous and sent to PostHog when enabled.",
        "zh-Hans": "事件数据有助于改进 Paste It（激活、面板使用、更新等）。启用后匿名发送至 PostHog。",
        "ja": "イベントは Paste It の改善に役立ちます（有効化、パネル利用、アップデートなど）。有効時は匿名で PostHog に送信されます。",
    },
    "privacy.neverCollected": {"en": "Never collected", "zh-Hans": "永不收集", "ja": "収集しないもの"},
    "privacy.productEvents": {"en": "Product events", "zh-Hans": "产品事件", "ja": "プロダクトイベント"},
    "privacy.fullDisclosure": {"en": "Full disclosure on GitHub", "zh-Hans": "GitHub 上的完整说明", "ja": "GitHub で完全な開示"},
    "privacy.analyticsFooter": {
        "en": "Optional. Off means no events are sent. See %@ in the open-source repo.",
        "zh-Hans": "可选。关闭后不会发送任何事件。详见开源仓库中的 %@。",
        "ja": "任意です。オフの場合イベントは送信されません。オープンソースリポジトリの %@ を参照してください。",
    },
    "privacy.noIgnoredApps": {"en": "No ignored apps", "zh-Hans": "没有忽略的应用", "ja": "無視するアプリはありません"},
    "privacy.addApp": {"en": "Add App", "zh-Hans": "添加应用", "ja": "アプリを追加"},
    "privacy.removeApp": {"en": "Remove App", "zh-Hans": "移除应用", "ja": "アプリを削除"},
    "privacy.ignoredApps": {"en": "Ignored Apps", "zh-Hans": "忽略的应用", "ja": "無視するアプリ"},
    "privacy.ignoredAppsFooter": {
        "en": "Copies made in these apps are never saved to history. Use this for password managers and other sensitive apps.",
        "zh-Hans": "这些应用中的复制内容不会保存到历史。适用于密码管理器等敏感应用。",
        "ja": "これらのアプリでのコピーは履歴に保存されません。パスワードマネージャーなどに使用してください。",
    },
    "privacy.protectedContent": {"en": "Protected Content", "zh-Hans": "受保护内容", "ja": "保護されたコンテンツ"},
    "privacy.protectedBlurb": {
        "en": "Sensitive clipboard markers from apps — such as password fields and temporary clips — are ignored automatically.",
        "zh-Hans": "来自应用的敏感剪贴板标记（如密码字段和临时剪贴）会自动忽略。",
        "ja": "パスワード欄や一時クリップなど、アプリの機密クリップボードマーカーは自動的に無視されます。",
    },
    "privacy.protectedFooter": {
        "en": "Ignored Apps skip everything from a whole app. Protected Content skips only marked sensitive pasteboard data, from any app.",
        "zh-Hans": "忽略的应用会跳过整个应用的所有内容。受保护内容仅跳过任何应用中标记为敏感的剪贴板数据。",
        "ja": "無視するアプリはアプリ全体をスキップします。保護されたコンテンツは、任意のアプリで機密とマークされたペーストボードデータのみをスキップします。",
    },
    "privacy.addIgnoredApp": {"en": "Add Ignored App", "zh-Hans": "添加忽略的应用", "ja": "無視するアプリを追加"},
    "privacy.chooseApp": {"en": "Choose…", "zh-Hans": "选择…", "ja": "選択…"},
    "privacy.search": {"en": "Search", "zh-Hans": "搜索", "ja": "検索"},
    "privacy.loadingApps": {"en": "Loading apps…", "zh-Hans": "正在加载应用…", "ja": "アプリを読み込み中…"},
    "privacy.chooseAppPanel": {"en": "Choose an app to ignore", "zh-Hans": "选择要忽略的应用", "ja": "無視するアプリを選択"},
    # Onboarding
    "onboarding.capture.title": {"en": "Copy to save", "zh-Hans": "复制即保存", "ja": "コピーして保存"},
    "onboarding.paste.title": {"en": "Pick from the timeline", "zh-Hans": "从时间线选取", "ja": "タイムラインから選択"},
    "onboarding.browse.title": {"en": "Preview & edit", "zh-Hans": "预览与编辑", "ja": "プレビューと編集"},
    "onboarding.organize.title": {"en": "Multi-select paste", "zh-Hans": "多选粘贴", "ja": "複数選択してペースト"},
    "onboarding.stack.title": {"en": "Paste Stack", "zh-Hans": "粘贴堆栈", "ja": "ペーストスタック"},
    "onboarding.capture.caption": {
        "en": "Copy anything — Paste It saves it and flashes ⌘C in the menu bar.",
        "zh-Hans": "复制任意内容 — Paste It 会保存并在菜单栏闪烁 ⌘C。",
        "ja": "何でもコピー — Paste It が保存し、メニューバーで ⌘C を点滅させます。",
    },
    "onboarding.paste.caption": {
        "en": "⇧⌘V opens history. Double-click a clip, then ⌘V — or ⌃⌘V to paste without formatting.",
        "zh-Hans": "⇧⌘V 打开历史。双击剪贴项后按 ⌘V — 或 ⌃⌘V 无格式粘贴。",
        "ja": "⇧⌘V で履歴を開く。項目をダブルクリックして ⌘V — または ⌃⌘V で書式なしペースト。",
    },
    "onboarding.browse.caption": {
        "en": "Press Space to preview above the timeline. Click the text to edit.",
        "zh-Hans": "按空格键在时间线上方预览。点击文本可编辑。",
        "ja": "スペースでタイムライン上にプレビュー。テキストをクリックして編集。",
    },
    "onboarding.organize.caption": {
        "en": "⌘-click several clips, then press Return to paste them in order.",
        "zh-Hans": "⌘-点击多个剪贴项，然后按 Return 按顺序粘贴。",
        "ja": "⌘-クリックで複数選択し、Return で順にペースト。",
    },
    "onboarding.stack.caption": {
        "en": "⇧⌘C opens a queue on the right. Copy several things, then ⌘V in the target app to paste them one by one.",
        "zh-Hans": "⇧⌘C 在右侧打开队列。复制多项后，在目标应用中按 ⌘V 逐一粘贴。",
        "ja": "⇧⌘C で右にキューを開く。複数コピー後、対象アプリで ⌘V を押して順にペースト。",
    },
    "onboarding.step.copy": {"en": "Copy", "zh-Hans": "复制", "ja": "コピー"},
    "onboarding.step.saved": {"en": "Saved", "zh-Hans": "已保存", "ja": "保存済み"},
    "onboarding.step.open": {"en": "Open", "zh-Hans": "打开", "ja": "開く"},
    "onboarding.step.doubleClick": {"en": "Double-click", "zh-Hans": "双击", "ja": "ダブルクリック"},
    "onboarding.step.paste": {"en": "Paste", "zh-Hans": "粘贴", "ja": "ペースト"},
    "onboarding.step.plain": {"en": "Plain", "zh-Hans": "纯文本", "ja": "プレーン"},
    "onboarding.step.space": {"en": "Space", "zh-Hans": "空格", "ja": "スペース"},
    "onboarding.step.preview": {"en": "Preview", "zh-Hans": "预览", "ja": "プレビュー"},
    "onboarding.step.edit": {"en": "Edit", "zh-Hans": "编辑", "ja": "編集"},
    "onboarding.step.cmdClick": {"en": "⌘-click", "zh-Hans": "⌘-点击", "ja": "⌘-クリック"},
    "onboarding.step.order": {"en": "Order", "zh-Hans": "顺序", "ja": "順序"},
    "onboarding.step.return": {"en": "Return", "zh-Hans": "Return", "ja": "Return"},
    "onboarding.demo.next": {"en": "NEXT", "zh-Hans": "下一步", "ja": "次へ"},
    "onboarding.demo.clickToEdit": {"en": "Click to edit", "zh-Hans": "点击编辑", "ja": "クリックして編集"},
    "onboarding.demo.copyToCollect": {"en": "Copy to collect", "zh-Hans": "复制以收集", "ja": "コピーして収集"},
    "onboarding.demo.doubleClick": {"en": "Double-click", "zh-Hans": "双击", "ja": "ダブルクリック"},
    # Misc
    "common.cancel": {"en": "Cancel", "zh-Hans": "取消", "ja": "キャンセル"},
    "common.delete": {"en": "Delete", "zh-Hans": "删除", "ja": "削除"},
    "common.create": {"en": "Create", "zh-Hans": "创建", "ja": "作成"},
}


# Product experience: primary actions, permission recovery, and removal undo.
STRINGS.update({
    "removal.undoShort": {
        "en": "Undo",
        "zh-Hans": "撤销",
        "ja": "取り消す"
    },
    "removal.namedFolder": {
        "en": "Remove from “%@”",
        "zh-Hans": "从「%@」移除",
        "ja": "「%@」から取り除く"
    },
    "removal.removedFolder": {
        "en": "Removed from “%@”",
        "zh-Hans": "已从「%@」移除",
        "ja": "「%@」から取り除きました"
    },
    "removal.removedHistory": {
        "en": "Removed from History",
        "zh-Hans": "已从历史移除",
        "ja": "履歴から取り除きました"
    },
    "removal.unpinned": {
        "en": "Unpinned",
        "zh-Hans": "已取消置顶",
        "ja": "ピン留めを解除しました"
    },
    "removal.restored": {
        "en": "Removal undone",
        "zh-Hans": "已撤销移除",
        "ja": "取り除きを取り消しました"
    }
})

STRINGS.update({
    "action.paste": {
        "en": "Direct Paste",
        "zh-Hans": "直接粘贴",
        "ja": "直接ペースト"
    },
    "action.copyOnly": {
        "en": "Copy Only",
        "zh-Hans": "仅复制",
        "ja": "コピーのみ"
    },
    "action.cannotEdit": {
        "en": "Editing is not available for this clip",
        "zh-Hans": "此剪贴项不支持编辑",
        "ja": "この項目は編集できません"
    },
    "removal.everywhere": {
        "en": "Delete Everywhere",
        "zh-Hans": "从所有位置删除",
        "ja": "すべての場所から削除"
    },
    "removal.everywhereDetail": {
        "en": "Delete this clip from history, Pinned, and all folders? This cannot be undone.",
        "zh-Hans": "从历史、置顶和所有文件夹中删除此项？此操作无法撤销。",
        "ja": "履歴、ピン留め、すべてのフォルダからこの項目を削除しますか？取り消しできません。"
    },
    "action.dismiss": {
        "en": "Dismiss message",
        "zh-Hans": "关闭提示",
        "ja": "メッセージを閉じる"
    },
    "action.retry": {
        "en": "Retry",
        "zh-Hans": "重试",
        "ja": "再試行"
    },
    "action.returnToApp": {
        "en": "Return to App",
        "zh-Hans": "返回目标应用",
        "ja": "アプリに戻る"
    },
    "action.selectionCount": {
        "en": "%lld selected",
        "zh-Hans": "已选 %lld 项",
        "ja": "%lld 件選択"
    },
    "removal.undo": {
        "en": "Undo Removal",
        "zh-Hans": "撤销移除",
        "ja": "取り除きを取り消す"
    },
    "removal.undoHelp": {
        "en": "Undo recent removals for 30 seconds (⌘Z).",
        "zh-Hans": "30 秒内可撤销最近的移除（⌘Z）。",
        "ja": "30秒以内の取り除きを取り消します（⌘Z）。"
    },
    "action.enablePaste": {
        "en": "Enable Direct Paste",
        "zh-Hans": "启用直接粘贴",
        "ja": "直接ペーストを有効にする"
    },
    "removal.stillSaved": {
        "en": "Removed from History; still saved in Pinned or folders",
        "zh-Hans": "已从历史移除，仍保存在置顶或文件夹中",
        "ja": "履歴から取り除きました。ピン留めまたはフォルダには残っています"
    },
    "removal.history": {
        "en": "Remove from History",
        "zh-Hans": "从历史移除",
        "ja": "履歴から取り除く"
    },
    "action.copySingle": {
        "en": "Select one clip to copy. Use ⇧Return to paste multiple clips as plain text.",
        "zh-Hans": "请选择一项进行复制。多项可用 ⇧Return 按纯文本粘贴。",
        "ja": "コピーする項目を1つ選択してください。複数項目は ⇧Return でプレーンテキストとしてペーストできます。"
    },
    "action.writeFailed": {
        "en": "Could not copy this clip. Its content or attachment may be unavailable. Restore the file, then retry.",
        "zh-Hans": "无法复制此项，内容或附件可能不可用。请恢复文件后重试。",
        "ja": "内容または添付ファイルを利用できないためコピーできませんでした。ファイルを復元して再試行してください。"
    },
    "action.copiedManual": {
        "en": "Copied. Return to your app and press ⌘V. Enable Accessibility for direct paste.",
        "zh-Hans": "已复制。返回目标应用后按 ⌘V。开启辅助功能即可直接粘贴。",
        "ja": "コピーしました。対象アプリに戻って ⌘V を押してください。直接ペーストにはアクセシビリティを許可してください。"
    },
    "action.copied": {
        "en": "Copied to Clipboard",
        "zh-Hans": "已复制到剪贴板",
        "ja": "クリップボードにコピーしました"
    },
    "action.multiPermission": {
        "en": "Enable Accessibility to paste multiple clips, or select one clip to copy manually.",
        "zh-Hans": "请启用辅助功能以粘贴多项，或选择一项复制后手动粘贴。",
        "ja": "複数項目のペーストにはアクセシビリティを許可するか、1項目を選んで手動でコピー・ペーストしてください。"
    },
    "action.focusChanged": {
        "en": "Paste stopped because the destination or permission changed. Focus your destination and try the remaining clips again.",
        "zh-Hans": "目标应用或权限已变化，粘贴已停止。请聚焦目标位置后重试剩余项。",
        "ja": "対象アプリまたは権限が変わったため停止しました。対象にフォーカスして残りの項目を再試行してください。"
    },
    "action.pasteSent": {
        "en": "Paste request sent",
        "zh-Hans": "已发送粘贴请求",
        "ja": "ペースト要求を送信しました"
    },
    "removal.confirmTitle": {
        "en": "Review History Cleanup",
        "zh-Hans": "确认历史清理范围",
        "ja": "履歴の整理内容を確認"
    },
    "removal.confirmCount": {
        "en": "%lld clips will be permanently deleted. This cannot be undone and ends removal undo.",
        "zh-Hans": "将永久删除 %lld 项。此操作无法撤销，并会结束之前的移除撤销。",
        "ja": "%lld 件を完全に削除します。この操作と以前の項目の削除を取り消せなくなります。"
    },
    "removal.keepSaved": {
        "en": "Pinned clips and clips in folders will be kept.",
        "zh-Hans": "置顶和文件夹中的内容将保留。",
        "ja": "ピン留めとフォルダ内の項目は保持されます。"
    },
    "removal.includeSaved": {
        "en": "This includes Pinned and every folder. The folders themselves will remain.",
        "zh-Hans": "包括置顶和所有文件夹中的内容，文件夹本身将保留。",
        "ja": "ピン留めとすべてのフォルダ内の項目を含みます。フォルダ自体は保持されます。"
    },
    "removal.newRetention": {
        "en": "New retention period: %@",
        "zh-Hans": "新的保留期限：%@",
        "ja": "新しい保存期間：%@"
    },
    "removal.confirmDelete": {
        "en": "Delete Reviewed Clips",
        "zh-Hans": "删除已确认的记录",
        "ja": "確認した項目を削除"
    },
    "removal.failedTitle": {
        "en": "History Was Not Changed",
        "zh-Hans": "历史记录未更改",
        "ja": "履歴は変更されませんでした"
    },
    "action.setting": {
        "en": "Timeline primary action",
        "zh-Hans": "时间线主要操作",
        "ja": "タイムラインの主操作"
    },
    "action.settingDetail": {
        "en": "Double-click, Return, and ⌘1–9 use the selected action. Direct Paste is the default. ⇧Return always pastes plain text.",
        "zh-Hans": "双击、Return 和 ⌘1–9 统一执行所选操作，默认直接粘贴。⇧Return 始终按纯文本粘贴。",
        "ja": "ダブルクリック・Return・⌘1–9は選択した操作を実行します。既定は直接ペーストです。⇧Returnは常にプレーンテキストでペーストします。"
    },
    "removal.clearKeepSaved": {
        "en": "Clear History, Keep Pinned & Folders…",
        "zh-Hans": "清空历史，保留置顶和文件夹…",
        "ja": "履歴を消去し、ピン留めとフォルダを保持…"
    },
    "action.permissionReady": {
        "en": "Direct paste is enabled",
        "zh-Hans": "已启用直接粘贴",
        "ja": "直接ペーストは有効です"
    },
    "action.permissionNeeded": {
        "en": "Direct paste needs Accessibility",
        "zh-Hans": "直接粘贴需要辅助功能权限",
        "ja": "直接ペーストにはアクセシビリティが必要です"
    },
    "action.permissionDetail": {
        "en": "Accessibility lets Paste It send ⌘V to your destination app. You can still copy clips and paste them manually without granting access.",
        "zh-Hans": "辅助功能允许 Paste It 向目标应用发送 ⌘V。未授权也可以复制内容后手动粘贴。",
        "ja": "アクセシビリティを許可すると対象アプリに ⌘V を送信できます。許可しなくてもコピーして手動でペーストできます。"
    },
    "removal.saveFailed": {
        "en": "Could not save the change. Your history has been restored; try again.",
        "zh-Hans": "无法保存更改，已恢复历史记录，请重试。",
        "ja": "変更を保存できませんでした。履歴を復元しました。再試行してください。"
    },
    "action.tutorial": {
        "en": "Select a clip, ⌘C to copy, then ⌘V in your app. Choose Direct Paste in Settings for one-step reuse.",
        "zh-Hans": "选中一项，按 ⌘C 复制，再到目标应用按 ⌘V。可在设置中选择直接粘贴以一步完成。",
        "ja": "項目を選んで ⌘C でコピーし、対象アプリで ⌘V。設定で直接ペーストを選ぶと一度の操作で再利用できます。"
    }
})


def escape_strings_value(value: str) -> str:
    return value.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def write_strings_files(strings: dict[str, dict[str, str]], out_dir: Path) -> None:
    for lang in SUPPORTED_LANGS:
        lproj = out_dir / f"{lang}.lproj"
        lproj.mkdir(parents=True, exist_ok=True)
        lines = []
        for key, locs in sorted(strings.items()):
            value = locs.get(lang, locs["en"])
            lines.append(f'"{escape_strings_value(key)}" = "{escape_strings_value(value)}";')
        (lproj / "Localizable.strings").write_text("\n".join(lines) + "\n", encoding="utf-8")


def build_catalog(strings: dict[str, dict[str, str]]) -> dict:
    catalog_strings: dict = {}
    for key, locs in strings.items():
        entry: dict = {
            "localizations": {
                lang: {
                    "stringUnit": {
                        "state": "translated",
                        "value": value,
                    }
                }
                for lang, value in locs.items()
            }
        }
        catalog_strings[key] = entry
    return {
        "sourceLanguage": "en",
        "strings": catalog_strings,
        "version": "1.0",
    }


# Native settings navigation and grouped forms.
STRINGS.update({
    "settings.windowTitle": {
        "en": "Paste It Settings",
        "zh-Hans": "Paste It 设置",
        "ja": "Paste It 設定"
    },
    "settings.sidebar.clipboard": {"en": "Clipboard", "zh-Hans": "剪贴板", "ja": "クリップボード"},
    "settings.tab.clipboard": {
        "en": "Clipboard & History",
        "zh-Hans": "剪贴板与历史",
        "ja": "クリップボードと履歴"
    },
    "settings.group.startup": {
        "en": "Startup",
        "zh-Hans": "启动",
        "ja": "起動"
    },
    "settings.group.pasting": {
        "en": "Pasting",
        "zh-Hans": "粘贴行为",
        "ja": "ペースト"
    },
    "settings.group.shortcuts": {
        "en": "Keyboard Shortcuts",
        "zh-Hans": "键盘快捷键",
        "ja": "キーボードショートカット"
    },
    "settings.group.capture": {
        "en": "Capture",
        "zh-Hans": "剪贴板采集",
        "ja": "キャプチャ"
    },
    "settings.group.history": {
        "en": "History",
        "zh-Hans": "历史记录",
        "ja": "履歴"
    },
    "settings.group.advanced": {
        "en": "Advanced",
        "zh-Hans": "高级设置",
        "ja": "詳細設定"
    },
    "settings.group.permissions": {
        "en": "System Permissions",
        "zh-Hans": "系统权限",
        "ja": "システム権限"
    },
    "settings.group.cleanup": {
        "en": "History Cleanup",
        "zh-Hans": "清理历史",
        "ja": "履歴の削除"
    },
    "settings.group.updates": {
        "en": "Updates",
        "zh-Hans": "应用更新",
        "ja": "アップデート"
    },
    "settings.automaticallyCheckUpdates": {
        "en": "Automatically check for updates",
        "zh-Hans": "自动检查更新",
        "ja": "アップデートを自動的に確認"
    },
    "settings.automaticallyDownloadUpdates": {
        "en": "Automatically download updates",
        "zh-Hans": "自动下载更新",
        "ja": "アップデートを自動的にダウンロード"
    },
    "settings.automaticUpdatesHelp": {
        "en": "Updates download in the background. When an update is ready, you’ll be asked to restart Paste It. You can also install when you quit.",
        "zh-Hans": "更新会在后台下载，准备就绪后提示重启 Paste It。你也可以选择退出时安装。",
        "ja": "アップデートはバックグラウンドでダウンロードされ、準備ができると Paste It の再起動を求める通知が表示されます。アプリの終了時にインストールすることもできます。"
    },
    "settings.group.help": {
        "en": "Help",
        "zh-Hans": "帮助",
        "ja": "ヘルプ"
    },
    "settings.featureGuide": {
        "en": "Feature Guide…",
        "zh-Hans": "功能指南…",
        "ja": "機能ガイド…"
    },
    "onboarding.skip": {
        "en": "Skip",
        "zh-Hans": "跳过",
        "ja": "スキップ"
    },
    "onboarding.back": {
        "en": "Back",
        "zh-Hans": "返回",
        "ja": "戻る"
    },
    "onboarding.interactive.sampleClip": {
        "en": "Paste It saves your copies locally — ready whenever you need them.",
        "zh-Hans": "Paste It 会将你复制的内容保存在本地，随时随地取用。",
        "ja": "Paste It はコピーした内容をローカルに保存し、いつでもすぐに取り出せます。"
    },
    "onboarding.v2.copy.title": {
        "en": "Copy this snippet to save it",
        "zh-Hans": "复制这段示例内容来保存它",
        "ja": "このスニペットをコピーして保存しましょう"
    },
    "onboarding.v2.copy.subtitle": {
        "en": "Press ⌘C now — watch the keys light up and ⌘C flash in your menu bar.",
        "zh-Hans": "现在按下 ⌘C —— 看键帽亮起，菜单栏里的 ⌘C 也会同步闪烁。",
        "ja": "今すぐ ⌘C を押してみましょう。キーが光り、メニューバーの ⌘C も点滅します。"
    },
    "onboarding.v2.copy.badge": {
        "en": "Sample clip",
        "zh-Hans": "示例片段",
        "ja": "サンプル"
    },
    "onboarding.v2.copy.captured": {
        "en": "Saved!",
        "zh-Hans": "已保存！",
        "ja": "保存しました！"
    },
    "onboarding.v2.copy.button": {
        "en": "Copy Sample",
        "zh-Hans": "复制示例",
        "ja": "サンプルをコピー"
    },
    "onboarding.v2.or": {
        "en": "or",
        "zh-Hans": "或",
        "ja": "または"
    },
    "onboarding.v2.step.copy": {
        "en": "Copy",
        "zh-Hans": "复制内容",
        "ja": "コピー"
    },
    "onboarding.v2.step.open": {
        "en": "Open Panel",
        "zh-Hans": "呼出面板",
        "ja": "パネルを開く"
    },
    "onboarding.v2.step.paste": {
        "en": "Paste",
        "zh-Hans": "一键粘贴",
        "ja": "ペースト"
    },
    "onboarding.v2.input.label": {
        "en": "Practice Input",
        "zh-Hans": "练习输入框",
        "ja": "練習用入力欄"
    },
    "onboarding.v2.focus.title": {
        "en": "Click the input box below to place your cursor",
        "zh-Hans": "先点击下方输入框放好光标",
        "ja": "まず下の入力欄をクリックしてカーソルを置きます"
    },
    "onboarding.v2.focus.subtitle": {
        "en": "Just like pasting in Notes or Messages: click where you want the text to go first.",
        "zh-Hans": "就像平时在备忘录或聊天框粘贴一样：先点一下文字要贴进去的位置。",
        "ja": "メモやチャットに貼り付けるときと同じように、まず貼り付け先をクリックします。"
    },
    "onboarding.v2.focus.clickTag": {
        "en": "Step 1: Click input",
        "zh-Hans": "第 1 步：点此放光标",
        "ja": "手順1：ここをクリック"
    },
    "onboarding.v2.focus.cursorReadyTag": {
        "en": "Cursor active",
        "zh-Hans": "光标闪烁中",
        "ja": "カーソル準備完了"
    },
    "onboarding.v2.focus.placeholderTap": {
        "en": "Click here to place your cursor…",
        "zh-Hans": "点击这里放好输入光标…",
        "ja": "ここをクリックしてカーソルを置く…"
    },
    "onboarding.v2.focus.placeholderReady": {
        "en": "Pasted text will appear right here…",
        "zh-Hans": "待会儿粘贴的内容会直接出现在这里…",
        "ja": "ペーストした内容がここに表示されます…"
    },
    "onboarding.v2.focus.inlineBeforeFocus": {
        "en": "After clicking the input box above, press ⇧⌘V:",
        "zh-Hans": "点击上方输入框放好光标后，按 ⇧⌘V 打开剪贴板：",
        "ja": "上の入力欄をクリックしたら、⇧⌘V を押します："
    },
    "onboarding.v2.open.title": {
        "en": "Now open your clipboard timeline",
        "zh-Hans": "现在按 ⇧⌘V 呼出剪贴板面板",
        "ja": "次に ⇧⌘V でクリップボードを開きましょう"
    },
    "onboarding.v2.open.subtitle": {
        "en": "Your cursor is blinking inside the input box. Press ⇧⌘V to pop up Paste It.",
        "zh-Hans": "光标已在输入框内闪烁。按住 ⇧ 和 ⌘ 再按 V，呼出底部剪贴板面板。",
        "ja": "入力欄でカーソルが点滅しています。⇧ と ⌘ を押したまま V を押します。"
    },
    "onboarding.v2.open.inlinePrompt": {
        "en": "Now hold ⇧ + ⌘ and press V to open Paste It:",
        "zh-Hans": "现在按住 ⇧ + ⌘，再按 V 打开剪贴板面板：",
        "ja": "今すぐ ⇧ + ⌘ を押したまま V を押してパネルを開きます："
    },
    "onboarding.v2.open.conflict": {
        "en": "⇧⌘V may be used by another app.",
        "zh-Hans": "⇧⌘V 可能被其他应用占用了。",
        "ja": "⇧⌘V は他のアプリで使用されている可能性があります。"
    },
    "onboarding.v2.open.fallback": {
        "en": "Open Timeline",
        "zh-Hans": "打开时间线",
        "ja": "タイムラインを開く"
    },
    "onboarding.v2.pick.title": {
        "en": "Paste the clip into the input box",
        "zh-Hans": "把下方卡片粘贴进上面的输入框",
        "ja": "下のカードを上の入力欄にペーストしましょう"
    },
    "onboarding.v2.pick.subtitle": {
        "en": "Double-click the sample card below or press Return to paste it straight into the box.",
        "zh-Hans": "在下方弹出的面板中按 Return 或双击卡片，内容就会直接贴进上方输入框。",
        "ja": "下のパネルで Return を押すかカードをダブルクリックすると、上の入力欄に入ります。"
    },
    "onboarding.v2.pick.targetTag": {
        "en": "Waiting for paste…",
        "zh-Hans": "等待贴入…",
        "ja": "ペースト待機中…"
    },
    "onboarding.v2.pick.inlinePrompt": {
        "en": "In the timeline below, press Return or double-click the card:",
        "zh-Hans": "在下方弹出的面板中，按 Return 或双击刚才的卡片：",
        "ja": "下のタイムラインで Return を押すかカードをダブルクリック："
    },
    "onboarding.v2.pick.alt": {
        "en": "Press Return, press ⌘1, or double-click the card below",
        "zh-Hans": "按 Return、按 ⌘1 或双击下方卡片",
        "ja": "Return・⌘1 を押すか、下のカードをダブルクリック"
    },
    "onboarding.v2.ax.title": {
        "en": "Enable one-step paste",
        "zh-Hans": "开启一步直贴权限",
        "ja": "ワンステップペーストを有効にする"
    },
    "onboarding.v2.ax.subtitle": {
        "en": "Allow Accessibility once so Paste It can paste directly into any Mac app.",
        "zh-Hans": "授权辅助功能一次，即可在所有 Mac 应用中选卡后直接贴入。",
        "ja": "アクセシビリティを許可すると、どの Mac アプリにも直接ペーストできます。"
    },
    "onboarding.v2.ax.step1": {
        "en": "1. Click “Grant Accessibility…” below (if macOS asks, choose Open System Settings).",
        "zh-Hans": "1. 点击下方「授权辅助功能…」（如系统弹窗提示，点击「打开系统设置」）。",
        "ja": "1. 下の「アクセシビリティを許可…」をクリックします（警告が出たらシステム設定を開きます）。"
    },
    "onboarding.v2.ax.step2": {
        "en": "2. Turn ON Paste It under Privacy & Security → Accessibility — we’ll return and paste automatically.",
        "zh-Hans": "2. 在「隐私与安全性 → 辅助功能」中打开 Paste It 开关，随后会自动返回并完成粘贴。",
        "ja": "2.「プライバシーとセキュリティ → アクセシビリティ」で Paste It をオンにすると自動で戻って貼り付けます。"
    },
    "onboarding.v2.ax.waiting": {
        "en": "Waiting for permission — also unlocks ⌃⌘V plain paste & Paste Stack",
        "zh-Hans": "等待授权中 —— 同时解锁 ⌃⌘V 纯文本粘贴与粘贴堆栈",
        "ja": "許可を待機中 — ⌃⌘V プレーンペーストとペーストスタックも有効になります"
    },
    "onboarding.v2.ax.grantButton": {
        "en": "Grant Accessibility…",
        "zh-Hans": "授权辅助功能…",
        "ja": "アクセシビリティを許可…"
    },
    "onboarding.v2.ax.skipButton": {
        "en": "Use Copy Only instead",
        "zh-Hans": "暂不授权，改用仅复制模式",
        "ja": "今は許可せず「コピーのみ」を使う"
    },
    "onboarding.v2.manual.title": {
        "en": "Paste into the box",
        "zh-Hans": "粘贴到输入框中",
        "ja": "入力欄にペーストしてください"
    },
    "onboarding.v2.manual.subtitle": {
        "en": "Clip copied! Press ⌘V inside the practice box to finish.",
        "zh-Hans": "已复制到剪贴板！在下方输入框按 ⌘V 即可完成。",
        "ja": "コピーしました！下の入力欄で ⌘V を押して完了します。"
    },
    "onboarding.v2.manual.placeholder": {
        "en": "Click here and press ⌘V to paste…",
        "zh-Hans": "点击这里并按 ⌘V 粘贴…",
        "ja": "ここをクリックして ⌘V でペースト…"
    },
    "onboarding.v2.manual.targetTag": {
        "en": "Press ⌘V here",
        "zh-Hans": "在此按 ⌘V",
        "ja": "ここで ⌘V"
    },
    "onboarding.v2.done.pastedTag": {
        "en": "Pasted!",
        "zh-Hans": "已贴入！",
        "ja": "ペースト完了！"
    },
    "onboarding.v2.done.title": {
        "en": "You're all set!",
        "zh-Hans": "全部就绪！",
        "ja": "準備が整いました！"
    },
    "onboarding.v2.done.subtitle": {
        "en": "Copied, opened with ⇧⌘V, and pasted. Paste It runs quietly in your menu bar.",
        "zh-Hans": "已掌握复制、⇧⌘V 呼出和粘贴全流程。Paste It 会在菜单栏安静待命。",
        "ja": "コピー、⇧⌘V で表示、ペーストまで完了しました。Paste It はメニューバーで静かに待機します。"
    },
    "onboarding.v2.done.modeDirect": {
        "en": "Direct Paste enabled — one-step paste ready",
        "zh-Hans": "已启用直接粘贴 —— 选卡即可一步贴入目标应用",
        "ja": "ダイレクトペースト有効 — ワンステップで貼り付け可能"
    },
    "onboarding.v2.done.modeCopyOnly": {
        "en": "Copy Only mode — enable Direct Paste anytime in Settings",
        "zh-Hans": "当前为仅复制模式 —— 随时可在设置中开启直接粘贴",
        "ja": "コピーのみモード — 設定からいつでもダイレクトペーストに変更できます"
    },
    "onboarding.v2.done.startButton": {
        "en": "Start Using Paste It",
        "zh-Hans": "开始使用 Paste It",
        "ja": "Paste It を使い始める"
    },
    # Modernized 5-page Settings UI
    "settings.tab.historyStorage": {
        "en": "History & Storage",
        "zh-Hans": "历史与存储",
        "ja": "履歴とストレージ"
    },
    "settings.tab.stackFolders": {
        "en": "Stack & Folders",
        "zh-Hans": "堆栈与文件夹",
        "ja": "スタックとフォルダ"
    },
    "settings.tab.privacyIntegrations": {
        "en": "Privacy & Integrations",
        "zh-Hans": "隐私与集成",
        "ja": "プライバシーと連携"
    },
    "settings.sidebar.historyStorage": {
        "en": "History & Storage",
        "zh-Hans": "历史与存储",
        "ja": "履歴とストレージ"
    },
    "settings.sidebar.stackFolders": {
        "en": "Stack & Folders",
        "zh-Hans": "堆栈与文件夹",
        "ja": "スタックとフォルダ"
    },
    "settings.sidebar.privacyIntegrations": {
        "en": "Privacy & Integrations",
        "zh-Hans": "隐私与集成",
        "ja": "プライバシーと連携"
    },
    "settings.defaultBadge": {
        "en": "Default",
        "zh-Hans": "默认",
        "ja": "既定"
    },
    "settings.pasteCardSubtitle": {
        "en": "Double-click, Return, or ⌘1–9 pastes straight into your active app.",
        "zh-Hans": "双击、按 Return 或 ⌘1–9 直接贴入当前活跃应用。",
        "ja": "ダブルクリック・Return・⌘1–9 で現在のアプリへ直接ペーストします。"
    },
    "settings.copyCardSubtitle": {
        "en": "Writes to the clipboard without Accessibility; press ⌘V yourself.",
        "zh-Hans": "无需辅助功能权限，仅写入剪贴板后由你手动按 ⌘V。",
        "ja": "アクセシビリティ不要でクリップボードにコピーし、手動で ⌘V を押します。"
    },
    "settings.permissionReadyDetail": {
        "en": "Accessibility is granted for one-step paste, ⌃⌘V plain paste, and Paste Stack.",
        "zh-Hans": "已授予辅助功能权限，支持一步直贴、⌃⌘V 纯文本粘贴与粘贴堆栈。",
        "ja": "アクセシビリティが許可されており、直接ペースト・⌃⌘V・ペーストスタックが利用可能です。"
    },
    "settings.statusReady": {
        "en": "Ready",
        "zh-Hans": "已就绪",
        "ja": "有効"
    },
    "settings.shortcutPauseCapture": {
        "en": "Pause / Resume Capture (in menu)",
        "zh-Hans": "暂停 / 恢复捕获（菜单内）",
        "ja": "キャプチャの一時停止 / 再開（メニュー内）"
    },
    "settings.storageQuotaSummary": {
        "en": "of %@ attachment limit · %lld clips",
        "zh-Hans": "/ %@ 附件上限 · 共 %lld 项",
        "ja": "/ 添付上限 %@ · %lld 件"
    },
    "settings.storageAttachments": {
        "en": "Attachments",
        "zh-Hans": "原图与文件",
        "ja": "添付ファイル"
    },
    "settings.storageThumbnails": {
        "en": "Thumbnails",
        "zh-Hans": "缩略图",
        "ja": "サムネイル"
    },
    "settings.storageDatabase": {
        "en": "Text & Index",
        "zh-Hans": "文本与索引",
        "ja": "テキストと索引"
    },
    "settings.storageLimitLabel": {
        "en": "Attachment storage limit",
        "zh-Hans": "附件存储容量上限",
        "ja": "添付ファイルの保存上限"
    },
    "settings.cleanupUnsavedLabel": {
        "en": "Unsaved timeline clips",
        "zh-Hans": "未收藏的普通历史项",
        "ja": "未保存の通常履歴"
    },
    "settings.cleanupEverythingLabel": {
        "en": "Everything including Pinned & folders",
        "zh-Hans": "包含已固定和文件夹在内的全部记录",
        "ja": "ピン留めとフォルダを含むすべての履歴"
    },
    "settings.stackFifoCardSubtitle": {
        "en": "Pastes in the order you copied — ideal for filling multi-field forms.",
        "zh-Hans": "按你复制的先后顺序依次粘贴，适合连续填表。",
        "ja": "コピーした順番どおりにペーストします。フォーム入力に最適です。"
    },
    "settings.stackLifoCardSubtitle": {
        "en": "Pastes your most recent copy first, stepping backward through the stack.",
        "zh-Hans": "优先粘贴最新复制的一项，从栈顶向后依次回退。",
        "ja": "直近にコピーした項目から逆順でペーストします。"
    },
    "folders.previewLabel": {
        "en": "Timeline Tabs Preview",
        "zh-Hans": "时间线标签栏预览",
        "ja": "タイムラインタブのプレビュー"
    },
    "folders.pinnedSubtitle": {
        "en": "Built-in tab · Pin or unpin from any clip",
        "zh-Hans": "系统内置标签 · 可在任意剪贴项上固定或取消固定",
        "ja": "標準タブ · 各項目のメニューからピン留め / 解除"
    },
    "folders.quotaCount": {
        "en": "%lld of %lld custom folders used",
        "zh-Hans": "已使用 %lld / %lld 个自定义文件夹",
        "ja": "カスタムフォルダ %lld / %lld 個を使用中"
    },
    "privacy.protectedInlineBadge": {
        "en": "Password & transient pasteboard markers are skipped automatically",
        "zh-Hans": "密码字段与临时剪贴板标记已默认全局自动跳过",
        "ja": "パスワードや一時クリップのマーカーは自動的にスキップされます"
    },
    "privacy.mcpSection": {
        "en": "Local MCP Server",
        "zh-Hans": "本地 MCP 服务",
        "ja": "ローカル MCP サーバー"
    },
    "privacy.mcpEnable": {
        "en": "Enable local MCP server",
        "zh-Hans": "启用本地 MCP 服务",
        "ja": "ローカル MCP サーバーを有効にする"
    },
    "privacy.mcpReadOnlyBadge": {
        "en": "Loopback · Read-only",
        "zh-Hans": "仅本机 · 只读",
        "ja": "ローカル限定 · 読み取り専用"
    },
    "privacy.mcpCopied": {
        "en": "Copied",
        "zh-Hans": "已复制",
        "ja": "コピー済み"
    },
    "privacy.mcpFooter": {
        "en": "Lets local AI agents search and read your clipboard history over 127.0.0.1 while Paste It is running. Timeline, capture, and settings modification are never exposed.",
        "zh-Hans": "允许本机 AI Agent 在 Paste It 运行期间通过 127.0.0.1 搜索和读取历史记录。不暴露时间线、采集或设置的修改能力。",
        "ja": "Paste It の起動中、127.0.0.1 経由でローカル AI エージェントによる履歴の検索・読み取りを許可します。履歴や設定の変更権限は公開されません。"
    },
    "settings.unlimitedByStorage": {
        "en": "Unlimited (by storage limit)",
        "zh-Hans": "不限条数（按存储空间控制）",
        "ja": "無制限（ストレージ上限で管理）"
    },
    "settings.newMaxItemsNotice": {
        "en": "New item limit: %@",
        "zh-Hans": "新的条数上限：%@",
        "ja": "新しい件数上限：%@"
    },
    "settings.sidebarCapturing": {
        "en": "Capturing",
        "zh-Hans": "监听中",
        "ja": "キャプチャ中"
    },
    "settings.sidebarPaused": {
        "en": "Capture Paused",
        "zh-Hans": "已暂停捕获",
        "ja": "一時停止中"
    },
    "settings.sidebarClipCount": {
        "en": "%lld clips on this Mac",
        "zh-Hans": "本机已存 %lld 项",
        "ja": "この Mac に %lld 件保存"
    },
    "settings.guidePracticeBadge": {
        "en": "Hands-on",
        "zh-Hans": "动手实操",
        "ja": "体験練習"
    },
    "settings.guidePracticeTitle": {
        "en": "Hands-On Practice",
        "zh-Hans": "新手实操练习",
        "ja": "基本操作を練習"
    },
    "settings.guidePracticeSubtitle": {
        "en": "Try copying, opening with ⇧⌘V, and pasting into a live practice box.",
        "zh-Hans": "在互动输入框中亲手练习复制、⇧⌘V 呼出面板与一键粘贴。",
        "ja": "練習用の入力欄でコピー、⇧⌘V で表示、ペーストを実際に試せます。"
    },
    "settings.guideTourTitle": {
        "en": "Power Features Lab",
        "zh-Hans": "进阶技巧实验室",
        "ja": "応用機能ラボ"
    },
    "settings.guideLabBadge": {
        "en": "4 Skills",
        "zh-Hans": "4 关实操",
        "ja": "4つの実践"
    },
    "settings.guideLabSubtitle": {
        "en": "Hands-on playground for Space preview, inline editing, multi-select, and Paste Stack.",
        "zh-Hans": "亲手实操空格预览、就地编辑、⌘ 多选连贴与粘贴堆栈。",
        "ja": "スペースプレビュー、編集、複数選択、ペーストスタックを実際に操作して体験。"
    },
    "common.close": {
        "en": "Close",
        "zh-Hans": "关闭",
        "ja": "閉じる"
    },
    "lab.windowTitle": {
        "en": "Power Features Lab",
        "zh-Hans": "进阶技巧交互实验室",
        "ja": "応用機能インタラクティブラボ"
    },
    "lab.reset": {
        "en": "Reset",
        "zh-Hans": "重置进度",
        "ja": "リセット"
    },
    "lab.allMasteredBadge": {
        "en": "All 4 Mastered ✓",
        "zh-Hans": "已全部掌握 4 / 4 ✓",
        "ja": "4つすべて習得済み ✓"
    },
    "lab.masteredCountBadge": {
        "en": "%lld / 4 Mastered",
        "zh-Hans": "已掌握 %lld / 4",
        "ja": "%lld / 4 習得済み"
    },
    "lab.tab.previewEdit": {
        "en": "Space & Edit",
        "zh-Hans": "预览与编辑",
        "ja": "プレビューと編集"
    },
    "lab.tab.plainPaste": {
        "en": "Plain Paste",
        "zh-Hans": "纯文本净化",
        "ja": "書式なしペースト"
    },
    "lab.tab.multiSelect": {
        "en": "Multi-Select",
        "zh-Hans": "⌘ 多选连贴",
        "ja": "複数選択ペースト"
    },
    "lab.tab.pasteStack": {
        "en": "Paste Stack",
        "zh-Hans": "连续粘贴栈",
        "ja": "ペーストスタック"
    },
    "lab.completedTag": {
        "en": "Completed ✓",
        "zh-Hans": "已通关 ✓",
        "ja": "完了 ✓"
    },
    "lab.nextSkill": {
        "en": "Next Skill →",
        "zh-Hans": "下一关 →",
        "ja": "次のスキル →"
    },
    "lab.doneButton": {
        "en": "Done",
        "zh-Hans": "完成",
        "ja": "完了"
    },
    "lab.orWord": {
        "en": "or",
        "zh-Hans": "或",
        "ja": "または"
    },
    "lab.m0.title": {
        "en": "Preview with Space & Edit Before Pasting",
        "zh-Hans": "空格大气泡预览 & 粘贴前原地改字",
        "ja": "スペースでプレビュー＆その場で編集"
    },
    "lab.m0.subtitle": {
        "en": "Press Space to inspect a clip in a large bubble, then press ⌘E (or click the text) to tweak it in place.",
        "zh-Hans": "按 Space 呼出预览气泡，再按 ⌘E（或直接点击文字）即可原地微调内容并保存。",
        "ja": "Space で大きなプレビューを表示し、⌘E（またはテキストをクリック）でその場で編集できます。"
    },
    "lab.m0.step1Hint": {
        "en": "Step 1: Press Space to preview",
        "zh-Hans": "第 1 步：按 Space 呼出预览",
        "ja": "ステップ 1：Space でプレビュー"
    },
    "lab.m0.step2Hint": {
        "en": "Step 2: Press ⌘E or click text to edit",
        "zh-Hans": "第 2 步：按 ⌘E 或点文字修改",
        "ja": "ステップ 2：⌘E またはクリックで編集"
    },
    "lab.m0.sampleText": {
        "en": "Design sync — Thu 3:00 PM · Room B",
        "zh-Hans": "周四 15:00 产品设计评审 — 3号会议室",
        "ja": "デザイン定例 — 木曜 15:00 · 会議室B"
    },
    "lab.m0.quickEditedText": {
        "en": "Design sync — Fri 4:30 PM · Online",
        "zh-Hans": "周五 16:30 产品设计评审 — 线上会议",
        "ja": "デザイン定例 — 金曜 16:30 · オンライン"
    },
    "lab.m0.bubbleHeader": {
        "en": "Space Preview",
        "zh-Hans": "Space 预览气泡",
        "ja": "スペースプレビュー"
    },
    "lab.m0.saveEdit": {
        "en": "Save ↩",
        "zh-Hans": "保存修改 ↩",
        "ja": "保存 ↩"
    },
    "lab.m0.editButton": {
        "en": "Edit (⌘E)",
        "zh-Hans": "编辑 (⌘E)",
        "ja": "編集 (⌘E)"
    },
    "lab.m0.quickTry": {
        "en": "Quick change:",
        "zh-Hans": "一键填入示例：",
        "ja": "サンプル変更："
    },
    "lab.m0.pressSpacePrompt": {
        "en": "Press the Space bar on your keyboard (or click Space below)",
        "zh-Hans": "按下键盘上的空格键 Space（或点击下方 Space 键帽）",
        "ja": "キーボードのスペースキーを押してください（または下の Space をクリック）"
    },
    "lab.m0.updatedTag": {
        "en": "Updated",
        "zh-Hans": "已原地更新",
        "ja": "更新済み"
    },
    "lab.m1.title": {
        "en": "One-Shot Paste Without Formatting",
        "zh-Hans": "⌃⌘V 单次纯文本无格式净化粘贴",
        "ja": "⌃⌘V で一度だけ書式なしペースト"
    },
    "lab.m1.subtitle": {
        "en": "Press ⌃⌘V (or ⇧↩ in the timeline) to strip loud fonts and colors once while keeping your rich clipboard intact.",
        "zh-Hans": "按 ⌃⌘V（或时间线内按 ⇧↩）剥离大字号与花哨底色，同时完整保留原剪贴板里的富文本。",
        "ja": "⌃⌘V（タイムライン内では ⇧↩）で装飾を除去して貼り付けつつ、元のリッチテキストも保持します。"
    },
    "lab.m1.stepHint": {
        "en": "Try Option 1 or 2",
        "zh-Hans": "试试方式 1 或方式 2",
        "ja": "方法 1 または 2 を試す"
    },
    "lab.m1.richSourceTitle": {
        "en": "Current Clipboard (Rich HTML)",
        "zh-Hans": "当前剪贴板（带样式富文本）",
        "ja": "現在のクリップボード（リッチテキスト）"
    },
    "lab.m1.richPreserved": {
        "en": "Original rich clipboard is still preserved!",
        "zh-Hans": "原剪贴板中的富文本依然完整保留！",
        "ja": "元のリッチテキストはそのまま保持されています！"
    },
    "lab.m1.richWarning": {
        "en": "Normal ⌘V would paste the giant purple styling.",
        "zh-Hans": "直接按 ⌘V 会把刺眼的大字号和底色一起贴过去。",
        "ja": "通常の ⌘V では大きな紫色の装飾まで貼り付けられます。"
    },
    "lab.m1.targetDocTitle": {
        "en": "Email Reply Draft",
        "zh-Hans": "目标邮件草稿框",
        "ja": "メール返信の下書き"
    },
    "lab.m1.cleanedBadge": {
        "en": "Plain Text ✓",
        "zh-Hans": "纯文本已贴入 ✓",
        "ja": "プレーンテキスト ✓"
    },
    "lab.m1.emailGreeting": {
        "en": "Hi team, quick update:",
        "zh-Hans": "Hi 团队，同步一下最新进展：",
        "ja": "お疲れさまです。最新の共有です："
    },
    "lab.m1.waitingPlaceholder": {
        "en": "Press ⌃⌘V (or click below) to paste clean text here…",
        "zh-Hans": "按下 ⌃⌘V（或点击下方按钮）将纯净文本贴入此处…",
        "ja": "⌃⌘V を押す（または下をクリック）とプレーンテキストが入ります…"
    },
    "lab.m1.tryButton": {
        "en": "Paste Without Formatting (⌃⌘V)",
        "zh-Hans": "无格式净化粘贴 (⌃⌘V)",
        "ja": "書式なしでペースト (⌃⌘V)"
    },
    "lab.m2.title": {
        "en": "⌘-Click Multi-Select Sequential Paste",
        "zh-Hans": "⌘-点击多选与按序批量连贴",
        "ja": "⌘-クリック複数選択で順番に一括ペースト"
    },
    "lab.m2.subtitle": {
        "en": "Click multiple cards in any order to assign ① ② ③ badges, then press Return to paste all of them in sequence.",
        "zh-Hans": "按任意顺序点选多张卡片生成 ① ② ③ 序号徽章，再按 Return 一次性按序输出。",
        "ja": "複数のカードを好きな順に選んで ① ② ③ の番号を付け、Return で順番どおり一括ペーストします。"
    },
    "lab.m2.step1Hint": {
        "en": "Step 1: Click 2–3 cards below",
        "zh-Hans": "第 1 步：点选下方 2–3 张卡片",
        "ja": "ステップ 1：下のカードを2〜3枚選択"
    },
    "lab.m2.step2Hint": {
        "en": "Step 2: Press Return to paste in order",
        "zh-Hans": "第 2 步：按 Return 按序连贴",
        "ja": "ステップ 2：Return で順番にペースト"
    },
    "lab.m2.card1Label": {
        "en": "Contact",
        "zh-Hans": "联系人",
        "ja": "担当者"
    },
    "lab.m2.card2Label": {
        "en": "Email",
        "zh-Hans": "邮箱",
        "ja": "メール"
    },
    "lab.m2.card3Label": {
        "en": "Order ID",
        "zh-Hans": "工单号",
        "ja": "注文番号"
    },
    "lab.m2.targetTitle": {
        "en": "Destination Note",
        "zh-Hans": "目标记录框",
        "ja": "貼り付け先メモ"
    },
    "lab.m2.pasteSelectedButton": {
        "en": "Paste %lld Items in Order ↩",
        "zh-Hans": "按顺序粘贴已选 %lld 项 ↩",
        "ja": "選択した %lld 件を順番にペースト ↩"
    },
    "lab.m2.emptyTargetHint": {
        "en": "Click 2 or 3 cards below (try clicking in reverse order!) and press Return…",
        "zh-Hans": "在下方点选 2–3 张卡片（试试倒序点选！），然后按 Return…",
        "ja": "下のカードを2〜3枚クリック（逆順も試せます！）して Return を押してください…"
    },
    "lab.m2.plusClick": {
        "en": "+ Click cards",
        "zh-Hans": "+ 点选多张卡片",
        "ja": "+ カードをクリック"
    },
    "lab.m3.title": {
        "en": "Paste Stack Queue for Multi-Field Forms",
        "zh-Hans": "⇧⌘C Paste Stack 跨应用连续填表队列",
        "ja": "⇧⌘C ペーストスタックでフォーム連続入力"
    },
    "lab.m3.subtitle": {
        "en": "Press ⇧⌘C to start collecting, copy items into the queue, then press ⌘V repeatedly to fill fields one by one.",
        "zh-Hans": "按 ⇧⌘C 开启队列，连续复制多项入队；切到表格后只需连按 ⌘V 即可逐项出栈填入。",
        "ja": "⇧⌘C でキューを開いて複数コピーし、⌘V を繰り返すだけで順番にフォームへ入力できます。"
    },
    "lab.m3.step1Hint": {
        "en": "Step 1: Press ⇧⌘C to open Stack",
        "zh-Hans": "第 1 步：按 ⇧⌘C 开启收集队列",
        "ja": "ステップ 1：⇧⌘C でスタックを開く"
    },
    "lab.m3.step2Hint": {
        "en": "Step 2: Press ⌘C or click snippets",
        "zh-Hans": "第 2 步：按 ⌘C 或点击素材入队",
        "ja": "ステップ 2：⌘C または項目をクリック"
    },
    "lab.m3.step3Hint": {
        "en": "Step 3: Press ⌘V to pop & paste",
        "zh-Hans": "第 3 步：连按 ⌘V 逐项出队填表",
        "ja": "ステップ 3：⌘V で順番に取り出して貼付"
    },
    "lab.m3.sampleCity": {
        "en": "Cupertino, CA",
        "zh-Hans": "上海市徐汇区",
        "ja": "東京都渋谷区"
    },
    "lab.m3.field1": {
        "en": "Name",
        "zh-Hans": "姓名",
        "ja": "氏名"
    },
    "lab.m3.field2": {
        "en": "Email",
        "zh-Hans": "邮箱",
        "ja": "メール"
    },
    "lab.m3.field3": {
        "en": "Location",
        "zh-Hans": "城市",
        "ja": "所在地"
    },
    "lab.m3.sourceHeader": {
        "en": "1. Copy fields into the queue (press ⌘C or click):",
        "zh-Hans": "1. 复制字段送入队列（按 ⌘C 或直接点击）：",
        "ja": "1. 項目をキューにコピー（⌘C またはクリック）："
    },
    "lab.m3.formHeader": {
        "en": "2. Target form (press ⌘V repeatedly):",
        "zh-Hans": "2. 目标报名表单（连续按 ⌘V 逐格填入）：",
        "ja": "2. 入力先フォーム（⌘V を続けて押す）："
    },
    "lab.m3.pasteNextButton": {
        "en": "Paste Next (⌘V)",
        "zh-Hans": "粘贴下一项 (⌘V)",
        "ja": "次をペースト (⌘V)"
    },
    "lab.m3.awaitingCmdV": {
        "en": "Waiting for ⌘V…",
        "zh-Hans": "待按 ⌘V 填入…",
        "ja": "⌘V 待機中…"
    },
    "lab.m3.queueDrained": {
        "en": "Queue pasted in order ✓",
        "zh-Hans": "队列已全部粘贴完毕 ✓",
        "ja": "すべて順番にペースト完了 ✓"
    },
    "lab.m3.stackClosed": {
        "en": "Paste Stack is closed",
        "zh-Hans": "粘贴堆栈尚未开启",
        "ja": "スタックは閉じています"
    },
    # Live-panel Coach HUD keys
    "lab.m1.sampleRichText": {
        "en": "Q4 Launch — Ship Clean Copy",
        "zh-Hans": "Q4 发布计划 — 一键净化冗余样式",
        "ja": "Q4 リリース計画 — 装飾を除去して貼り付け"
    },
    "lab.spatial.belowTimeline": {
        "en": "↓ Operate in the real Timeline below",
        "zh-Hans": "↓ 直接在屏幕下方的真实时间线中操作",
        "ja": "↓ 画面下の実際のタイムラインで操作"
    },
    "lab.spatial.hereAndBelow": {
        "en": "Practice box below + real Timeline",
        "zh-Hans": "在下方输入框对比 · 联动底部真实时间线",
        "ja": "下の入力欄で比較 · 実際のタイムラインと連動"
    },
    "lab.spatial.rightStack": {
        "en": "→ Real Paste Stack opens on the right",
        "zh-Hans": "→ 屏幕右侧滑出真实 Paste Stack 队列",
        "ja": "→ 画面右端に実際のペーストスタックが表示"
    },
    "lab.capturePausedNotice": {
        "en": "Clipboard capture is paused — resume it so sample copies appear in the real panels.",
        "zh-Hans": "剪贴板捕获已暂停 —— 恢复后示例复制才能进入真实面板。",
        "ja": "クリップボード記録が一時停止中です — 再開すると実際のパネルに反映されます。"
    },
    "lab.m0.liveSpaceLabel": {
        "en": "Open bubble",
        "zh-Hans": "弹出预览气泡",
        "ja": "プレビュー表示"
    },
    "lab.m0.liveEditLabel": {
        "en": "Edit text & press Esc",
        "zh-Hans": "修改文字并按 Esc 保存",
        "ja": "文字を編集して Esc で保存"
    },
    "lab.m0.focusTimeline": {
        "en": "Timeline ↓",
        "zh-Hans": "时间线 ↓",
        "ja": "タイムライン ↓"
    },
    "lab.m0.liveSavedPrefix": {
        "en": "Saved to real Timeline card:",
        "zh-Hans": "已真实写回底部时间线卡片：",
        "ja": "実際のタイムラインカードに保存済み："
    },
    "lab.m0.liveCurrentPrefix": {
        "en": "Selected Timeline card:",
        "zh-Hans": "底部当前选中卡片：",
        "ja": "選択中のタイムラインカード："
    },
    "lab.m1.tryRichFirst": {
        "en": "Compare:",
        "zh-Hans": "对比体验：",
        "ja": "比較："
    },
    "lab.m1.vsPlain": {
        "en": "styled vs",
        "zh-Hans": "带样式 vs",
        "ja": "書式あり vs"
    },
    "lab.m1.plainTag": {
        "en": "plain",
        "zh-Hans": "纯文本",
        "ja": "書式なし"
    },
    "lab.clearBox": {
        "en": "Clear",
        "zh-Hans": "清空",
        "ja": "クリア"
    },
    "lab.m1.option1Badge": {
        "en": "Option 1",
        "zh-Hans": "方式 1",
        "ja": "方法 1"
    },
    "lab.m1.option1Context": {
        "en": "In editor:",
        "zh-Hans": "输入框内：",
        "ja": "入力欄:"
    },
    "lab.m1.option2Badge": {
        "en": "Option 2",
        "zh-Hans": "方式 2",
        "ja": "方法 2"
    },
    "lab.m1.option2Context": {
        "en": "Selected Timeline card:",
        "zh-Hans": "选中下方时间线卡片：",
        "ja": "タイムラインでカード選択:"
    },
    "lab.m1.option2Action": {
        "en": "paste plain directly",
        "zh-Hans": "直接无格式粘贴",
        "ja": "直接プレーン貼付"
    },
    "lab.m1.nowTryPlainHint": {
        "en": "Styled! Now try plain",
        "zh-Hans": "已带样式！再试纯文本",
        "ja": "書式付き！次はプレーン"
    },
    "lab.m1.livePlaceholder": {
        "en": "Rich clip ready! Try Option 1 here (⌘V vs ⌃⌘V), or Option 2 by clicking a card on the Timeline below and pressing ⇧↩…",
        "zh-Hans": "富文本已就绪！在此框试方式 1（⌘V 对比 ⌃⌘V），或点击下方时间线卡片按 ⇧↩ 试方式 2…",
        "ja": "リッチテキスト準備完了！ここで方法 1（⌘V と ⌃⌘V）、または下のタイムラインのカードを選んで ⇧↩（方法 2）を試せます…"
    },
    "lab.m2.livePromptPrefix": {
        "en": "Hold",
        "zh-Hans": "在下方时间线按住",
        "ja": "下のタイムラインで"
    },
    "lab.m2.livePromptMid": {
        "en": "and click multiple cards, then",
        "zh-Hans": "点选多张卡片，再按",
        "ja": "を押しながら複数選び、"
    },
    "lab.m2.liveCountZero": {
        "en": "Select at least 2",
        "zh-Hans": "请至少点选 2 张",
        "ja": "2枚以上選択"
    },
    "lab.m2.liveCountOne": {
        "en": "1 selected · click 1 more",
        "zh-Hans": "已选 1 张 · 再点选 1 张",
        "ja": "1枚選択中 · もう1枚クリック"
    },
    "lab.m2.liveCountNeedMore": {
        "en": "%lld selected (pick at least 2)",
        "zh-Hans": "已选 %lld 项（请选至少 2 项）",
        "ja": "%lld 件選択中（2件以上選択）"
    },
    "lab.m2.liveSelectionHeader": {
        "en": "Timeline Selection Order",
        "zh-Hans": "底部时间线已选顺序",
        "ja": "タイムラインの選択順"
    },
    "lab.m2.liveEmptySelection": {
        "en": "⌘-click cards on the Timeline below…",
        "zh-Hans": "按住 ⌘ 点选下方时间线卡片…",
        "ja": "下のタイムラインで ⌘-クリック…"
    },
    "lab.m2.needTwoWarning": {
        "en": "⌘-click at least 2 cards first",
        "zh-Hans": "请先按住 ⌘ 点选至少 2 张卡片",
        "ja": "先に ⌘-クリックで2枚以上選択してください"
    },
    "lab.m2.outputHeader": {
        "en": "Sequential Paste Output",
        "zh-Hans": "顺序连贴输出区",
        "ja": "順番ペースト結果"
    },
    "lab.m2.readyPressReturn": {
        "en": "Ready! Press Return on the Timeline…",
        "zh-Hans": "已就绪！按 Return 一次性贴入…",
        "ja": "準備完了！Return で一括ペースト…"
    },
    "lab.m2.outputPlaceholder": {
        "en": "Selected clips will paste here in order…",
        "zh-Hans": "所选卡片将按顺序贴入此处…",
        "ja": "選択したカードが順番にここへ入ります…"
    },
    "lab.m3.liveQueueBadge": {
        "en": "Right Stack: %lld · %@",
        "zh-Hans": "右侧队列：%lld 项 · %@",
        "ja": "右スタック：%lld 件 · %@"
    },
    "lab.m3.copySourceLabel": {
        "en": "Copy into Stack:",
        "zh-Hans": "点选或按 ⌘C 入栈：",
        "ja": "スタックへコピー："
    },
    "lab.m3.pressCmdVHere": {
        "en": "Click & press ⌘V",
        "zh-Hans": "点击并按 ⌘V",
        "ja": "クリックして ⌘V"
    },
    "lab.axOptionalHint": {
        "en": "Auto-paste into external apps requires Accessibility.",
        "zh-Hans": "跨外部应用自动上屏需开启辅助功能权限。",
        "ja": "外部アプリへの自動ペーストにはアクセシビリティが必要です。"
    },
    "lab.m0.footerTip": {
        "en": "Tip: Space also previews images (with OCR text) and web links.",
        "zh-Hans": "提示：对图片卡按 Space 还可直接查看与复制 OCR 识别文字。",
        "ja": "ヒント：画像カードで Space を押すと OCR テキストも確認できます。"
    },
    "lab.m1.footerTip": {
        "en": "Tip: ⌃⌘V strips styles once without overwriting your rich clipboard.",
        "zh-Hans": "提示：⌃⌘V 只在本次粘贴去格式，剪贴板里原本的富文本仍完整保留。",
        "ja": "ヒント：⌃⌘V は一度だけ書式を外し、元のリッチテキストはそのまま残します。"
    },
    "lab.m2.footerTip": {
        "en": "Tip: Press ⇧↩ after multi-selecting to paste all clips as plain text.",
        "zh-Hans": "提示：多选后按 ⇧↩ 可将所有选中卡片一并转为纯文本连贴。",
        "ja": "ヒント：複数選択後に ⇧↩ を押すとすべてプレーンテキストで貼り付けます。"
    },
    "lab.m3.footerTip": {
        "en": "Tip: Click the ↑/↓ arrow on the right Stack panel to flip FIFO / LIFO order.",
        "zh-Hans": "提示：点击屏幕右侧队列面板顶部的 ↑/↓ 按钮可随时切换先进先出 / 后进先出。",
        "ja": "ヒント：右側のスタック上部の ↑/↓ ボタンで FIFO / LIFO の順序を切り替えられます。"
    },
    # Tiered Onboarding Completion -> Lab CTA & What's New v4 Upgrade Card
    "onboarding.v2.done.labTitle": {
        "en": "Unlock 4 Power Features",
        "zh-Hans": "继续解锁 4 项进阶技巧",
        "ja": "4つの応用スキルをさらに体験"
    },
    "onboarding.v2.done.labSubtitle": {
        "en": "Practice Space preview & ⌘E edit, ⌃⌘V plain paste, ⌘-click multi-select, and ⇧⌘C Paste Stack in real panels.",
        "zh-Hans": "在真实面板里亲手体验 Space 预览原地改字、⌃⌘V 纯文本、⌘ 多选连贴与 ⇧⌘C 粘贴队列。",
        "ja": "実際のパネルで Space プレビュー＆⌘E 編集、⌃⌘V 書式なし、⌘複数選択、⇧⌘C スタックを体験できます。"
    },
    "onboarding.v2.done.labCTA": {
        "en": "Try Lab",
        "zh-Hans": "开始体验",
        "ja": "ラボを開く"
    },
    "whatsNew.v4.badge": {
        "en": "Interactive Experience Update",
        "zh-Hans": "全新交互体验升级",
        "ja": "インタラクティブ体験アップデート"
    },
    "whatsNew.v4.title": {
        "en": "Master Paste It Right Inside Live Panels",
        "zh-Hans": "在真实面板中解锁 4 项高频进阶技巧",
        "ja": "実際のパネルを操作して4つの応用機能を習得"
    },
    "whatsNew.v4.subtitle": {
        "en": "Your clipboard history and settings are untouched. Spend 1 minute trying 4 power workflows hands-on — click any skill to jump right in:",
        "zh-Hans": "你的剪贴板历史与偏好设置均完好保留。花 1 分钟亲手实操以下 4 项高阶工作流（点击任一卡片可直接跳转体验）：",
        "ja": "履歴と設定はそのまま保持されています。1分で4つの便利なワークフローを実際に試してみましょう（カードをクリックで直接開始）："
    },
    "whatsNew.v4.card1Title": {
        "en": "Space Preview & Inline Edit",
        "zh-Hans": "Space 预览与 ⌘E 原地改字",
        "ja": "Space プレビュー＆⌘E 編集"
    },
    "whatsNew.v4.card1Subtitle": {
        "en": "Peek full content above the timeline and press ⌘E to edit text in place.",
        "zh-Hans": "在时间线上方弹出大号气泡预览，粘贴前直接按 ⌘E 修改文字并保存。",
        "ja": "タイムライン上で全文をプレビューし、⌘E で貼り付け前にその場で編集・保存。"
    },
    "whatsNew.v4.card2Title": {
        "en": "One-Shot Plain Paste",
        "zh-Hans": "⌃⌘V 单次纯文本净化",
        "ja": "⌃⌘V 書式なしペースト"
    },
    "whatsNew.v4.card2Subtitle": {
        "en": "Strip loud web fonts and colors once while keeping your rich clipboard intact.",
        "zh-Hans": "一键剥离网页与文档的花哨字号底色，同时完整保留原富文本剪贴板。",
        "ja": "一度だけ余分なフォントや色を除去し、元のリッチテキストはそのまま保持。"
    },
    "whatsNew.v4.card3Title": {
        "en": "⌘-Click Sequential Paste",
        "zh-Hans": "⌘-点击多选顺序连贴",
        "ja": "⌘-クリック複数選択ペースト"
    },
    "whatsNew.v4.card3Subtitle": {
        "en": "Select multiple timeline cards and press Return to paste them all in order.",
        "zh-Hans": "按住 ⌘ 在时间线点选多张卡片，按 Return 一次性按顺序批量输出。",
        "ja": "タイムラインで複数のカードを選び、Return で順番どおり一括ペースト。"
    },
    "whatsNew.v4.card4Title": {
        "en": "Paste Stack Queue",
        "zh-Hans": "⇧⌘C 连续粘贴队列",
        "ja": "⇧⌘C ペーストスタック"
    },
    "whatsNew.v4.card4Subtitle": {
        "en": "Collect multiple fields into the side rail, then press ⌘V repeatedly to fill forms.",
        "zh-Hans": "开启右侧收集队列连续复制多项，切到表单后只需连按 ⌘V 逐格填入。",
        "ja": "右端のキューに複数項目を集め、フォームで ⌘V を繰り返すだけで順番に入力。"
    },
    "whatsNew.v4.replayBasics": {
        "en": "Replay 30s Basics",
        "zh-Hans": "重温 30 秒新版基础引导",
        "ja": "30秒の基本ガイドを見る"
    },
    "whatsNew.v4.later": {
        "en": "Later",
        "zh-Hans": "稍后再说",
        "ja": "あとで"
    },
    "whatsNew.v4.tryLabButton": {
        "en": "Try Power Features Lab →",
        "zh-Hans": "体验 4 项进阶技巧 →",
        "ja": "応用機能ラボを試す →"
    },
    # Universal Clipboard (Handoff) & Pasteboard Access
    "source.otherDevice": {
        "en": "From Another Device",
        "zh-Hans": "来自其他设备",
        "ja": "ほかのデバイスから"
    },
    "privacy.universalClipboardSection": {
        "en": "Universal Clipboard (Handoff)",
        "zh-Hans": "通用剪贴板（接力）",
        "ja": "ユニバーサルクリップボード（Handoff）"
    },
    "privacy.universalClipboardToggle": {
        "en": "Capture Universal Clipboard from iPhone & iPad",
        "zh-Hans": "记录来自 iPhone 与 iPad 的通用剪贴板",
        "ja": "iPhone・iPad からのユニバーサルクリップボードを記録"
    },
    "privacy.universalClipboardHint": {
        "en": "Requires same Apple Account, Wi-Fi, Bluetooth, and Handoff on both devices.",
        "zh-Hans": "需两台设备登录同一 Apple 账户，并开启 Wi-Fi、蓝牙与“接力”。",
        "ja": "両方のデバイスで同じ Apple アカウント、Wi-Fi、Bluetooth、Handoff が必要です。"
    },
    "privacy.openHandoffSettings": {
        "en": "AirDrop & Handoff…",
        "zh-Hans": "隔空投送与接力…",
        "ja": "AirDrop と Handoff…"
    },
    "privacy.universalClipboardFooter": {
        "en": "macOS delivers nearby iPhone and iPad copies via Continuity. When off, Paste It skips remote clipboard items without affecting native ⌘V in other apps.",
        "zh-Hans": "macOS 通过连续互通接收附近 iPhone 与 iPad 的复制内容。关闭后 Paste It 不再收录远端剪贴项，不影响其他应用的原生 ⌘V 粘贴。",
        "ja": "macOS は連係機能で近くの iPhone・iPad のコピーを受信します。オフにすると遠隔項目を履歴から除外しますが、他アプリでの ⌘V ペーストには影響しません。"
    },
    "privacy.pasteboardAccessReady": {
        "en": "Clipboard reading is allowed",
        "zh-Hans": "剪贴板读取已允许",
        "ja": "クリップボードの読み取りは許可されています"
    },
    "privacy.pasteboardAccessReadyDetail": {
        "en": "Paste It can capture local copies and incoming Universal Clipboard items in the background.",
        "zh-Hans": "Paste It 可在后台正常捕获本机复制与通用剪贴板传入的内容。",
        "ja": "バックグラウンドでローカルのコピーとユニバーサルクリップボードの項目を記録できます。"
    },
    "privacy.pasteboardAccessAsk": {
        "en": "Clipboard reading asks for confirmation",
        "zh-Hans": "读取剪贴板时每次均需确认",
        "ja": "クリップボードの読み取りに毎回確認が必要です"
    },
    "privacy.pasteboardAccessAskDetail": {
        "en": "Choose Always Allow for Paste It in Privacy & Security → Paste from Other Apps to avoid repeated prompts.",
        "zh-Hans": "请在「隐私与安全性 → 从其他 App 粘贴」中将 Paste It 设为“始终允许”，避免后台采集重复弹窗。",
        "ja": "繰り返しの確認を防ぐには、「プライバシーとセキュリティ → ほかのアプリからペースト」で「常に許可」を選択してください。"
    },
    "privacy.pasteboardAccessDenied": {
        "en": "Clipboard reading is blocked by macOS",
        "zh-Hans": "macOS 已阻止读取剪贴板",
        "ja": "macOS によりクリップボードの読み取りがブロックされています"
    },
    "privacy.pasteboardAccessDeniedDetail": {
        "en": "Allow Paste It in Privacy & Security → Paste from Other Apps so local and iPhone Handoff copies can be captured.",
        "zh-Hans": "请在「隐私与安全性 → 从其他 App 粘贴」中允许 Paste It，否则无法采集本机及 iPhone 接力复制内容。",
        "ja": "ローカルおよび iPhone の Handoff コピーを記録するには、「プライバシーとセキュリティ → ほかのアプリからペースト」で許可してください。"
    },
    "privacy.openPasteboardPrivacy": {
        "en": "Allow Access…",
        "zh-Hans": "前往允许…",
        "ja": "アクセスを許可…"
    },
    "privacy.handoffDesyncTitle": {
        "en": "macOS Handoff needs a refresh",
        "zh-Hans": "macOS“接力”服务需要刷新",
        "ja": "macOS の Handoff の再読み込みが必要です"
    },
    "privacy.handoffDesyncDetail": {
        "en": "macOS restarted its clipboard service in the background, which pauses Mac → iPhone sync. Toggle Handoff off and back on in System Settings (or restart your Mac) to recover.",
        "zh-Hans": "macOS 曾重启底层剪贴板服务，会导致 Mac 复制到 iPhone 暂停同步。点击右侧打开系统设置，将“接力”关闭再重新开启（或重启 Mac）即可恢复。",
        "ja": "macOS のクリップボードサービスが再起動されたため、Mac → iPhone の同期が一時停止しています。システム設定で Handoff を一度オフにして再度オンにするか、Mac を再起動してください。"
    },
    # Install location guidance (DMG / AppTranslocation)
    "installLocation.alert.title": {
        "en": "Move Paste It to Applications?",
        "zh-Hans": "将 Paste It 移到“应用程序”文件夹？",
        "ja": "Paste It を「アプリケーション」に移動しますか？"
    },
    "installLocation.alert.message": {
        "en": "Paste It is running from a disk image or temporary folder. Move it to your Applications folder now so automatic updates and Launch at Login work reliably.",
        "zh-Hans": "Paste It 当前从磁盘映像或临时目录运行。现在将它移入“应用程序”文件夹并重新打开，以便自动更新与开机自启稳定工作。",
        "ja": "Paste It は現在ディスクイメージまたは一時フォルダから実行されています。自動アップデートとログイン時に開く機能を正常に動作させるため、今すぐ「アプリケーション」フォルダに移動して開き直します。"
    },
    "installLocation.updateBlocked.title": {
        "en": "Move Paste It to Applications to Update",
        "zh-Hans": "请先移到“应用程序”文件夹再更新",
        "ja": "アップデートするには「アプリケーション」に移動してください"
    },
    "installLocation.updateBlocked.message": {
        "en": "Updates can’t be installed while Paste It is running from a disk image or temporary folder. Move Paste It to Applications now to reopen it and enable updates.",
        "zh-Hans": "从磁盘映像或临时目录运行时无法安装更新。现在将 Paste It 移入“应用程序”文件夹即可重新打开并启用更新。",
        "ja": "ディスクイメージまたは一時フォルダから実行中はアップデートをインストールできません。今すぐ Paste It を「アプリケーション」に移動して開き直すとアップデートが有効になります。"
    },
    "installLocation.alert.moveToApplications": {
        "en": "Move to Applications",
        "zh-Hans": "移到“应用程序”文件夹",
        "ja": "「アプリケーション」に移動"
    },
    "installLocation.alert.continueAnyway": {
        "en": "Continue Anyway",
        "zh-Hans": "暂时继续使用",
        "ja": "このまま続ける"
    },
    "settings.launchAtLoginMoveHint": {
        "en": "Move Paste It to your Applications folder to enable Launch at Login and automatic updates.",
        "zh-Hans": "将 Paste It 移入“应用程序”文件夹后即可启用开机自启与自动更新。",
        "ja": "ログイン時に開く機能と自動アップデートを有効にするには、Paste It を「アプリケーション」フォルダに移動してください。"
    },
    "settings.githubTitle": {
        "en": "Open Source on GitHub",
        "zh-Hans": "在 GitHub 上开源",
        "ja": "GitHub でオープンソース公開"
    },
    "settings.githubSubtitle": {
        "en": "MIT License · Star the repo or report an issue",
        "zh-Hans": "MIT 许可证 · 欢迎点亮 Star 或反馈问题",
        "ja": "MIT ライセンス · Star で応援や不具合の報告"
    },
    "settings.starOnGitHub": {
        "en": "Star on GitHub",
        "zh-Hans": "在 GitHub 点 Star",
        "ja": "GitHub で Star"
    },
    # Custom global shortcuts (UX-11 / Issue #6)
    "settings.shortcut.pressKeys": {
        "en": "Press shortcut…",
        "zh-Hans": "请按下快捷键…",
        "ja": "ショートカットを入力…"
    },
    "settings.shortcut.clickToRecord": {
        "en": "Click to change shortcut",
        "zh-Hans": "点击修改快捷键",
        "ja": "クリックして変更"
    },
    "settings.shortcut.escToCancel": {
        "en": "Press Esc to cancel",
        "zh-Hans": "按 Esc 取消",
        "ja": "Esc でキャンセル"
    },
    "settings.shortcut.resetOne": {
        "en": "Restore default shortcut",
        "zh-Hans": "恢复默认快捷键",
        "ja": "デフォルトに戻す"
    },
    "settings.shortcut.resetAll": {
        "en": "Restore Defaults",
        "zh-Hans": "全部恢复默认",
        "ja": "すべてデフォルトに戻す"
    },
    "settings.shortcut.error.missingModifier": {
        "en": "Include ⌘, ⌃, or ⌥ (or use a function key F1–F20).",
        "zh-Hans": "请包含 ⌘、⌃ 或 ⌥ 修饰键（或使用 F1–F20 功能键）。",
        "ja": "⌘、⌃、または ⌥ を含めてください（F1〜F20 は単独で可）。"
    },
    "settings.shortcut.error.unsupportedKey": {
        "en": "That key can’t be used as a global shortcut.",
        "zh-Hans": "该按键不支持作为全局快捷键。",
        "ja": "このキーはグローバルショートカットに使えません。"
    },
    "settings.shortcut.error.reserved": {
        "en": "That shortcut is reserved by macOS or standard editing.",
        "zh-Hans": "该快捷键为系统或通用编辑保留键，无法占用。",
        "ja": "このショートカットは macOS または標準編集用に予約されています。"
    },
    "settings.shortcut.error.conflict": {
        "en": "Already used by “%@”. Choose a different shortcut.",
        "zh-Hans": "与“%@”冲突，请换一个快捷键。",
        "ja": "「%@」で使用中です。別のショートカットを選んでください。"
    },
    "settings.shortcut.error.registerFailed": {
        "en": "Couldn’t register this shortcut (it may be used by macOS or another app). Kept %@.",
        "zh-Hans": "系统无法注册该快捷键（可能已被系统或其他应用占用），已保留 %@。",
        "ja": "ショートカットを登録できませんでした（macOS または他のアプリで使用中の可能性があります）。%@ を維持します。"
    },
    "settings.plainTextFootnoteDynamic": {
        "en": "%@ pastes once as plain text, then restores the original clipboard (Accessibility required to auto-paste). In the timeline, ⇧↩ pastes the selection as plain text.",
        "zh-Hans": "%@ 会以纯文本粘贴一次，然后恢复原剪贴板（自动粘贴需要辅助功能权限）。在时间线中，⇧↩ 可将选中项粘贴为纯文本。",
        "ja": "%@ は一度だけ書式なしでペーストし、元のクリップボードを復元します（自動ペーストにはアクセシビリティが必要です）。タイムラインでは ⇧↩ で選択項目をプレーンテキストとしてペーストできます。"
    },
    "settings.stackFootnoteDynamic": {
        "en": "%@ opens or closes Paste Stack. While the stack has items, ⌘V in any app pastes the next one (Accessibility required). Runtime controls live in the Stack panel and the ⋯ menu.",
        "zh-Hans": "%@ 可打开或关闭粘贴堆栈。当堆栈中有内容时，在任意应用中按 ⌘V 会粘贴下一项（需要辅助功能权限）。运行控制位于堆栈面板和 ⋯ 菜单中。",
        "ja": "%@ でペーストスタックを開閉します。スタックに項目がある間は、どのアプリでも ⌘V で次の項目をペーストします（アクセシビリティが必要です）。操作はスタックパネルと ⋯ メニューにあります。"
    },
    "settings.guidePracticeSubtitleDynamic": {
        "en": "Try copying, opening with %@, and pasting into a live practice box.",
        "zh-Hans": "体验复制、用 %@ 打开时间线并粘贴到实时练习框。",
        "ja": "コピーして %@ で開き、練習ボックスへペーストする流れを体験します。"
    },
    "stack.closeHelpDynamic": {
        "en": "Close Paste Stack (%@)",
        "zh-Hans": "关闭粘贴堆栈 (%@)",
        "ja": "ペーストスタックを閉じる (%@)"
    },
    "onboarding.v2.open.subtitleDynamic": {
        "en": "Your cursor is blinking inside the input box. Press %@ to pop up Paste It.",
        "zh-Hans": "光标已在输入框中闪烁。按下 %@ 唤出 Paste It。",
        "ja": "入力ボックス内でカーソルが点滅しています。%@ を押して Paste It を開いてください。"
    },
    "onboarding.v2.done.subtitleDynamic": {
        "en": "Copied, opened with %@, and pasted. Paste It runs quietly in your menu bar.",
        "zh-Hans": "已完成复制、用 %@ 唤出并粘贴。Paste It 会在菜单栏安静运行。",
        "ja": "コピーして %@ で開き、ペーストできました。Paste It はメニューバーで静かに動作します。"
    },
    "onboarding.v2.open.inlinePromptDynamic": {
        "en": "Now press %@ to open Paste It:",
        "zh-Hans": "现在按下 %@ 打开 Paste It：",
        "ja": "%@ を押して Paste It を開いてください："
    },
    "onboarding.v2.focus.inlineBeforeFocusDynamic": {
        "en": "After clicking the input box above, press %@:",
        "zh-Hans": "点击上方输入框后，按下 %@：",
        "ja": "上の入力ボックスをクリックしてから、%@ を押してください："
    },
    "onboarding.v2.open.conflictDynamic": {
        "en": "%@ may be used by another app.",
        "zh-Hans": "%@ 可能已被其他应用占用。",
        "ja": "%@ は他のアプリで使用されている可能性があります。"
    },
    # Dedicated Shortcuts settings tab
    "settings.tab.shortcuts": {
        "en": "Shortcuts",
        "zh-Hans": "快捷键",
        "ja": "ショートカット"
    },
    "settings.shortcuts.globalHeader": {
        "en": "Global Shortcuts",
        "zh-Hans": "全局快捷键",
        "ja": "グローバルショートカット"
    },
    "settings.shortcuts.inAppHeader": {
        "en": "Timeline & Menu",
        "zh-Hans": "时间线与菜单",
        "ja": "タイムラインとメニュー"
    },
    "settings.shortcuts.quickPaste": {
        "en": "Paste Item 1–9",
        "zh-Hans": "快速取用第 1–9 项",
        "ja": "項目 1〜9 をペースト"
    },
    "settings.shortcuts.plainPasteSelected": {
        "en": "Paste Selected as Plain Text",
        "zh-Hans": "选中项粘贴为纯文本",
        "ja": "選択項目を書式なしペースト"
    },
    "settings.shortcuts.quickPreview": {
        "en": "Quick Preview",
        "zh-Hans": "快速预览",
        "ja": "クイックプレビュー"
    },
    "settings.shortcuts.editClip": {
        "en": "Edit Selected Clip",
        "zh-Hans": "编辑选中项",
        "ja": "選択項目を編集"
    },
    "settings.shortcuts.searchHistory": {
        "en": "Search History",
        "zh-Hans": "搜索历史",
        "ja": "履歴を検索"
    },
    "settings.shortcuts.undoRemoval": {
        "en": "Undo Removal",
        "zh-Hans": "撤销删除",
        "ja": "削除を取り消す"
    },
    "settings.shortcut.edit": {
        "en": "Edit",
        "zh-Hans": "编辑",
        "ja": "編集"
    },
    "settings.shortcuts.globalHint": {
        "en": "Click Edit to record a new shortcut combination.",
        "zh-Hans": "点击“编辑”即可录制新的快捷键组合。",
        "ja": "「編集」をクリックして新しい組み合わせを記録します。"
    },
    "settings.shortcuts.inAppFooter": {
        "en": "Built-in shortcuts for browsing, previewing, and editing clips.",
        "zh-Hans": "用于浏览、预览和编辑剪贴内容的内置快捷键。",
        "ja": "履歴の閲覧・プレビュー・編集に使う内蔵ショートカットです。"
    },
    # Relative timestamps
    "time.justNow": {
        "en": "Just now",
        "zh-Hans": "刚刚",
        "ja": "たった今"
    },
    "time.minutesAgo": {
        "en": "%lldm ago",
        "zh-Hans": "%lld 分钟前",
        "ja": "%lld分前"
    },
    "time.hoursAgo": {
        "en": "%lldh ago",
        "zh-Hans": "%lld 小时前",
        "ja": "%lld時間前"
    },
    "time.daysAgo": {
        "en": "%lldd ago",
        "zh-Hans": "%lld 天前",
        "ja": "%lld日前"
    }
})


def main() -> None:
    strings = merge_batch_ru(merge_batch_cjk(merge_batch2(STRINGS)))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(build_catalog(strings), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    write_strings_files(strings, LPROJ_ROOT)
    print(f"Wrote {len(strings)} keys × {len(SUPPORTED_LANGS)} langs to {OUT} and {LPROJ_ROOT}/*.lproj")


if __name__ == "__main__":
    main()
