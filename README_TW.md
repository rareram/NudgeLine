# NudgeLine

<p align="center">
  輕量純原生 macOS 螢幕邊緣時間線，整合 Apple 行事曆與提醒事項，支援一鍵加入視訊會議與可愛桌面寵物。
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <strong>繁體中文</strong> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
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
  <img src="docs/images/preview_en.png" width="100%" alt="NudgeLine macOS 螢幕邊緣時間線預覽：展示 Apple 行事曆行程懸浮卡片、提醒事項標記、一鍵視訊會議按鈕與桌面寵物" />
</p>

---

## 為什麼選擇 NudgeLine？

在 32 位元 macOS 時代，我很喜歡一款叫 [PixelScheduler](https://pixelscheduler.art-mixture.com/) 的小工具。後來 macOS 全面轉向 64 位元，它也跟著停止更新。帶著這份懷念，我為現在的 macOS 重新打造了純原生的 NudgeLine。

它保留了貼在螢幕邊緣的極簡時間線概念，加上會閃躲游標的小寵物、溫和的會前提醒、迷你月曆，以及視訊會議與 Apple「提醒事項」的一鍵連動：

- **安靜貼邊，不打擾工作**: 貼在螢幕邊緣的 1–10px 細線，不用打開行事曆視窗也能一眼掌握今天的節奏。細線以外的點擊和捲動都會直接穿透到後面的視窗，完全不打斷工作流程。
- **一鍵進入會議與任務**: 支援 Google Meet、Zoom、Microsoft Teams、FaceTime 等 11 種視訊會議一鍵加入，自動還原企業安全轉址（SafeLinks、Google Redirects），也能用專屬標籤直接開啟 Notion、Slack、Things、Obsidian 等工具連結。
- **溫和提醒與 5 隻小寵物**: 會議或提醒開始前 5–20 分鐘，小寵物會跳出簡短氣泡（或時間線柔和閃動）提醒你。氣泡 5 秒後自動淡出，游標一靠近就化成雲朵消散。內建三花貓、白色珍島犬、白虎、月熊、薩普薩利犬 5 隻寵物陪伴工作，隨時也能點一下讓牠休息。
- **輕量原生，隱私安心**: 零第三方相依套件，純 SwiftUI / AppKit / EventKit 打造，記憶體佔用約 50MB。完全不連網傳送資料，所有行程都在你的 Mac 本機處理。

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="隱藏 (搖尾巴)" alt="隱藏 (搖尾巴)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="隱藏 (探出頭)" alt="隱藏 (探出頭)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="消失 (壓扁)" alt="消失 (壓扁)" style="margin: 0 18px;" /><br>
  <em>游標靠近時，小寵物會機靈地躲到螢幕邊框後面（支援 6 種躲避動作）。<br>除了內建 5 隻，也能用 <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a> 打造你的專屬寵物。</em>
</p>

---

## 安裝與初始化指南

### 1. 透過 Homebrew 安裝 (推薦)

在終端機中執行以下單行指令即可輕鬆完成安裝：

```bash
brew install rareram/tap/nudgeline
```

更新至最新版本：
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. 直接下載 DMG 映像檔安裝

1. 前往 [GitHub Releases](https://github.com/rareram/NudgeLine/releases) 下載 `NudgeLine.dmg`，並將 `NudgeLine.app` 拖移至 `/Applications`（應用程式）檔案夾中。
2. 後續更新版本可透過選單列圖示的 **[檢查更新項目…]** 選單實現一鍵應用程式內靜默升級。

---

### 3. 首次啟動權限與安全須知

NudgeLine 已透過 Apple Developer ID 正式程式碼簽章並完成 Apple 公證 (Notarization)，首次執行僅需確認 macOS 標準系統權限：

1. **Apple 正式簽章與公證**:
   - 官方 `.dmg` 已完成 Apple Developer ID 簽章與公證，無須繞過 Gatekeeper 或在終端機執行額外指令，拖入「應用程式」檔案夾後即可直接開啟。
2. **行事曆與提醒事項取用權限 (TCC)**:
   - 首次啟動時會彈出系統提示，要求讀取行程和提醒事項以呈現時間線。
   - 您可隨時在 **系統設定 > 隱私權與安全性 > 行事曆 / 提醒事項** 中審查和管理權限狀態。
3. **Apple Events 聯動權限**:
   - 當點擊懸浮卡片在官方「行事曆」應用程式中跳轉至特定日期時，系統可能會要求授予 Apple Events 權限。
4. **完全本地化隱私保障**:
   - NudgeLine 絕不包含任何使用者追蹤、行為分析或外部資料回傳程式碼。所有資料僅在您個人的 Mac 本地安全運行。詳情請參閱 [隱私權政策](PRIVACY.md)。

---

## 核心特性詳解

### 1. 螢幕邊緣時間線
- **自由停靠**: 可貼齊螢幕的左側、右側或底部邊緣。
- **多顯示器支援**: 只顯示在主螢幕，或同步顯示於所有連接的螢幕。
- **全螢幕與螢幕分享自動隱藏**: 全螢幕觀看影片或簡報時（包含瀏海機型 MacBook）會自動隱藏，也能設定在螢幕分享時隱藏。
- **粗細與懸停展開**: 寬度支援 1–10px 微調，滑鼠移上去時可平滑加寬。
- **已結束行程淡化**: 過去的行程會自動淡化，滑鼠移上去立刻恢復原色。
- **重疊行程柔和切換**: 同時間有多筆行程時，顏色會平滑交替顯示，清楚不雜亂。
- **時間指示器**: 提供三角刻度、圓頂、凸起色塊、圓環 4 種樣式，並支援微光效果。

### 2. 懸浮卡片與迷你月曆
- **快捷卡片**: 滑鼠移到行程色塊上，即可查看標題、時間、地點、備忘錄，以及一鍵加入會議按鈕。
- **迷你月曆與鍵盤日期預覽**: 可點擊或使用方向鍵（`←/→/↑/↓`、回到今天 `T`、確認 `Enter`、在行事曆開啟 `⌘+Enter`、取消 `Esc`）直接在時間線上預覽任意日期的行程，關閉後自動回到今天。
- **反應輕快、清楚好讀**: 懸停即現，淺色與深色模式下都保有清楚對比。
- **時間線外行程彙整**: 自動整理整天行程與超出顯示時段的安排（例如：`整天: 產品研討會 · 時間線外 2 項 (21:00)`）。

### 3. 桌面寵物與趣味互動
- **5 款內建寵物**: 三花貓、白色珍島犬、白虎、月熊、薩普薩利犬（16 格 3D 風格動畫）。
- **分組多配飾與國慶國旗**: 可同時搭配頭飾（聖誕帽、小黃鴨、迷你雪人）與前爪配飾（15 國國旗）。在**自動**模式下，聖誕期間（12/20–12/26）會自動戴上聖誕帽，並在系統地區的國慶節日自動揮舞國旗與簡短祝賀氣泡。
- **寵物氣泡與會前提醒**: 行程或提醒開始前 5–20 分鐘，可選**氣泡**（預設）或**時間軸**（微光脈衝）提醒。氣泡會顯示簡短重點與可愛擬聲詞 5 秒，游標一靠近立刻化成雲朵消散。開啟**詳細提醒**後，還會涵蓋一般行程、一般提醒、每日首次概覽與開始前 3 分鐘的再次提醒。
- **6 種躲避動作**:
  - `tailPeek`: 藏起身體，只留尾巴輕輕搖晃。
  - `headPeek`: 藏起身體，只探出小腦袋偷看。
  - `pop`: 縮小後「啵」一聲消失。
  - `vortex`: 像小漩渦一樣轉圈消失。
  - `squish`: 像果凍一樣貼邊壓扁躲起來。
  - `smoke`: 像一縷輕煙慢慢散開。
- **可分享的自訂寵物（`.nudgepet`）**: 支援經 5 階段本機安全驗證的單檔 `.nudgepet`（最多 120 格、30 MB 解碼記憶體以內）匯入與匯出分享，內建各配飾位置拖曳微調、點心表情、擬聲詞與躲藏位置即時預覽。
- **寵物小憩 (Snooze)**: 點擊時間指示器或懸浮提示就能讓寵物暫時休息，並顯示柔和的呼吸光暈與倒數進度。

> **使用 [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker) 打造你的專屬寵物**
> 不必侷限於內建的 5 隻寵物。官方開源配套儲存庫 **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** 提供 AI Agent 技能與打包工具，任何人都能在幾分鐘內將自家寵物或原創角色製作成可直接匯入並分享的 `.nudgepet` 檔案。

### 4. 時間線上的 Apple「提醒事項」
- **精準錨點**: 今日設有時間的提醒事項會直接標示在時間線上。
- **兩種標記樣式**:
  - **SF Symbols 圖示**: 旗標、菱形、愛心、星形（保留列表主題色）。
  - **寵物小點心**: 對應目前寵物的專屬點心（小貓的小魚、珍島犬與薩普薩利犬的骨頭、白虎的肉塊、月熊的蜂蜜罐）。
- **卡片內直接打勾**: 不用打開「提醒事項」App，在懸浮卡片就能直接勾選完成。

---

## 外部生態無縫聯動

深度對接您日常工作中最常用的高頻工具：

### 1. 視訊會議加入 11 種 (1-Click Launch)
在行程卡片中一鍵瞬間加入會議：
- **全球與企業級**: Google Meet、Zoom、Microsoft Teams、Apple FaceTime、Cisco Webex、Amazon Chime。
- **協作辦公與社群**: Discord、Lark (飛書海外版)、Whereby、Jitsi Meet。
- **區域服務**: NAVER Whale ON。
- **安全連結自動解包**: 智慧解析剝離 Microsoft Defender SafeLinks 與 Google Redirects 重新導向包裝，直達真實目標網址，支援 Teams (`msteams://`) 和 FaceTime (`facetime://`) 協定直接啟動。

### 2. 生產力工具與深度連結 10 種 + Web
自動辨識行事曆和提醒事項備忘錄中的工作連結並賦予專屬高亮徽章：
- **知識庫與協作**: Notion (`notion://`)、Slack (`slack://`)、Things 3 (`things://`)、Obsidian (`obsidian://`)、Bear (`bear://`)、Linear (`linear://`)、Figma (`figma://`)。
- **Apple 系統內建應用程式**: Apple 郵件 (`message://`)、備忘錄 (`notes://`)、提醒事項 (`x-apple-reminderkit://`)。
- **標準 Web 連結**: 自動擷取並展示整潔的網域名稱主機名稱徽章（如：`github.com`、`docs.google.com`）。
- **三重安全防護**: 嚴格阻斷惡意本地檔案調用與腳本注入協定（`file`、`javascript` 等），點擊未驗證的外部應用程式協定連結前會顯示完整 URL 確認警告視窗。

### 3. 地圖定位與導航 5 種
一鍵在您偏好的地圖服務中查詢行程地點：
- **支援服務**: Apple 地圖、Google 地圖、OpenStreetMap（韓語環境下另提供 NAVER 地圖與 Kakao 地圖）。
- **偏好設定**: 可在 **設定 > 一般 > 偏好地圖服務** 中自由切換。

---

## 捷徑、專注模式與全域快捷鍵

- **首次啟動 3 步驟導覽**: 依序引導權限授權、螢幕邊緣位置與寵物挑選（隨時可在**設定 > 一般**重新開啟）。
- **macOS 專注模式過濾器**: 依工作、勿擾等專注模式自動隱藏時間線或寵物，結束專注模式後自動還原原本設定。
- **全域快捷鍵與 URL Scheme**: 可為迷你月曆、切換寵物、寵物小憩、重新整理行程設定全域熱鍵，或透過 `nudgeline://` URL（`refresh`、`toggle-pet`、`snooze`、`calendar`、`settings`）串接自動化工具。
- **選單列控制與原生資訊面板**: 快速開啟設定、立即重新整理、檢查更新（同步顯示 GitHub 版本資訊）及關於視窗。
- **macOS 捷徑 (AppIntents) 4 項**:
  - `重新整理 NudgeLine 行程`: 在背景立即重新同步當天行事曆項目。
  - `切換 NudgeLine 寵物`: 快速顯示或隱藏時間線上的桌面寵物。
  - `讓寵物小憩`: 依設定時間暫時隱藏寵物。
  - `開啟迷你月曆`: 立即呼叫日期預覽迷你月曆。

---

## 建置與測試指南

### 系統需求
- macOS 15.0+ (Sequoia)
- Apple Silicon (M系列) 或 Intel 架構 Mac

### 從原始碼編譯執行

```bash
# 1. 複製程式碼儲存庫
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. 建置本機開發偵錯版 (產生獨立的 NudgeLine (Dev).app)
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# 或建置正式發布版本
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### 執行自動化單元測試

可直接執行涵蓋多語系字典、提醒解析、行程分段、氣泡提醒、全螢幕偵測與安全過濾器的自動化單元測試（12 個測試套件，共 83 項測試）：

```bash
./scripts/run_tests.sh
```

---

## 專案架構一覽

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Swift Testing 單元測試套件
└── scripts/            # 打包腳本、DMG 產生工具、測試執行器、Git 掛鉤
```

---

## 多語言支援 (Localization)

NudgeLine 嚴格遵循 Apple macOS HIG 官方標準術語，原生支援以下 13 種語言環境：
- **系統預設** (自動跟隨 macOS 系統偏好語言)
- **繁體中文**
- **English** (英文)
- **한국어** (韓文)
- **日本語** (日文)
- **简体中文** (簡體中文)
- **俄文** (Русский)
- **荷蘭文** (Nederlands)
- **法文** (Français)
- **德文** (Deutsch)
- **西班牙文** (Español)
- **義大利文** (Italiano)
- **葡萄牙文** (Português)
- **土耳其文** (Türkçe)
此外，亦隱藏著一種神秘的隱藏語言，等待在特定時刻或透過探索被喚醒。

您可以隨時在 **設定 > 一般 > 語言** 中自由切換介面顯示語言。

---

## 常見問題 (FAQ)

**可以顯示 Google 日曆或 Outlook 的行程嗎？**
可以。NudgeLine 直接讀取 macOS 行事曆（EventKit），只要在 macOS 系統設定中連接 **iCloud、Google Calendar、Outlook 或 Exchange** 帳號，所有行程就會自動呈現，不需要額外登入。

**全螢幕看影片或分享螢幕時會干擾畫面嗎？**
不會。細線以外的點擊與捲動會直接穿透到底層視窗，也支援在全螢幕影片/簡報（含瀏海機型 MacBook）及螢幕分享時自動隱藏。

**我的行程資料會傳送到外部伺服器嗎？**
完全不會。所有行程與提醒事項都只在你的 Mac 本機記憶體中處理，零追蹤、零上傳。詳情請見 [PRIVACY.md](PRIVACY.md)。

**可以用自家寵物或原創角色製作自訂寵物嗎？**
可以。使用官方開源配套工具包 [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)，透過內附的 AI Agent 技能與打包工具，無須手動組裝素材即可快速產出並分享單檔 `.nudgepet` 寵物。

---

## 鳴謝與授權合約

- 本專案深受 Andreas Katzian 與 ARTMIXTURE 創作的經典工具 PixelScheduler (2014-2015) 設計理念啟發，並以現代 macOS 技術進行了全新詮釋。
- 授權合約: [MIT License](LICENSE)
- 版權所有: (c) 2026 rareram. All rights reserved.
