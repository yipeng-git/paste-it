# 通用剪贴板兼容性调研

调研日期：2026-09-23。代码基线：`6e90459`。本次仅调研，未修改应用行为，也未完成 iPhone ↔ Mac 真机复现。

结论：Paste It 可以与 Apple 通用剪贴板共存。用户已补充：iPhone 复制后，Mac 直接按 ⌘V 也无法粘贴。因此不能只修复历史漏采；优先验证 Paste Stack 覆盖系统内容、纯文本粘贴恢复旧内容，以及退出 Paste It 后的系统对照结果。仍不能认定具体根因，也不能认定系统 Handoff 已被关闭。

## 系统机制与兼容边界

- `NSPasteboard.general` 自动参与 Universal Clipboard；Apple 没有提供专门用于主动拉取远端内容或控制此次跨设备传输的 macOS API。兼容应围绕系统剪贴板的读取和写入时机实现。[Apple NSPasteboard](https://developer.apple.com/documentation/appkit/nspasteboard/)
- 通用剪贴板需要同一 Apple 账户、设备靠近、Wi-Fi、蓝牙和 Handoff 开启。内容只保留片刻，任一设备新复制会替换它；它不是完整历史同步服务。[Apple 使用说明](https://support.apple.com/zh-cn/102430)
- `changeCount` 表示剪贴板所有权发生变化；文档没有承诺“计数变化时所有格式都已读取成功”。它适合识别新一代内容，以及恢复前检查是否仍持有自己写入的内容。[Apple changeCount](https://developer.apple.com/documentation/appkit/nspasteboard/changecount?changes=_3)
- Apple 明确读取可能失败或超时并返回 nil。这支持为暂时读取失败设计恢复路径，但不能证明这次问题一定由远端延迟造成，也没有证据表明所有远端内容必定分阶段到达且保持同一计数。[Apple pasteboardItems](https://developer.apple.com/documentation/appkit/nspasteboard/pasteboarditems?changes=__2&language=objc)、[Apple propertyList](https://developer.apple.com/documentation/appkit/nspasteboard/propertylist%28fortype%3A%29?changes=l_9&language=objc)
- 社区约定的 `com.apple.is-remote-clipboard` 可用于辅助识别远端内容。它不是 Apple 公开承诺稳定的设备来源 API，不能依赖它判断具体是哪台 iPhone，更不能用它放宽敏感内容过滤。[NSPasteboard 社区规范](https://github.com/NSPasteboard/NSPasteboard.org/blob/main/index.md)
- `.currentHostOnly` 限制新写入内容向其他设备共享。`prepareForNewContents(with:)` 会清除当前内容，选项持续到下一次 prepare/clear；因此它不能修复远端接收，也不能用作读取或探测操作。用户明确复制历史记录时不宜统一加此选项，否则会影响 Mac → iPhone。[Apple currentHostOnly](https://developer.apple.com/documentation/appkit/nspasteboard/contentsoptions/currenthostonly)、本机 SDK `AppKit.framework/Headers/NSPasteboard.h` 的声明与注释

开源参照：[Maccy FAQ](https://github.com/p0deje/Maccy#how-to-ignore-copies-from-universal-clipboard) 说明可以主动配置忽略远端复制，支持剪贴板历史工具与通用剪贴板共存的判断。不过其当前 [Clipboard.swift](https://github.com/p0deje/Maccy/blob/master/Maccy/Clipboard.swift) 也先消费计数再读取，不能当作远端重试已经解决问题的证据。另有 [Maccy #397](https://github.com/p0deje/Maccy/issues/397) 的远端内容变为文件路径报告，适合作为富文本格式兼容的补充测试。

## 仓库审计

下表的代码行为已确认；“可能影响”描述的是尚待实验确认的触发场景。

| 路径 | 已确认的代码行为 | 可能影响 |
| --- | --- | --- |
| `Sources/PasteIt/Core/PasteboardMonitor.swift:65–92` | 先保存 `lastChangeCount`，再读取快照；读取失败后，同一计数不会再次处理。 | 远端内容暂时不可读时，可能永久漏掉这一条历史。不能单独解释其他应用原生 ⌘V 失败。 |
| 同文件 `97–109`、`210–219` | items 为空、应用或类型被忽略、内容为空都结束本次读取，没有区分失败原因。 | 暂时无数据和明确应忽略被同样处理，无法有选择地重试。 |
| 同文件 `101–104`、`139–140` | 将 Mac 前台应用当作复制来源，再执行忽略应用规则。 | iPhone 内容可能被错误标记为 Mac 应用；Mac 恰好前台是忽略应用时会漏收。 |
| 同文件 `113–126`、`150–168` | 主 actor 上请求文件 URL、文本、HTML、RTF、PNG/TIFF。 | 延迟提供的数据可能拖慢读取；是否触发远端获取、是否造成阻塞需实测，不能直接归因于 0.35 秒轮询。 |
| `Sources/PasteIt/Features/PasteStack/PasteStackController.swift:247–260`、`335–367` | 队列非空、未暂停拦截且权限允许时启用事件拦截；吞掉用户 ⌘V，写入队列下一条后再发送 ⌘V。 | 即使远端内容已经到达，也会被队列内容替换。FIFO 下远端内容即使成功入队也未必马上粘贴。 |
| `Sources/PasteIt/App/AppRuntime.swift:383–413` | ⌃⌘V 保存快照、写入纯文本；自动粘贴分支异步等待粘贴完成后，有快照就直接恢复，未检查是否出现更新复制。 | 等待期间到达的新本地或远端复制，会被旧内容覆盖。 |
| `Sources/PasteIt/Core/PasteController.swift:72–89`、`119–132` | 快照只复制类型与非空数据，恢复是一次新的 clear/write。 | 不能把恢复字节理解为恢复原来的远端来源、所有权和系统共享状态。 |

同时排除了几个容易混淆的解释：

- 普通监听器、历史入库、`suppress(changeCount:)` 没有清空或回写系统剪贴板。
- 默认忽略类型中不包含 `com.apple.is-remote-clipboard`；没有发现禁用 Handoff 的代码。
- 菜单栏 ⌘C/⌘V 动画的事件监听不吞掉其他应用的按键。全局快捷键注册的是 ⇧⌘V、⇧⌘C、⌃⌘V，普通 ⌘V 的主动拦截在 Paste Stack。
- 打开历史面板前的 `flushPendingCapture()` 仍走相同计数判断，无法挽救已经被消费的空读取。
- “暂停采集”只设置 `capturePaused`，不会关闭 Paste Stack 的 ⌘V 拦截。诊断时必须分别控制这两个状态。

## 建议的兼容方案

### 1. 让读取失败可恢复

将采集结果区分为成功、明确忽略、暂时不可读、不支持的内容。对暂时不可读做有次数和总时长上限的重试；退避参数通过真机实验确定，不声明固定延迟一定可靠。

重试绑定具体 `changeCount`，更新复制、自身写入、停止或暂停采集后取消旧任务。读取前后复核计数，变化时重新采集，避免混合两次复制的格式。每次重试重新获取 items；Apple 说明旧 item 在所有者变化后可能失效，不能把旧对象保留作重试依据。[Apple NSPasteboardItem](https://developer.apple.com/documentation/appkit/nspasteboarditem?changes=l_5&language=objc) 受保护类型、暂停和忽略规则仍须生效，明确忽略和不支持的格式不能无限重试。打开面板时允许推进尚未完成的读取。

先检查声明的类型，再请求实际支持的格式；保留现有 actor 隔离，耗时内容处理继续使用不可变快照。不要仅为绕开延迟就把非 Sendable 的 AppKit 对象传到 detached task。

### 2. 为远端内容与队列确定优先级

普通历史模式保持只读采集，原生 ⌘V 由目标应用处理。Paste Stack 的远端优先是产品行为选择，不能仅靠底层重试解决：

| 策略 | 用户体验 | 建议 |
| --- | --- | --- |
| 保持 FIFO/LIFO | 手机内容按队列顺序粘贴，可能不是下一条。 | 适合明确希望跨设备入队的人，但需要清晰提示。 |
| 检测到新远端内容时让本次 ⌘V 走系统 | 保留队列，不先写队列项；远端内容不自动重复入队。 | 建议作为兼容行为，需验证标记何时可见及按键处理。 |
| 关闭 Paste Stack | 彻底移除队列拦截，让原生粘贴正常执行。 | 当前版本最直接的隔离办法。 |

远端标记只能作为辅助信号。若原始类型或最新变化尚未确认，不能先覆盖剪贴板再尝试判断；需要一个明确的系统粘贴让路路径。事件回调不得等待网络或同步读取大内容，并且 keyDown/keyUp 必须一致放行，保留合成事件防重入和快速连续粘贴的串行处理。

来源识别用于显示时，标为“来自其他设备”，不伪装成 Mac 当前前台应用。标记可用于显示和调度，但可伪造或缺失，不能作为信任凭证；缺少可信来源时，不得仅凭该标记绕过忽略应用规则。远端记录仍受暂停和敏感类型规则保护，来源过滤语义的调整需另行明确。

### 3. 防止旧快照覆盖新复制

临时写入后保存本次写入的 `changeCount`，恢复前仅在计数仍匹配时恢复；已经出现更新复制则保留新内容。继续沿用 `onPasteboardMutation` → `suppress`，避免自身写入重新入库。

这个检查降低异步等待期间的覆盖风险，但不等同于系统提供原子比较交换。远端标记和临时格式也不应机械地当作新本地内容的来源标签回放。临时纯文本写入是否使用 `.currentHostOnly` 应单独评估；即使用它，仍然需要恢复前检查，而且不能保证恢复原有跨设备宣告状态。

## 最小复现与验收

每个场景都在 iPhone 重新复制不同的合成文本，然后立即执行对应测试；不要复用可能已过期的跨设备内容。分别记录“目标应用实际粘贴结果”和“Paste It 历史记录结果”。

| 场景 | 操作与判定目的 |
| --- | --- |
| Paste It 退出 | iPhone 复制 → Mac 文本编辑器原生 ⌘V，建立系统基线。失败时再检查 Apple 所列账户、网络与 Handoff 条件。 |
| Paste It 开启、Stack 关闭、采集开启 | 同时观察原生 ⌘V 和历史；仅历史缺失重点查采集路径。 |
| Stack 关闭、采集暂停 | 若前一场景原生粘贴失败而此场景正常，才有证据继续定位后台读取影响。 |
| Stack 开启但为空 / 已有本地条目 | 对比原生 ⌘V 与目标应用“编辑 → 粘贴”。后者不经过此项目的 ⌘V 事件拦截，有助于定位队列覆盖。每次都重新在手机复制。 |
| 打开历史面板 | iPhone 复制后直接 ⇧⌘V，验证无需先到其他应用粘贴也能收录；若只能在原生粘贴后收录，应如实记录系统获取边界。 |
| 临时纯文本粘贴期间再次复制 | 验证完成后不恢复覆盖更新内容。竞态先用隔离剪贴板确定性测试，再做设备测试。 |
| 文本、网页链接、富文本、图片 | 检查延迟、大图片、类型选择和去重；远端富文本不应误变成系统临时文件路径。 |
| Mac → iPhone | 普通复制及从历史明确复制仍能跨设备使用，避免错误地统一加 `.currentHostOnly`。 |

诊断只记录计数、是否远端、允许记录的类型元数据、耗时和结果类别，不记录正文、路径、文件名或 OCR。不要通过重启系统剪贴板服务、清理历史或重置系统权限来掩盖冲突。

后续实现可复用现有 `PasteItIntegrationTests` 的 `NSPasteboard.withUniqueName()`、独立 UserDefaults 和临时存储，为监听器注入可控读取源与时钟，覆盖读取重试、新变化取消旧重试、保护类型跳过、自身写入抑制、恢复期间出现新内容等边界。实际 `Package.swift` 已包含该集成测试目标。

行为修复需执行 `swift test`、`swift build`，再按 [签名打包说明](../mac-packaging.md) 进行 Developer ID arm64 签名安装，并完成上述相关真机操作；模拟远端标记的测试不能替代实际 iPhone ↔ Mac 验证。

## 本次完成范围

完成静态调用链审计、Apple 文档与本机 SDK 核对，产出兼容设计和复现矩阵。没有读取真实剪贴板内容、改动偏好设置、替换应用或声称跨设备行为已修复。用户已经确认：退出 Paste It 后，使用 iPhone 自带备忘录重新复制合成文字，在 Mac 仍无法粘贴。因此当前故障不能仅由 Paste It 正在运行时的按键拦截解释，应用内候选缺陷也不能直接当作本次根因。

后续排查：用户补充 Mac → iPhone 可用、iPhone → Mac 不可用。通过系统设置界面只读确认 Mac 的 Handoff、Wi-Fi、蓝牙均开启，没有修改开关。换用 iPhone 自带备忘录后仍失败，原复制来源 App 的个别限制已不是优先假设。Mac 的 `useractivityd` 和 `pboard` 状态均为 running，未显示曾退出；这只证明进程存在，不能证明跨设备同步正常。下一步按 Apple 官方建议重启设备，保持 Paste It 退出后重新测试。尚未执行服务重启或设备重启。
