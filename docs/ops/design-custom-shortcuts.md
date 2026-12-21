# 自定义全局快捷键技术方案（UX-11 / Issue #6）

- 日期：2026-12-21
- 状态：已实现并完成签名打包与验证
- 关联需求：GitHub Issue #6（`feature: add shortcuts customization`）、[`roadmap.md`](roadmap.md#ux-11--task-oriented-settings-and-configurable-shortcuts)（UX-11）
- 数据背景：近 30 天（`2026-11-21 ~ 2026-12-21`）`panel_opened` 中 `status_item`（鼠标点击菜单栏）仍占 **30.6%**（736 次，涉及 72 个独立用户），同时已有真实用户在 GitHub 提交 Issue #6 反馈默认热键需要支持自定义。

---

## 1. 目标与范围

1. **首批开放 3 个全局热键**：
   - `showTimeline`（打开时间线）：默认 `⇧⌘V`
   - `togglePasteStack`（开关 Paste Stack）：默认 `⇧⌘C`
   - `pastePlain`（无格式粘贴）：默认 `⌃⌘V`
2. **面板内快捷键保持固定**：`⌘1…9`、`Space`、`Return`、`⇧Return`、`⌘F`、`⌘E`、`⌘Z`、`Esc` 不开放自定义，避免与系统文本输入和卡片导航规则冲突。
3. **暂缓项**：`togglePauseCapture`（`⇧⌘T`）当前仅在菜单和设置页内生效，二期再评估是否开放为“默认留空/可选”的全局热键。

---

## 2. 数据模型、校验与持久化（`Sources/PasteItCore/`）

将纯逻辑与模型放在 `PasteItCore`，保持与 AppKit / 单例解耦，便于 Swift Testing 覆盖边界用例。

### 2.1 模型定义

- **`GlobalHotKeyAction`** 枚举（`CaseIterable, Codable, Hashable, Sendable`）：
  - `showTimeline`
  - `togglePasteStack`
  - `pastePlain`
  - 提供默认绑定表 `defaultBinding`。
- **`HotKeyModifiers`**（`OptionSet, Codable, Hashable, Sendable`）：位掩码表示 `command`、`shift`、`option`、`control`，并提供与 Carbon（`cmdKey` / `shiftKey` / `optionKey` / `controlKey`）及 AppKit（`NSEvent.ModifierFlags`）的纯映射方法。
- **`HotKeyBinding`**（`Codable, Equatable, Hashable, Sendable`）：保存 `keyCode: UInt16` 与 `modifiers: HotKeyModifiers`。

### 2.2 `HotKeyValidator` 纯函数校验

1. **主修饰键要求**：至少包含 `⌘` / `⌃` / `⌥` 中一个修饰键，禁止裸键或仅 `⇧` + 字母/数字（功能键 `F1–F20` 例外）。
2. **系统 / 编辑高危保留键拦截**：禁止绑定 `⌘Q`、`⌘W`、`⌘H`、`⌘M`、`⌘Tab`、`⌘Space`、`⌘C`、`⌘V`、`⌘X`、`⌘Z`、`⌘A`、`⌘,`。
3. **应用内冲突检测**：与另外 2 个全局动作的生效绑定重复时拒绝保存，并返回具体占用的功能名称。

### 2.3 键盘布局展示

- 基于当前输入源布局（`UCKeyTranslate`）与特殊键/功能键映射表生成统一符号串（如 `⇧⌘V`）及 `InteractiveKeyToken` 序列，供设置页触感键帽、菜单栏 `keyEquivalent` 与引导文案复用。

### 2.4 持久化策略

- 在 [AppSettings.swift](../../Sources/PasteIt/App/AppSettings.swift) 中通过 `@AppStorage` 保存 JSON 字符串（继续支持 `init(defaults:)` 注入，方便集成测试隔离）。
- 任一动作字段缺失或 JSON 损坏时自动回退默认绑定，不丢配置也不崩溃，兼容老版本升级。

---

## 3. 动态注册、原子回滚与录制防自触发

改动入口：[HotkeyManager.swift](../../Sources/PasteIt/Core/HotkeyManager.swift)

1. **移除硬编码**：
   - 将 `installCarbonHotKeys()` 与 `handleLocal(_:)` 中的固定 `kVK_ANSI_V` / `kVK_ANSI_C` 判断改为遍历当前生效绑定表，并保留 `onChordTriggered` 与 `SettingsKeycapMonitor` 联动。
2. **原子切换与失败回滚**：
   - 新增 `updateBinding(_ newBinding: HotKeyBinding, for action: GlobalHotKeyAction) -> HotKeyRegistrationResult`：
     1. 备份当前 `oldBinding` 与对应 `EventHotKeyRef`；
     2. 先注销旧热键；
     3. 调用 `RegisterEventHotKey` 注册新组合；
     4. 若返回非 `noErr`，**立刻重新注册 `oldBinding`**，并向 UI 返回明确错误（“系统无法注册该快捷键（可能已被系统或其他应用占用），已保留原快捷键”），不臆测具体冲突应用名。
3. **录制态暂停机制**：
   - 新增 `setRecordingSuspended(_ suspended: Bool)`：
     - 进入录制器时暂时注销/屏蔽 Carbon 全局热键与 `HotkeyManager.handleLocal(_:)`，同时暂停 [SettingsKeycapMonitor.swift](../../Sources/PasteIt/Settings/SettingsKeycapMonitor.swift) 的本地消费；
     - 防止用户按下当前已绑定的热键或 `Esc` 时误呼出时间线；
     - 录制完成、按 `Esc` 取消或设置窗口失焦时立即恢复注册。

---

## 4. UI 与全链路展示同步

1. **独立 `Shortcuts` 设置 Tab（[SettingsView.swift](../../Sources/PasteIt/Settings/SettingsView.swift)）**：
   - 将快捷键从 `General` 移出，在侧边栏作为独立 `Shortcuts` 页面（位于 `General` 下方，紫色 `command` 图标）。
   - 分两组展示：
     - **Global Shortcuts（可编辑）**：复用现有触感键帽视觉，升级为可点击录制控件（`ShortcutRecorderRow`），支持等待按键高亮态、`Esc` 取消、单项“恢复默认”与“全部恢复默认”按钮、内联错误/回滚提示；
     - **Timeline & Menu（内置速查）**：展示 `⇧⌘T`、`⌘1–9`、`⇧↩`、`Space`、`⌘E`、`⌘F`、`⌘Z`。
2. **全链路文案与菜单同步**：
   - [AppRuntime.swift](../../Sources/PasteIt/App/AppRuntime.swift) 的 `makeAppMenu()` 根据生效绑定动态设置 `keyEquivalent` 与 `keyEquivalentModifierMask`。
   - 设置页脚注及 `OnboardingInteractiveController` 提示语读取当前生效绑定，不出现硬编码与实际不符的情况。
3. **本地化**：
   - 新增文案 key 写入 `scripts/generate-localizations.py`（及对应 batch 源表），运行 `python3 scripts/generate-localizations.py` 重新生成全 9 种语言资源并检查占位符。

---

## 5. 埋点与隐私

- 可选新增低基数元数据事件（如 `shortcut_customized`），仅记录 `action` 与 `result`（`saved` / `conflict_internal` / `register_failed` / `reset`），不记录剪贴板内容或用户自定义按键文本细节之外的敏感信息。
- 若新增事件，须同步更新 `AnalyticsCatalog` 与 [`../analytics.md`](../analytics.md)。

---

## 6. 验证清单

- [ ] `PasteItCore` 单测（Swift Testing）：JSON 编解码、字段缺失/损坏回退、修饰键约束、保留键拦截、应用内冲突检测。
- [ ] `swift test && swift build` 全部通过。
- [ ] 打包 Developer ID 签名 arm64 构建并安装到 `/Applications/Paste It.app`，按 [`AGENTS.md`](../../AGENTS.md) 实测：
  - 修改 3 个全局热键后跨应用立即生效；
  - 退出重开后自定义绑定保留；
  - 录制过程中按下已有热键或 `Esc` 不误触时间线/Stack；
  - 构造冲突或系统占用时自动回滚并保留原热键可用；
  - 菜单栏快捷键展示与设置页一致，单项/全部恢复默认正常；
  - 中/英文及长标签显示无截断。
