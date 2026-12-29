# NudgeLine

<p align="center">
  Apple 캘린더와 미리알림을 화면 모서리에 띄우는 가벼운 macOS 네이티브 타임라인 바 — 원클릭 화상회의 입장과 데스크톱 펫까지.
</p>

<p align="center">
  <a href="README.md">English</a> | <strong>한국어</strong> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
</p>

<p align="center">
  <a href="https://nudgeline.web.app/"><img src="https://img.shields.io/badge/Website-nudgeline.web.app-0A84FF.svg" alt="Website" /></a>
  <a href="https://github.com/rareram/NudgePet-Maker/blob/main/README_KR.md"><img src="https://img.shields.io/badge/Custom%20Pets-NudgePet--Maker-FF9500.svg" alt="NudgePet-Maker" /></a>
  <a href="https://github.com/rareram/NudgeLine/releases/latest"><img src="https://img.shields.io/github/v/release/rareram/NudgeLine?label=Release&color=34C759" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Platform-macOS%2015.0%2B%20(Sequoia)-blue.svg" alt="Platform" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Swift Version" />
  <img src="https://img.shields.io/badge/Architecture-Apple%20Silicon%20%2F%20Intel-success.svg" alt="Architecture" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License" />
</p>

<p align="center">
  <img src="docs/images/preview_kr.png" width="100%" alt="macOS 화면 가장자리에 배치된 NudgeLine 타임라인 바, Apple 캘린더 일정 액션 카드, 미리알림 마커, 원클릭 화상회의 입장 버튼 및 데스크톱 펫 미리보기" />
</p>

---

## 왜 NudgeLine인가요?

예전 32-bit macOS 시절 즐겨 쓰던 [PixelScheduler](https://pixelscheduler.art-mixture.com/)라는 작은 앱이 있었습니다. macOS가 64-bit로 넘어가면서 더 이상 쓸 수 없게 되어 늘 아쉬웠고, 그 마음을 담아 지금의 macOS에 맞게 새로 만든 앱이 NudgeLine입니다.

화면 가장자리에 조용히 머무는 타임라인은 그대로 이어가되, 마우스를 피해 숨는 귀여운 펫, 회의 전 가벼운 알림, 미니 달력, 화상회의와 Apple 미리알림 연동을 더해 매일 쓰기 편하게 다듬었습니다.

- **작업에 방해 없는 타임라인**: 화면 모서리에 1~10px의 얇은 선으로 머물러, 캘린더를 열지 않아도 하루 흐름이 한눈에 들어옵니다. 바 바깥의 클릭과 스크롤은 뒤쪽 창으로 그대로 넘어가므로 작업 흐름을 깨지 않습니다.
- **클릭 한 번으로 바로 연결**: Google Meet, Zoom, Teams, FaceTime 등 11개 화상회의에 바로 들어가고, 사내 보안 링크(SafeLinks, Google Redirects)도 원래 주소로 깔끔하게 열어 줍니다. Notion, Slack, Things, Obsidian 같은 업무 링크도 배지로 바로 이동할 수 있습니다.
- **부담 없는 미리 알림과 펫**: 회의나 미리알림 시작 5~20분 전, 펫 말풍선이나 은은한 바 반짝임으로 미리 알려 줍니다. 말풍선은 5초 뒤 사라지고 마우스가 다가오면 구름처럼 흩어집니다. 삼색고양이, 진도백구, 백호, 반달곰, 삽살이 5종 펫이 화면 모서리에 함께 머물며, 필요할 땐 언제든 잠시 숨겨 둘 수 있습니다.
- **가볍고 안전한 macOS 네이티브**: 외부 라이브러리 없이 SwiftUI, AppKit, EventKit만으로 만들어 메모리 사용량이 약 50MB 수준입니다. 외부로 보내는 데이터는 전혀 없고, 모든 일정은 사용자의 Mac 안에서만 처리됩니다.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="숨기 (꼬리 살랑)" alt="숨기 (꼬리 살랑)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="숨기 (머리 빼꼼)" alt="숨기 (머리 빼꼼)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="사라지기 (쫀득)" alt="사라지기 (쫀득)" style="margin: 0 18px;" /><br>
  <em>마우스가 다가오면 화면 모서리 뒤로 쏙 숨는 마스코트 펫 (숨김 모션 6종 지원)<br>기본 5종 외에도 <a href="https://github.com/rareram/NudgePet-Maker/blob/main/README_KR.md">NudgePet-Maker</a>로 나만의 펫을 직접 만들 수 있습니다.</em>
</p>

---

## 설치 및 최초 설정 안내

### 1. Homebrew 설치 (권장)

터미널에서 명령어 한 줄로 간편하게 설치할 수 있습니다:

```bash
brew install rareram/tap/nudgeline
```

최신 버전으로 업데이트할 때:
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. DMG 파일 직접 다운로드

1. [GitHub Releases](https://github.com/rareram/NudgeLine/releases)에서 `NudgeLine.dmg`를 다운로드하여 `NudgeLine.app`을 `/Applications` 폴더로 드래그합니다.
2. 이후 배포되는 최신 버전은 메뉴바 아이콘의 **[새 버전 업데이트]** 메뉴를 통해 원클릭으로 간편하게 인앱 업데이트할 수 있습니다.

---

### 3. 유의점: 시스템 권한 및 보안 설정 안내

NudgeLine은 Apple Developer ID 정식 코드 서명 및 Apple 공증(Notarization)을 거쳐 배포되므로, 별도 보안 우회 없이 바로 실행할 수 있으며 최초 실행 시 macOS 표준 권한만 요청합니다:

1. **Apple 정식 서명 및 공증 완료**:
   - 공식 배포 `.dmg`는 Apple Developer ID 서명과 공증이 적용되어 있어 `xattr` 명령이나 보안 경고 우회 없이 `/Applications`에서 바로 실행됩니다.
2. **캘린더 및 미리알림 접근 권한 (TCC)**:
   - 앱 실행 시 일정과 미리알림을 표시하기 위한 접근 권한 확인 창이 나타납니다.
   - 시스템 설정 > 개인정보 보호 및 보안 > **캘린더** 및 **미리알림**에서 언제든 권한 상태를 확인하고 변경할 수 있습니다.
3. **Apple Events 권한 안내**:
   - 팝오버에서 캘린더 바로가기를 클릭하여 Apple 공식 캘린더의 해당 날짜로 이동할 때 시스템이 Apple Events 허용을 요청할 수 있습니다.
4. **무통신 프라이버시 보증**:
   - NudgeLine은 사용자의 개인정보나 일정을 수집·분석·외부 전송하는 코드가 전혀 포함되어 있지 않습니다. 모든 데이터는 오직 사용자의 Mac 내부에서만 안전하게 동작합니다. 자세한 내용은 [개인정보 처리방침](PRIVACY.md)을 참고해 주세요.

---

## 주요 기능 상세

### 1. 화면 테두리 타임라인 바
- **자유로운 위치 배치**: 화면 왼쪽, 오른쪽, 아래쪽 중 편한 곳에 붙일 수 있습니다.
- **다중 모니터 지원**: 주 모니터에만 띄우거나 연결된 모든 모니터에 함께 표시합니다.
- **전체화면·화면 공유 자동 숨김**: 영상이나 프레젠테이션을 전체화면으로 볼 때(노치 MacBook 포함) 자동으로 숨겨지며, 화면 공유 시 숨김 옵션도 지원합니다.
- **두께와 호버 확장**: 기본 두께(1~10px)를 조절하고, 마우스를 올리면 부드럽게 넓어지게 설정할 수 있습니다.
- **지난 일정 흐리게 표시**: 끝난 일정은 은은하게 흐려져 남은 일정이 잘 보이고, 마우스를 올리면 원래 색으로 돌아옵니다.
- **겹치는 일정 교차 페이드**: 같은 시간대에 겹친 일정은 색상이 부드럽게 번갈아 바뀌며 깔끔하게 구분됩니다.
- **시간 인디케이터**: 삼각 틱, 라운드 돔, 돌출 블록, 포인트 링 4가지 모양과 네온 글로우를 고를 수 있습니다.

### 2. 액션 카드 팝오버와 미니 달력
- **액션 카드**: 일정에 마우스를 올리면 제목, 시간, 장소, 메모와 원클릭 회의 입장 버튼이 바로 뜹니다.
- **미니 달력 날짜 미리보기 & 키보드 탐색**: 미니 달력에서 클릭하거나 방향키(`←/→/↑/↓`, 오늘 `T`, 확정 `Enter`, 캘린더 열기 `⌘+Enter`, 취소 `Esc`)로 날짜를 옮기면 해당 날의 일정을 타임라인에서 바로 훑어볼 수 있고, 달력을 닫고 마우스를 떼면 오늘로 자연스럽게 돌아옵니다.
- **빠른 반응과 선명한 가독성**: 끊김 없이 즉각 반응하며 라이트·다크 모드 모두 글자가 또렷하게 보입니다.
- **타임라인 외 일정 요약**: 종일 일정이나 표시 시간대 밖 일정도 놓치지 않게 한 줄로 정리해 줍니다 (예: `종일: 워크샵 · 타임라인 외 2건 (21:00)`).

### 3. 마스코트 펫과 인터랙션
- **기본 내장 펫 5종**: 삼색고양이, 진도백구, 백호, 반달곰, 삽살이 (각 16프레임 3D 스타일 애니메이션).
- **그룹별 다중 소품 & 국경일 국기**: 모자(산타모자·노란 오리·작은 눈사람)와 앞발(15개국 국기)을 그룹별로 동시에 착용할 수 있습니다. **자동** 모드에서는 크리스마스 시즌(12/20~12/26) 산타모자와 시스템 지역 축하 국경일 당일 국기·기념일 말풍선이 자동으로 표시됩니다.
- **펫 말풍선과 사전 알림**: 일정·미리알림 시작 5~20분 전에 `말풍선`(기본)이나 `타임라인`(바·마커 반짝임)으로 알려 줍니다. 말풍선은 핵심 내용과 펫 의성어(어흥·멍·야옹·크앙)를 5초간 띄우고 마우스가 다가오면 구름처럼 흩어집니다. **상세 알림**을 켜면 일반 일정, 미리알림, 하루 첫 브리핑, 시작 3분 전 알림까지 받아볼 수 있습니다.
- **6가지 숨김 모션**:
  - `tailPeek`: 몸은 숨고 꼬리만 살랑살랑 흔듭니다.
  - `headPeek`: 몸통은 숨고 머리와 눈만 빼꼼 내밉니다.
  - `pop`: 작아지며 톡 터지듯 사라집니다.
  - `vortex`: 소용돌이처럼 빙글 돌며 사라집니다.
  - `squish`: 젤리처럼 납작하게 찌그러지며 숨습니다.
  - `smoke`: 연기처럼 부드럽게 흩어집니다.
- **커스텀 펫 공유 (`.nudgepet`)**: 5단계 로컬 보안 검증을 거치는 단일 `.nudgepet` 번들(최대 120프레임·30 MB 디코딩 예산)을 끌어다 넣거나 내보내 공유할 수 있습니다. 소품별 위치 드래그·미세조정, 먹이 이모지, 의성어, 숨김 오프셋 실시간 미리보기를 지원합니다.
- **펫 잠시 숨김 (스누즈)**: 시간 인디케이터나 시계 툴팁을 클릭하면 펫이 잠시 숨고, 은은한 숨쉬기 효과와 남은 시간 게이지가 표시됩니다.

> **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker/blob/main/README_KR.md)로 나만의 펫 직접 만들기**
> 기본 내장 펫 5종에 머무르지 않고, 공식 오픈소스 동반 저장소 **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker/blob/main/README_KR.md)**의 AI 에이전트 스킬과 패키저를 활용하면 누구나 반려동물이나 오리지널 캐릭터를 `.nudgepet` 파일로 손쉽게 만들어 불러오고 공유할 수 있습니다.

### 4. 타임라인 위 Apple 미리알림 (Reminders)
- **핀포인트 마커**: 오늘 시간이 지정된 미리알림을 타임라인 위에 딱 맞춰 표시합니다.
- **두 가지 마커 스타일**:
  - **SF 심볼**: 깃발, 다이아몬드, 하트, 별 모양 (미리알림 목록 색상 유지).
  - **펫 먹이 아이템**: 선택한 펫에 어울리는 간식 (고양이 생선, 진도백구·삽살이 뼈다귀, 백호 고기, 반달곰 꿀단지).
- **바로 완료 체크**: 미리알림 앱을 열지 않고 팝오버에서 바로 체크해 끝낼 수 있습니다.

---

## 지원 연동 목록 (Supported Integrations)

NudgeLine은 매일 사용하는 업무 도구들과 긴밀하게 연동됩니다:

### 1. 화상회의 플랫폼 11종 (1-Click Launch)
일정 상세 카드에서 한 번의 클릭으로 즉시 회의실에 입장합니다:
- **글로벌 & 엔터프라이즈**: Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime.
- **협업 툴 & 커뮤니티**: Discord, Lark, Whereby, Jitsi Meet.
- **국내 서비스**: 네이버 웨일온 (Whale ON).
- **보안 링크 자동 복원 & 네이티브 실행**: 사내 메일 보안 솔루션이 래핑한 URL(Microsoft Defender SafeLinks, Google Redirects)을 분석하여 순수 목적지 URL을 자동 복원하며, Teams(`msteams://`) 및 FaceTime(`facetime://`)의 네이티브 앱 스킴 직결 지원.

### 2. 생산성 앱 및 스마트 딥링크 10종 + 웹
미리알림과 캘린더 메모에 적힌 업무 링크를 자동으로 감지하여 전용 배지로 연결합니다:
- **생산성 & 노트 도구**: Notion (`notion://`), Slack (`slack://`), Things 3 (`things://`), Obsidian (`obsidian://`), Bear (`bear://`), Linear (`linear://`), Figma (`figma://`).
- **Apple 순정 앱**: Apple Mail (`message://`), Apple Notes (`notes://`), Apple Reminders (`x-apple-reminderkit://`).
- **일반 웹 링크**: 깔끔한 도메인 호스트명 배지 표시 (예: `github.com`, `docs.google.com`).
- **3단계 안전 파서**: 악성 로컬 파일 실행이나 스크립트 주입 스킴(`file`, `javascript` 등)을 철저히 차단하며, 미검증 외부 앱 스킴 클릭 시 전체 URL을 보여주는 확인 경고창을 거쳐 안전하게 실행.

### 3. 지도 및 길찾기 서비스 5종
일정에 입력된 장소를 선호하는 지도 서비스로 원클릭 조회합니다:
- **지원 지도**: Apple 지도, Google 지도, OpenStreetMap, 네이버 지도, 카카오맵 (비한국어 환경은 글로벌 3종 제공).
- **설정 방법**: **설정 > 일반 > 위치 열기**에서 기본 서비스를 자유롭게 선택할 수 있습니다.

---

## 단축어 · 집중 모드 · 글로벌 단축키

- **최초 실행 3단계 시작 가이드**: 권한 설정, 바 위치, 마스코트 선택을 한 번에 안내합니다(**설정 > 일반**에서 언제든 다시 열 수 있습니다).
- **macOS 집중 모드 필터**: 업무·방해금지 등 집중 모드마다 타임라인 바나 펫을 자동으로 숨길 수 있으며, 집중 모드가 끝나면 원래 설정으로 돌아옵니다.
- **글로벌 단축키 & URL 스킴**: 미니 달력 열기, 펫 토글, 펫 스누즈, 일정 새로고침을 전역 단축키로 지정하거나 `nudgeline://` URL(`refresh`, `toggle-pet`, `snooze`, `calendar`, `settings`)로 외부 자동화에 연결할 수 있습니다.
- **메뉴바 제어 & 네이티브 정보 창**: 설정 열기, 일정 즉시 새로고침, 업데이트 확인(GitHub 릴리스 노트 연동), NudgeLine 정보 창 열기 지원.
- **macOS 단축어 (AppIntents) 4종**:
  - `NudgeLine 새로고침`: 오늘 일정을 백그라운드에서 즉시 재조회.
  - `NudgeLine 펫 토글`: 타임라인 바 위의 펫 표시 여부를 단축어로 전환.
  - `NudgeLine 펫 잠시 숨김`: 설정된 시간 동안 펫 스누즈 실행.
  - `NudgeLine 미니 달력 열기`: 날짜 미리보기 미니 달력을 즉시 호출.

---

## 빌드 및 테스트 방법

### 시스템 요구 사양
- macOS 15.0+ (Sequoia)
- Apple Silicon 또는 Intel Mac

### 소스코드 빌드

```bash
# 1. 저장소 클론
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. 로컬 개발용 빌드 (독립된 NudgeLine (Dev).app 생성)
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# 또는 프로덕션 배포용 빌드
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### 단위 테스트 실행

다국어 사전, 미리알림 파서, 일정 분할, 말풍선 알림, 전체화면 감지, 보안 필터를 확인하는 자동화 단위 테스트(12개 스위트 83개 테스트)를 실행할 수 있습니다:

```bash
./scripts/run_tests.sh
```

---

## 프로젝트 아키텍처

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Swift Testing 단위 테스트 스위트
└── scripts/            # 패키징, DMG 빌더, 테스트 러너, Git 훅
```

---

## 다국어 지원

NudgeLine은 Apple macOS HIG 공식 표준 용어를 준수하여 13개 언어를 기본 지원합니다:
- **시스템 기본값** (macOS 시스템 언어 자동 추종)
- **한국어**
- **영어** (English)
- **일본어** (日本語)
- **중국어 간체** (简体中文)
- **중국어 번체** (繁體中文)
- **러시아어** (Русский)
- **네덜란드어** (Nederlands)
- **프랑스어** (Français)
- **독일어** (Deutsch)
- **스페인어** (Español)
- **이탈리아어** (Italiano)
- **포르투갈어** (Português)
- **터키어** (Türkçe)

또한 특별한 순간이나 숨겨진 인터랙션을 통해 발견할 수 있는 비밀 언어가 숨겨져 있습니다.

언어 설정은 **설정 > 일반 > 언어**에서 언제든 변경할 수 있습니다.

---

## 자주 묻는 질문 (FAQ)

**Google 캘린더나 Outlook 일정도 볼 수 있나요?**
네. NudgeLine은 macOS 캘린더(EventKit)에 연결된 일정을 그대로 읽어 오므로, macOS 시스템 설정에 추가된 **iCloud, Google Calendar, Outlook, Exchange** 일정이 별도 로그인 없이 자동으로 표시됩니다.

**전체화면 영상이나 화면 공유를 방해하지 않나요?**
방해하지 않습니다. 바 바깥의 클릭과 스크롤은 뒤쪽 창으로 그대로 넘어가며, 영상·프레젠테이션 전체화면(노치 MacBook 포함)과 화면 공유 시 자동으로 숨길 수 있습니다.

**내 일정 데이터가 외부 서버로 전송되나요?**
전혀 전송되지 않습니다. 모든 일정과 미리알림은 사용자의 Mac 로컬 메모리에서만 처리됩니다. 자세한 내용은 [PRIVACY.md](PRIVACY.md)에서 확인할 수 있습니다.

**내 반려동물이나 캐릭터로 커스텀 펫을 직접 만들 수 있나요?**
네. 공식 오픈소스 동반 툴킷인 [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker/blob/main/README_KR.md)를 사용하면 포함된 AI 에이전트 스킬과 패키저로 번거로운 수작업 없이 단일 `.nudgepet` 파일을 만들어 바로 적용하고 공유할 수 있습니다.

---

## 크레딧 및 라이선스

- 본 프로젝트는 Andreas Katzian & ARTMIXTURE의 PixelScheduler(2014-2015) 콘셉트에서 영감을 받아 현대적인 macOS 기술로 재해석되었습니다.
- 라이선스: [MIT License](LICENSE)
- 저작권: (c) 2026 rareram. All rights reserved.
