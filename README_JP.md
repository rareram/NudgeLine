# NudgeLine

<p align="center">
  Apple カレンダーとリマインダーを画面の端にそっと表示する、軽快な macOS ネイティブ・タイムラインバー。ワンクリック会議参加とデスクトップペット付き。
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <strong>日本語</strong> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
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
  <img src="docs/images/preview_en.png" width="100%" alt="macOS 画面端の NudgeLine タイムラインバー、Apple カレンダーのポップオーバー、リマインダーマーカー、ワンクリック会議参加ボタンとデスクトップペットのプレビュー" />
</p>

---

## なぜ NudgeLine なのか？

かつて 32-bit macOS の時代に愛用していた [PixelScheduler](https://pixelscheduler.art-mixture.com/) という小さなアプリがありました。64-bit への移行で使えなくなってしまった寂しさから、今の macOS に合わせてネイティブで作り直したのが NudgeLine です。

画面の端にそっと寄り添うタイムラインはそのままに、カーソルを避けて隠れる可愛いペット、会議前のやさしいお知らせ、ミニカレンダー、ビデオ会議や Apple リマインダーとの連携をひとつにまとめました。

- **作業の邪魔をしないタイムライン**: 画面の端に 1〜10px の細いバーとして常駐し、カレンダーを開かなくても 1 日の流れがひと目でわかります。バーの外側ではクリックやスクロールがそのまま後ろのアプリに届くので、作業に集中したまま使えます。
- **ワンクリックですぐつながる**: Google Meet、Zoom、Microsoft Teams、FaceTime など 11 のビデオ会議にワンクリックで参加でき、企業メールの保護リンク（SafeLinks など）も自動で元の URL に戻します。Notion、Slack、Things、Obsidian などのリンクも専用バッジからすぐ開けます。
- **やさしいお知らせと 5 匹のペット**: 会議やリマインダーの 5〜20 分前に、ペットの小さなふきだしやバーのやさしい光でお知らせします。ふきだしは 5 秒で消え、カーソルが近づくと雲のようにふわっと消えます。三毛猫、珍島犬 (白)、白虎、ツキノワグマ、サプサル犬の 5 匹が画面の端に寄り添い、必要なときはいつでも一時非表示にできます。
- **軽くて安心の macOS ネイティブ**: 外部ライブラリは一切使わず SwiftUI / AppKit / EventKit だけで構築し、メモリ使用量は約 50MB。外部へのデータ送信はゼロで、予定はすべてあなたの Mac の中だけで安全に扱われます。

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="隠れる (尻尾フリフリ)" alt="隠れる (尻尾フリフリ)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="隠れる (頭ひょっこり)" alt="隠れる (頭ひょっこり)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="消滅 (むぎゅっ)" alt="消滅 (むぎゅっ)" style="margin: 0 18px;" /><br>
  <em>カーソルが近づくと画面の端の後ろへひょっこり隠れるマスコットペット（6 種類のモーションに対応）。<br>標準 5 匹だけでなく、<a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a> で自分だけのペットを作ることもできます。</em>
</p>

---

## インストールと初期設定

### 1. Homebrew によるインストール (推奨)

ターミナルから以下のコマンド 1 行で手軽にインストールできます：

```bash
brew install rareram/tap/nudgeline
```

最新バージョンへアップデートする場合：
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. DMG ファイルの直接ダウンロード

1. [GitHub Releases](https://github.com/rareram/NudgeLine/releases) から `NudgeLine.dmg` をダウンロードし、`NudgeLine.app` を `/Applications` フォルダへドラッグ＆ドロップします。
2. 以後リリースされるアップデートは、メニューバーアイコンの **[アップデートを確認…]** からワンクリックで簡単に更新できます。

---

### 3. 初回起動時のセキュリティと権限設定について

NudgeLine は Apple Developer ID による正式なコード署名と Apple の公証 (Notarization) を取得して配布されています。初回起動時は macOS 標準のアクセス権限のみ確認されます：

1. **Apple 署名・公証済み**:
   - 公式 `.dmg` は Apple Developer ID で署名および公証済みのため、Gatekeeper の回避操作やターミナルコマンドなしで `/Applications` からそのまま起動できます。
2. **カレンダーおよびリマインダーへのアクセス権限 (TCC)**:
   - 起動時に予定とリマインダーを表示するためのアクセス許可ダイアログが表示されます。
   - **システム設定 > プライバシーとセキュリティ > カレンダー / リマインダー** からいつでも設定を確認・変更できます。
3. **Apple Events 権限について**:
   - ポップオーバーから公式の「カレンダー」アプリを特定の日付で開く際、システムが Apple Events の許可を求める場合があります。
4. **完全ローカル動作とプライバシー保証**:
   - NudgeLine には、ユーザーの個人情報や予定データを収集・追跡・外部送信するコードは一切含まれていません。すべての情報は Mac 内部でのみ安全に処理されます。詳しくは [プライバシーポリシー](PRIVACY.md) をご覧ください。

---

## 主な機能

### 1. 画面端のタイムラインバー
- **自由な配置**: 画面の左端、右端、下端から好みの位置に置けます。
- **マルチディスプレイ対応**: メイン画面のみ、または接続中のすべての画面に同時表示できます。
- **フルスクリーン・画面共有時の自動非表示**: 動画やプレゼンのフルスクリーン再生時（ノッチ付き MacBook を含む）に自動で隠れ、画面共有中の非表示オプションも備えています。
- **太さとホバー拡大**: 基本の太さ（1〜10px）を調節でき、マウスを乗せるとふんわり広がる設定も可能です。
- **過ぎた予定をやさしく淡く**: 終わった予定は控えめな色合いに変わり、マウスを合わせると元の色に戻ります。
- **重なった予定のクロスフェード**: 同じ時間帯の予定が重なっても、色がなめらかに切り替わって見やすく表示します。
- **時間インジケータ**: 三角ティック、ラウンドドーム、突出ブロック、ポイントリングの 4 形状とネオングローを選べます。

### 2. ポップオーバーとミニカレンダー
- **アクションカード**: 予定にカーソルを合わせると、タイトル・時間・場所・メモとワンクリック会議参加ボタンがすぐ表示されます。
- **ミニカレンダー＆キーボード日付プレビュー**: クリックだけでなく矢印キー（`←/→/↑/↓`、今日 `T`、確定 `Enter`、カレンダーで開く `⌘+Enter`、キャンセル `Esc`）でも過去や未来の予定をタイムラインでサッと確認でき、閉じると自動で今日に戻ります。
- **軽快なレスポンスと高い視認性**: もたつきのない反応で、ライト・ダーク両モードで見やすく表示します。
- **タイムライン外の予定まとめ**: 終日予定や表示時間帯の外にある予定もひと目で確認できます（例: `終日: カンファレンス · タイムライン外2件 (21:00)`）。

### 3. デスクトップペットとインタラクション
- **5 種類のプリセットペット**: 三毛猫、珍島犬 (白)、白虎、ツキノワグマ、サプサル犬（3D スタイル 16 フレームアニメーション）。
- **グループ別アクセサリー＆祝日の国旗**: 帽子（サンタ帽・あひる・ミニ雪だるま）と前足（15か国の国旗）を組み合わせて同時に装着できます。**自動**モードではクリスマス（12/20〜12/26）のサンタ帽や、システム地域の祝日に合わせた国旗と短いお祝いふきだしが自動で表示されます。
- **ふきだし＆開始前通知**: 予定やリマインダーの 5〜20 分前に **ふきだし**（デフォルト）または **タイムライン**（バー・マーカーの点滅）でお知らせします。ふきだしは要点と鳴き声（ガオー・ワン・ニャー・グルル）を 5 秒間表示し、カーソルが近づくと雲のように消えます。**詳細通知**をオンにすると、一般の予定・リマインダー・朝の初回案内・3 分前の再通知も受け取れます。
- **6 種類の隠れモーション**:
  - `tailPeek`: 体は隠れ、尻尾だけフリフリ振ります。
  - `headPeek`: 体は隠れ、頭と目だけひょっこり覗かせます。
  - `pop`: 小さくなってポンと弾けるように消えます。
  - `vortex`: くるっと渦を巻くように消えます。
  - `squish`: ゼリーのようにむぎゅっと縮んで隠れます。
  - `smoke`: 煙のようにふわっと溶けて消えます。
- **共有できるカスタムペット（`.nudgepet`）**: 5段階のローカル安全性チェックを備えた単一ファイル `.nudgepet`（最大120フレーム・デコード30 MB以内）をインポート・エクスポートできます。アクセサリーごとの位置ドラッグ調整、おやつ絵文字、鳴き声、隠れ位置のライブプレビューに対応しています。
- **ペットのスヌーズ（一時非表示）**: 時間インジケータやツールチップをクリックするとペットが静かに隠れ、やさしい光とカウントダウンで残り時間を知らせます。

> **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker) で自分だけのマスコットを作る**
> 標準の 5 匹にとどまらず、公式オープンソースのコンパニオンリポジトリ **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** に含まれる AI エージェントスキルとパッケージャーを使えば、愛犬・愛猫やオリジナルキャラクターをそのまま取り込める `.nudgepet` ファイルとして誰でも簡単に作成・共有できます。

### 4. タイムライン上の Apple リマインダー
- **ピンポイントマーカー**: 今日期限・時間指定のリマインダーをタイムライン上にわかりやすく表示します。
- **2 つのマーカースタイル**:
  - **SF Symbols**: フラグ、ダイヤ、ハート、スター（リストの色をそのまま反映）。
  - **ペットのおやつ**: 選んだペットに合うおやつ（猫は魚、珍島犬・サプサル犬は骨、白虎は肉、ツキノワグマはハチミツ）。
- **その場で完了チェック**: リマインダーアプリを開かず、ポップオーバーからそのままチェックして完了できます。

---

## 対応している外部連携

日常の業務フローで使用するツール群とシームレスに連携します：

### 1. ビデオ会議プラットフォーム 11種 (1-Click Launch)
予定カードからワンクリックで直接ミーティングに参加できます：
- **グローバル＆エンタープライズ**: Google Meet、Zoom、Microsoft Teams、Apple FaceTime、Cisco Webex、Amazon Chime。
- **コラボレーション＆コミュニティ**: Discord、Lark、Whereby、Jitsi Meet。
- **地域サービス**: NAVER Whale ON。
- **セキュリティリンク自動復元**: Microsoft Defender SafeLinks や Google Redirects などの保護リンクを解析して本来の接続先へ自動復元し、Teams (`msteams://`) や FaceTime (`facetime://`) のネイティブ起動もサポート。

### 2. 生産性ツール＆ディープリンク 10種 ＋ Web
リマインダーやカレンダーのメモ内に含まれるリンクを自動検知し、専用バッジを表示します：
- **生産性＆ノート**: Notion (`notion://`)、Slack (`slack://`)、Things 3 (`things://`)、Obsidian (`obsidian://`)、Bear (`bear://`)、Linear (`linear://`)、Figma (`figma://`)。
- **Apple 純正アプリ**: Apple メール (`message://`)、Apple メモ (`notes://`)、Apple リマインダー (`x-apple-reminderkit://`)。
- **Web リンク**: ドメインホスト名（例: `github.com`、`docs.google.com`）をすっきりとしたバッジで表示。
- **安全な 3 段階検証**: 悪意あるローカルファイル実行やスクリプト注入（`file`、`javascript` など）を未然に遮断し、未確認の外部アプリスキームは完全な URL を示す確認アラートを経て安全に開きます。

### 3. マップ＆道案内 5種
登録された予定の場所をお好みの地図サービスで即座に開きます：
- **対応サービス**: Apple マップ、Google マップ、OpenStreetMap（韓国語環境では NAVER マップ、Kakao マップも対応）。
- **設定方法**: **設定 > 一般 > 優先マップサービス** から自由に変更できます。

---

## ショートカット・集中モード・グローバルキー

- **初回起動 3 ステップガイド**: 権限設定、バーの位置、ペット選びを順番に案内します（**設定 > 一般**からいつでも再表示可能）。
- **macOS 集中モードフィルタ**: 仕事・おやすみモードなどの集中モードごとに、元の設定を崩さずバーやペットを自動で非表示にできます。
- **グローバルショートカット＆URL スキーム**: ミニカレンダー、ペット切替、スヌーズ、更新に任意のショートカットを割り当てたり、`nudgeline://` URL（`refresh`, `toggle-pet`, `snooze`, `calendar`, `settings`）で外部ツールと連携できます。
- **メニューバー操作＆ネイティブ情報パネル**: 設定を開く、予定を即時更新、アップデートを確認（GitHub リリースノート連携）、NudgeLine についての表示。
- **macOS ショートカット (AppIntents) 4種**:
  - `NudgeLine を更新`: バックグラウンドで今日の予定を再同期。
  - `NudgeLine ペット切り替え`: タイムライン上のペット表示・非表示を切り替え。
  - `NudgeLine ペットをスヌーズ`: 設定時間だけペットを一時的に隠す。
  - `NudgeLine ミニカレンダーを開く`: 日付プレビュー用のミニカレンダーを即座に開く。

---

## ビルドおよびテスト

### システム要件
- macOS 15.0+ (Sequoia)
- Apple Silicon または Intel Mac

### ソースコードからのビルド

```bash
# 1. リポジトリをクローン
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. ローカル開発用ビルド (独立した NudgeLine (Dev).app を生成)
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# または本番配布用ビルド
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### ユニットテストの実行

言語辞書、リマインダー解析、予定分割、ふきだし通知、フルスクリーン判定、セキュリティフィルターを検証する自動テスト（12 スイート・83 テスト）を実行できます：

```bash
./scripts/run_tests.sh
```

---

## プロジェクト構成

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Swift Testing ユニットテストスイート
└── scripts/            # パッケージング、DMG ビルダー、テストランナー、Git フック
```

---

## 多言語対応 (Localization)

NudgeLine は Apple macOS HIG 公式標準用語に準拠し、以下の 13 言語をサポートしています：
- **システムデフォルト** (macOS のシステム言語に自動追従)
- **日本語**
- **英語** (English)
- **韓国語** (한국어)
- **簡体字中国語** (简体中文)
- **繁体字中国語** (繁體中文)
- **ロシア語** (Русский)
- **オランダ語** (Nederlands)
- **フランス語** (Français)
- **ドイツ語** (Deutsch)
- **スペイン語** (Español)
- **イタリア語** (Italiano)
- **ポルトガル語** (Português)
- **トルコ語** (Türkçe)
さらに、特別な記念日や隠されたインタラクションによって目覚める秘密の言語（イースターエッグ）がどこかに眠っています。

言語は **設定 > 一般 > 言語** からいつでも切り替えることができます。

---

## よくある質問 (FAQ)

**Google カレンダーや Outlook の予定も表示できますか？**
はい。macOS のカレンダー（EventKit）から直接読み込むため、macOS のシステム設定に連携済みの **iCloud、Google カレンダー、Outlook、Exchange** の予定が追加ログインなしでそのまま表示されます。

**フルスクリーン動画や画面共有の邪魔になりませんか？**
なりません。バーの外側ではクリックやスクロールが背後のアプリへ透過され、動画やプレゼンのフルスクリーン時（ノッチ付き MacBook を含む）や画面共有時の自動非表示にも対応しています。

**予定データが外部サーバーに送信されることはありますか？**
ありません。予定やリマインダーはすべて Mac のローカルメモリ内だけで処理されます。詳細は [PRIVACY.md](PRIVACY.md) をご確認ください。

**自分のペットやキャラクターでカスタムマスコットを作れますか？**
はい。公式オープンソースツールキットの [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker) を使えば、同梱の AI エージェントスキルとパッケージャーにより手作業なしで単一ファイルの `.nudgepet` を作成し、すぐに取り込んで共有できます。

---

## クレジットとライセンス

- 本プロジェクトは Andreas Katzian 氏および ARTMIXTURE による PixelScheduler (2014-2015) のコンセプトに着想を得て、現代の macOS 技術で再構築されたものです。
- ライセンス: [MIT License](LICENSE)
- 著作権: (c) 2026 rareram. All rights reserved.
