# 把「训练记录」装进你的 iPhone（免费自签版，¥0）

> 适用：你的 iPhone 是 iOS 16 及以上，电脑是 Windows 10/11，手边有一根数据线。
> 这条路线**不用买 ¥688 的开发者账号**，只把 App 装到你自己这一台手机上。
> 代价：证书 **7 天过期**（过期重装一次即可，数据不丢）；用不了 ¥1 内购（要卖钱/长期用请看文末「正式上架路线」）。
>
> 本目录里的 `FitnessRecord-unsigned.ipa` 是 **v1.1**：训练中带火柴人+器械姿势示意图、组间休息计时、训练总结与个人纪录、历史趋势图、JSON 备份恢复、今日页常驻付费入口。已在 GitHub 云端 iPhone 模拟器上实际编译运行并截图验证。

---

## 你需要的东西（都已备好或免费下载）

| 东西 | 在哪 |
|---|---|
| `FitnessRecord-unsigned.ipa` | 已在本目录（GitHub Actions 云端 Mac 编译出来的真机版，未签名） |
| Sideloadly（Windows 签名工具，免费） | https://sideloadly.io/ （下载 Windows 版安装） |
| Apple 设备驱动 | 微软商店装 **Apple Devices**，或装苹果官网非商店版 **iTunes**（二者装一个即可，让电脑能识别 iPhone） |
| 你的 Apple ID | 免费账号即可（没开过开发者账号也能签） |
| iPhone + 数据线 | 手机解锁，弹出「信任此电脑」时点**信任** |

---

## 一步步做

1. **装驱动和 Sideloadly**
   - 微软商店搜索安装「Apple Devices」（或苹果官网装 iTunes）。
   - 打开 https://sideloadly.io/ 下载 Windows 版并安装。
2. **连手机**
   - 数据线连上电脑，iPhone 解锁 → 点「信任此电脑」。
   - 如果弹出要输入锁屏密码，照输。
3. **打开 Sideloadly**
   - 把 `FitnessRecord-unsigned.ipa` 拖进左上角的 IPA 框。
   - **Apple ID** 填你自己的 Apple 邮箱；电脑会自动识别到你的 iPhone。
   - 点 **Start**。
4. **登录与双重认证**
   - 弹出 Apple 登录框：输入 Apple ID 密码（开了双重认证的话，推荐先在 appleid.apple.com 生成一个「App 专用密码」填进去）。
   - 如果 Sideloadly 提示需要验证码，在 iPhone 上查看 6 位验证码填入；等待它显示 **Done**。
5. **开启开发者模式（iOS 16+ 必须）**
   - iPhone 打开 设置 → 隐私与安全性 → 滑到最底 **开发者模式** → 打开 → 按提示**重启手机** → 重启后再确认打开。
   - 找不到「开发者模式」：先把第 4 步装完（或手机连着电脑），再回设置里看就会出现。
6. **信任开发者证书**
   - 设置 → 通用 → VPN 与设备管理 → 开发者 App → 点你的 Apple ID → **信任**。
7. **回到桌面打开「训练记录」**，开始用。

---

## 免费自签版的限制（先说清楚）

- **7 天过期**：第 8 天点开 App 会提示不受信任。重新走第 3–6 步装一遍即可，**手机里的训练数据不会丢**（覆盖安装保留数据）。想省事可以每周固定重装一次。
- **¥1 专业版解锁用不了**：StoreKit 内购需要 App Store 上架/TestFlight 沙盒环境，自签版点购买会失败；免费版功能（每场 2 个动作、最近 5 场历史、122 动作库全部可搜索）完全可用。
- 每个免费 Apple ID 同时最多 3 个自签 App。
- 不需要越狱，不会影响手机保修。

---

## 正式上架路线（想卖钱、想长期不折腾时）

| 路径 | 花费 | 能得到什么 |
|---|---|---|
| **免费自签**（本文） | ¥0 | 只装自己手机，7 天过期，无内购 |
| **TestFlight**（`ios-testflight.yml` 工作流已写好） | Apple Developer Program ¥688/年 | 装到自己的和多台测试手机，90 天有效，可测 ¥1 内购（沙盒），之后可提交 App Store |
| **App Store 上架** | 同上 ¥688/年 | 任何人可搜到、¥1 一次性买断真实收款、永久安装 |

走付费路线时需要的步骤见《发布到iPhone指南.md》路径 B/C 与《AppStore上架与变现指南.md》：注册开发者 → App Store Connect 新建 App 与内购商品 `com.fitnessrecord.pro.lifetime`（定价 ¥1）→ 生成团队 API Key 配到仓库 Secrets → 手动跑「上传 TestFlight」。

---

## 常见问题

- **Sideloadly 报错「Apple ID 登录失败」**：先确认账号密码正确；开了双重认证就用 App 专用密码；Apple ID 地区/年龄限制也可能导致，换一次重试。
- **提示 "Unable to install" / 设备不兼容**：确认 iPhone 系统 ≥ iOS 16.0（App 最低要求），且 Sideloadly 里选中的设备是你这台。
- **安装后图标是白的/点开闪退**：先做第 5、6 步（开发者模式 + 信任证书）；仍不行就重新用 Sideloadly 装一次。
- **想换回自己电脑重新编译**：源码在工作区 `FitnessRecord/` 目录，推 GitHub 后 Actions 里「生成未签名 IPA」可随时出新包，产物在运行页 Artifacts 下载。
