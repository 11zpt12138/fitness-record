# 训练记录（iOS）— 工程说明

按《健身记录应用分步构建手册》的核心交互做成原生 SwiftUI App，并加入一次性买断内购用于变现。

重要限制：当前是 Windows 环境，没有 Xcode（iOS 模拟器也只随 macOS 的 Xcode 提供），**源码无法在这里编译、签名或真机调试**。推到 GitHub 后可用免费工作流「iOS 模拟器预览」在云端 iPhone 模拟器里打开并截图；完整的交互调试需要在 Mac 上用 Xcode 打开工程。

## 文件结构

- `FitnessRecord.xcodeproj` — Xcode 工程，已配置 scheme 指向本地 StoreKit 配置
- `FitnessRecord.storekit` — 内购本地测试配置（商品 ID `com.fitnessrecord.pro.lifetime`）
- `FitnessRecord/FitnessRecordApp.swift` — 入口，注入数据仓库与购买管理器
- `FitnessRecord/Models.swift` — 数据对象与训练总结（`WorkoutSummary`）
- `FitnessRecord/ExerciseLibrary.swift` — 122 个内置动作（八分类、器械、英文名），与网页版同源
- `FitnessRecord/StickFigureData.swift` — 40 种动作模式的火柴人姿势数据（两帧关键帧 + 动作要领 tip），122 个动作按名称映射，自定义动作按关键词/部位兜底
- `FitnessRecord/RestTimer.swift` — 组间休息倒计时（默认 90 秒、±15 秒、跳过、到点本地通知）
- `FitnessRecord/BackupDocument.swift` — JSON 备份文件导出/导入的 `FileDocument`
- `FitnessRecord/DataStore.swift` — 本地 JSON 持久化、组数派生、训练流程、旧数据升级、训练总结与个人纪录、JSON 备份导出/恢复
- `FitnessRecord/StoreManager.swift` — StoreKit 2 非消耗型内购、恢复购买
- `FitnessRecord/Views/` — 今日、训练中（含火柴人姿势卡与休息条）、历史（含趋势图）、总结页、动作选择、付费墙
- `.github/workflows/ios-build-check.yml` — 免费编译检查（云端 Mac，模拟器编译）
- `.github/workflows/ios-simulator-preview.yml` — 免费云端 iOS 模拟器预览：编译 → 启动模拟器 → 安装并打开 App → 自动截图（今日浅色/深色 + 训练中火柴人姿势卡浅色/深色）+ 启动录屏，产物在 Actions 运行的 Artifacts 里
- `.github/workflows/ios-unsigned-ipa.yml` — 手动触发，在云端 Mac 编译未签名真机 IPA，供 Sideloadly 免费自签安装
- `.github/workflows/ios-testflight.yml` — 手动触发，归档并上传 TestFlight（需要 Apple Developer 账号与 4 个 Secrets）

配套文档：

- `发布到iPhone指南.md` — 没有 Mac 怎么装到 iPhone、怎么用 GitHub Actions 上传 TestFlight、三条路径怎么选
- `AppStore上架与变现指南.md` — 开发者账号、内购、审核、收款
- `AppStore文案.md` — 名称、副标题、描述、关键词、截图脚本、审核备注、隐私政策
- `产品一页纸与上线清单.md` — 产品判断、¥1 的单位经济、谁做什么

## 在 Mac 上运行

1. 把整个 `FitnessRecord` 文件夹拷到 Mac，双击 `FitnessRecord.xcodeproj`。
2. 选 Target → Signing & Capabilities → Team 选你的 Apple 账户（免费账户即可在真机调试）。
3. 选模拟器或你的 iPhone，Cmd+R 运行。共享 scheme 已勾选 `FitnessRecord.storekit`，可直接测试购买，不会产生真实扣款。
4. 查看/重置测试交易：Xcode 菜单 `Debug → StoreKit → Manage Transactions`。
5. 真机调试需要在 iPhone 设置里信任开发者证书；免费账户 7 天有效。

常见问题：如果付费墙按钮点了没反应，多半是 scheme 没选 StoreKit 配置，或商品 ID 与配置文件不一致（`StoreManager.productID` 和 `.storekit` 里的 `productID` 必须完全相同）。

## 功能与手册的对应关系

- 今日页：两秒内开始一场训练，显示上次训练日期与动作
- 训练中：当前动作名、全屏最大的「第 X / Y 组」、上一组重量次数
- 单击「+1 组」零输入记一组；长按 0.4 秒弹出加减面板（重量 ±2.5kg、次数 ±1），单击与长按互斥
- 卡片切换当前动作，左滑删除动作；撤销上一组、结束训练均二次确认
- 历史页：按日期倒序 + 按动作反查最近十次，支持 CSV 导出
- 选动作页：122 个动作按八个部位分组；搜索支持中文名/英文名/器械；分类横条含「最近」；搜不到可一键新建动作（免费）
- 组数不存计数字段，永远从组记录条数数出来；删一组后组号自动连续
- 数据存在 App 沙盒 Documents/fitness-data.json，刷新和重启都不丢

## v1.1 优化（第二轮）

- **训练中 · 火柴人姿势卡**：训练中页顶部固定显示当前动作的正确姿势示意图——极简火柴人 + 器械（杠铃/哑铃/器械/绳索/自重等），起始位与顶点两帧平滑循环动画（3.6 秒一循环、30fps），旁边配一句动作要领（如「肩胛贴凳收紧，杠铃下放到胸，推起时肘不锁死」），旁边小字注明「示意图，供训练时快速对照」。器械用灰色、负重（杠铃片/哑铃）用主题橙色区分。40 种动作模式覆盖 122 个内置动作，自定义动作按名称关键词或部位自动匹配最接近的一种；canvas 中已 `accessibilityHidden`，不干扰读屏
- **组间休息计时**：点「+1 组」自动开始 90 秒倒计时，底部浮条显示「休息 mm:ss」，可 −15s / +15s / 跳过；到点显示「休息结束，开始下一组」，并推送一条本地通知（切到后台也能提醒）
- **继续上次训练**：今日页有未结束的训练时显示「继续上次训练 · N 个动作」，一键回到上次的进度与默认重量
- **付费入口常驻**：今日页右上角常驻「专业版 ¥1」胶囊按钮（已解锁显示「已解锁专业版」），底部说明免费额度；免费用户点导出 CSV 也会引导到付费墙
- **训练总结 + 个人纪录**：结束训练后弹出总结页：动作数 / 总组数 / 用时 / 总容量，以及本场刷新个人纪录的动作列表
- **历史趋势图**：历史页「按动作」里每个动作显示个人最佳与最近几次的折线趋势（至少 2 次记录时显示）
- **JSON 备份与恢复**：历史页右上角菜单新增「备份数据（JSON）」「从备份恢复」，通过系统文件选择器导出/导入 `fitness-backup.json`；导入失败不会破坏现有数据
- 修复 `StoreManager` 在后台线程访问静态属性产生的 Swift 并发警告
- 自动化：`-demo` 启动参数会在空数据下生成一份演示数据（三次历史深蹲 + 一场进行中的卧推/深蹲训练），仅用于云端模拟器自动截图，正常启动不会触发

## 免费版 / 专业版

免费：每场最多 2 个动作、历史只显示最近 5 场；122 个动作库、搜索、分类、新建自定义动作全部免费。
专业版（一次买断）：每场最多 6 个动作、完整历史、CSV 导出。

定价为 ¥1 一次性买断，实际以 App Store Connect 配置为准，代码里通过 `product.displayPrice` 动态读取。¥1 是走量策略：按 30% 佣金每单约到手 ¥0.70，光覆盖 ¥688/年的开发者年费就需要约 1000 单付费解锁。

## 与手册有意不同的地方

手册原方案是「纯前端、只给自己用、不做登录不做云」。你选择了原生 iOS + 一次性买断，因此增加了：StoreKit 内购、付费墙、恢复购买、CSV 导出。这些是变现必需；训练核心交互仍按手册实现。

会弹出键盘的地方只有两处：选动作时的搜索框、新建动作时的名称输入。动作录入本身仍然不用键盘。

## 旧数据升级

旧安装只有 10 个动作且名字较短（平板卧推、深蹲、侧平举）。首次启动新版本时会原地改名对齐（→ 平板杠铃卧推、杠铃深蹲、哑铃侧平举）、补齐器械与英文名，再把动作库里缺的 112 个一次性补进来。动作 id 不变，历史记录和按动作反查不受影响；`libraryVersion` 记在数据文件里，只迁移一次。
