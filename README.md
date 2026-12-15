# 训练记录（iOS）— 工程说明

按《健身记录应用分步构建手册》的核心交互做成原生 SwiftUI App，并加入一次性买断内购用于变现。

重要限制：当前是 Windows 环境，没有 Xcode（iOS 模拟器也只随 macOS 的 Xcode 提供），**源码无法在这里编译、签名或真机调试**。推到 GitHub 后可用免费工作流「iOS 模拟器预览」在云端 iPhone 模拟器里打开并截图；完整的交互调试需要在 Mac 上用 Xcode 打开工程。

## 文件结构

- `FitnessRecord.xcodeproj` — Xcode 工程，已配置 scheme 指向本地 StoreKit 配置
- `FitnessRecord.storekit` — 内购本地测试配置（商品 ID `com.fitnessrecord.pro.lifetime`）
- `FitnessRecord/FitnessRecordApp.swift` — 入口，注入数据仓库与购买管理器
- `FitnessRecord/Models.swift` — 三种数据对象与免费/专业版限制
- `FitnessRecord/ExerciseLibrary.swift` — 122 个内置动作（八分类、器械、英文名），与网页版同源
- `FitnessRecord/DataStore.swift` — 本地 JSON 持久化、组数派生、训练流程、旧数据升级
- `FitnessRecord/StoreManager.swift` — StoreKit 2 非消耗型内购、恢复购买
- `FitnessRecord/Views/` — 今日、训练中、历史、动作选择、付费墙
- `.github/workflows/ios-build-check.yml` — 免费编译检查（云端 Mac，模拟器编译）
- `.github/workflows/ios-simulator-preview.yml` — 免费云端 iOS 模拟器预览：编译 → 启动模拟器 → 安装并打开 App → 自动截图（浅色/深色）+ 启动录屏，产物在 Actions 运行的 Artifacts 里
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

## 免费版 / 专业版

免费：每场最多 2 个动作、历史只显示最近 5 场；122 个动作库、搜索、分类、新建自定义动作全部免费。
专业版（一次买断）：每场最多 6 个动作、完整历史、CSV 导出。

定价为 ¥1 一次性买断，实际以 App Store Connect 配置为准，代码里通过 `product.displayPrice` 动态读取。¥1 是走量策略：按 30% 佣金每单约到手 ¥0.70，光覆盖 ¥688/年的开发者年费就需要约 1000 单付费解锁。

## 与手册有意不同的地方

手册原方案是「纯前端、只给自己用、不做登录不做云」。你选择了原生 iOS + 一次性买断，因此增加了：StoreKit 内购、付费墙、恢复购买、CSV 导出。这些是变现必需；训练核心交互仍按手册实现。

会弹出键盘的地方只有两处：选动作时的搜索框、新建动作时的名称输入。动作录入本身仍然不用键盘。

## 旧数据升级

旧安装只有 10 个动作且名字较短（平板卧推、深蹲、侧平举）。首次启动新版本时会原地改名对齐（→ 平板杠铃卧推、杠铃深蹲、哑铃侧平举）、补齐器械与英文名，再把动作库里缺的 112 个一次性补进来。动作 id 不变，历史记录和按动作反查不受影响；`libraryVersion` 记在数据文件里，只迁移一次。
