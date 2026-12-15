# App Store 上架与变现指南（一次性买断版）

> 没有 Mac、想在 Windows 上把 App 传到手机？先看 `发布到iPhone指南.md`（GitHub Actions / TestFlight 路线）。这份文档讲的是账号、内购、审核、收款本身。

## 0. 先说清楚成本与收入

- Apple Developer Program：中国大陆个人 ¥688/年（必要时可查 developer.apple.com/cn 的「计划概览」确认最新价格）。
- 数字商品佣金：默认 30%；符合 App Store Small Business Program 条件（上一年收益不超过 100 万美元）可申请降到 15%。
- 定价 ¥1 时，粗略到手：30% 佣金约 ¥0.70/单，15% 约 ¥0.85/单，实际还会受税费与当地定价表影响。
- ¥1 是走量策略：按 30% 佣金算，覆盖 ¥688/年开发者年费需要约 1000 单付费解锁；再算上税费和退款，实际要到 1100–1200 单才不亏年费。这还没算你的时间成本。
- 结论：¥1 适合先冲下载量和评价，不适合当主要收入来源。真正的收入要么靠量（几万单），要么后续加更高价的功能包。
- 这个品类用户量有限，**不保证赚钱**。先按手册真实用满一个月，再考虑投钱上架。

## 1. 上架前要准备的东西

1. 一台 Mac + Xcode（App Store 下载，免费）。
2. Apple Developer Program 会员，个人身份即可；用 Apple Developer App 完成实名和付费。
3. App Store Connect 里创建一个 App 记录：
   - 名称：训练记录（名字被占用就换一个，例如「训练记录 Pro」）
   - Bundle ID：`com.fitnessrecord.app`（必须与工程里 `PRODUCT_BUNDLE_IDENTIFIER` 一致）
   - SKU：随意唯一字符串，例如 `fitnessrecord-2026`
   - 语言：简体中文
4. 在 App Store Connect 的「App 内购买项目」中新建：
   - 类型：**非消耗型**（一次性买断必须用这个，不能选订阅）
   - 产品 ID：`com.fitnessrecord.pro.lifetime`
   - 参考名称：专业版终身解锁
   - 价格：选择 ¥1 价格等级（对应 Tier 1，以实际价格表为准）
   - 本地化显示名称与描述：写清楚「一次买断，永久解锁完整历史与数据导出」
   - 审核备注：说明本 App 无账号体系，购买后自动解锁；审核员可在付费墙直接看到权益列表
5. 准备隐私政策 URL。没有自己的网站时，可用任意静态托管放下面这段文本：

> 隐私政策：本应用不收集、不上传、不共享任何个人数据。所有训练记录仅保存在你设备的本地存储中。应用内购买由 Apple 的 App Store 处理，本应用不接触你的支付信息。删除应用即删除全部本地数据。联系方式：〔填你的邮箱〕。

6. 准备截图（按 App Store Connect 当前提示的尺寸上传，通常需要 6.9 英寸 iPhone 截图；把「今日」「训练中」「历史」「按动作反查」四屏截出来即可）。

## 2. 在 Xcode 里打包

1. 打开 `FitnessRecord.xcodeproj`，Target → Signing & Capabilities，选你的 Team。
2. Bundle ID 保持 `com.fitnessrecord.app`。
3. Target → General，确认版本 1.0、构建号 1。
4. 手机连上电脑，先跑一次真机，确认加组、长按、结束训练、历史反查都正常。
5. 测试内购：确认 scheme 的 Run → Options → StoreKit Configuration 选了 `FitnessRecord.storekit`，点击付费墙按钮，应弹出系统付款面板且不产生真实扣款。用 `Debug → StoreKit → Manage Transactions` 重置交易。
6. 选 `Any iOS Device (arm64)`，菜单 Product → Archive。
7. Organizer 里点 Distribute App → App Store Connect → Upload。

注意：`.storekit` 只在从 Xcode 启动时生效。直接打包上传时不会影响线上内购；线上商品由 App Store Connect 配置决定。

## 3. 审核前自查

- 有「恢复购买」按钮（已在付费墙中实现，苹果要求必备）。
- 购买是非消耗型，永久有效，不含「会员到期」措辞。
- App 隐私问卷选「不收集数据」。
- 填写年龄分级，建议 4+。
- 审核备注里写：无登录，无需演示账号；内购解锁项可在付费墙查看；所有数据本地保存。
- 如果审核员要求演示账号，说明本 App 设计上无账号体系即可。

## 4. 提交与发布

1. App Store Connect → 该 App → 版本 1.0 → 填描述、关键词、隐私政策 URL、截图。
2. 选择刚上传的构建版本，提交审核。
3. 审核通过后选择手动发布或自动发布。
4. 收款：在 App Store Connect → 付款与财务，填写银行账户、税务和联系人信息，否则收入无法结算。

## 5. 卖得动的关键（比功能更重要）

- 这个 App 的卖点不是「功能多」，而是「在健身房单手、出汗、强光下记一组比拿手机打字还快」。截图和描述要围绕这一点。
- 免费版要真的好用，否则没有转化；付费点放在「完整历史」和「每场 6 个动作」，这两项是长期用户才需要的。
- 上架后先看 App Store Connect 的「转化率」（产品页浏览 → 安装），再决定要不要改截图。
- 后续增改按手册第 9 章的句式：一次只改一处，改完自己真实用一周。

## 6. 不做什么

首版不要加：登录注册、云同步、社交排行、饮食体重睡眠、统计图表、动画特效。这些不在手册范围内，也会拖慢上架。
