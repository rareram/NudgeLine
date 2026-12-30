# NudgeLine

<p align="center">
  轻量级纯原生 macOS 屏幕边缘时间线，整合 Apple 日历与提醒事项，支持一键加入视频会议与可爱桌面宠物。
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <strong>简体中文</strong> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
</p>

<p align="center">
  <a href="https://nudgeline.web.app/"><img src="https://img.shields.io/badge/Website-nudgeline.web.app-0A84FF.svg" alt="Website" /></a>
  <a href="https://github.com/rareram/NudgePet-Maker"><img src="https://img.shields.io/badge/Custom%20Pets-NudgePet--Maker-FF9500.svg" alt="NudgePet-Maker" /></a>
  <a href="https://github.com/rareram/NudgeLine/releases/latest"><img src="https://img.shields.io/github/v/release/rareram/NudgeLine?label=Release&color=34C759" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Platform-macOS%2015.0%2B%20(Sequoia)-blue.svg" alt="Platform" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Swift Version" />
  <img src="https://img.shields.io/badge/Architecture-Apple%20Silicon%20%2F%20Intel-success.svg" alt="Architecture" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License" />
</p>

<p align="center">
  <img src="docs/images/preview_en.png" width="100%" alt="NudgeLine macOS 屏幕边缘时间线预览：展示 Apple 日历日程悬浮卡片、提醒事项标记、一键视频会议按钮与桌面宠物" />
</p>

---

## 为什么选择 NudgeLine？

在 32 位 macOS 时代，我很喜欢一款叫 [PixelScheduler](https://pixelscheduler.art-mixture.com/) 的小工具。后来 macOS 升级到 64 位，它也停止了更新。带着这份怀念，我为现在的 macOS 重新做了一款纯原生的替代品——NudgeLine。

它保留了屏幕边缘极简时间线的想法，又加入了会躲鼠标的小宠物、柔和的日程前提醒、迷你日历，以及视频会议和 Apple“提醒事项”的一键联动：

- **安静贴边，不打扰工作**: 贴在屏幕边缘的 1–10px 细条，不用打开日历窗口也能一眼掌握今天的时间节奏。细条之外的点击和滚动会直接穿透到后面的应用，完全不影响你看网页或写代码。
- **一键直达会议和任务**: 支持 Google Meet、Zoom、Microsoft Teams、FaceTime 等 11 个视频会议平台一键入会，还能自动还原企业安全跳转链接（SafeLinks、Google Redirects），并用专属标签直接打开 Notion、Slack、Things、Obsidian 等常用工具链接。
- **温和提醒与 5 只小宠物**: 会议或提醒开始前 5–20 分钟，小宠物会用气泡（或时间线微光脉冲）轻轻提醒你。气泡 5 秒后自动淡出，鼠标靠近就会像云朵一样散开。内置三花猫、白色珍岛犬、白虎、月熊、萨普萨利犬 5 只宠物，陪你在屏幕边工作，随时也能点一下让它小憩。
- **轻量原生，隐私放心**: 不依赖任何第三方库，纯 SwiftUI / AppKit / EventKit 编写，内存占用约 50MB。没有任何数据上传，所有日程都在你的 Mac 本地处理。

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="隐藏 (摇尾巴)" alt="隐藏 (摇尾巴)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="隐藏 (探出头)" alt="隐藏 (探出头)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="消失 (压扁)" alt="消失 (压扁)" style="margin: 0 18px;" /><br>
  <em>鼠标靠近时，小宠物会机灵地躲到屏幕边缘后面（支持 6 种躲避动作）。<br>除了内置 5 只，还可以用 <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a> 打造你的专属宠物。</em>
</p>

---

## 安装与初始化指南

### 1. 通过 Homebrew 安装 (推荐)

在终端中执行以下单行命令即可便捷完成安装：

```bash
brew install rareram/tap/nudgeline
```

更新至最新版本：
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. 直接下载 DMG 镜像安装

1. 前往 [GitHub Releases](https://github.com/rareram/NudgeLine/releases) 下载 `NudgeLine.dmg`，并将 `NudgeLine.app` 拖入 `/Applications`（应用程序）文件夹中。
2. 后续更新版本可通过菜单栏图标的 **[检查更新…]** 菜单实现一键应用内静默升级。

---

### 3. 首次启动权限与安全须知

NudgeLine 已通过 Apple Developer ID 正式代码签名并完成 Apple 公证 (Notarization)，首次运行仅需确认 macOS 标准系统权限：

1. **Apple 正式签名与公证**:
   - 官方 `.dmg` 已完成 Apple Developer ID 签名与公证，无需绕过 Gatekeeper 或在终端执行额外命令，拖入“应用程序”文件夹后即可直接打开。
2. **日历与提醒事项访问权限 (TCC)**:
   - 首次启动时会弹出系统提示，请求读取日程和提醒事项以渲染时间线。
   - 您可随时在 **系统设置 > 隐私与安全性 > 日历 / 提醒事项** 中审查和管理权限状态。
3. **Apple Events 联动权限**:
   - 当点击悬浮卡片在官方“日历”应用中跳转至特定日期时，系统可能会请求授予 Apple Events 权限。
4. **完全本地化隐私保障**:
   - NudgeLine 绝不包含任何用户追踪、行为分析或外部数据回传代码。所有数据仅在您个人的 Mac 本地安全运行。详情请参阅 [隐私政策](PRIVACY.md)。

---

## 核心特性详解

### 1. 屏幕边缘时间线
- **自由停靠**: 可以放在屏幕的左侧、右侧或底部边缘。
- **多显示器支持**: 只在主屏显示，或同步显示在所有连接的屏幕上。
- **全屏与共享屏幕自动隐藏**: 全屏看视频或演示 PPT 时（包括刘海屏 MacBook）自动隐藏，也支持在屏幕共享时隐藏。
- **粗细与悬停展开**: 宽度支持 1–10px 调节，并可在鼠标移上去时平滑变宽。
- **已结束日程自动变淡**: 过去的日程会柔和降淡，鼠标移上去立刻恢复原色。
- **重叠日程柔和切换**: 同一时段有多个日程时，颜色会平滑交替过渡，一目了然。
- **时间指示器**: 提供三角刻度、圆顶、凸起色块、圆环 4 种样式，并可开启微光效果。

### 2. 悬浮卡片与迷你日历
- **快捷卡片**: 鼠标悬停在日程色块上，就能看到标题、时间、地点、备注，以及一键入会按钮。
- **迷你日历与键盘日期预览**: 既可点击也能用方向键（`←/→/↑/↓`、回到今天 `T`、确认 `Enter`、在日历中打开 `⌘+Enter`、取消 `Esc`）直接在时间线上预览任意日期的安排，关闭后自动回到今天。
- **响应轻快、清晰易读**: 悬停即现，深色和浅色模式下都保持清晰对比度。
- **时间线外日程汇总**: 自动汇总全天日程和超出显示时段的安排（例如：`全天: 产品研讨会 · 时间线外 2 项 (21:00)`）。

### 3. 桌面宠物与趣味互动
- **5 款内置宠物**: 三花猫、白色珍岛犬、白虎、月熊、萨普萨利犬（16 帧 3D 风格动画）。
- **分组多配饰与国庆国旗**: 支持同时搭配头饰（圣诞帽、小黄鸭、迷你雪人）与前爪配饰（15 国国旗）。在**自动**模式下，圣诞期间（12/20–12/26）自动戴上圣诞帽，并在系统地区的国庆节日自动挥舞国旗与简短祝福气泡。
- **宠物气泡与提前提醒**: 日程或提醒开始前 5–20 分钟，可选**气泡**（默认）或**时间轴**（微光脉冲）提醒。气泡会显示简短提示和可爱的拟声词 5 秒，鼠标靠近立刻化作云朵消散。开启**详细提醒**后，还会涵盖普通日程、普通提醒、每日首条概览和开始前 3 分钟的再次提醒。
- **6 种躲避动作**:
  - `tailPeek`: 藏起身体，只留尾巴轻轻摇晃。
  - `headPeek`: 藏起身体，只探出小脑袋偷看。
  - `pop`: 缩小后“啵”地一下消失。
  - `vortex`: 像小漩涡一样转着圈消失。
  - `squish`: 像果冻一样贴边压扁躲起来。
  - `smoke`: 像一缕轻烟慢慢散开。
- **可分享的自定义宠物（`.nudgepet`）**: 通过 5 重本地安全校验的单文件 `.nudgepet` 包（最多 120 帧、30 MB 解码内存以内）一键导入或导出分享，支持各配饰位置拖拽微调、专属零食表情、拟声词及躲藏位置实时预览。
- **宠物小憩 (Snooze)**: 点击时间指示器或悬浮提示即可让宠物暂时躲起来，并显示柔和的呼吸光晕与倒计时。

> **使用 [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker) 制作你的专属宠物**
> 不必局限于内置的 5 只宠物。官方开源配套仓库 **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** 提供 AI Agent 技能与打包工具，任何人都能在几分钟内将自家宠物或原创角色制作成可直接导入并分享的 `.nudgepet` 文件。

### 4. 时间线里的 Apple“提醒事项”
- **精准锚点**: 今天带时间的提醒事项会直接标在时间线上。
- **两种标记样式**:
  - **SF Symbols 图标**: 旗标、菱形、爱心、星形（保留列表主题色）。
  - **宠物小零食**: 对应当前宠物的专属点心（小猫的小鱼、珍岛犬与萨普萨利犬的骨头、白虎的肉块、月熊的蜂蜜罐）。
- **卡片内直接打勾**: 不用打开“提醒事项”App，悬停卡片就能直接勾选完成。

---

## 外部生态无缝联动

深度对接您日常工作中最常用的高频工具：

### 1. 视频会议接入 11 种 (1-Click Launch)
在日程卡片中一键瞬时入会：
- **全球与企业级**: Google Meet、Zoom、Microsoft Teams、Apple FaceTime、Cisco Webex、Amazon Chime。
- **协作办公与社区**: Discord、Lark (飞书海外版)、Whereby、Jitsi Meet。
- **区域服务**: NAVER Whale ON。
- **安全链接自动解包**: 智能解析剥离 Microsoft Defender SafeLinks 与 Google Redirects 重定向封装，直达真实目标网址，支持 Teams (`msteams://`) 和 FaceTime (`facetime://`) 协议直启。

### 2. 生产力工具与深度链接 10 种 + Web
自动识别日历和提醒事项备忘录中的工作链接并赋予专属高亮徽标：
- **知识库与协作**: Notion (`notion://`)、Slack (`slack://`)、Things 3 (`things://`)、Obsidian (`obsidian://`)、Bear (`bear://`)、Linear (`linear://`)、Figma (`figma://`)。
- **Apple 系统内置应用**: Apple 邮件 (`message://`)、备忘录 (`notes://`)、提醒事项 (`x-apple-reminderkit://`)。
- **标准 Web 链接**: 自动提取并展示整洁的域名主机名徽标（如：`github.com`、`docs.google.com`）。
- **三重安全防护**: 严格阻断恶意本地文件调用与脚本注入协议（`file`、`javascript` 等），点击未验证的外部应用协议链接前弹出完整 URL 确认提示。

### 3. 地图定位与导航 5 种
一键在您偏好的地图服务中查询日程地点：
- **支持服务**: Apple 地图、Google 地图、OpenStreetMap（韩语环境下另提供 NAVER 地图与 Kakao 地图）。
- **偏好设置**: 可在 **设置 > 通用 > 首选地图服务** 中自由切换。

---

## 快捷指令、专注模式与全局快捷键

- **首次启动 3 步引导**: 依次完成权限授权、边缘位置与宠物选择（随时可在**设置 > 通用**中重新打开）。
- **macOS 专注模式过滤**: 按工作、勿扰等专注模式自动隐藏时间线或宠物，退出专注模式后自动恢复原有设置。
- **全局快捷键与 URL Scheme**: 可为迷你日历、切换宠物、宠物小憩、刷新日程绑定全局热键，或通过 `nudgeline://` URL（`refresh`、`toggle-pet`、`snooze`、`calendar`、`settings`）接入自动化工作流。
- **菜单栏控制与原生信息面板**: 快速打开设置、立即刷新、检查更新（同步展示 GitHub 发布说明）及查看关于窗口。
- **macOS 快捷指令 (AppIntents) 4 项**:
  - `刷新 NudgeLine 日程`: 在后台立即重新同步当天日历项。
  - `切换 NudgeLine 宠物`: 快速显示或隐藏时间线上的桌面宠物。
  - `让宠物小憩`: 按设定时长暂时隐藏宠物。
  - `打开迷你日历`: 立即呼出日期预览迷你日历。

---

## 构建与测试指南

### 系统要求
- macOS 15.0+ (Sequoia)
- Apple Silicon (M系列) 或 Intel 架构 Mac

### 从源码编译运行

```bash
# 1. 克隆代码仓库
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. 构建本地开发调试版 (生成独立的 NudgeLine (Dev).app)
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# 或构建正式发布版本
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### 运行自动化单元测试

可直接运行覆盖多语言词典、提醒解析、日程分段、气泡提醒、全屏检测及安全过滤器的自动化单元测试（12 个测试套件，共 83 项测试）：

```bash
./scripts/run_tests.sh
```

---

## 项目架构一览

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Swift Testing 单元测试套件
└── scripts/            # 打包脚本、DMG 生成工具、测试运行器、Git 钩子
```

---

## 多语言支持 (Localization)

NudgeLine 严格遵循 Apple macOS HIG 官方标准术语，原生支持以下 13 种语言环境：
- **系统默认** (自动跟随 macOS 系统首选语言)
- **简体中文**
- **English** (英语)
- **한국어** (韩语)
- **日本語** (日语)
- **繁體中文** (繁体中文)
- **俄语** (Русский)
- **荷兰语** (Nederlands)
- **法语** (Français)
- **德语** (Deutsch)
- **西班牙语** (Español)
- **意大利语** (Italiano)
- **葡萄牙语** (Português)
- **土耳其语** (Türkçe)
此外，还隐藏着一种神秘的隐藏语言，等待在特定时刻或通过探索被唤醒。

您可以随时在 **设置 > 通用 > 语言** 中自由切换界面显示语言。

---

## 常见问题 (FAQ)

**支持显示 Google 日历或 Outlook 的日程吗？**
支持。NudgeLine 通过 macOS 日历（EventKit）读取日程，只要在 macOS 系统设置里添加好 **iCloud、Google Calendar、Outlook 或 Exchange** 账号，相关日程就会自动显示，无需在应用内再次登录。

**全屏看视频或共享屏幕时会挡住画面吗？**
不会。细条以外的点击和滚动会直接穿透到底层应用，同时支持在全屏播放视频/演示（含刘海屏 MacBook）及屏幕共享时自动隐藏。

**我的日程数据会上传到外部服务器吗？**
绝不会。所有日程与提醒事项均仅在您的 Mac 本地内存中处理，零追踪、零上传。详见 [PRIVACY.md](PRIVACY.md)。

**可以用自家宠物或原创角色制作自定义宠物吗？**
可以。使用官方开源配套工具包 [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)，借助其中的 AI Agent 技能和打包工具，无需手动拼装素材即可快速生成并分享单文件 `.nudgepet` 宠物。

---

## 鸣谢与许可协议

- 本项目深受 Andreas Katzian 与 ARTMIXTURE 创作的经典工具 PixelScheduler (2014-2015) 设计理念启发，并以现代 macOS 技术进行了全新诠释。
- 许可协议: [MIT License](LICENSE)
- 版权所有: (c) 2026 rareram. All rights reserved.
