# Paste It 交互式新手引导重构方案（Onboarding Redesign Plan）

- 状态：**已实现（待实机验收）**
- 编制日期：2026-12-10
- 数据基线：PostHog 生产环境统计（UTC，已启用测试账号过滤，截至 `2026-12-09` 完整日）

---

## 1. 背景与 PostHog 数据依据

截至 `2026-12-09`，PostHog 生产数据已经验证了 Paste It 的核心留存价值，但同时暴露出首次启动转化断层与快捷键/权限认知不足的问题：

### 1.1 90 天激活漏斗（7 天转化窗）
- `app_install`：**60** → `panel_opened`：**45（75.0%）** → `clip_staged`：**35（58.3%）**
- 首次打开时间线中位耗时：`1m 39s`；首次 `clip_staged` 中位耗时：`2m 36s`。
- **41.7% 的新装用户在首周内从未完成一次有效粘贴复用**。

### 1.2 Aha Moment 留存验证（基于 2026-12-03 前满 7 天的 `n = 98` 成熟安装）
| 用户分群 | 样本数 `n` | D1–7 留存率 | D7+ 留存率 | 相对提升 |
| --- | ---: | ---: | ---: | --- |
| 全部成熟安装 | 98 | 41.8% | 33.7% | 基准 |
| Day 0 未完成 `clip_staged` | 49 | 24.5% | **16.3%** | — |
| **Day 0 完成 ≥1 次 `clip_staged`** | 49 | **59.2%** | **51.0%** | **3.1×** |
| **Day 0 完成 ≥3 次 `clip_staged`** | 37 | **64.9%** | **54.1%** | **3.3×** |
| **Day 0 使用过快捷键 (`hotkey`)** | 48 | 58.3% | **47.9%** | **2.9×** |
| 完成新手引导 (`completed`) | 74 | 51.4% | **41.9%** | **2.3×**（vs 跳过） |
| 跳过/关闭新手引导 (`dismissed`/`skipped`) | 11 | 27.3% | 18.2% | — |

**核心结论**：**安装 24 小时内完成至少 1 次真实剪贴板复用（`clip_staged`）+ 学会全局快捷键（`⇧⌘V`）**，是经过留存验证的 Paste It Aha Moment。

---

## 2. 最终定稿的 3 步交互式流程（`① → ② → ③` 步骤条 + 常驻真实输入框 + Just-in-Time Accessibility）

顶部采用横向圆圈进度条（`① 复制内容 ──▶ ② 呼出面板 ──▶ ③ 一键粘贴`，已完成态为对勾实心圆，当前步带外圈光晕与胶囊底色，后续步为轻量描边圆），并用 **3 步真实肌肉记忆交互** 替代原 5 页被动动画（原 5 页动画保留在 **Settings → Help → Feature Guide…**）：

1. **Step 1：`try_copy`（按 `⌘C` 复制示例卡 → 真实采集）**
   - 展示安全合成示例卡 + 实时键帽 `[⌘] + [C]`（同时提供 `Copy Sample` 鼠标兜底按钮）；
   - 按住 `⌘` 即亮 `[⌘]`、按 `C` 写入剪贴板且**不走** `PasteboardMonitor.suppress(changeCount:)`，真实触发 `PasteboardMonitor` 入库与菜单栏 `⌘C` 闪烁；
   - 复制后示例卡**保留在历史记录中**；确认保存后键帽变绿并自动推进至 Step 2。
2. **Step 2：`open_timeline`（点击真实练习输入框放好闪烁光标 → 按 `⇧⌘V` 呼出真实主面板）**
   - 卡片上方放置**常驻的真实 macOS 输入框**（`textBackgroundColor` 白底输入区，跨 Step 2 → Step 3 → 完成态位置保持不变，不再变形成突兀的状态按钮）；
   - 点击输入框后，框内出现真实原生闪烁光标 `|`，同时**紧贴输入框正下方**亮起明确行动提示（“现在按住 ⇧ + ⌘，再按 V 打开剪贴板面板：”）与全亮实时键帽 `[⇧] + [⌘] + [V]`，按几个亮几个、松开回弹；
   - 全部按齐触发 `HotkeyManager` 全局热键，底部真实 `TimelinePanelController` 主面板（`320pt`）弹出，`~380ms` 后自动进入 Step 3。
3. **Step 3：`paste_clip` → 按需触发 `grant_accessibility` → 落入同一输入框完成**
   - 上方真实练习输入框继续保留在原位（带闪烁光标等待贴入），下方真实主面板保持开启（[TimelinePanelController.swift](../../Sources/PasteIt/UI/TimelinePanelController.swift) 放行引导窗口点击，不触发外部点击误关）；
   - 用户在主面板双击卡片、点悬停操作或按 `[Return]` / `[⌘1]`（由 [TimelineView.swift](../../Sources/PasteIt/UI/Timeline/TimelineView.swift) 拦截引导期激活，记录真实 `clipStaged` 并写入剪贴板、收起主面板）：
     - **若已授予 Accessibility**：直接填入练习框，进入内联完成态 **`You're all set! ✓`** + **`Launch at Login`** 开关 + **`Start Using Paste It`**；
     - **若未授予 Accessibility（Just-in-Time 索权）**：就地弹出 **`Enable one-step paste`** 授权卡片（`Grant Accessibility…` 调用 `SystemPasteSynthesizer.openAccessibilitySettings()` + `0.6s` 轮询与 `didBecomeActive` 检测）；用户打开系统设置开关后**无需重启**，引导窗自动拉回前台、写入 `TimelinePrimaryAction.paste` 并**自动把刚才选的文本落进练习框完成收尾**；
     - **非阻塞兜底**：用户也可点 **`Use Copy Only instead`**，切换为 `TimelinePrimaryAction.copyOnly`，通过实时 `[⌘] + [V]` 键帽亲手贴入练习框完成闭环。

---

## 3. 已实现模块清单

- 核心纯状态机与单测：[OnboardingInteractiveState.swift](../../Sources/PasteItCore/OnboardingInteractiveState.swift)、[OnboardingInteractiveStateTests.swift](../../Tests/PasteItTests/OnboardingInteractiveStateTests.swift)
- 本地实时键帽监听与视觉组件：[OnboardingKeyEventMonitor.swift](../../Sources/PasteIt/Onboarding/OnboardingKeyEventMonitor.swift)、[InteractiveKeycapView.swift](../../Sources/PasteIt/Onboarding/InteractiveKeycapView.swift)
- 交互控制器、视图与窗口协调：[OnboardingInteractiveController.swift](../../Sources/PasteIt/Onboarding/OnboardingInteractiveController.swift)、[InteractiveOnboardingView.swift](../../Sources/PasteIt/Onboarding/InteractiveOnboardingView.swift)、[OnboardingWindowController.swift](../../Sources/PasteIt/Onboarding/OnboardingWindowController.swift)、[OnboardingPage.swift](../../Sources/PasteIt/Onboarding/OnboardingPage.swift)
- 运行时与设置入口接入：[AppRuntime.swift](../../Sources/PasteIt/App/AppRuntime.swift)、[PasteboardMonitor.swift](../../Sources/PasteIt/Core/PasteboardMonitor.swift)、[HotkeyManager.swift](../../Sources/PasteIt/Core/HotkeyManager.swift)、[TimelinePanelController.swift](../../Sources/PasteIt/UI/TimelinePanelController.swift)、[TimelineView.swift](../../Sources/PasteIt/UI/Timeline/TimelineView.swift)、[SettingsView.swift](../../Sources/PasteIt/Settings/SettingsView.swift)
- 埋点与 9 语言本地化：[Analytics.swift](../../Sources/PasteIt/Analytics/Analytics.swift)、[AnalyticsCatalog.swift](../../Sources/PasteIt/Analytics/AnalyticsCatalog.swift)、[analytics.md](../analytics.md)、[generate-localizations.py](../../scripts/generate-localizations.py)
