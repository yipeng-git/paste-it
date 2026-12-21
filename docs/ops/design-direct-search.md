# 直接打字搜索与零结果恢复技术方案（UX-07）

- 日期：2026-12-21
- 状态：已实施（待真机 IME / 交互验收）
- 关联需求：[`roadmap.md`](roadmap.md#ux-07--discoverable-search-and-understandable-results)（UX-07）
- 数据背景：近 30 天（`2026-11-21 ~ 2026-12-21`）共 `2,401` 次面板会话（`session_summary`），搜索使用率仅 **2.29%**（55 次），其中零结果率高达 **23.64%**（13/55）；与此同时，打开面板时历史条数 `200+` 占 **39.2%**、`51–200` 占 **18.4%**，且 **21.1%** 的取用来自 1 小时以前（`<1d` / `<1w` / `older`）。

---

## 1. 问题诊断与设计目标

当前 [TimelineView.swift](../../Sources/PasteIt/UI/Timeline/TimelineView.swift) 为了防止面板打开时自动抢占输入框焦点，在 `isSearchActive == false` 时会将 SwiftUI `TextField` 从视图树移除。这带来两个问题：

1. **发现成本高**：用户必须先按 `⌘F` 或用鼠标点击搜索框才能输入；
2. **输入法兼容风险**：若靠拦截按键字符再异步挂载 SwiftUI `TextField`，英文首字母虽可补回，但中文拼音、日文假名等输入法的首键会被直接吐成英文字母（例如输入 `nihao` 变成 `n你好`）。

**设计目标**：打开面板后直接打字即可搜索，做到**首键零丢失、完整兼容中日韩输入法（IME）**，并同步用智能空态恢复降低零结果率。

---

## 2. 架构方案：常驻 AppKit `NSTextField` + `sendEvent` 同步转发

1. **常驻原生搜索输入框**：
   - 新增轻量 `NSViewRepresentable`（`TimelineSearchTextField`）包装原生 `NSTextField`，常驻于工具栏右侧搜索区。
   - 保持现有面板 `320pt` 固定高度、工具栏布局与液态玻璃外观；浏览态不持有 `firstResponder`，不破坏打开面板即用 `←/→`、`Space`、`Return`、`⌘1…9` 的手感。
2. **直打触发判定（纯规则抽入 `PasteItCore`）**：
   - 在 [TimelinePanelController.swift](../../Sources/PasteIt/UI/TimelinePanelController.swift) 的 `FloatingTimelinePanel.sendEvent(_ event: NSEvent)` 中增加直打转发判断。
   - **前置条件**：
     - `event.type == .keyDown && isKeyWindow && attachedSheet == nil && !(firstResponder is NSText)`（排除已在搜索框、新建文件夹 Popover 或预览编辑器内）；
     - 修饰键仅允许为空或 `.shift`（排除 `.command` / `.control` / `.option`，确保 `⌘1…9`、`⌘C`、`⌘E`、`⌘Z`、`⌘F`、`⇧Return` 无干扰）；
     - 排除保留功能键：`Space`（快速预览）、`Return` / `KeypadEnter`、`Escape`、`Tab`、`Delete` / `ForwardDelete`、方向键（`←/→/↑/↓`）、`F1–F20`、`Home` / `End` / `PageUp` / `PageDown`；
     - 确认属于可打印输入键。
3. **同步聚焦 + 原始事件直通**：
   - 命中直打条件后，在同一事件周期内依次执行：
     1. 关闭预览气泡（`appState.dismissPreview()`）；
     2. 同步调用 `panel.makeFirstResponder(searchField)` 激活原生 `fieldEditor`；
     3. **不吞掉该事件，直接调用 `super.sendEvent(event)`**，让原始 `NSEvent` 完整进入系统 `NSTextInputContext`，从而确保英文首字与中/日/韩 IME 组词零丢失、零错位。

---

## 3. 搜索态按键流协同（严格尊重 IME `hasMarkedText()`）

在搜索框持有焦点时，所有按键分发必须先检查 `fieldEditor.hasMarkedText()`：

1. **IME 组字中（`hasMarkedText() == true`）**：
   - `Esc`、`Return`、方向键全部交给输入法，绝不截胡候选词选择或上屏。
2. **非组字态（`hasMarkedText() == false`）**：
   - `Return`：直接对当前选中卡片执行主动作（Direct Paste / Copy Only），消除“搜完 → `Esc` → `Return`”的两步摩擦；
   - `⇧Return`：直接以纯文本粘贴当前选中卡片；
   - `Esc`：有搜索词时清空搜索词并退回浏览态；无搜索词时退回浏览态，再按一次 `Esc` 关闭面板；
   - `↑/↓`（及 `⌃N` / `⌃P`）：切换高亮卡片，保留 `←/→` 在搜索词内正常移动光标。

---

## 4. 降低 23.64% 零结果率的配套体验

1. **智能空态恢复**：
   - 当 `clips.isEmpty && !appState.query.isEmpty` 时，文案明确告知当前搜索范围（例如“在『置顶』/『图片』中未找到匹配项”），并按当前激活条件提供一键按钮：
     - **在全部历史中搜索**：切回 `.timeline` 并保留当前搜索词；
     - **清除类型筛选**：恢复 `FilterCategory.all` 并保留搜索词；
     - **清除搜索**：清空草稿并退回浏览态。
2. **占位文案引导**：
   - 未聚焦占位文字由 `Search (⌘F)` 调整为 `Type to search…`，仍保留 `⌘F` 快捷键入口。
3. **保持现有性能边界**：
   - 沿用 [AppState.swift](../../Sources/PasteIt/App/AppState.swift) 的非 `@Published` `query` 草稿、`searchGeneration` 最新优先异步取消机制及 `TimelineCardStrip` 的 `Equatable` 边界，确保连续击键不引起卡片带全量重绘。
4. **二期扩展（不阻塞首期）**：
   - 图片仅因 OCR 文本命中时，在卡片底部展示高亮 OCR 摘要片段；
   - 在过滤按钮中暴露来源应用与日期筛选可视化芯片（复用现有 `SearchService` 查询能力）。

---

## 5. 验证清单

- [x] `PasteItCore` 单测（Swift Testing）：覆盖直打按键判定矩阵（字母/数字、`Shift` 大写与符号、排除 `Space`/`Return`/`Esc`/`Tab`/方向键/功能键/`⌘`·`⌃`·`⌥` 组合）。
- [x] `swift test --no-parallel && swift build` 全部通过（145 tests / 28 suites，含 1 个既有预期 `withKnownIssue`）。
- [ ] 打包 Developer ID 签名 arm64 构建并安装到 `/Applications/Paste It.app`，按 [`AGENTS.md`](../../AGENTS.md) 实测：
  - 打开面板直接输入英文/数字，首字无丢失且及时过滤；
  - 简体中文拼音（如 `nihao`）、日文假名直打首键正确进入 IME 组词；
  - IME 组词中按 `Return` / `Esc` / 方向键不误触发粘贴、退出或切卡；
  - 非组字态搜完直接 `Return` 粘贴成功并恢复目标应用焦点、`⇧Return` 纯文本粘贴正常；
  - 在 `Pinned` 或单类型筛选下搜不到时，点击“在全部历史中搜索”保留查询词并命中结果；
  - `Space` 预览、`←/→` 选卡、面板关闭后焦点与历史缓存均无回归；
  - 浅色/深色与 9 种语言文案检查。
