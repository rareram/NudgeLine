// NudgeLine - 다국어 현지화(Localization) 코어 엔진 및 기본 언어셋(한국어, 영어)
// CJK는 Localization+CJK.swift, 유럽권(ru, nl, fr, de, es)은 Localization+Europe.swift,
// 확장 언어권(it, pt, tr)은 Localization+Extended.swift, 히든 로케일은 Localization+Special.swift에 모듈화 분리되어 있습니다.
import Foundation

// MARK: - 1. 지원 언어 모델
public enum AppLanguage: String, Codable, CaseIterable, Sendable {
    case system = "system"
    case sindarin = "sindarin"
    case de = "de"
    case en = "en"
    case es = "es"
    case fr = "fr"
    case it = "it"
    case nl = "nl"
    case pt = "pt"
    case ru = "ru"
    case tr = "tr"
    case ja = "ja"
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case ko = "ko"

    public var title: String {
        switch self {
        case .system:
            switch resolvedCode {
            case "ko": return "시스템 기본값"
            case "ja": return "システムデフォルト"
            case "zh-Hans": return "系统默认"
            case "zh-Hant": return "系統預設"
            case "ru": return "По умолчанию"
            case "nl": return "Systeemstandaard"
            case "fr": return "Système par défaut"
            case "de": return "Systemstandard"
            case "es": return "Predeterminado del sistema"
            case "it": return "Predefinito di sistema"
            case "pt": return "Padrão do sistema"
            case "tr": return "Sistem Varsayılanı"
            default: return "System Default"
            }
        case .en: return "English"
        case .ko: return "한국어"
        case .ja: return "日本語"
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .ru: return "Русский"
        case .nl: return "Nederlands"
        case .fr: return "Français"
        case .de: return "Deutsch"
        case .es: return "Español"
        case .it: return "Italiano"
        case .pt: return "Português"
        case .tr: return "Türkçe"
        case .sindarin: return "Sindarin (Elvish)"
        }
    }

    public var resolvedCode: String {
        switch self {
        case .system:
            // macOS 시스템의 선호 언어(Preferred Languages) 목록을 순차 탐색하여 지원 언어 중 최우선 언어 매칭
            for preferred in Locale.preferredLanguages {
                let lower = preferred.lowercased()
                if lower.hasPrefix("ko") { return "ko" }
                if lower.hasPrefix("ja") { return "ja" }
                if lower.hasPrefix("zh-hans") || lower.hasPrefix("zh-cn") || lower.hasPrefix("zh-sg") { return "zh-Hans" }
                if lower.hasPrefix("zh-hant") || lower.hasPrefix("zh-tw") || lower.hasPrefix("zh-hk") { return "zh-Hant" }
                if lower.hasPrefix("ru") { return "ru" }
                if lower.hasPrefix("nl") { return "nl" }
                if lower.hasPrefix("fr") { return "fr" }
                if lower.hasPrefix("de") { return "de" }
                if lower.hasPrefix("es") { return "es" }
                if lower.hasPrefix("it") { return "it" }
                if lower.hasPrefix("pt") { return "pt" }
                if lower.hasPrefix("tr") { return "tr" }
                if lower.hasPrefix("en") { return "en" }
            }
            return "en"
        case .en: return "en"
        case .ko: return "ko"
        case .ja: return "ja"
        case .zhHans: return "zh-Hans"
        case .zhHant: return "zh-Hant"
        case .ru: return "ru"
        case .nl: return "nl"
        case .fr: return "fr"
        case .de: return "de"
        case .es: return "es"
        case .it: return "it"
        case .pt: return "pt"
        case .tr: return "tr"
        case .sindarin: return "sindarin"
        }
    }

    public var isKorean: Bool {
        return resolvedCode == "ko"
    }

    public var isHidden: Bool {
        return self == .sindarin
    }
}

// MARK: - 2. 다국어 엔진 및 번역 키 정의
public struct L10n {
    public static func tr(_ key: Key, lang: AppLanguage = AppSettings.shared.language) -> String {
        switch lang.resolvedCode {
        case "ko": return key.ko
        case "ja": return key.ja
        case "zh-Hans": return key.zhHans
        case "zh-Hant": return key.zhHant
        case "ru": return key.ru
        case "nl": return key.nl
        case "fr": return key.fr
        case "de": return key.de
        case "es": return key.es
        case "it": return key.it
        case "pt": return key.pt
        case "tr": return key.tr
        case "sindarin": return key.sindarin
        default: return key.en
        }
    }

    public enum Key: Sendable {
        // 메뉴바 및 컨텍스트 메뉴
        case refresh
        case settings
        case settingsWindowTitle
        case aboutApp
        case quit
        case checkForUpdates
        case restart
        case checkingForUpdates
        case upToDate
        case newVersionAvailable(String)
        case newVersionAvailableMenu(String)
        case checkUpdateFailed
        case viewRelease
        case downloadingUpdate(String)
        case installingAndRestarting
        case updateNowInApp
        case inAppUpdateFailed
        case updateWindowTitle

        // 환경설정 5대 핵심 탭
        case tabTimeline
        case tabAppearance
        case tabSchedule
        case tabReminders
        case tabGeneral

        // 탭 1: 타임라인 섹션
        case barPositionAndThicknessSection
        case barHoverEffectsSection
        case barBackgroundSection

        // 탭 2: 인디케이터 섹션
        case hoverCardStyleSection
        case timeIndicatorSection

        // 탭 3: 일정 섹션
        case workHoursSection
        case visibleCalendarsSection

        // 탭 4: 미리알림 섹션
        case remindersIntegrationSection
        case enableRemindersLabel
        case enableRemindersDescription
        case remindersPermissionNeeded
        case reminderProximitySection
        case reminderProximityLabel
        case reminderRange1Hour
        case reminderRange2Hours
        case reminderRange3Hours
        case reminderRange4Hours
        case reminderRange12Hours
        case reminderRangeAllDay
        case reminderMarkerStyleLabel
        case reminderStyleFlag
        case reminderStyleDiamond
        case reminderStyleHeart
        case reminderStyleStar
        case reminderStylePetItem
        case reminderMarkerGlowLabel
        case clearPastReminderMarkersLabel
        case visibleReminderListsSection
        case noReminderLists
        case openRemindersApp
        case reminderDefaultListTitle

        // 탭 5: 일반 섹션
        case systemPreferencesSection
        case enableSegmentRimLabel
        case enableSegmentGlowLabel
        case dimPastEventsLabel
        case creditsOriginal
        case githubRepo

        // 캘린더 권한 및 연동
        case permissionNeeded
        case requestPermission
        case openSystemPrivacy
        case noCalendars
        case noCalendarsWithSettings
        case noEventsToday
        case noEventsShort
        case allDayNotice(String)
        case allDayNoticeWithCount(String, Int)
        case moreEventsNotice(Int)
        case noTimedEventsWithAllDayCard(String)
        case noTimedEventsWithAllDayCountCard(String, Int)
        case outOfRangeSingleCard(String, String)
        case outOfRangeMultipleCard(Int, String, String)
        case outOfRangeSimple(Int, String)
        case allDayWithOutOfRangeCard(String, Int, String)
        case allDayWithOutOfRangeSimple(String, Int)
        case allDayRemindersNotice(Int)
        case allDayRemindersSectionTitle
        case allDayEventsSectionTitle
        case moreRemindersCount(Int)
        case todayRemindersOnlyNotice(String, Int)
        case manageAccountsButton
        case openCalendarApp
        case miniCalendarToday
        case miniCalendarIncludeCompleted
        case miniCalendarIncludeCompletedHelp
        case resetDefault

        // 업무 시간 및 타임라인 범위
        case mode24Hours
        case workStartTime
        case workEndTime

        // 바 외형 및 배치
        case barPositionLabel
        case showOnAllScreens
        case positionLeft
        case positionRight
        case positionBottom
        case defaultThickness
        case expandOnHover
        case hoverThickness
        case backgroundStyle
        case styleAdaptive
        case styleDark
        case styleLight
        case styleCustom
        case backgroundColor
        case backgroundOpacity
        case cardStyleLabel
        case cardThemeLabel
        case cardOpacityLabel
        case cardOpacityManagedBySystem
        case styleActionCard
        case styleLiquidGlassCard
        case styleSummaryBubble

        // 펫 캐릭터 및 표시자
        case indicatorStyleLabel
        case styleTriangleTick
        case styleRoundDome
        case styleBlock
        case stylePointRing
        case indicatorColorLabel
        case indicatorRimLabel
        case indicatorGlowLabel
        case petCompanionSection
        case showPetCompanionLabel
        case petCharacterLabel
        case petAccessoryAuto
        case petAccessoryNone
        case petAccessorySantaHat
        case petAccessoryGat
        case petAccessoryFlag
        case petAccessoryRubberDuck
        case petAccessoryMiniSnowman
        case petAccessorySunglasses
        case petAccessorySwirlGlasses
        case petAccessoryGroupHat
        case petAccessoryGroupEyes
        case petAccessoryGroupPaw
        case petAccessoryFlagAuto
        case petAccessoryFlagSelectMenu
        case petAccessoryBouquet
        case petAccessoryRose
        case petAccessoryCherryBlossom
        case petAccessoryDaisy
        case petAccessoryHeart
        // 온보딩 3단계 가이드
        case onboardingWindowTitle
        case onboardingWelcomeTitle
        case onboardingWelcomeSubtitle
        case onboardingCalendarTitle
        case onboardingCalendarDesc
        case onboardingRemindersTitle
        case onboardingRemindersDesc
        case onboardingAllowButton
        case onboardingGrantedBadge
        case onboardingPrivacyNote
        case onboardingPositionTitle
        case onboardingPositionSubtitle
        case onboardingPetTitle
        case onboardingPetNone
        case onboardingMenuBarTip
        case onboardingSkipButton
        case onboardingBackButton
        case onboardingNextButton
        case onboardingFinishButton
        case onboardingReopenButton
        // 글로벌 단축키 섹션
        case hotkeysSectionTitle
        case hotkeyMiniCalendarLabel
        case hotkeyPetSnoozeLabel
        case hotkeyRefreshLabel
        case hotkeyNotSet
        case hotkeyRecording
        case hotkeyClearHelp
        // .nudgepet 커스텀 펫 번들 에디터
        case petPackageImportButton
        case petPackageExportButton
        case petPackageGuideButton
        case petPackageDropHint
        case petPackageInvalidError
        case petPackageSnackLabel
        case petPackageSoundLabel
        case petPackageAccessoryPreviewToggle
        case petPackageSocketXLabel
        case petPackageSocketYLabel
        case petPackageSocketAngleLabel
        case petPackageExportSuccess
        case petPackageSupportsAccessories
        case petPackageEmojiPickerHelp
        case petPackageEditButton
        case petPackageMemoryEstimate(String)
        case petPackageMemoryWarning
        case petPackageMemoryExceededError
        case petPackageFrameCountExceededError
        case urlSchemeEnableLabel
        case urlSchemePopoverTitle
        case urlSchemePopoverSubtitle
        case urlSchemeCmdRefresh
        case urlSchemeCmdTogglePet
        case urlSchemeCmdSnooze
        case urlSchemeCmdCalendar
        case urlSchemeCmdSettings
        case urlSchemeCmdPet
        case urlSchemeCopiedFeedback
        case urlSchemeShortcutsNotice
        case urlSchemeOpenShortcutsButton
        case petAccessoryHelp
        case styleHangingCat
        case styleHangingDog
        case styleHangingWhiteTiger
        case styleHangingMoonBear
        case styleHangingSapsaree
        case styleCustomPet
        case languageLabel

        // 일정 알림 효과
        case eventTriggerEffectSection
        case preEventAlertLabel
        case preEventAlertStyleTimeline
        case preEventAlertStyleBubble
        case preEventAlertLevelBasic
        case preEventAlertLevelDetailed
        case preEventAlertDetailedLabel
        case preEventAlertDetailedHelp
        case speechBubbleRequiresPetNotice
        case bubbleMeetingIn(Int)
        case bubbleEventIn(Int)
        case bubbleReminderIn(Int)
        case bubbleTodayCount(Int)
        case bubbleGoodMorning
        case bubbleNewUpdate
        case petSoundTiger
        case petSoundDog
        case petSoundCat
        case petSoundBear
        case minutesPrior(Int)
        case eventContactEffectLabel
        case hourlyAlertLabel
        case effectThunder
        case effectCherry
        case effectAutumn
        case effectWinter

        // 펫 숨김 모션
        case petHideMotionLabel
        case hideStyleTailPeek
        case hideStyleHeadPeek
        case hideStylePop
        case hideStyleVortex
        case hideStyleSquish
        case hideStyleSmoke
        case petSnoozeLabel
        case petSnoozeDescription
        case petSnoozedTooltip(Int)
        case minutesDuration(Int)
        case hoursDuration(Int)

        // 커스텀 펫 편집기
        case customPetSection
        case addCustomPet
        case customPetEditorTitle
        case petNameLabel
        case petNamePlaceholder
        case petFramesCount(Int)
        case noFramePlaceholder
        case previewLabel
        case speedLabel
        case leftHideOffsetLabel
        case rightHideOffsetLabel
        case cancelButton
        case addButton
        case okButton
        case noCustomPets

        // 팝오버 및 회의 연동
        case untitledEvent
        case otherSource
        case allDayText
        case openInCalendarApp
        case durationMinutes(Int)
        case overlappingEvents(Int)
        case joinMeeting(String)
        case unverifiedMeetingLink
        case unverifiedExternalLinkAlertTitle
        case unverifiedExternalLinkAlertMessage(String)
        case openLinkButton
        case eventStatusCanceled
        case eventStatusDeclined
        case declinedMeeting
        case canceledMeeting

        // 일반 설정
        case preferredMapServiceLabel
        case mapServiceApple
        case mapServiceGoogle
        case mapServiceOpenStreetMap
        case mapServiceNaver
        case mapServiceKakao
        case launchAtLogin
        case hideOnScreenShareLabel
        case hideOnFullScreenLabel
        case appDescription

        // 앱 정보(About)
        case officialWebsite
        case aboutReleaseNotes
        case aboutFeedback

        // 18. 특정 상태 알림 및 안내 텍스트
        case oneRingBadgeHelp
        case specialSessionRevealedToast
    }
}

// MARK: - 3. 한국어(KO) 번역 테이블
extension L10n.Key {
    var ko: String {
        switch self {
        case .refresh: return "새로 고침"
        case .settings: return "설정…"
        case .settingsWindowTitle: return "NudgeLine 설정"
        case .aboutApp: return "NudgeLine 정보"
        case .quit: return "NudgeLine 종료"
        case .checkForUpdates: return "업데이트 확인…"
        case .restart: return "재시작"
        case .checkingForUpdates: return "업데이트 확인 중…"
        case .upToDate: return "현재 최신 버전을 사용 중입니다."
        case .newVersionAvailable(let v): return "새로운 버전(\(v))을 사용할 수 있습니다."
        case .newVersionAvailableMenu(let v): return "새 버전 업데이트 가능 (v\(v)) →"
        case .checkUpdateFailed: return "업데이트 확인 실패"
        case .viewRelease: return "릴리스 보기"
        case .downloadingUpdate(let v): return "NudgeLine v\(v) 다운로드 중…"
        case .installingAndRestarting: return "업데이트 설치 및 재시작 중…"
        case .updateNowInApp: return "지금 업데이트"
        case .inAppUpdateFailed: return "인앱 업데이트 실패"
        case .updateWindowTitle: return "NudgeLine 업데이트"

        case .tabTimeline: return "타임라인"
        case .tabAppearance: return "표시 및 효과"
        case .tabSchedule: return "시간 및 캘린더"
        case .tabReminders: return "미리알림"
        case .tabGeneral: return "일반"

        case .barPositionAndThicknessSection: return "화면 배치 및 크기"
        case .barHoverEffectsSection: return "마우스 반응 및 블록"
        case .barBackgroundSection: return "타임라인 배경"
        case .hoverCardStyleSection: return "일정 카드"
        case .timeIndicatorSection: return "시간 표시자"
        case .workHoursSection: return "시간 표시 범위"
        case .visibleCalendarsSection: return "표시할 캘린더"
        case .remindersIntegrationSection: return "미리알림 연동"
        case .enableRemindersLabel: return "타임라인에 미리알림 표시"
        case .enableRemindersDescription: return "날짜 및 시간 정보가 있는 미리알림만 타임라인에 표시됩니다."
        case .remindersPermissionNeeded: return "macOS 미리알림 접근 권한이 필요합니다."
        case .reminderProximitySection: return "마커 설정"
        case .reminderProximityLabel: return "표시 범위:"
        case .reminderRange1Hour: return "1시간"
        case .reminderRange2Hours: return "2시간"
        case .reminderRange3Hours: return "3시간"
        case .reminderRange4Hours: return "4시간"
        case .reminderRange12Hours: return "12시간"
        case .reminderRangeAllDay: return "하루 전체"
        case .reminderMarkerStyleLabel: return "스타일:"
        case .reminderStyleFlag: return "기본 깃발 심볼"
        case .reminderStyleDiamond: return "다이아몬드 심볼"
        case .reminderStyleHeart: return "하트 심볼"
        case .reminderStyleStar: return "별 심볼"
        case .reminderStylePetItem: return "펫 먹이·간식"
        case .reminderMarkerGlowLabel: return "마커 네온 효과 및 테두리 강조"
        case .clearPastReminderMarkersLabel: return "마감 지난 마커 숨기기"
        case .visibleReminderListsSection: return "표시할 미리알림 목록"
        case .noReminderLists: return "등록된 미리알림 목록이 없습니다."
        case .openRemindersApp: return "미리알림 앱 열기"
        case .reminderDefaultListTitle: return "미리알림"
        case .systemPreferencesSection: return "시스템 설정"

        case .enableSegmentRimLabel: return "블록 테두리 강조"
        case .enableSegmentGlowLabel: return "블록 네온 효과"
        case .dimPastEventsLabel: return "지난 일정 흐리게"
        case .creditsOriginal: return "원작: Andreas Katzian & ARTMIXTURE (2014-2015)"
        case .githubRepo: return "GitHub 저장소 ↗"

        case .preferredMapServiceLabel: return "일정 위치 열기:"
        case .mapServiceApple: return "Apple 지도"
        case .mapServiceGoogle: return "Google 지도"
        case .mapServiceOpenStreetMap: return "OpenStreetMap"
        case .mapServiceNaver: return "네이버 지도"
        case .mapServiceKakao: return "카카오맵"

        case .launchAtLogin: return "로그인할 때 자동 실행"
        case .hideOnScreenShareLabel: return "화상회의 · 녹화 · 가상화면에 표시 안 함"
        case .hideOnFullScreenLabel: return "전체 화면 시 숨김 (영상, 프레젠테이션)"
        case .appDescription: return "화면 모서리에 머무는 오늘의 타임라인"

        case .permissionNeeded: return "macOS 캘린더 접근 권한이 필요합니다."
        case .requestPermission: return "권한 요청"
        case .openSystemPrivacy: return "시스템 설정 열기"
        case .noCalendars: return "등록된 캘린더가 없습니다."
        case .noCalendarsWithSettings: return "연동된 캘린더가 없습니다 (설정 ⌘,)"
        case .noEventsToday: return "오늘 예정된 일정이 없습니다."
        case .noEventsShort: return "일정 없음"
        case .allDayNotice(let title): return "종일: \(title)"
        case .allDayNoticeWithCount(let title, let others): return "종일: \(title) 외 \(others)건"
        case .moreEventsNotice(let count): return "외 \(count)건의 일정 더 보기…"
        case .noTimedEventsWithAllDayCard(let title): return "시간 일정 없음 · 종일: \(title)"
        case .noTimedEventsWithAllDayCountCard(let title, let others): return "시간 일정 없음 · 종일: \(title) 외 \(others)건"
        case .outOfRangeSingleCard(let time, let title): return "타임라인 외 1건 (\(time) \(title))"
        case .outOfRangeMultipleCard(let count, let time, let title): return "타임라인 외 \(count)건 (\(time) \(title) 외)"
        case .outOfRangeSimple(let count, let time): return "타임라인 외 \(count)건 (\(time))"
        case .allDayWithOutOfRangeCard(let title, let count, let time): return "종일: \(title) · 타임라인 외 \(count)건 (\(time))"
        case .allDayWithOutOfRangeSimple(let title, let count): return "종일: \(title) · 외 \(count)건"
        case .allDayRemindersNotice(let count): return "할 일 \(count)건"
        case .allDayRemindersSectionTitle: return "오늘의 미리알림"
        case .allDayEventsSectionTitle: return "오늘의 종일 일정"
        case .moreRemindersCount(let count): return "외 \(count)개 더보기…"
        case .todayRemindersOnlyNotice(let title, let others):
            return others == 0 ? "오늘 할 일: \(title)" : "오늘 할 일: \(title) 외 \(others)건"
        case .manageAccountsButton: return "시스템 계정 관리…"
        case .openCalendarApp: return "캘린더 앱 열기"
        case .miniCalendarToday: return "오늘"
        case .miniCalendarIncludeCompleted: return "완료된 미리알림 포함"
        case .miniCalendarIncludeCompletedHelp: return "달력과 타임라인 프리뷰에 이미 완료한 미리알림도 함께 표시합니다."
        case .resetDefault: return "기본값"

        case .mode24Hours: return "24시간 전체 타임라인 (00:00 ~ 24:00)"
        case .workStartTime: return "시작 시간:"
        case .workEndTime: return "종료 시간:"

        case .barPositionLabel: return "바 위치:"
        case .showOnAllScreens: return "모든 디스플레이에 표시"
        case .positionLeft: return "화면 좌측"
        case .positionRight: return "화면 우측"
        case .positionBottom: return "화면 하단"
        case .defaultThickness: return "기본 두께:"
        case .expandOnHover: return "두께 자동 확장"
        case .hoverThickness: return "확장 두께:"
        case .backgroundStyle: return "배경 스타일:"
        case .styleAdaptive: return "시스템 테마 (자동)"
        case .styleDark: return "다크"
        case .styleLight: return "라이트"
        case .styleCustom: return "사용자 정의 색상"
        case .backgroundColor: return "배경 색상:"
        case .backgroundOpacity: return "배경 투명도:"
        case .cardStyleLabel: return "카드 형태:"
        case .cardThemeLabel: return "카드 테마:"
        case .cardOpacityLabel: return "카드 투명도:"
        case .cardOpacityManagedBySystem: return "리퀴드 글래스의 투명도는 macOS가 결정합니다."
        case .styleActionCard: return "액션 카드 (클래식)"
        case .styleLiquidGlassCard: return "액션 카드 (리퀴드 글래스)"
        case .styleSummaryBubble: return "요약 말풍선"

        case .indicatorStyleLabel: return "표시자 형태:"
        case .styleTriangleTick: return "삼각 틱"
        case .styleRoundDome: return "라운드 돔"
        case .styleBlock: return "돌출 블록"
        case .stylePointRing: return "포인트 링"
        case .indicatorColorLabel: return "표시자 색상:"
        case .indicatorRimLabel: return "테두리 강조"
        case .indicatorGlowLabel: return "네온 효과"

        case .petCompanionSection: return "대롱대롱 펫"
        case .showPetCompanionLabel: return "대롱대롱 펫 표시:"
        case .petCharacterLabel: return "펫 캐릭터:"
        case .petAccessoryAuto: return "자동 (소품)"
        case .petAccessoryNone: return "없음"
        case .petAccessorySantaHat: return "산타모자"
        case .petAccessoryGat: return "갓"
        case .petAccessoryFlag: return "국기"
        case .petAccessoryRubberDuck: return "노란 오리"
        case .petAccessoryMiniSnowman: return "작은 눈사람"
        case .petAccessorySunglasses: return "선글라스"
        case .petAccessorySwirlGlasses: return "회오리 안경"
        case .petAccessoryGroupHat: return "모자"
        case .petAccessoryGroupEyes: return "얼굴"
        case .petAccessoryGroupPaw: return "앞발"
        case .petAccessoryFlagAuto: return "국기 (시스템 지역)"
        case .petAccessoryFlagSelectMenu: return "국기 선택"
        case .petAccessoryBouquet: return "꽃다발"
        case .petAccessoryRose: return "장미"
        case .petAccessoryCherryBlossom: return "벚꽃"
        case .petAccessoryDaisy: return "데이지"
        case .petAccessoryHeart: return "하트"
        case .onboardingWindowTitle: return "NudgeLine 시작 가이드"
        case .onboardingWelcomeTitle: return "화면 모서리에 머무는 오늘의 타임라인"
        case .onboardingWelcomeSubtitle: return "캘린더와 미리알림을 연결하면 하루 흐름을 한눈에 볼 수 있습니다."
        case .onboardingCalendarTitle: return "캘린더 접근 권한"
        case .onboardingCalendarDesc: return "오늘 일정을 화면 모서리 바에 표시합니다."
        case .onboardingRemindersTitle: return "미리알림 접근 권한 (선택)"
        case .onboardingRemindersDesc: return "시간이 지정된 할 일을 마커로 표시합니다."
        case .onboardingAllowButton: return "허용하기"
        case .onboardingGrantedBadge: return "허용됨"
        case .onboardingPrivacyNote: return "외부 전송 없이 Mac 안에서만 안전하게 처리됩니다."
        case .onboardingPositionTitle: return "타임라인 바 위치를 골라주세요"
        case .onboardingPositionSubtitle: return "선택하는 즉시 화면 모서리에서 실제 위치를 확인할 수 있습니다."
        case .onboardingPetTitle: return "함께할 마스코트 펫을 선택하세요"
        case .onboardingPetNone: return "바만 표시"
        case .onboardingMenuBarTip: return "팁: 메뉴바 아이콘을 클릭하면 미니 달력이, 우클릭하면 설정이 열립니다."
        case .onboardingSkipButton: return "건너뛰기"
        case .onboardingBackButton: return "이전"
        case .onboardingNextButton: return "다음"
        case .onboardingFinishButton: return "시작하기"
        case .onboardingReopenButton: return "시작 가이드"
        case .hotkeysSectionTitle: return "글로벌 단축키"
        case .hotkeyMiniCalendarLabel: return "미니 달력 열기/닫기"
        case .hotkeyPetSnoozeLabel: return "펫 잠시 숨김 토글"
        case .hotkeyRefreshLabel: return "일정 새로고침"
        case .hotkeyNotSet: return "단축키 지정"
        case .hotkeyRecording: return "키 입력 중… (Esc)"
        case .hotkeyClearHelp: return "단축키 해제"
        case .petPackageImportButton: return ".nudgepet 불러오기"
        case .petPackageExportButton: return ".nudgepet 내보내기"
        case .petPackageGuideButton: return "제작 가이드"
        case .petPackageDropHint: return ".nudgepet 파일을 끌어다 놓거나 불러오기 버튼을 누르세요."
        case .petPackageInvalidError: return "올바르지 않거나 규격을 초과한 .nudgepet 파일입니다."
        case .petPackageSnackLabel: return "먹이 이모지"
        case .petPackageSoundLabel: return "말풍선 의성어"
        case .petPackageAccessoryPreviewToggle: return "소품 미리보기 (산타모자)"
        case .petPackageSocketXLabel: return "소품 가로 (X)"
        case .petPackageSocketYLabel: return "소품 세로 (Y)"
        case .petPackageSocketAngleLabel: return "소품 각도"
        case .petPackageExportSuccess: return ".nudgepet 파일로 저장했습니다."
        case .petPackageSupportsAccessories: return "시즌 소품 허용 (산타모자 등)"
        case .petPackageEmojiPickerHelp: return "macOS 이모지 선택기 열기"
        case .petPackageEditButton: return "편집"
        case .petPackageMemoryEstimate(let mb): return "예상 메모리: \(mb)"
        case .petPackageMemoryWarning: return "상주 앱 특성상 8 MB 이하를 권장합니다. 해상도나 프레임 수를 줄이면 더 가볍게 동작합니다."
        case .petPackageMemoryExceededError: return "디코딩 메모리 한도(30 MB)를 초과해 불러올 수 없습니다. 해상도나 프레임 수를 줄여 주세요."
        case .petPackageFrameCountExceededError: return "프레임 수가 허용 범위(1~120)를 초과해 불러올 수 없습니다."
        case .urlSchemeEnableLabel: return "nudgeline:// URL 스킴 사용"
        case .urlSchemePopoverTitle: return "지원되는 URL 스킴 명령"
        case .urlSchemePopoverSubtitle: return "Raycast, Alfred, 단축어 등에서 사용할 명령을 클릭해 복사하세요."
        case .urlSchemeCmdRefresh: return "오늘 일정 및 미리알림 새로고침"
        case .urlSchemeCmdTogglePet: return "펫 표시 / 숨김 전환"
        case .urlSchemeCmdSnooze: return "펫 잠시 숨김 (스누즈)"
        case .urlSchemeCmdCalendar: return "미니 달력 열기 / 닫기"
        case .urlSchemeCmdSettings: return "환경설정 창 열기"
        case .urlSchemeCmdPet: return "지정한 이름의 펫으로 변경"
        case .urlSchemeCopiedFeedback: return "복사됨"
        case .urlSchemeShortcutsNotice: return "Apple 단축어(Shortcuts)에서도 NudgeLine 액션을 사용할 수 있습니다."
        case .urlSchemeOpenShortcutsButton: return "단축어 앱 열기"
        case .petAccessoryHelp: return "펫 소품 (자동 선택 시 시즌에 맞춰 장착)"
        case .styleHangingCat: return "삼색고양이"
        case .styleHangingDog: return "진도백구"
        case .styleHangingWhiteTiger: return "백호"
        case .styleHangingMoonBear: return "반달곰"
        case .styleHangingSapsaree: return "삽살이"
        case .styleCustomPet: return "사용자 설정 펫"
        case .languageLabel: return "언어:"

        case .eventTriggerEffectSection: return "일정 알림 효과"
        case .preEventAlertLabel: return "일정 시작 전 알림:"
        case .preEventAlertStyleTimeline: return "타임라인"
        case .preEventAlertStyleBubble: return "말풍선"
        case .preEventAlertLevelBasic: return "기본"
        case .preEventAlertLevelDetailed: return "상세"
        case .preEventAlertDetailedLabel: return "상세 알림"
        case .preEventAlertDetailedHelp: return "모든 일정, 일반 미리알림, 당일 브리핑 및 시작 3분 전 추가 알림을 포함합니다."
        case .speechBubbleRequiresPetNotice: return "말풍선 알림은 대롱대롱 펫이 켜져 있을 때 표시됩니다."
        case .bubbleMeetingIn(let min): return "\(min)분 후 미팅"
        case .bubbleEventIn(let min): return "\(min)분 후 일정"
        case .bubbleReminderIn(let min): return "\(min)분 후 할 일"
        case .bubbleTodayCount(let count): return "오늘 \(count)건"
        case .bubbleGoodMorning: return "좋은 아침"
        case .bubbleNewUpdate: return "새 버전"
        case .petSoundTiger: return "어흥"
        case .petSoundDog: return "멍"
        case .petSoundCat: return "야옹"
        case .petSoundBear: return "크앙"
        case .minutesPrior(let min): return "\(min)분 전"
        case .eventContactEffectLabel: return "일정 시작 효과:"
        case .hourlyAlertLabel: return "정각 알림"
        case .effectThunder: return "네온 썬더"
        case .effectCherry: return "체리 블라섬"
        case .effectAutumn: return "메이플 리프"
        case .effectWinter: return "스노우 플러리"

        case .petHideMotionLabel: return "마우스 접근 시 숨기:"
        case .hideStyleTailPeek: return "숨기 (꼬리 살랑)"
        case .hideStyleHeadPeek: return "숨기 (머리 빼꼼)"
        case .hideStylePop: return "사라지기 (퐁!)"
        case .hideStyleVortex: return "사라지기 (빙글빙글)"
        case .hideStyleSquish: return "사라지기 (쫀득)"
        case .hideStyleSmoke: return "사라지기 (스르륵)"
        case .petSnoozeLabel: return "클릭 시 펫 일시 숨김:"
        case .petSnoozeDescription: return "시간 표시자나 말풍선을 클릭하면 지정된 시간 동안 펫이 숨어있습니다. (재클릭 시 즉시 복귀)"
        case .petSnoozedTooltip(let min): return "펫 숨김 \(min)분 남음 · 클릭 시 복귀"
        case .minutesDuration(let min): return "\(min)분"
        case .hoursDuration(let hr): return "\(hr)시간"

        case .customPetSection: return "사용자 설정 펫"
        case .addCustomPet: return "사용자 설정 펫 추가"
        case .customPetEditorTitle: return "사용자 설정 펫 편집기"
        case .petNameLabel: return "펫 이름"
        case .petNamePlaceholder: return "예: 삼색이, 백구"
        case .petFramesCount(let count): return "\(count)개 프레임"
        case .noFramePlaceholder: return "프레임 없음"
        case .previewLabel: return "미리보기"
        case .speedLabel: return "애니메이션 속도"
        case .leftHideOffsetLabel: return "왼쪽 숨기 오프셋"
        case .rightHideOffsetLabel: return "오른쪽 숨기 오프셋"
        case .cancelButton: return "취소"
        case .addButton: return "추가"
        case .okButton: return "확인"
        case .noCustomPets: return "등록된 사용자 설정 펫이 없습니다."

        case .untitledEvent: return "(제목 없음)"
        case .otherSource: return "기타"
        case .allDayText: return "하루 종일"
        case .openInCalendarApp: return "캘린더 앱에서 보기"
        case .durationMinutes(let m): return "(\(m)분)"
        case .overlappingEvents(let count): return "일정 \(count)개 겹침"
        case .joinMeeting(let p): return "\(p) 바로 참여"
        case .unverifiedMeetingLink: return "링크 확인 필요"
        case .unverifiedExternalLinkAlertTitle: return "외부 앱 링크 열기"
        case .unverifiedExternalLinkAlertMessage(let url): return "확인되지 않은 외부 앱 링크입니다. 신뢰할 수 있는 출처인 경우에만 여세요.\n\n\(url)"
        case .openLinkButton: return "열기"
        case .eventStatusCanceled: return "취소됨"
        case .eventStatusDeclined: return "참석 거절됨"
        case .declinedMeeting: return "참석 거절된 회의"
        case .canceledMeeting: return "취소된 회의"

        case .officialWebsite: return "공식 웹사이트"
        case .aboutReleaseNotes: return "릴리스 노트"
        case .aboutFeedback: return "피드백 및 문의"

        // 18. 특정 상태 알림 및 안내 텍스트
        case .oneRingBadgeHelp: return "클릭하면 절대반지를 운명의 산 불길 속으로 던져 파괴합니다."
        case .specialSessionRevealedToast: return "Mellon! 신비로운 신다린(요정어)이 모습을 드러냅니다."
        }
    }
}

// MARK: - 4. 영어(EN) 번역 테이블
extension L10n.Key {
    var en: String {
        switch self {
        case .refresh: return "Refresh"
        case .settings: return "Settings…"
        case .settingsWindowTitle: return "NudgeLine Settings"
        case .aboutApp: return "About NudgeLine"
        case .quit: return "Quit NudgeLine"
        case .checkForUpdates: return "Check for Updates…"
        case .restart: return "Restart"
        case .checkingForUpdates: return "Checking for updates…"
        case .upToDate: return "You are using the latest version."
        case .newVersionAvailable(let v): return "A new version (\(v)) is available."
        case .newVersionAvailableMenu(let v): return "Update Available (v\(v)) →"
        case .checkUpdateFailed: return "Failed to check for updates"
        case .viewRelease: return "View Release"
        case .downloadingUpdate(let v): return "Downloading NudgeLine v\(v)…"
        case .installingAndRestarting: return "Installing update & restarting…"
        case .updateNowInApp: return "Update Now"
        case .inAppUpdateFailed: return "In-App Update Failed"
        case .updateWindowTitle: return "NudgeLine Update"

        case .tabTimeline: return "Timeline"
        case .tabAppearance: return "Appearance"
        case .tabSchedule: return "Time & Calendars"
        case .tabReminders: return "Reminders"
        case .tabGeneral: return "General"

        case .barPositionAndThicknessSection: return "Position & Size"
        case .barHoverEffectsSection: return "Hover & Block Styles"
        case .barBackgroundSection: return "Timeline Background"
        case .hoverCardStyleSection: return "Event Card"
        case .timeIndicatorSection: return "Time Indicator"
        case .workHoursSection: return "Display Time Range"
        case .visibleCalendarsSection: return "Visible Calendars"
        case .remindersIntegrationSection: return "Apple Reminders"
        case .enableRemindersLabel: return "Show Reminders on Timeline"
        case .enableRemindersDescription: return "Only reminders with a due date and time are shown."
        case .remindersPermissionNeeded: return "macOS Reminders access permission required."
        case .reminderProximitySection: return "Markers"
        case .reminderProximityLabel: return "Display Range:"
        case .reminderRange1Hour: return "1 hour"
        case .reminderRange2Hours: return "2 hours"
        case .reminderRange3Hours: return "3 hours"
        case .reminderRange4Hours: return "4 hours"
        case .reminderRange12Hours: return "12 hours"
        case .reminderRangeAllDay: return "All Day"
        case .reminderMarkerStyleLabel: return "Style:"
        case .reminderStyleFlag: return "Flag Symbol (Default)"
        case .reminderStyleDiamond: return "Diamond Symbol"
        case .reminderStyleHeart: return "Heart Symbol"
        case .reminderStyleStar: return "Star Symbol"
        case .reminderStylePetItem: return "Pet Snack"
        case .reminderMarkerGlowLabel: return "Marker neon glow & border accent"
        case .clearPastReminderMarkersLabel: return "Hide past due markers"
        case .visibleReminderListsSection: return "Visible Reminder Lists"
        case .noReminderLists: return "No reminder lists found."
        case .openRemindersApp: return "Open Reminders"
        case .reminderDefaultListTitle: return "Reminders"
        case .systemPreferencesSection: return "System Settings"

        case .enableSegmentRimLabel: return "Block Rim Highlight"
        case .enableSegmentGlowLabel: return "Block Neon Glow"
        case .dimPastEventsLabel: return "Dim past events"
        case .creditsOriginal: return "Inspired by PixelScheduler (2014-2015) by Andreas Katzian & ARTMIXTURE"
        case .githubRepo: return "GitHub Repository ↗"

        case .preferredMapServiceLabel: return "Open Location with:"
        case .mapServiceApple: return "Apple Maps"
        case .mapServiceGoogle: return "Google Maps"
        case .mapServiceOpenStreetMap: return "OpenStreetMap"
        case .mapServiceNaver: return "Naver Map"
        case .mapServiceKakao: return "KakaoMap"

        case .launchAtLogin: return "Launch at Login"
        case .hideOnScreenShareLabel: return "Exclude from Meetings, Capture & Virtual Display"
        case .hideOnFullScreenLabel: return "Hide in Full Screen (Video, Presentation)"
        case .appDescription: return "Today's schedule, quietly resting at your screen edge."

        case .permissionNeeded: return "Calendar access permission is required."
        case .requestPermission: return "Request Access"
        case .openSystemPrivacy: return "Open System Settings"
        case .noCalendars: return "No calendars found."
        case .noCalendarsWithSettings: return "No calendars connected (Settings ⌘,)"
        case .noEventsToday: return "No events scheduled for today."
        case .noEventsShort: return "No events"
        case .allDayNotice(let title): return "All Day: \(title)"
        case .allDayNoticeWithCount(let title, let others): return "All Day: \(title) +\(others)"
        case .moreEventsNotice(let count): return "+\(count) more events…"
        case .noTimedEventsWithAllDayCard(let title): return "No timed events · All-Day: \(title)"
        case .noTimedEventsWithAllDayCountCard(let title, let others): return "No timed events · All-Day: \(title) +\(others)"
        case .outOfRangeSingleCard(let time, let title): return "1 event outside timeline (\(time) \(title))"
        case .outOfRangeMultipleCard(let count, let time, let title): return "\(count) events outside timeline (\(time) \(title)…)"
        case .outOfRangeSimple(let count, let time): return "\(count) outside timeline (\(time))"
        case .allDayWithOutOfRangeCard(let title, let count, let time): return "All-Day: \(title) · \(count) outside timeline (\(time))"
        case .allDayWithOutOfRangeSimple(let title, let count): return "All-Day: \(title) · +\(count) more"
        case .allDayRemindersNotice(let count): return "\(count) tasks"
        case .allDayRemindersSectionTitle: return "Today's Reminders"
        case .allDayEventsSectionTitle: return "Today's All-Day Events"
        case .moreRemindersCount(let count): return "+\(count) more…"
        case .todayRemindersOnlyNotice(let title, let others):
            return others == 0 ? "Today's Task: \(title)" : "Today's Tasks: \(title) +\(others)"
        case .manageAccountsButton: return "Accounts…"
        case .openCalendarApp: return "Open Calendar"
        case .miniCalendarToday: return "Today"
        case .miniCalendarIncludeCompleted: return "Show completed reminders"
        case .miniCalendarIncludeCompletedHelp: return "Show completed reminders in the calendar and timeline preview."
        case .resetDefault: return "Default"

        case .mode24Hours: return "Full 24-Hour Timeline (00:00 - 24:00)"
        case .workStartTime: return "Start Time:"
        case .workEndTime: return "End Time:"

        case .barPositionLabel: return "Bar Position:"
        case .showOnAllScreens: return "Show on All Displays"
        case .positionLeft: return "Left Edge"
        case .positionRight: return "Right Edge"
        case .positionBottom: return "Bottom Edge"
        case .defaultThickness: return "Default Width:"
        case .expandOnHover: return "Auto-expand Thickness"
        case .hoverThickness: return "Expanded Width:"
        case .backgroundStyle: return "Background Style:"
        case .styleAdaptive: return "System Adaptive (Auto)"
        case .styleDark: return "Dark"
        case .styleLight: return "Light"
        case .styleCustom: return "Custom Color"
        case .backgroundColor: return "Background Color:"
        case .backgroundOpacity: return "Opacity:"
        case .cardStyleLabel: return "Card Style:"
        case .cardThemeLabel: return "Card Theme:"
        case .cardOpacityLabel: return "Card Opacity:"
        case .cardOpacityManagedBySystem: return "Liquid Glass transparency is determined by macOS."
        case .styleActionCard: return "Action Card (Classic)"
        case .styleLiquidGlassCard: return "Action Card (Liquid Glass)"
        case .styleSummaryBubble: return "Summary Bubble"

        case .indicatorStyleLabel: return "Indicator Style:"
        case .styleTriangleTick: return "Triangle Tick"
        case .styleRoundDome: return "Round Dome"
        case .styleBlock: return "Protruding Block"
        case .stylePointRing: return "Point Ring"
        case .indicatorColorLabel: return "Indicator Color:"
        case .indicatorRimLabel: return "Rim Highlight"
        case .indicatorGlowLabel: return "Neon Glow"

        case .petCompanionSection: return "Hanging Pet Companion"
        case .showPetCompanionLabel: return "Pet Companion:"
        case .petCharacterLabel: return "Pet Character:"
        case .petAccessoryAuto: return "Auto (Item)"
        case .petAccessoryNone: return "None"
        case .petAccessorySantaHat: return "Santa Hat"
        case .petAccessoryGat: return "Korean Gat"
        case .petAccessoryFlag: return "Flag"
        case .petAccessoryRubberDuck: return "Rubber Duck"
        case .petAccessoryMiniSnowman: return "Mini Snowman"
        case .petAccessorySunglasses: return "Sunglasses"
        case .petAccessorySwirlGlasses: return "Swirl Glasses"
        case .petAccessoryGroupHat: return "Head"
        case .petAccessoryGroupEyes: return "Face"
        case .petAccessoryGroupPaw: return "Paw"
        case .petAccessoryFlagAuto: return "Flag (System Region)"
        case .petAccessoryFlagSelectMenu: return "Choose Flag"
        case .petAccessoryBouquet: return "Bouquet"
        case .petAccessoryRose: return "Rose"
        case .petAccessoryCherryBlossom: return "Cherry Blossom"
        case .petAccessoryDaisy: return "Daisy"
        case .petAccessoryHeart: return "Heart"
        case .onboardingWindowTitle: return "Welcome to NudgeLine"
        case .onboardingWelcomeTitle: return "Today's schedule, at your screen edge"
        case .onboardingWelcomeSubtitle: return "Connect Calendars and Reminders to keep your day in sight."
        case .onboardingCalendarTitle: return "Calendar Access"
        case .onboardingCalendarDesc: return "Shows today's events along your screen edge."
        case .onboardingRemindersTitle: return "Reminders Access (Optional)"
        case .onboardingRemindersDesc: return "Displays timed reminders as markers on the bar."
        case .onboardingAllowButton: return "Allow"
        case .onboardingGrantedBadge: return "Allowed"
        case .onboardingPrivacyNote: return "100% local on your Mac. Zero tracking or external servers."
        case .onboardingPositionTitle: return "Choose where your timeline sits"
        case .onboardingPositionSubtitle: return "Select an edge to preview it live on your screen."
        case .onboardingPetTitle: return "Pick a mascot to keep you company"
        case .onboardingPetNone: return "Bar Only"
        case .onboardingMenuBarTip: return "Tip: Click the menu bar icon for the mini calendar, or right-click for Settings."
        case .onboardingSkipButton: return "Skip"
        case .onboardingBackButton: return "Back"
        case .onboardingNextButton: return "Next"
        case .onboardingFinishButton: return "Get Started"
        case .onboardingReopenButton: return "Welcome Guide"
        case .hotkeysSectionTitle: return "Global Shortcuts"
        case .hotkeyMiniCalendarLabel: return "Toggle Mini Calendar"
        case .hotkeyPetSnoozeLabel: return "Toggle Pet Snooze"
        case .hotkeyRefreshLabel: return "Refresh Schedule"
        case .hotkeyNotSet: return "Record Shortcut"
        case .hotkeyRecording: return "Press keys… (Esc)"
        case .hotkeyClearHelp: return "Clear shortcut"
        case .petPackageImportButton: return "Import .nudgepet"
        case .petPackageExportButton: return "Export .nudgepet"
        case .petPackageGuideButton: return "Pet Maker Guide"
        case .petPackageDropHint: return "Drop a .nudgepet file here or click Import."
        case .petPackageInvalidError: return "Invalid or oversized .nudgepet file."
        case .petPackageSnackLabel: return "Treat Emoji"
        case .petPackageSoundLabel: return "Pet Sound"
        case .petPackageAccessoryPreviewToggle: return "Preview Accessory (Santa Hat)"
        case .petPackageSocketXLabel: return "Accessory X"
        case .petPackageSocketYLabel: return "Accessory Y"
        case .petPackageSocketAngleLabel: return "Accessory Angle"
        case .petPackageExportSuccess: return "Exported .nudgepet file."
        case .petPackageSupportsAccessories: return "Enable Seasonal Accessories"
        case .petPackageEmojiPickerHelp: return "Open macOS Emoji Picker"
        case .petPackageEditButton: return "Edit"
        case .petPackageMemoryEstimate(let mb): return "Est. memory: \(mb)"
        case .petPackageMemoryWarning: return "Under 8 MB is recommended for a resident app. Reducing resolution or frame count keeps it lighter."
        case .petPackageMemoryExceededError: return "Cannot import: exceeds the 30 MB decoded memory limit. Reduce resolution or frame count."
        case .petPackageFrameCountExceededError: return "Cannot import: frame count must be between 1 and 120."
        case .urlSchemeEnableLabel: return "Enable nudgeline:// URL scheme"
        case .urlSchemePopoverTitle: return "Supported URL Scheme Commands"
        case .urlSchemePopoverSubtitle: return "Click any command to copy for Raycast, Alfred, Shortcuts, or scripts."
        case .urlSchemeCmdRefresh: return "Refresh today's schedule & reminders"
        case .urlSchemeCmdTogglePet: return "Toggle mascot pet visibility"
        case .urlSchemeCmdSnooze: return "Snooze mascot pet temporarily"
        case .urlSchemeCmdCalendar: return "Open or close mini calendar"
        case .urlSchemeCmdSettings: return "Open Settings window"
        case .urlSchemeCmdPet: return "Switch mascot by name or ID"
        case .urlSchemeCopiedFeedback: return "Copied"
        case .urlSchemeShortcutsNotice: return "You can also automate NudgeLine actions in Apple Shortcuts."
        case .urlSchemeOpenShortcutsButton: return "Open Shortcuts"
        case .petAccessoryHelp: return "Pet accessory (Auto wears seasonal items automatically)"
        case .styleHangingCat: return "Calico Cat"
        case .styleHangingDog: return "Jindo Dog"
        case .styleHangingWhiteTiger: return "White Tiger"
        case .styleHangingMoonBear: return "Moon Bear"
        case .styleHangingSapsaree: return "Sapsali"
        case .styleCustomPet: return "Custom Pet"
        case .languageLabel: return "Language:"

        case .eventTriggerEffectSection: return "Event Alert Effects"
        case .preEventAlertLabel: return "Pre-event Alert:"
        case .preEventAlertStyleTimeline: return "Timeline"
        case .preEventAlertStyleBubble: return "Bubble"
        case .preEventAlertLevelBasic: return "Basic"
        case .preEventAlertLevelDetailed: return "Detailed"
        case .preEventAlertDetailedLabel: return "Detailed Alerts"
        case .preEventAlertDetailedHelp: return "Includes all events, regular reminders, daily briefing, and an extra 3-minute alert."
        case .speechBubbleRequiresPetNotice: return "Speech bubbles appear while the pet companion is enabled."
        case .bubbleMeetingIn(let min): return "Meeting in \(min)m"
        case .bubbleEventIn(let min): return "Event in \(min)m"
        case .bubbleReminderIn(let min): return "Task in \(min)m"
        case .bubbleTodayCount(let count): return "\(count) today"
        case .bubbleGoodMorning: return "Good morning"
        case .bubbleNewUpdate: return "New update"
        case .petSoundTiger: return "Roar"
        case .petSoundDog: return "Woof"
        case .petSoundCat: return "Meow"
        case .petSoundBear: return "Grrr"
        case .minutesPrior(let min): return "\(min) min"
        case .eventContactEffectLabel: return "Event Start Effect:"
        case .hourlyAlertLabel: return "On the Hour"
        case .effectThunder: return "Neon Thunder"
        case .effectCherry: return "Cherry Blossom"
        case .effectAutumn: return "Maple Leaf"
        case .effectWinter: return "Snow Flurry"

        case .petHideMotionLabel: return "Hover Hide Motion:"
        case .hideStyleTailPeek: return "Hide (Tail Wag)"
        case .hideStyleHeadPeek: return "Hide (Head Peek)"
        case .hideStylePop: return "Disappear (Pop)"
        case .hideStyleVortex: return "Disappear (Swirl)"
        case .hideStyleSquish: return "Disappear (Squish)"
        case .hideStyleSmoke: return "Disappear (Smoke)"
        case .petSnoozeLabel: return "Pause Pet on Click:"
        case .petSnoozeDescription: return "Click the time indicator or tooltip to pause the pet for the set duration. (Click again to resume)"
        case .petSnoozedTooltip(let min): return "Pet paused for \(min)m · Click to resume"
        case .minutesDuration(let min): return "\(min) min"
        case .hoursDuration(let hr): return "\(hr) hr"

        case .customPetSection: return "Custom Pets"
        case .addCustomPet: return "Add Custom Pet"
        case .customPetEditorTitle: return "Custom Pet Editor"
        case .petNameLabel: return "Pet Name"
        case .petNamePlaceholder: return "e.g., Patches, Snowy"
        case .petFramesCount(let count): return "\(count) Frames"
        case .noFramePlaceholder: return "No Frame"
        case .previewLabel: return "Preview"
        case .speedLabel: return "Animation Speed"
        case .leftHideOffsetLabel: return "Left Hide Offset"
        case .rightHideOffsetLabel: return "Right Hide Offset"
        case .cancelButton: return "Cancel"
        case .addButton: return "Add"
        case .okButton: return "OK"
        case .noCustomPets: return "No custom pets registered."

        case .untitledEvent: return "(Untitled)"
        case .otherSource: return "Other"
        case .allDayText: return "All Day"
        case .openInCalendarApp: return "Open in Calendar App"
        case .durationMinutes(let m): return "(\(m)m)"
        case .overlappingEvents(let count): return "\(count) Overlapping Events"
        case .joinMeeting(let p): return "Join \(p)"
        case .unverifiedMeetingLink: return "Verify Link"
        case .unverifiedExternalLinkAlertTitle: return "Open External App Link"
        case .unverifiedExternalLinkAlertMessage(let url): return "This link uses an unverified external app scheme. Open it only if you trust the source.\n\n\(url)"
        case .openLinkButton: return "Open"
        case .eventStatusCanceled: return "Canceled"
        case .eventStatusDeclined: return "Declined"
        case .declinedMeeting: return "Declined Meeting"
        case .canceledMeeting: return "Canceled Meeting"

        case .officialWebsite: return "Website"
        case .aboutReleaseNotes: return "Release Notes"
        case .aboutFeedback: return "Feedback & Support"

        // 18. 특정 상태 알림 및 안내 텍스트
        case .oneRingBadgeHelp: return "Click to cast the One Ring into the fire and destroy it."
        case .specialSessionRevealedToast: return "Mellon! The secret Sindarin tongue has revealed itself."
        }
    }
}
