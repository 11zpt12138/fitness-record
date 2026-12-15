# 把「训练记录」装到 iPhone，并发布到 App Store

你这边是 Windows，没有 Mac。这份指南只讲一件事：**不买 Mac，怎么把 App 装到你的 iPhone 上，最后上架收 ¥1。**

## 先看清三条路

| 路径 | 花费 | 要不要 Mac | 能得到什么 |
|---|---|---|---|
| **0 云端模拟器预览（先做这个）** | ¥0 | **不需要** | GitHub 云端 Mac 启动一台 iPhone 模拟器，装上并打开 App，自动截图（浅色/深色）+ 启动录屏；你在 Windows 浏览器里看结果，不能上手点 |
| **A 白嫖试玩** | ¥0 | 借或租一台 Mac，约 30 分钟 | 只能装你自己这一台 iPhone；证书 7 天过期，过期要重新连 Mac 装；不能给别人、不能上架 |
| **B GitHub Actions 上传 TestFlight（推荐）** | 苹果开发者 ¥688/年 | **不需要** | 手机装 TestFlight 版（90 天有效，可拉朋友内测）；可继续提交 App Store；可收 ¥1 内购 |
| **C 借/租 Mac + Xcode 直接发布** | ¥688/年 + 租机费 | 借或租 | 和 B 结果一样，但能看界面，出问题最好排查 |

两个硬事实先说明白：

1. **App Store 没有免费上架通道。** 只要想给别人用、想上架、想收钱，就必须加入 Apple Developer Program（中国大陆个人 ¥688/年，以结账页为准）。
2. **我这边是 Windows，没有 Xcode，代码没编译过。** 已经做了静态检查（括号配对、工程引用、JSON、YAML、动作库去重），但 Swift 编译错误只会在云端 Mac 或你的 Mac 上暴露。第一次跑如果红了，把报错日志发我，我直接改。

---

## 路径 0：不花钱，在云端 iOS 模拟器里打开（约 10 分钟）

**iOS 模拟器只随 macOS 的 Xcode 提供，Windows 上装不了。** 这里借用 GitHub 免费的 macOS 机器替你开一台 iPhone 模拟器：编译 → 启动模拟器 → 安装并打开 App → 自动截图和录屏，你在 Windows 浏览器里看结果。**不需要 Mac、不需要 Apple 开发者账号、不需要任何密钥。**

1. 注册/登录 GitHub，新建一个**公开**仓库（例如 `fitness-record`），把 `FitnessRecord` 文件夹**里面的全部内容**推到仓库根目录（和路径 B 第 3 步一样，`.github` 是隐藏文件夹，别漏）。
   - 不用 git 也行：仓库页面 **Add file → Upload files**，把除 `.github` 以外的文件和文件夹拖进去提交；再 **Add file → Create new file**，文件名填 `.github/workflows/ios-simulator-preview.yml`，把本地这个文件的全文复制进去提交。
2. 推到 `main` 后会自动运行；没跑的话：**Actions** → 左侧 **iOS 模拟器预览** → **Run workflow**。
3. 等 5–10 分钟变绿 → 点进这次运行 → 页面底部 **Artifacts** → 下载 `ios-simulator-preview` 并解压：
   - `preview/01-home-light.png` — 模拟器里打开 App 的浅色界面
   - `preview/02-home-dark.png` — 深色界面
   - `preview/launch.mp4` — 启动过程录屏（可选步骤，失败不影响截图）
   - `build.log` — 编译日志
4. 如果变红：点开「模拟器编译（不签名）」或「编译失败时打印最后 80 行日志」，把最后 50 行报错发我。

**想真正上手点模拟器**（搜索动作、加组、看历史）：只能在一台 Mac 上做（借/租/云 Mac）。Mac 上从 App Store 装 Xcode，双击 `FitnessRecord.xcodeproj`，顶部设备选任意一台 iPhone 模拟器，按 **Cmd+R** 就直接打开了——模拟器不需要签名，也不需要 Apple 开发者账号。

---

## 路径 B：GitHub Actions 上传 TestFlight（不用买 Mac）

原理：把工程推到 GitHub，让 GitHub 的云端 Mac 编译、签名、上传到 App Store Connect，再用 iPhone 上的 TestFlight 装。工作流已经写好放在 `.github/workflows/`，你只需要点按钮。

### 第 1 步：加入 Apple Developer Program（约 1 天）

1. iPhone 上安装 **Apple Developer** App，或浏览器打开 developer.apple.com/programs/enroll。
2. 用你的 Apple ID 登录 → 注册 → 选「个人 / Individual」→ 填英文姓名、地址（要和银行卡一致）→ 用支付宝/银行卡付 ¥688/年。
3. 等苹果审核通过（通常 24–48 小时），收到邮件后登录 developer.apple.com 能看到 Membership。

### 第 2 步：在 App Store Connect 建 App 和内购

打开 appstoreconnect.apple.com → App → 点「＋」新建 App：

- 平台：iOS
- 名称：`训练记录 - 健身加组打卡`（被占用就换一个，名称唯一）
- 主要语言：简体中文
- 套装 ID（Bundle ID）：选 `com.fitnessrecord.app`。列表里没有的话，先去 developer.apple.com → Certificates, Identifiers & Profiles → Identifiers → 「＋」→ App IDs → App，Bundle ID 填 `com.fitnessrecord.app`。
- SKU：随便填，例如 `fitnessrecord001`

建好 App 后，**建内购商品**：

- App 页面 → 「App 内购买项目」→ 「＋」→ 选 **非消耗型**
- 参考名称：`专业版`；产品 ID：`com.fitnessrecord.pro.lifetime`（必须和代码 `StoreManager.productID`、`FitnessRecord.storekit` 一模一样，大小写都不能差）
- 价格：选最低档 **¥1**（人民币价格表里对应 ¥1 的那一档）
- 保存，状态是「准备提交」。**内购不用单独提交审核**，等提交 App 版本时一起勾选。

### 第 3 步：把代码推到 GitHub

1. 注册/登录 GitHub，新建一个**公开**仓库（例如 `fitness-record`）。公开仓库的 Actions 免费。
2. 把 `FitnessRecord` 文件夹**里面的全部内容**传到仓库根目录：
   - `FitnessRecord.xcodeproj`、`FitnessRecord/`、`FitnessRecord.storekit`、`.github/`（**隐藏文件夹，别漏**）、各个 `.md`
   - 结构应是仓库根目录点进去就能看到 `FitnessRecord.xcodeproj`。
3. 推送后打开仓库的 **Actions** 页，看 **iOS 编译检查** 是否变绿。
   - 绿了：说明 Swift 能编过，继续第 4 步。
   - 红了：点进日志，把最后 50 行报错发我。**先别做后面几步。**

### 第 4 步：创建 App Store Connect API 团队密钥

用于让云端 Mac 自动签名，不用你手动装证书。

1. App Store Connect → 「用户和访问」→ 「集成」→ App Store Connect API → **团队密钥（Team Keys）** → 生成。
   - 必须是**团队密钥**，不要用个人密钥——个人密钥不能调用自动签名依赖的接口。
2. 访问权限：选 **App 管理**；如果建不了证书，就用 **管理（Admin）**。
3. 记下 **Key ID** 和页面上方的 **Issuer ID**。
4. 下载 `.p8` 文件（只能下载一次，保存好，别上传到仓库）。

### 第 5 步：在 GitHub 配 4 个 Secrets

仓库 → Settings → Secrets and variables → Actions → New repository secret，依次建：

| 名称 | 填什么 |
|---|---|
| `APPLE_TEAM_ID` | 团队 ID，10 位字母数字。在 developer.apple.com → 会员资格详情，或 App Store Connect → 用户和访问里能看到 |
| `ASC_KEY_ID` | 第 4 步的 Key ID（10 位） |
| `ASC_ISSUER_ID` | 第 4 步的 Issuer ID（一串 UUID 格式） |
| `ASC_PRIVATE_KEY` | 用记事本打开 `.p8` 文件，**全文**复制粘贴（包含 `-----BEGIN PRIVATE KEY-----` 和 `-----END PRIVATE KEY-----`） |

### 第 6 步：运行「上传 TestFlight」

仓库 → Actions → 左侧 **上传 TestFlight** → Run workflow → 选 `main` → 绿色按钮。

- 第一次会先归档（约 5–10 分钟），再导出并上传（约 5–10 分钟）。
- 自动签名会顺带创建分发证书和描述文件，不用你管。
- 版本号用 `github.run_number` 自动递增，重复跑不会撞版本。

### 第 7 步：在 iPhone 上装 TestFlight 版

1. App Store Connect → 你的 App → **TestFlight** → 「内部测试」→ 新建群组（例如「自己」）→ 添加测试员：填你的 Apple ID 邮箱。
2. 构建处理完成后（上传后等 10–30 分钟），把构建版本分配到该群组。
3. iPhone 装 **TestFlight** App → 用同一个 Apple ID 登录 → 看到「训练记录」→ 安装。
4. 内部测试**不需要 Beta 审核**，最快当天就能装上；TestFlight 构建 90 天有效。

### 第 8 步：真机测内购

- TestFlight 版里点「专业版 ¥1」→ 走的是苹果沙盒流程，不会真扣你那 ¥1，但购买、恢复购买都走真实通道。
- 确认：买完能选 6 个动作、历史不再截断、导出 CSV 可用；卸载重装后「恢复购买」能恢复。
- 没 Mac 也能测内购：本地 `.storekit` 配置只有 Xcode 里才生效，线上验证靠 TestFlight。

### 第 9 步：提交 App Store 审核

材料都在 `AppStore文案.md`，直接抄：

- 名称、副标题、描述、关键词、推广文本
- 截图：在 iPhone 真机上截 5 张（按文案里的顺序：训练中、加组后、选动作搜索、长按调整、历史反查）
- 隐私政策 URL：把文案里的隐私政策文本放到能公开访问的地方（GitHub Pages、公开的腾讯文档链接都行），填进 App 信息 → 隐私政策
- 隐私标签：App 不收集数据，选「不收集」
- 年龄分级 4+；类别 健康健美
- 出口合规：工程里已设置「不使用非豁免加密」，不会再问
- 版本页 → App 内购买项目：勾上 `专业版（¥1）`
- 点「提交审核」，一般 24–48 小时出结果

### 第 6 步报错怎么处理

| 报错关键词 | 原因 | 处理 |
|---|---|---|
| `No signing certificate` / `No profiles for 'com.fitnessrecord.app'` | API 密钥不是团队密钥、权限不够，或 App ID 没建 | 检查第 2 步的 Bundle ID 和第 4 步的密钥类型；再跑一次 |
| `The bundle identifier is not available` | `com.fitnessrecord.app` 已被别人占用 | 到 developer.apple.com 新建一个唯一 Bundle ID（如 `com.你的名字拼音.fitnessrecord`），同时改工程 `project.pbxproj` 里的 `PRODUCT_BUNDLE_IDENTIFIER` 和 App Store Connect 的套装 ID |
| 构建号重复 | 极小概率 | 重跑即可（run_number 会 +1） |
| 其他 | — | 把 Actions 日志最后 50 行发我 |

---

## 路径 A：一分钱不花，先装到自己手机（需要借一台 Mac，约 30 分钟）

适合先验证手感，不打算上架：

1. 在 Mac 上从 App Store 安装 **Xcode**（免费，要求 macOS 13 以上）。
2. 把 `FitnessRecord` 文件夹拷到 Mac，双击 `FitnessRecord.xcodeproj`。
3. 选中左侧工程 → Target `FitnessRecord` → Signing & Capabilities：
   - 勾选 `Automatically manage signing`
   - Team 选 `你的名字 (Personal Team)`（用你平时的 Apple ID 登录 Xcode 就有，不用付费）
   - Bundle Identifier 改成唯一的，例如 `com.你的名字拼音.fitnessrecord`（免费团队不能和别人撞）
4. 数据线连 iPhone，信任电脑；Xcode 顶部设备选你的 iPhone，按 **Cmd+R**。
5. 第一次装完，iPhone → 设置 → 通用 → VPN 与设备管理 → 点你的开发者 Apple ID → 信任。
6. 桌面上就有了「训练记录」。

**限制**：证书 7 天过期，过期后要重新连 Mac 装一次；只能装自己的手机；不能上架、不能拉朋友；内购只能在本地 `.storekit` 模拟，收不了钱。

**没有 Mac 又不想付费**：按小时租云 Mac（MacinCloud、国内云 Mac 平台都有，约几元到十几元一小时），远程登进去按上面步骤做。只适合路径 A 或路径 C，不适合长期开发。

---

## 路径 C：借/租 Mac 直接归档发布

按 `README.md` 在 Mac 上 Cmd+R 跑通 → 测完内购 → Xcode 菜单 Product → Archive → Distribute App → App Store Connect → Upload。之后同路径 B 的第 7–9 步（TestFlight / 提交审核）。比 B 稳，因为能看到界面和具体报错。

---

## 这些事只能你本人做

| 事项 | 为什么只能你来 |
|---|---|
| 注册 Apple Developer Program、付 ¥688 | 要实名认证、人脸和银行卡 |
| Apple ID 双重认证、生成 API 密钥 | 账号安全 |
| 在 GitHub 建仓库、配 Secrets、点运行 | 你的账号 |
| iPhone 上装 TestFlight、真机点购买/恢复 | 真机在你手上 |
| 截图、隐私政策链接、填 App Store Connect、点提交审核 | 要签你的名字 |
| 填收款与税务信息 | 苹果把 ¥0.70/单打到你的银行账户 |

## 建议的顺序

1. 先把 `FitnessRecord` 推到 GitHub，跑 **iOS 编译检查**（免费，不需要任何账号/密钥）——先把编译错误消灭掉；同一仓库里的 **iOS 模拟器预览** 会顺带在云端 iPhone 模拟器里打开 App 并截图，直接在浏览器里看界面。
2. 编译绿了再去付 ¥688，开 App、建内购、配密钥、跑上传。
3. TestFlight 装到自己手机，真实用一周。
4. 没问题再提交 App Store 审核；有问题改代码重新跑上传，直到满意。
