import Testing
import Foundation
import SwiftUI
import EventKit
@testable import NudgeLine

import Testing
import Foundation
import SwiftUI
import EventKit
@testable import NudgeLine

// MARK: - 1. 다국어 현지화 단위 테스트
@Suite("Localization Tests")
struct LocalizationTests {
    @Test("핵심 화면 및 빈 상태 다국어 키 검증")
    func testCoreAndEmptyStateLocalization() {
        // 캘린더 미연동 및 오늘 예정된 일정 없음 키
        #expect(L10n.tr(.noCalendars, lang: .ko) == "등록된 캘린더가 없습니다.")
        #expect(L10n.tr(.noCalendars, lang: .en) == "No calendars found.")
        #expect(L10n.tr(.noCalendarsWithSettings, lang: .ko) == "연동된 캘린더가 없습니다 (설정 ⌘,)")
        #expect(L10n.tr(.noCalendarsWithSettings, lang: .en) == "No calendars connected (Settings ⌘,)")
        #expect(L10n.tr(.noEventsToday, lang: .ko) == "오늘 예정된 일정이 없습니다.")
        #expect(L10n.tr(.noEventsToday, lang: .en) == "No events scheduled for today.")
        #expect(L10n.tr(.noEventsShort, lang: .ko) == "일정 없음")
        #expect(L10n.tr(.noEventsShort, lang: .en) == "No events")

        // 캘린더 권한 및 시스템 설정 열기 키
        #expect(L10n.tr(.openSystemPrivacy, lang: .ko) == "시스템 설정 열기")
        #expect(L10n.tr(.openSystemPrivacy, lang: .en) == "Open System Settings")
        #expect(L10n.tr(.permissionNeeded, lang: .ko) == "macOS 캘린더 접근 권한이 필요합니다.")
        #expect(L10n.tr(.permissionNeeded, lang: .en) == "Calendar access permission is required.")

        // 캘린더 계정 및 앱 열기 버튼 키
        #expect(L10n.tr(.manageAccountsButton, lang: .ko) == "시스템 계정 관리…")
        #expect(L10n.tr(.manageAccountsButton, lang: .en) == "Accounts…")
        #expect(L10n.tr(.openCalendarApp, lang: .ko) == "캘린더 앱 열기")
        #expect(L10n.tr(.openCalendarApp, lang: .en) == "Open Calendar")
        #expect(L10n.tr(.openRemindersApp, lang: .ko) == "미리알림 앱 열기")
        #expect(L10n.tr(.openRemindersApp, lang: .en) == "Open Reminders")
    }

    @Test("설정창 탭 및 메뉴바 생명주기 다국어 키 검증")
    func testSettingsTabsAndNavigationLocalization() {
        // 설정창 5대 탭 타이틀 검증
        #expect(SettingsTab.timeline.title(lang: .ko) == "타임라인")
        #expect(SettingsTab.timeline.title(lang: .en) == "Timeline")
        #expect(SettingsTab.appearance.title(lang: .ko) == "표시 및 효과")
        #expect(SettingsTab.appearance.title(lang: .en) == "Appearance")
        #expect(SettingsTab.schedule.title(lang: .ko) == "시간 및 캘린더")
        #expect(SettingsTab.schedule.title(lang: .en) == "Time & Calendars")
        #expect(SettingsTab.reminders.title(lang: .ko) == "미리알림")
        #expect(SettingsTab.reminders.title(lang: .en) == "Reminders")
        #expect(SettingsTab.general.title(lang: .ko) == "일반")
        #expect(SettingsTab.general.title(lang: .en) == "General")

        // 업데이트 확인, 재시작, 새로 고침 및 새 버전 알림 키
        #expect(L10n.tr(.checkForUpdates, lang: .ko) == "업데이트 확인…")
        #expect(L10n.tr(.checkForUpdates, lang: .en) == "Check for Updates…")
        #expect(L10n.tr(.restart, lang: .ko) == "재시작")
        #expect(L10n.tr(.restart, lang: .en) == "Restart")
        #expect(L10n.tr(.refresh, lang: .ko) == "새로 고침")
        #expect(L10n.tr(.refresh, lang: .en) == "Refresh")
        #expect(L10n.tr(.newVersionAvailableMenu("0.4"), lang: .ko) == "새 버전 업데이트 가능 (v0.4) →")
        #expect(L10n.tr(.newVersionAvailableMenu("0.4"), lang: .en) == "Update Available (v0.4) →")
        #expect(L10n.tr(.githubRepo, lang: .ko) == "GitHub 저장소 ↗")
        #expect(L10n.tr(.githubRepo, lang: .en) == "GitHub Repository ↗")

        // 시스템 설정 섹션 헤더
        #expect(L10n.tr(.systemPreferencesSection, lang: .ko) == "시스템 설정")
        #expect(L10n.tr(.systemPreferencesSection, lang: .en) == "System Settings")

        // 인앱 업데이트 및 옵션 라벨
        #expect(L10n.tr(.updateNowInApp, lang: .ko) == "지금 업데이트")
        #expect(L10n.tr(.updateNowInApp, lang: .en) == "Update Now")
        #expect(L10n.tr(.installingAndRestarting, lang: .ko) == "업데이트 설치 및 재시작 중…")
        #expect(L10n.tr(.installingAndRestarting, lang: .en) == "Installing update & restarting…")
        #expect(L10n.tr(.preferredMapServiceLabel, lang: .ko) == "일정 위치 열기:")
        #expect(L10n.tr(.preferredMapServiceLabel, lang: .en) == "Open Location with:")
        #expect(L10n.tr(.hideOnFullScreenLabel, lang: .ko) == "전체 화면 시 숨김 (영상, 프레젠테이션)")
        #expect(L10n.tr(.hideOnFullScreenLabel, lang: .en) == "Hide in Full Screen (Video, Presentation)")
        #expect(L10n.tr(.dimPastEventsLabel, lang: .ko) == "지난 일정 흐리게")
        #expect(L10n.tr(.dimPastEventsLabel, lang: .en) == "Dim past events")
    }

    @Test("미리알림 및 스누즈 다국어 키 검증")
    func testRemindersAndRangeLocalization() {
        // 미리알림 설명문 및 표시 범위 키
        #expect(L10n.tr(.enableRemindersDescription, lang: .ko) == "날짜 및 시간 정보가 있는 미리알림만 타임라인에 표시됩니다.")
        #expect(L10n.tr(.enableRemindersDescription, lang: .en) == "Only reminders with a due date and time are shown.")
        #expect(L10n.tr(.reminderProximityLabel, lang: .ko) == "표시 범위:")
        #expect(L10n.tr(.reminderProximityLabel, lang: .en) == "Display Range:")
        #expect(L10n.tr(.reminderRange1Hour, lang: .ko) == "1시간")
        #expect(L10n.tr(.reminderRangeAllDay, lang: .ko) == "하루 전체")
        #expect(L10n.tr(.reminderRangeAllDay, lang: .en) == "All Day")
        #expect(L10n.tr(.reminderMarkerGlowLabel, lang: .ko) == "마커 네온 효과 및 테두리 강조")
        #expect(L10n.tr(.reminderMarkerGlowLabel, lang: .en) == "Marker neon glow & border accent")
        #expect(L10n.tr(.clearPastReminderMarkersLabel, lang: .ko) == "마감 지난 마커 숨기기")
        #expect(L10n.tr(.clearPastReminderMarkersLabel, lang: .en) == "Hide past due markers")

        // 펫 일시 숨김(스누즈) 다국어 키
        #expect(L10n.tr(.petSnoozeLabel, lang: .ko) == "클릭 시 펫 일시 숨김:")
        #expect(L10n.tr(.petSnoozeLabel, lang: .en) == "Pause Pet on Click:")
        #expect(L10n.tr(.petSnoozedTooltip(10), lang: .ko) == "펫 숨김 10분 남음 · 클릭 시 복귀")
        #expect(L10n.tr(.petSnoozedTooltip(10), lang: .en) == "Pet paused for 10m · Click to resume")
    }

    @Test("종일 일정 및 초과 일정 포맷 다국어 검증")
    func testAllDayAndNoticeFormatLocalization() {
        #expect(L10n.tr(.allDayNotice("전사 휴무"), lang: .ko) == "종일: 전사 휴무")
        #expect(L10n.tr(.allDayNotice("Company Holiday"), lang: .en) == "All Day: Company Holiday")
        #expect(L10n.tr(.allDayNoticeWithCount("전사 휴무", 2), lang: .ko) == "종일: 전사 휴무 외 2건")
        #expect(L10n.tr(.allDayNoticeWithCount("Company Holiday", 2), lang: .en) == "All Day: Company Holiday +2")
        #expect(L10n.tr(.noTimedEventsWithAllDayCard("연차"), lang: .ko) == "시간 일정 없음 · 종일: 연차")
        #expect(L10n.tr(.noTimedEventsWithAllDayCard("Vacation"), lang: .en) == "No timed events · All-Day: Vacation")
        #expect(L10n.tr(.outOfRangeSingleCard("21:00", "회의"), lang: .ko) == "타임라인 외 1건 (21:00 회의)")
        #expect(L10n.tr(.outOfRangeSingleCard("21:00", "Meeting"), lang: .en) == "1 event outside timeline (21:00 Meeting)")
        #expect(L10n.tr(.outOfRangeSimple(2, "21:00"), lang: .ko) == "타임라인 외 2건 (21:00)")
        #expect(L10n.tr(.outOfRangeSimple(2, "21:00"), lang: .en) == "2 outside timeline (21:00)")
    }

    @Test("신규 표준 다국어 키 (업데이트창, 확인버튼, 프레임, 미리알림 기본목록) 검증")
    func testNewlyAddedLocalizationKeys() {
        #expect(L10n.tr(.updateWindowTitle, lang: .ko) == "NudgeLine 업데이트")
        #expect(L10n.tr(.updateWindowTitle, lang: .en) == "NudgeLine Update")
        #expect(L10n.tr(.okButton, lang: .ko) == "확인")
        #expect(L10n.tr(.okButton, lang: .en) == "OK")
        #expect(L10n.tr(.petFramesCount(5), lang: .ko) == "5개 프레임")
        #expect(L10n.tr(.petFramesCount(5), lang: .en) == "5 Frames")
        #expect(L10n.tr(.noFramePlaceholder, lang: .ko) == "프레임 없음")
        #expect(L10n.tr(.noFramePlaceholder, lang: .en) == "No Frame")
        #expect(L10n.tr(.reminderDefaultListTitle, lang: .ko) == "미리알림")
        #expect(L10n.tr(.reminderDefaultListTitle, lang: .en) == "Reminders")
    }

    @Test("일본어, 중국어 간체, 중국어 번체(CJK) 다국어 정합성 검증")
    func testCJKLocalization() {
        // 1. 지원 언어 메타데이터 검증
        #expect(AppLanguage.ja.title == "日本語")
        #expect(AppLanguage.ja.resolvedCode == "ja")
        #expect(AppLanguage.zhHans.title == "简体中文")
        #expect(AppLanguage.zhHans.resolvedCode == "zh-Hans")
        #expect(AppLanguage.zhHant.title == "繁體中文")
        #expect(AppLanguage.zhHant.resolvedCode == "zh-Hant")

        // 2. 5대 핵심 탭 타이틀 검증 (Apple HIG 네이티브 용어)
        #expect(SettingsTab.timeline.title(lang: .ja) == "タイムライン")
        #expect(SettingsTab.timeline.title(lang: .zhHans) == "时间线")
        #expect(SettingsTab.timeline.title(lang: .zhHant) == "時間線")

        #expect(SettingsTab.reminders.title(lang: .ja) == "リマインダー")
        #expect(SettingsTab.reminders.title(lang: .zhHans) == "提醒事项")
        #expect(SettingsTab.reminders.title(lang: .zhHant) == "提醒事項")

        #expect(SettingsTab.general.title(lang: .ja) == "一般")
        #expect(SettingsTab.general.title(lang: .zhHans) == "通用")
        #expect(SettingsTab.general.title(lang: .zhHant) == "一般")

        // 3. 캘린더 및 빈 일정 상태 검증
        #expect(L10n.tr(.noEventsToday, lang: .ja) == "今日の予定はありません。")
        #expect(L10n.tr(.noEventsToday, lang: .zhHans) == "今日无日程安排。")
        #expect(L10n.tr(.noEventsToday, lang: .zhHant) == "今日沒有排定行程。")

        #expect(L10n.tr(.openCalendarApp, lang: .ja) == "カレンダーを開く")
        #expect(L10n.tr(.openCalendarApp, lang: .zhHans) == "打开“日历”")
        #expect(L10n.tr(.openCalendarApp, lang: .zhHant) == "打開「行事曆」")

        // 4. 미리알림 마커 및 앱 열기 검증
        #expect(L10n.tr(.openRemindersApp, lang: .ja) == "リマインダーを開く")
        #expect(L10n.tr(.openRemindersApp, lang: .zhHans) == "打开“提醒事项”")
        #expect(L10n.tr(.openRemindersApp, lang: .zhHant) == "打開「提醒事項」")

        // 5. 버튼 및 상태 텍스트 검증
        #expect(L10n.tr(.okButton, lang: .ja) == "OK")
        #expect(L10n.tr(.okButton, lang: .zhHans) == "好")
        #expect(L10n.tr(.okButton, lang: .zhHant) == "好")

        #expect(L10n.tr(.cancelButton, lang: .ja) == "キャンセル")
        #expect(L10n.tr(.cancelButton, lang: .zhHans) == "取消")
        #expect(L10n.tr(.cancelButton, lang: .zhHant) == "取消")

        // 6. 릴리스 노트 레이블 검증
        #expect(L10n.tr(.aboutReleaseNotes, lang: .ja) == "リリースノート")
        #expect(L10n.tr(.aboutReleaseNotes, lang: .zhHans) == "发行说明")
        #expect(L10n.tr(.aboutReleaseNotes, lang: .zhHant) == "版本資訊")

        // 7. 미리알림 상세 레이블 및 스타일 (원어민 자연스러운 번역 검증)
        #expect(L10n.tr(.reminderProximityLabel, lang: .ja) == "表示する期間:")
        #expect(L10n.tr(.reminderStyleFlag, lang: .ja) == "フラグ")
        #expect(L10n.tr(.reminderStyleDiamond, lang: .ja) == "ダイヤ")
        #expect(L10n.tr(.reminderStyleHeart, lang: .ja) == "ハート")
        #expect(L10n.tr(.reminderStyleStar, lang: .ja) == "スター")
        #expect(L10n.tr(.reminderStylePetItem, lang: .ja) == "ペットのおやつ")
        #expect(L10n.tr(.reminderMarkerGlowLabel, lang: .ja) == "ネオングロー効果")
        #expect(L10n.tr(.clearPastReminderMarkersLabel, lang: .ja) == "期限切れを非表示")

        // 8. 캘린더 상태 및 시스템 설정 네이티브 용어 검증
        #expect(L10n.tr(.enableSegmentRimLabel, lang: .ja) == "枠線の強調")
        #expect(L10n.tr(.enableSegmentRimLabel, lang: .zhHans) == "高光边框")
        #expect(L10n.tr(.enableSegmentRimLabel, lang: .zhHant) == "高光邊框")
        #expect(L10n.tr(.eventStatusDeclined, lang: .zhHant) == "已拒絕")
        #expect(L10n.tr(.declinedMeeting, lang: .ja) == "辞退した予定")
    }

    @Test("유럽 언어권 및 히든 로케일 다국어 정합성 검증")
    func testEuropeAndSpecialLocalization() {
        // 1. 지원 언어 메타데이터 검증
        #expect(AppLanguage.ru.title == "Русский")
        #expect(AppLanguage.ru.resolvedCode == "ru")
        #expect(AppLanguage.nl.title == "Nederlands")
        #expect(AppLanguage.nl.resolvedCode == "nl")
        #expect(AppLanguage.fr.title == "Français")
        #expect(AppLanguage.fr.resolvedCode == "fr")
        #expect(AppLanguage.de.title == "Deutsch")
        #expect(AppLanguage.de.resolvedCode == "de")
        #expect(AppLanguage.es.title == "Español")
        #expect(AppLanguage.es.resolvedCode == "es")
        #expect(AppLanguage.it.title == "Italiano")
        #expect(AppLanguage.it.resolvedCode == "it")
        #expect(AppLanguage.pt.title == "Português")
        #expect(AppLanguage.pt.resolvedCode == "pt")
        #expect(AppLanguage.tr.title == "Türkçe")
        #expect(AppLanguage.tr.resolvedCode == "tr")
        #expect(AppLanguage.sindarin.title == "Sindarin (Elvish)")
        #expect(AppLanguage.sindarin.resolvedCode == "sindarin")
        #expect(AppLanguage.sindarin.isHidden == true)
        #expect(AppLanguage.ru.isHidden == false)
        #expect(AppLanguage.fr.isHidden == false)
        #expect(AppLanguage.de.isHidden == false)
        #expect(AppLanguage.es.isHidden == false)
        #expect(AppLanguage.it.isHidden == false)
        #expect(AppLanguage.pt.isHidden == false)
        #expect(AppLanguage.tr.isHidden == false)

        // 2. 5대 핵심 탭 타이틀 검증 (Apple HIG 네이티브 및 신다린 명칭)
        #expect(SettingsTab.timeline.title(lang: .ru) == "Шкала")
        #expect(SettingsTab.timeline.title(lang: .nl) == "Tijdlijn")
        #expect(SettingsTab.timeline.title(lang: .fr) == "Chronologie")
        #expect(SettingsTab.timeline.title(lang: .de) == "Zeitleiste")
        #expect(SettingsTab.timeline.title(lang: .it) == "Timeline")
        #expect(SettingsTab.timeline.title(lang: .pt) == "Linha do tempo")
        #expect(SettingsTab.timeline.title(lang: .tr) == "Zaman Çizgisi")
        #expect(L10n.tr(.petAccessoryGat, lang: .it) == "Gat coreano")
        #expect(L10n.tr(.petAccessoryGat, lang: .pt) == "Gat coreano")
        #expect(L10n.tr(.petAccessoryGat, lang: .tr) == "Kore Gatı")
        #expect(SettingsTab.timeline.title(lang: .es) == "Línea de tiempo")
        #expect(SettingsTab.timeline.title(lang: .sindarin) == "Lû-râd")

        #expect(SettingsTab.reminders.title(lang: .ru) == "Напоминания")
        #expect(SettingsTab.reminders.title(lang: .nl) == "Herinneringen")
        #expect(SettingsTab.reminders.title(lang: .fr) == "Rappels")
        #expect(SettingsTab.reminders.title(lang: .de) == "Erinnerungen")
        #expect(SettingsTab.reminders.title(lang: .es) == "Recordatorios")
        #expect(SettingsTab.reminders.title(lang: .sindarin) == "Rennas")

        #expect(SettingsTab.general.title(lang: .ru) == "Основные")
        #expect(SettingsTab.general.title(lang: .nl) == "Algemeen")
        #expect(SettingsTab.general.title(lang: .fr) == "Général")
        #expect(SettingsTab.general.title(lang: .de) == "Allgemein")
        #expect(SettingsTab.general.title(lang: .es) == "General")
        #expect(SettingsTab.general.title(lang: .sindarin) == "Pân")

        // 3. 캘린더 및 빈 일정 상태 검증
        #expect(L10n.tr(.noEventsToday, lang: .ru) == "На сегодня событий нет.")
        #expect(L10n.tr(.noEventsToday, lang: .nl) == "Geen activiteiten gepland voor vandaag.")
        #expect(L10n.tr(.noEventsToday, lang: .sindarin) == "Ú-aur sí (No events today)")

        #expect(L10n.tr(.openCalendarApp, lang: .ru) == "Открыть Календарь")
        #expect(L10n.tr(.openCalendarApp, lang: .nl) == "Open Agenda")
        #expect(L10n.tr(.openCalendarApp, lang: .sindarin) == "Edro Auriel (Open Calendar)")

        // 4. 미리알림 마커 및 앱 열기 검증
        #expect(L10n.tr(.openRemindersApp, lang: .ru) == "Открыть Напоминания")
        #expect(L10n.tr(.openRemindersApp, lang: .nl) == "Open Herinneringen")
        #expect(L10n.tr(.openRemindersApp, lang: .sindarin) == "Edro Rennas")

        // 5. 버튼 및 상태 텍스트 검증
        #expect(L10n.tr(.okButton, lang: .ru) == "ОК")
        #expect(L10n.tr(.okButton, lang: .nl) == "OK")
        #expect(L10n.tr(.okButton, lang: .sindarin) == "Mae (OK)")

        #expect(L10n.tr(.cancelButton, lang: .ru) == "Отмена")
        #expect(L10n.tr(.cancelButton, lang: .nl) == "Annuleer")
        #expect(L10n.tr(.cancelButton, lang: .sindarin) == "Bando (Cancel)")

        // 6. 07:00 ~ 익일 07:00 단일 주기 특수 이벤트 검증
        let settings = AppSettings.shared
        let calendar = Calendar.current

        // 3/25 새벽 5시 (07:00 시작 전이므로 비활성)
        var springEarlyComponents = DateComponents()
        springEarlyComponents.year = 2026
        springEarlyComponents.month = 3
        springEarlyComponents.day = 25
        springEarlyComponents.hour = 5
        if let springEarly = calendar.date(from: springEarlyComponents) {
            settings.isSpecialSessionDismissedTonight = false
            #expect(settings.isSpecialLanguageAvailable(on: springEarly) == false)
            #expect(settings.isSpecialNightEffectActive(on: springEarly) == false)
        }

        // 3/25 낮 2시 (07:00~19:00: 활성, 야간 글로우 비활성)
        var springDayComponents = DateComponents()
        springDayComponents.year = 2026
        springDayComponents.month = 3
        springDayComponents.day = 25
        springDayComponents.hour = 14
        if let springDay = calendar.date(from: springDayComponents) {
            settings.isSpecialSessionDismissedTonight = false
            #expect(settings.isSpecialLanguageAvailable(on: springDay) == true)
            #expect(settings.isSpecialNightEffectActive(on: springDay) == false)
        }

        // 3/25 밤 9시 (19:00~익일 07:00: 활성 + 야간 글로우 활성)
        var springNightComponents = DateComponents()
        springNightComponents.year = 2026
        springNightComponents.month = 3
        springNightComponents.day = 25
        springNightComponents.hour = 21
        if let springNight = calendar.date(from: springNightComponents) {
            settings.isSpecialSessionDismissedTonight = false
            #expect(settings.isSpecialLanguageAvailable(on: springNight) == true)
            #expect(settings.isSpecialNightEffectActive(on: springNight) == true)

            // 세션 리셋 시 비활성화 검증
            settings.resetSpecialSession()
            #expect(settings.isSpecialSessionDismissedTonight == true)
            #expect(settings.isSpecialLanguageAvailable(on: springNight) == false)
            settings.isSpecialSessionDismissedTonight = false
        }

        // 3/26 새벽 5시 (익일 07:00 전까지 유지) 및 아침 7시 정각 (자동 만료 및 기본 언어 복귀)
        var nextEarlyComponents = DateComponents()
        nextEarlyComponents.year = 2026
        nextEarlyComponents.month = 3
        nextEarlyComponents.day = 26
        nextEarlyComponents.hour = 5
        if let nextEarly = calendar.date(from: nextEarlyComponents) {
            #expect(settings.isSpecialLanguageAvailable(on: nextEarly) == true)
            #expect(settings.isSpecialNightEffectActive(on: nextEarly) == true)
        }

        var nextMorningComponents = DateComponents()
        nextMorningComponents.year = 2026
        nextMorningComponents.month = 3
        nextMorningComponents.day = 26
        nextMorningComponents.hour = 7
        if let nextMorning = calendar.date(from: nextMorningComponents) {
            #expect(settings.isSpecialLanguageAvailable(on: nextMorning) == false)
            settings.language = .sindarin
            settings.checkSpecialExpiration(on: nextMorning)
            #expect(settings.language == .system)
        }

        // 9/22 낮 12시 (07:00~19:00: 활성, 야간 글로우 비활성)
        var hobbitDayComponents = DateComponents()
        hobbitDayComponents.year = 2026
        hobbitDayComponents.month = 9
        hobbitDayComponents.day = 22
        hobbitDayComponents.hour = 12
        if let hobbitDay = calendar.date(from: hobbitDayComponents) {
            #expect(settings.isSpecialLanguageAvailable(on: hobbitDay) == true)
            #expect(settings.isSpecialNightEffectActive(on: hobbitDay) == false)
        }

        // 7. 일반 날짜 (이벤트 미지정일) 비활성화 및 키워드 트리거 검증
        var normalNightComponents = DateComponents()
        normalNightComponents.year = 2026
        normalNightComponents.month = 5
        normalNightComponents.day = 10
        normalNightComponents.hour = 21
        if let normalNight = calendar.date(from: normalNightComponents) {
            #expect(settings.isSpecialLanguageAvailable(on: normalNight) == false)

            // 8. 일반 날짜에서 일정/미리알림 키워드 트리거 및 세션 해제 복구 검증
            let prevCal = settings.hasSpecialCalendarKeyword
            let prevRem = settings.hasSpecialReminderKeyword
            let prevDismissed = settings.isSpecialSessionDismissedTonight
            let prevLang = settings.language
            defer {
                settings.hasSpecialCalendarKeyword = prevCal
                settings.hasSpecialReminderKeyword = prevRem
                settings.isSpecialSessionDismissedTonight = prevDismissed
                settings.language = prevLang
            }
            settings.hasSpecialReminderKeyword = true
            #expect(settings.isSpecialLanguageAvailable(on: normalNight) == true)
            #expect(settings.isSpecialNightEffectActive(on: normalNight) == true)
            settings.resetSpecialSession()
            #expect(settings.isSpecialLanguageAvailable(on: normalNight) == false)
        }

        // SpecialEventManager cross-year dateRange 스케줄 판정 검증
        let crossYearWindow = SpecialEventScheduleWindow.dateRange(startMonth: 12, startDay: 25, endMonth: 1, endDay: 5)
        var dec26 = DateComponents(); dec26.year = 2026; dec26.month = 12; dec26.day = 26
        var jan3 = DateComponents(); jan3.year = 2027; jan3.month = 1; jan3.day = 3
        var feb1 = DateComponents(); feb1.year = 2027; feb1.month = 2; feb1.day = 1
        if let d1 = calendar.date(from: dec26), let d2 = calendar.date(from: jan3), let d3 = calendar.date(from: feb1) {
            #expect(crossYearWindow.isActive(at: d1, calendar: calendar) == true)
            #expect(crossYearWindow.isActive(at: d2, calendar: calendar) == true)
            #expect(crossYearWindow.isActive(at: d3, calendar: calendar) == false)
        }

        // 특수 색상 토큰 및 언어별 펫 의성어 해석 검증
        #expect(AppSettings.specialGoldPrimary != Color.clear)
        #expect(AppSettings.specialGoldText != Color.clear)
        #expect(AppSettings.specialGlowOrange != Color.clear)
        #expect(settings.enableURLScheme == true)
        #expect(!L10n.tr(.urlSchemeEnableLabel, lang: .ko).isEmpty)
        #expect(!L10n.tr(.urlSchemePopoverTitle, lang: .en).isEmpty)
        #expect(PetSpeechBubbleEvaluator.resolvePetSound(petType: .calicoCat, language: .ko) == L10n.tr(.petSoundCat, lang: .ko))
        #expect(PetSpeechBubbleEvaluator.resolvePetSound(petType: .calicoCat, language: .en) == L10n.tr(.petSoundCat, lang: .en))
        #expect(PetSpeechBubbleEvaluator.resolvePetSound(petType: .calicoCat, language: .sindarin) == L10n.tr(.petSoundCat, lang: .sindarin))

        // SpecialEventManager 이벤트 묶음(Bundle) 구조 및 넛지 시리즈 공유 스냅샷 검증
        let eventManager = SpecialEventManager.shared
        #expect(eventManager.registeredEvents.count == 1)
        #expect(eventManager.registeredEvents.first?.id == "special_event_1")
        #expect(eventManager.registeredEvents.first?.schedules.count == 3)

        // 넛지 시리즈 공유 상태 스냅샷 및 Codable 인코딩 검증
        let snapshot = eventManager.createSharedSnapshot(
            at: Date(),
            isSpecialSessionUnlocked: true,
            isSessionDismissed: false
        )
        #expect(snapshot.isSpecialSessionUnlocked == true)
        let encodedData = try? JSONEncoder().encode(snapshot)
        #expect(encodedData != nil)
        if let data = encodedData {
            let decoded = try? JSONDecoder().decode(NudgeSeriesSharedEventState.self, from: data)
            #expect(decoded == snapshot)
        }

        #expect(L10n.tr(.specialSessionRevealedToast, lang: .sindarin) == "Mellon! Lam Edhellen ad-thîla mi dhu.")
    }
}

// MARK: - 2. 앱 전역 설정 및 색상 유틸리티 단위 테스트
@Suite("AppSettings Tests")
struct AppSettingsTests {
    @Test("앱 환경설정 기본값 정합성 검증")
    func testDefaultSettings() {
        let settings = AppSettings.shared
        #expect(settings.startHour >= 0 && settings.startHour < 24)
        #expect(settings.endHour >= 0 && settings.endHour <= 24)
        #expect(settings.barWidth >= 1.0 && settings.barWidth <= 10.0)
        #expect(settings.hoverWidth >= settings.barWidth)
        #expect(settings.preEventAlertMinutes >= 5 && settings.preEventAlertMinutes <= 20)
        #expect(settings.enableReminderMarkerGlow == true)
        #expect(settings.clearPastReminderMarkers == true)
    }

    @Test("테마 다크모드 판별 검증")
    func testEventCardTheme() {
        #expect(EventCardTheme.dark.isDark(for: .light) == true)
        #expect(EventCardTheme.dark.isDark(for: .dark) == true)
        #expect(EventCardTheme.light.isDark(for: .light) == false)
        #expect(EventCardTheme.light.isDark(for: .dark) == false)
        #expect(EventCardTheme.adaptive.isDark(for: .dark) == true)
        #expect(EventCardTheme.adaptive.isDark(for: .light) == false)
    }

    @Test("펫 일시 숨김(스누즈) 토글 및 상태 정합성 검증")
    func testPetSnooze() {
        let settings = AppSettings.shared
        #expect(settings.enablePetSnooze == true)
        #expect(settings.petSnoozeDurationMinutes >= 5)

        // 초기 상태: 스누즈 비활성
        settings.snoozeUntil = nil
        #expect(settings.isPetSnoozed == false)
        #expect(settings.remainingSnoozeMinutes == 0)
        #expect(settings.remainingSnoozeRatio == 0.0)

        // 스누즈 발동
        settings.togglePetSnooze()
        #expect(settings.isPetSnoozed == true)
        #expect(settings.remainingSnoozeMinutes > 0)
        #expect(settings.remainingSnoozeRatio > 0.0)

        // 재토글 시 복귀
        settings.togglePetSnooze()
        #expect(settings.isPetSnoozed == false)
        #expect(settings.snoozeUntil == nil)

        // 만료 체크 메서드 검증
        settings.snoozeUntil = Date().addingTimeInterval(-10) // 과거 시점
        #expect(settings.isPetSnoozed == false)
        settings.checkSnoozeExpiration()
        #expect(settings.snoozeUntil == nil)
    }

    @Test("펫 스누즈 테마 색상 토큰 및 HEX 변환 검증")
    func testPetSnoozeAccentColorAndHex() {
        // 다크 모드: 고시인성 스카이블루 토큰 (ADR-58)
        let darkColor = AppSettings.petSnoozeAccentColor(isDark: true)
        #expect(darkColor.toHex() != nil)

        // 라이트 모드: 고대비 딥 로열블루 토큰 (ADR-58)
        let lightColor = AppSettings.petSnoozeAccentColor(isDark: false)
        #expect(lightColor.toHex() != nil)

        // Color(hex:) 파싱 및 toHex() 상호 변환 검증
        let hexColor = Color(hex: "#FF5733")
        #expect(hexColor != nil)
        let convertedHex = hexColor?.toHex()
        #expect(convertedHex?.uppercased() == "#FF5733")

        // 잘못된 HEX 문자열 방어
        #expect(Color(hex: "invalid") == nil)
        #expect(Color(hex: "#123") == nil)

        // 명암비 자동 보정(adjustedForContrast) 검증
        let baseColor = Color.blue
        let darkAdjusted = baseColor.adjustedForContrast(isDark: true)
        let lightAdjusted = baseColor.adjustedForContrast(isDark: false)
        #expect(darkAdjusted.toHex() != nil)
        #expect(lightAdjusted.toHex() != nil)
    }

    @Test("타임라인 시작 및 종료 시각 계산 검증")
    func testTimelineDateRangeCalculation() {
        let settings = AppSettings.shared
        let today = Date()

        let start = settings.startDate(for: today)
        let end = settings.endDate(for: today)

        #expect(end > start)
        let diffHours = end.timeIntervalSince(start) / 3600.0
        #expect(diffHours >= 1.0)
    }

    @Test("지도 검색 URL 쿼리 파라미터 안전 이스케이프 검증")
    func testMapSearchURLSafeEncoding() {
        let location = "강남역 & 역삼역 = 테헤란로?"
        let url = PreferredMapService.google.url(for: location)
        #expect(url != nil)
        let urlString = url!.absoluteString
        #expect(urlString.contains("%26"))
        #expect(urlString.contains("%3D"))
        #expect(urlString.contains("%3F"))
        #expect(!urlString.contains("& 역삼역"))
    }

    @Test("커스텀 펫 FPS 범위 클램핑 및 비정상 입력 방어 검증")
    func testCustomPetFPSClamping() {
        let petLow = CustomPet(name: "테스트", fps: -10.0, frameCount: 5)
        #expect(petLow.fps == 8.0)

        let petHigh = CustomPet(name: "테스트", fps: 120.0, frameCount: 5)
        #expect(petHigh.fps == 60.0)

        let petNormal = CustomPet(name: "테스트", fps: 12.0, frameCount: 5)
        #expect(petNormal.fps == 12.0)

        let petInf = CustomPet(name: "테스트", fps: Double.infinity, frameCount: 5)
        #expect(petInf.fps == 8.0)
    }
}

// MARK: - 3. 캘린더 일정 모델 및 세그먼트 슬라이싱 단위 테스트
@Suite("CalendarEvent Model Tests")
struct CalendarEventModelTests {
    @Test("이벤트 시간 범위 및 기본값 검증")
    func testEventModelInitialization() {
        let start = Date()
        let end = start.addingTimeInterval(3600)
        let event = CalendarEvent(
            id: "test-event-1",
            rawTitle: "스프린트 리뷰 미팅",
            startDate: start,
            endDate: end,
            isAllDay: false,
            calendarTitle: "업무",
            defaultColor: .blue
        )

        #expect(event.id == "test-event-1")
        #expect(event.title(lang: .ko) == "스프린트 리뷰 미팅")
        #expect(event.startDate == start)
        #expect(event.endDate == end)
        #expect(event.isAllDay == false)
        #expect(event.calendarTitle == "업무")
    }

    @Test("종일 일정 모델 및 시간 범위 포맷 검증")
    func testAllDayEventModel() {
        let today = Date()
        let allDayEvent = CalendarEvent(
            id: "all-day-1",
            rawTitle: "삼일절",
            startDate: today,
            endDate: today,
            isAllDay: true,
            calendarTitle: "대한민국 공휴일",
            defaultColor: .red
        )

        #expect(allDayEvent.isAllDay == true)
        #expect(allDayEvent.formattedTimeRange(lang: .ko) == "하루 종일")
        #expect(allDayEvent.formattedTimeRange(lang: .en) == "All Day")
    }

    @Test("단일 일정의 타임라인 단일 세그먼트 생성 검증")
    func testBuildSegmentsSingleEvent() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let dayStart = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today)!
        let dayEnd = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: today)!

        let evStart = calendar.date(bySettingHour: 10, minute: 0, second: 0, of: today)!
        let evEnd = calendar.date(bySettingHour: 11, minute: 0, second: 0, of: today)!
        let event = CalendarEvent(id: "single-1", rawTitle: "단일 미팅", startDate: evStart, endDate: evEnd)

        let segments = CalendarEvent.buildSegments(from: [event], dayStart: dayStart, dayEnd: dayEnd)
        #expect(segments.count == 1)
        #expect(segments.first?.start == evStart)
        #expect(segments.first?.end == evEnd)
        #expect(segments.first?.events.count == 1)
        #expect(segments.first?.events.first?.id == "single-1")
        #expect(segments.first?.isOverlap == false)
    }

    @Test("2개 중첩 일정의 3단계 슬라이스 분할 검증")
    func testBuildSegmentsOverlappingEvents() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let dayStart = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today)!
        let dayEnd = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: today)!

        // 일정 A: 10:00 ~ 11:30
        let aStart = calendar.date(bySettingHour: 10, minute: 0, second: 0, of: today)!
        let aEnd = calendar.date(bySettingHour: 11, minute: 30, second: 0, of: today)!
        let eventA = CalendarEvent(id: "ev-A", rawTitle: "일정 A", startDate: aStart, endDate: aEnd)

        // 일정 B: 11:00 ~ 12:00 (11:00~11:30 구간 중첩)
        let bStart = calendar.date(bySettingHour: 11, minute: 0, second: 0, of: today)!
        let bEnd = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: today)!
        let eventB = CalendarEvent(id: "ev-B", rawTitle: "일정 B", startDate: bStart, endDate: bEnd)

        let segments = CalendarEvent.buildSegments(from: [eventA, eventB], dayStart: dayStart, dayEnd: dayEnd)
        // 3개 슬라이스로 정확히 분할되어야 함: [10:00~11:00 (A)], [11:00~11:30 (A+B)], [11:30~12:00 (B)]
        #expect(segments.count == 3)

        // 1구간: 일정 A 단독
        #expect(segments[0].start == aStart)
        #expect(segments[0].end == bStart)
        #expect(segments[0].events.count == 1)
        #expect(segments[0].events.first?.id == "ev-A")
        #expect(segments[0].isOverlap == false)

        // 2구간: 일정 A + B 중첩
        #expect(segments[1].start == bStart)
        #expect(segments[1].end == aEnd)
        #expect(segments[1].events.count == 2)
        #expect(segments[1].isOverlap == true)

        // 3구간: 일정 B 단독
        #expect(segments[2].start == aEnd)
        #expect(segments[2].end == bEnd)
        #expect(segments[2].events.count == 1)
        #expect(segments[2].events.first?.id == "ev-B")
        #expect(segments[2].isOverlap == false)
    }

    @Test("종일 일정 및 표시 범위 외 일정의 세그먼트 제외 필터링 검증")
    func testBuildSegmentsFiltersAllDayAndOutOfRange() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let dayStart = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today)!
        let dayEnd = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: today)!

        // 종일 일정
        let allDay = CalendarEvent(id: "allday-1", rawTitle: "휴가", startDate: today, endDate: today, isAllDay: true)

        // 범위 이전 일정 (07:00 ~ 08:30)
        let pastStart = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: today)!
        let pastEnd = calendar.date(bySettingHour: 8, minute: 30, second: 0, of: today)!
        let pastEvent = CalendarEvent(id: "past-1", rawTitle: "조찬", startDate: pastStart, endDate: pastEnd)

        // 범위 이후 일정 (19:00 ~ 20:00)
        let futureStart = calendar.date(bySettingHour: 19, minute: 0, second: 0, of: today)!
        let futureEnd = calendar.date(bySettingHour: 20, minute: 0, second: 0, of: today)!
        let futureEvent = CalendarEvent(id: "future-1", rawTitle: "야근", startDate: futureStart, endDate: futureEnd)

        let segments = CalendarEvent.buildSegments(from: [allDay, pastEvent, futureEvent], dayStart: dayStart, dayEnd: dayEnd)
        #expect(segments.isEmpty)
    }
}

@Suite("Version Comparison Tests")
struct VersionComparisonTests {
    @Test("최신 버전 판별 로직 검증")
    func testIsNewerVersion() {
        // 더 높은 마이너 버전
        #expect(UpdateService.isNewerVersion(latest: "0.4", current: "0.3", currentBuild: "275") == true)
        // 동일 버전 동일 빌드
        #expect(UpdateService.isNewerVersion(latest: "0.3", current: "0.3", currentBuild: "275") == false)
        // 동일 메이저/마이너지만 더 높은 패치/빌드
        #expect(UpdateService.isNewerVersion(latest: "0.3.276", current: "0.3", currentBuild: "275") == true)
        // 이전 버전
        #expect(UpdateService.isNewerVersion(latest: "0.2.9", current: "0.3", currentBuild: "275") == false)
        // 더 높은 메이저 버전
        #expect(UpdateService.isNewerVersion(latest: "1.0.0", current: "0.3", currentBuild: "275") == true)
    }

    @Test("ReleaseInfo ZIP Asset 식별 검증")
    func testReleaseInfoZipAsset() {
        let releaseWithZip = UpdateService.ReleaseInfo(
            version: "0.4.0",
            url: URL(string: "https://github.com/rareram/NudgeLine/releases/tag/v0.4.0")!,
            zipURL: URL(string: "https://github.com/rareram/NudgeLine/releases/download/v0.4.0/NudgeLine.zip")!
        )
        #expect(releaseWithZip.version == "0.4.0")
        #expect(releaseWithZip.zipURL != nil)
        #expect(releaseWithZip.zipURL?.pathExtension == "zip")

        let releaseWithoutZip = UpdateService.ReleaseInfo(
            version: "0.4.0",
            url: URL(string: "https://github.com/rareram/NudgeLine/releases/tag/v0.4.0")!
        )
        #expect(releaseWithoutZip.zipURL == nil)
        #expect(releaseWithoutZip.releaseNotes == nil)

        let releaseWithNotes = UpdateService.ReleaseInfo(
            version: "0.4.500",
            url: URL(string: "https://github.com/rareram/NudgeLine/releases/tag/v0.4.500")!,
            zipURL: URL(string: "https://github.com/rareram/NudgeLine/releases/download/v0.4.500/NudgeLine.zip")!,
            releaseNotes: "• 신규 기능 추가"
        )
        #expect(releaseWithNotes.releaseNotes == "• 신규 기능 추가")
    }

    @Test("버전 비교 엣지 케이스 및 세 자릿수 빌드 정밀 판별 검증")
    func testIsNewerVersionEdgeCases() {
        // 빌드 번호가 주어졌을 때의 패치 비교
        #expect(UpdateService.isNewerVersion(latest: "0.4.500", current: "0.4", currentBuild: "425") == true)
        #expect(UpdateService.isNewerVersion(latest: "0.4.425", current: "0.4", currentBuild: "425") == false)
        #expect(UpdateService.isNewerVersion(latest: "0.4.424", current: "0.4", currentBuild: "425") == false)

        // 자릿수가 다른 동일 프리픽스 버전 비교
        #expect(UpdateService.isNewerVersion(latest: "0.4.0", current: "0.4", currentBuild: "") == false)
        #expect(UpdateService.isNewerVersion(latest: "0.4.0.1", current: "0.4.0", currentBuild: "") == true)

        // 비정상/빈 문자열 입력 방어
        #expect(UpdateService.isNewerVersion(latest: "", current: "0.4", currentBuild: "425") == false)
        #expect(UpdateService.isNewerVersion(latest: "invalid", current: "0.4", currentBuild: "425") == false)
        #expect(UpdateService.isNewerVersion(latest: "0.5.alpha", current: "0.4", currentBuild: "425") == true)
    }

    @Test("업데이터 다운로드 호스트 화이트리스트 검증")
    func testUpdateHostValidation() {
        #expect(UpdateService.isTrustedDownloadHost(URL(string: "https://github.com/rareram/NudgeLine/releases/download/v0.4/NudgeLine.zip")!) == true)
        #expect(UpdateService.isTrustedDownloadHost(URL(string: "https://objects.githubusercontent.com/github-production-release-asset-2e65be/123/NudgeLine.zip")!) == true)
        #expect(UpdateService.isTrustedDownloadHost(URL(string: "https://release-assets.githubusercontent.com/123/NudgeLine.zip")!) == true)
        // 사용자 임의 콘텐츠 호스트 차단 검증
        #expect(UpdateService.isTrustedDownloadHost(URL(string: "https://raw.githubusercontent.com/user/repo/main/malicious.zip")!) == false)
        #expect(UpdateService.isTrustedDownloadHost(URL(string: "https://gist.githubusercontent.com/user/123/malicious.zip")!) == false)
        #expect(UpdateService.isTrustedDownloadHost(URL(string: "https://malicious-site.com/NudgeLine.zip")!) == false)
        #expect(UpdateService.isTrustedDownloadHost(URL(string: "https://github.com.attacker.com/NudgeLine.zip")!) == false)
        #expect(UpdateService.isTrustedDownloadHost(URL(string: "https://evilgithub.com/NudgeLine.zip")!) == false)
    }

    @Test("릴리스 노트 언어별 섹션 추출(신규 헤더 및 레거시 태그 호환) 검증")
    func testLocalizedReleaseNotesSlicing() {
        let modernNotes = """
        ### What's New
        - Pet Speech Bubbles

        ### 주요 변경 사항
        - 펫 말풍선 알림
        """
        #expect(UpdateService.localizedReleaseNotes(modernNotes, isKorean: true) == "- 펫 말풍선 알림")
        #expect(UpdateService.localizedReleaseNotes(modernNotes, isKorean: false) == "- Pet Speech Bubbles")

        let legacyNotes = """
        ### [ko]
        • 한글 변경 사항

        ### [en]
        • English changes
        """
        #expect(UpdateService.localizedReleaseNotes(legacyNotes, isKorean: true) == "• 한글 변경 사항")
        #expect(UpdateService.localizedReleaseNotes(legacyNotes, isKorean: false) == "• English changes")

        // 중복 커밋 제목이나 H2 헤더가 섞여도 첫 번째 대상 섹션만 깔끔하게 추출
        let duplicatedNotes = """
        feat: sample release

        ## What's New
        - First English item

        ## 주요 변경 사항
        - 첫 번째 한글 항목
        feat: sample release

        ## What's New
        - First English item
        """
        #expect(UpdateService.localizedReleaseNotes(duplicatedNotes, isKorean: true) == "- 첫 번째 한글 항목")
        #expect(UpdateService.localizedReleaseNotes(duplicatedNotes, isKorean: false) == "- First English item")
    }
}

@Suite("Meeting Integration and Inactive Event Tests")
struct MeetingIntegrationAndInactiveEventTests {
    @Test("SafeLinks 및 Google Redirect 언래핑과 피싱 방어 검증")
    func testSafeLinksAndRedirectUnwrapping() {
        // 1. SafeLinks로 감싸진 정상 Microsoft Teams 링크
        let safeTeamsUrl = URL(string: "https://nam01.safelinks.protection.outlook.com/?url=https%3A%2F%2Fteams.microsoft.com%2Fl%2Fmeetup-join%2F19%253ameeting_xyz%40thread.v2%2F0%3Fcontext%3Dabc&data=test")!
        let teamsEvent = CalendarEvent(
            id: "safe-teams-1",
            rawTitle: "팀 주간 회의",
            url: safeTeamsUrl
        )
        #expect(teamsEvent.meetingInfo != nil)
        #expect(teamsEvent.meetingInfo?.platform == .teams)
        #expect(teamsEvent.meetingInfo?.url.host == "teams.microsoft.com")
        #expect(teamsEvent.meetingInfo?.url.absoluteString.contains("19%3ameeting_xyz@thread.v2") == true)

        // 2. SafeLinks로 감싸진 악성 피싱 도메인 (피싱 방어 화이트리스트 차단 검증)
        let phishingUrl = URL(string: "https://nam01.safelinks.protection.outlook.com/?url=https%3A%2F%2Fevil-phishing-site.com%2Flogin-teams&data=fake")!
        let phishingEvent = CalendarEvent(
            id: "phishing-1",
            rawTitle: "긴급 계정 확인",
            url: phishingUrl
        )
        #expect(phishingEvent.meetingInfo != nil)
        #expect(phishingEvent.meetingInfo?.platform == .unverified) // 클릭 차단 배지

        // 3. Google Redirect로 감싸진 Zoom 회의 링크
        let googleZoomUrl = URL(string: "https://www.google.com/url?q=https%3A%2F%2Fzoom.us%2Fj%2F123456789%3Fpwd%3Dmysecretpwd&source=calendar")!
        let zoomEvent = CalendarEvent(
            id: "google-zoom-1",
            rawTitle: "외부 파트너 미팅",
            url: googleZoomUrl
        )
        #expect(zoomEvent.meetingInfo != nil)
        #expect(zoomEvent.meetingInfo?.platform == .zoom)
        #expect(zoomEvent.meetingInfo?.url.host == "zoom.us")

        // 4. 미인증 외부 링크의 .unverified 플랫폼 격리 검증
        let unverifiedEvent = CalendarEvent(
            id: "unverified-1",
            rawTitle: "외부 참고 링크",
            url: URL(string: "https://unknown-external-domain.com/portal/login")!
        )
        #expect(unverifiedEvent.meetingInfo != nil)
        #expect(unverifiedEvent.meetingInfo?.platform == .unverified)

        // 5. Zoom pwd의 %/+ 문자 보존 및 Google 국가 도메인(google.co.kr) 리디렉터 언래핑 검증
        let zoomPwdEvent = CalendarEvent(
            id: "zoom-pwd-special",
            rawTitle: "특수문자 비밀번호 Zoom",
            notes: "Join: https://zoom.us/j/123456789?pwd=ab%2Bcd+ef"
        )
        #expect(zoomPwdEvent.meetingInfo?.platform == .zoom)
        #expect(zoomPwdEvent.meetingInfo?.url.absoluteString.hasSuffix("pwd=ab%2Bcd+ef") == true)

        let googleKrEvent = CalendarEvent(
            id: "google-kr-redirect",
            rawTitle: "구글 코리아 리디렉터",
            notes: "https://www.google.co.kr/url?q=https%3A%2F%2Fmeet.google.com%2Fabc-defg-hij"
        )
        #expect(googleKrEvent.meetingInfo?.platform == .googleMeet)
        #expect(googleKrEvent.meetingInfo?.url.host == "meet.google.com")
    }

    @Test("거절 및 취소 일정 모델 플래그 검증")
    func testDeclinedAndCanceledModel() {
        let normalEvent = CalendarEvent(id: "ev-1", rawTitle: "정상 일정", isDeclined: false, isCanceled: false)
        let declinedEvent = CalendarEvent(id: "ev-2", rawTitle: "거절 일정", isDeclined: true, isCanceled: false)
        let canceledEvent = CalendarEvent(id: "ev-3", rawTitle: "취소 일정", isDeclined: false, isCanceled: true)

        #expect(normalEvent.isCanceledOrDeclined == false)
        #expect(declinedEvent.isCanceledOrDeclined == true)
        #expect(canceledEvent.isCanceledOrDeclined == true)
    }

    @Test("타임라인 세그먼트 isInactive 판별 검증")
    func testTimelineSegmentInactive() {
        let cluster = EventCluster(id: "c-1", start: Date(), end: Date().addingTimeInterval(3600), events: [])
        let declinedEv = CalendarEvent(id: "d-1", isDeclined: true)
        let activeEv = CalendarEvent(id: "a-1", isDeclined: false, isCanceled: false)

        let inactiveSegment = TimelineSegment(id: "seg-1", start: Date(), end: Date().addingTimeInterval(1800), events: [declinedEv], cluster: cluster)
        #expect(inactiveSegment.isInactive == true)

        let activeSegment = TimelineSegment(id: "seg-2", start: Date(), end: Date().addingTimeInterval(1800), events: [declinedEv, activeEv], cluster: cluster)
        #expect(activeSegment.isInactive == false)
    }

    @Test("MeetingAppLauncher 네이티브 URL 스킴 변환 검증")
    func testMeetingAppLauncherSchemes() {
        // Teams
        let teamsInfo = MeetingInfo(platform: .teams, url: URL(string: "https://teams.microsoft.com/l/meetup-join/123")!)
        let nativeTeams = MeetingAppLauncher.nativeSchemeUrl(for: teamsInfo)
        #expect(nativeTeams?.scheme == "msteams")

        // Zoom
        let zoomInfo = MeetingInfo(platform: .zoom, url: URL(string: "https://zoom.us/j/987654321?pwd=abc")!)
        let nativeZoom = MeetingAppLauncher.nativeSchemeUrl(for: zoomInfo)
        #expect(nativeZoom?.scheme == "zoommtg")
        #expect(nativeZoom?.absoluteString.contains("join?confno=987654321") == true)

        // Webex
        let webexInfo = MeetingInfo(platform: .webex, url: URL(string: "https://company.webex.com/meet/room")!)
        let nativeWebex = MeetingAppLauncher.nativeSchemeUrl(for: webexInfo)
        #expect(nativeWebex?.scheme == "webex")

        // Discord
        let discordInfo = MeetingInfo(platform: .discord, url: URL(string: "https://discord.gg/invite123")!)
        let nativeDiscord = MeetingAppLauncher.nativeSchemeUrl(for: discordInfo)
        #expect(nativeDiscord?.scheme == "discord")

        // FaceTime
        let faceTimeInfo = MeetingInfo(platform: .faceTime, url: URL(string: "facetime://user@example.com")!)
        let nativeFaceTime = MeetingAppLauncher.nativeSchemeUrl(for: faceTimeInfo)
        #expect(nativeFaceTime?.scheme == "facetime")
    }

    @Test("FaceTime 미팅 링크 및 네이티브 스킴 추출 검증")
    func testFaceTimeLinkDetection() {
        // 1. Apple FaceTime 웹 통화 링크 (iOS 15 / macOS Monterey 이후)
        let webEvent = CalendarEvent(
            id: "ft-web-1",
            rawTitle: "디자인 리뷰 미팅",
            url: URL(string: "https://facetime.apple.com/join#v=1&p=abcdef123456&k=xyz")!
        )
        #expect(webEvent.meetingInfo != nil)
        #expect(webEvent.meetingInfo?.platform == .faceTime)
        #expect(webEvent.meetingInfo?.url.host == "facetime.apple.com")

        // 2. FaceTime 네이티브 URL 스킴 (메모/위치 필드에 포함된 경우)
        let schemeEvent = CalendarEvent(
            id: "ft-scheme-1",
            rawTitle: "팀장님 면담",
            notes: "회의 링크: facetime://test@apple.com"
        )
        #expect(schemeEvent.meetingInfo != nil)
        #expect(schemeEvent.meetingInfo?.platform == .faceTime)
        #expect(schemeEvent.meetingInfo?.url.scheme == "facetime")
    }

    @Test("PreferredMapService 지도 검색 URL 생성 및 순서 검증")
    func testPreferredMapServiceURLs() {
        // 0. 케이스 순서 검증: Apple, Google, OpenStreetMap, 네이버, 카카오
        #expect(PreferredMapService.allCases == [.apple, .google, .openStreetMap, .naver, .kakao])
        #expect(PreferredMapService.availableCases(for: .ko) == [.apple, .google, .openStreetMap, .naver, .kakao])
        #expect(PreferredMapService.availableCases(for: .en) == [.apple, .google, .openStreetMap])

        let location = "서울특별시 강남구 테헤란로 152"

        // 1. Apple 지도 (maps:// 스킴)
        let appleUrl = PreferredMapService.apple.url(for: location)
        #expect(appleUrl != nil)
        #expect(appleUrl?.scheme == "maps")
        #expect(appleUrl?.query?.contains("q=") == true)

        // 2. Google 지도
        let googleUrl = PreferredMapService.google.url(for: location)
        #expect(googleUrl != nil)
        #expect(googleUrl?.host == "www.google.com")
        #expect(googleUrl?.path == "/maps/search")
        #expect(googleUrl?.query?.contains("api=1") == true)

        // 3. OpenStreetMap
        let osmUrl = PreferredMapService.openStreetMap.url(for: location)
        #expect(osmUrl != nil)
        #expect(osmUrl?.host == "www.openstreetmap.org")
        #expect(osmUrl?.path == "/search")
        #expect(osmUrl?.query?.contains("query=") == true)

        // 4. 네이버 지도
        let naverUrl = PreferredMapService.naver.url(for: location)
        #expect(naverUrl != nil)
        #expect(naverUrl?.host == "map.naver.com")
        #expect(naverUrl?.absoluteString.contains("/v5/search/") == true)

        // 5. 카카오맵
        let kakaoUrl = PreferredMapService.kakao.url(for: location)
        #expect(kakaoUrl != nil)
        #expect(kakaoUrl?.host == "map.kakao.com")
        #expect(kakaoUrl?.absoluteString.contains("/link/search/") == true)

        // 5. 빈 문자열 처리
        #expect(PreferredMapService.apple.url(for: "") == nil)
        #expect(PreferredMapService.naver.url(for: "   ") == nil)

        // 6. 슬래시 및 쿼리 파라미터 구분자 이스케이프 검증
        let complexLocation = "서울시 강남구 123/45 & 2?test=1"
        let naverComplex = PreferredMapService.naver.url(for: complexLocation)
        #expect(naverComplex != nil)
        #expect(naverComplex?.absoluteString.contains("%2F") == true)
        #expect(naverComplex?.absoluteString.contains("%26") == true)
        #expect(naverComplex?.absoluteString.contains("%3F") == true)
    }
}

@Suite("WebLink and Seminar URL Extraction Tests")
struct WebLinkExtractionTests {
    @Test("Apple 캘린더 URL 필드 우선 추출 검증")
    func testAppleCalendarExplicitUrl() {
        let event = CalendarEvent(
            id: "apple-url-1",
            rawTitle: "AWS 이노베이션 세미나",
            url: URL(string: "https://aws.amazon.com/ko/events/summit")!
        )
        #expect(event.webLink != nil)
        #expect(event.webLink?.displayHost == "aws.amazon.com")
        #expect(event.webLink?.url.absoluteString == "https://aws.amazon.com/ko/events/summit")
    }

    @Test("구글 캘린더 본문(notes) 내 일반 웹 링크 추출 검증")
    func testGoogleCalendarNotesUrlExtraction() {
        let event = CalendarEvent(
            id: "google-notes-1",
            rawTitle: "기획안 싱크",
            notes: "사전 검토 부탁드립니다:\nhttps://notion.so/my-team-workspace/page-1234\n감사합니다."
        )
        #expect(event.webLink != nil)
        #expect(event.webLink?.displayHost == "notion.so")
        #expect(event.webLink?.url.absoluteString.contains("notion.so/my-team-workspace") == true)
    }

    @Test("본문 내 화상회의 링크와 일반 참고 링크 공존 시 분리 검증")
    func testMeetingAndWebLinkCoexistence() {
        let notesText = """
        팀 주간 회의입니다.
        화상 회의 참가: https://meet.google.com/abc-defg-hij
        참고 피그마: https://www.figma.com/file/abcdef/Design-System?node-id=0%3A1
        """
        let event = CalendarEvent(
            id: "coexist-1",
            rawTitle: "프로덕트 디자인 리뷰",
            notes: notesText
        )
        // 1. 화상회의 버튼은 Google Meet으로 분리
        #expect(event.meetingInfo != nil)
        #expect(event.meetingInfo?.platform == .googleMeet)
        #expect(event.meetingInfo?.url.host == "meet.google.com")

        // 2. 웹 링크는 Figma로 분리 (www. 접두사 제거)
        #expect(event.webLink != nil)
        #expect(event.webLink?.displayHost == "figma.com")
        #expect(event.webLink?.url.absoluteString.contains("figma.com/file/abcdef") == true)
    }

    @Test("엔터프라이즈 SafeLinks 래핑 URL의 실제 타깃 호스트 표시 및 원본 보존 검증")
    func testEnterpriseSafeLinksWebLink() {
        let safeUrl = URL(string: "https://nam01.safelinks.protection.outlook.com/?url=https%3A%2F%2Faws.amazon.com%2Fevents%2Fcloud-day&data=corp-safe-data")!
        let event = CalendarEvent(
            id: "safelinks-web-1",
            rawTitle: "클라우드 데이 기조연설",
            url: safeUrl
        )
        #expect(event.webLink != nil)
        #expect(event.webLink?.displayHost == "aws.amazon.com")
        #expect(event.webLink?.url == safeUrl)
    }

    @Test("구글 캘린더 시스템 자동 링크 필터링 검증")
    func testSystemCalendarUrlExclusion() {
        let event = CalendarEvent(
            id: "system-url-1",
            rawTitle: "사내 티타임",
            notes: "캘린더 상세 정보 보기: https://calendar.google.com/calendar/event?eid=abcdef"
        )
        // calendar.google.com은 시스템 링크이므로 일반 웹 링크로 표출되지 않음
        #expect(event.webLink == nil)
    }

    @Test("화상회의 링크만 URL 필드에 있는 경우 중복 제외 검증")
    func testMeetingUrlDeduplication() {
        let zoomUrl = URL(string: "https://zoom.us/j/987654321")!
        let event = CalendarEvent(
            id: "zoom-only-1",
            rawTitle: "화상 인터뷰",
            url: zoomUrl
        )
        #expect(event.meetingInfo != nil)
        #expect(event.meetingInfo?.platform == .zoom)
        // 하단 줌 버튼이 생기므로 상단 웹 링크로는 중복 노출되지 않음
        #expect(event.webLink == nil)
    }

    @Test("웹 링크 끝단 문장부호 정제 및 위험 스킴 방어 검증")
    func testWebLinkPunctuationTrimmingAndSafety() {
        // 문장 끝 괄호 및 마침표가 붙은 웹 링크
        let eventWithPunctuation = CalendarEvent(
            id: "punct-1",
            rawTitle: "문서 공유",
            notes: "참고 문서 확인 부탁드립니다: (https://github.com/rareram/NudgeLine)."
        )
        #expect(eventWithPunctuation.webLink != nil)
        #expect(eventWithPunctuation.webLink?.displayHost == "github.com")
        #expect(eventWithPunctuation.webLink?.url.absoluteString == "https://github.com/rareram/NudgeLine")

        // 위험한 자바스크립트 스킴 삽입 시도 방어
        let unsafeEvent = CalendarEvent(
            id: "unsafe-1",
            rawTitle: "보안 테스트",
            notes: "클릭하세요: javascript:alert('xss')"
        )
        #expect(unsafeEvent.webLink == nil)
    }
}

// MARK: - 본문 메모 정제 및 보일러플레이트 필터링 검증
@Suite("Notes Sanitization and Display Tests")
struct NotesSanitizationTests {
    @Test("Google Meet 자동 생성 시스템 보일러플레이트만 있는 경우 메모 숨김(nil) 검증")
    func testGoogleMeetBoilerplateFiltering() {
        let rawNotes = """
        -::~:~::~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:::~-
        Do not edit this section of the description.
        This event has a video call.
        Join: https://meet.google.com/abc-defg-hij
        -::~:~::~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:::~-
        """
        let event = CalendarEvent(
            id: "meet-boilerplate-1",
            rawTitle: "스프린트 기획 회의",
            notes: rawNotes
        )
        // 사용자가 작성한 메모가 없으므로 nil을 반환하여 카드에서 완전 숨김 처리됨
        #expect(event.displayNotes == nil)
    }

    @Test("실제 사용자 메모와 Google Meet 보일러플레이트 공존 시 실제 메모만 보존 검증")
    func testUserNotesPreservedWithBoilerplate() {
        let rawNotes = """
        Q4 로드맵 우선순위 산정 및 신규 피처 논의
        준비물: 기획안 문서

        -::~:~::~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:::~-
        Do not edit this section of the description.
        This event has a video call.
        Join: https://meet.google.com/abc-defg-hij
        -::~:~::~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:~:::~-
        """
        let event = CalendarEvent(
            id: "user-notes-1",
            rawTitle: "스프린트 기획 회의",
            notes: rawNotes
        )
        #expect(event.displayNotes != nil)
        #expect(event.displayNotes?.contains("Q4 로드맵 우선순위 산정") == true)
        #expect(event.displayNotes?.contains("준비물: 기획안 문서") == true)
        #expect(event.displayNotes?.contains("-::~") == false)
        #expect(event.displayNotes?.contains("Do not edit") == false)
    }

    @Test("MS Teams 시스템 구분선 및 안내 문구 필터링 검증")
    func testTeamsBoilerplateFiltering() {
        let rawNotes = """
        ________________________________________________________________________________
        Microsoft Teams Need help?
        Join the meeting now: https://teams.microsoft.com/l/meetup-join/12345
        Meeting ID: 293 847 192 012
        Passcode: aBcD12
        ________________________________________________________________________________
        """
        let event = CalendarEvent(
            id: "teams-boilerplate-1",
            rawTitle: "팀 주간 싱크",
            notes: rawNotes
        )
        #expect(event.displayNotes == nil)
    }

    @Test("구글 캘린더 Teams 애드온 주입 시 회의 버튼 정상 감지 및 부가 링크와 안내문구 은폐 검증")
    func testGoogleCalendarTeamsAddonNotes() {
        let rawNotes = """
        Microsoft Teams Meeting 참여
        (https://teams.live.com/meet/9332192349757?p=2go8p171oCTqwlRYZQ&launchAgent=GSuiteAddOn&correlationId=a03e1a2b-7aac-4ceb-97c2-a803b10f38e9

        https://www.google.com/url?q=https://teams.live.com/meetingOptions/meetings/9332192349757/view?localeCode%3Den-US&amp;sa=D&amp;source=calendar&amp;usg=AOvVaw206AkhYZrpX5FfK4OmsXkW

        https://www.google.com/url?q=https://teams.live.com/meet/9332192349757?p%3D2go8p171oCTqwlRYZQ%26launchAgent%3DGSuiteAddOn%26correlationId%3Da03e1a2b-7aac-4ceb-97c2-a803b10f38e9&amp;sa=D&amp;source=calendar&amp;usg=AOvVaw0MGOGtT-NiZ1UZiHxl9lH2

        " target="_blank">웹에서 참가</a><br />

        이 섹션을 수정하지 마시기 바랍니다.)
        """

        let event = CalendarEvent(
            id: "gsuite-teams-1",
            rawTitle: "구글 캘린더 팀즈 회의",
            notes: rawNotes
        )

        // 1. 화상회의 버튼은 정상적으로 Teams 플랫폼으로 감지되어야 함
        #expect(event.meetingInfo != nil)
        #expect(event.meetingInfo?.platform == .teams)
        #expect(event.meetingInfo?.url.host == "teams.live.com")

        // 2. 모임 옵션이나 리디렉션 링크가 엉뚱하게 웹 링크 버튼으로 생성되지 않아야 함
        #expect(event.webLink == nil)

        // 3. 사용자 메모가 없으므로 시스템 안내 문구가 모두 걸러져 displayNotes도 nil이어야 함
        #expect(event.displayNotes == nil)
    }

    @Test("구글 캘린더 Teams 애드온과 사용자 메모 및 참고 링크 공존 시 정상 추출 검증")
    func testGoogleCalendarTeamsAddonWithUserNotesAndLink() {
        let rawNotes = """
        프로젝트 킥오프 회의
        참고 문서: https://notion.so/my-team/kickoff-doc

        Microsoft Teams Meeting 참여
        (https://teams.live.com/meet/9332192349757?p=2go8p171oCTqwlRYZQ&launchAgent=GSuiteAddOn&correlationId=a03e1a2b-7aac-4ceb-97c2-a803b10f38e9

        https://www.google.com/url?q=https://teams.live.com/meetingOptions/meetings/9332192349757/view?localeCode%3Den-US&amp;sa=D&amp;source=calendar&amp;usg=AOvVaw206AkhYZrpX5FfK4OmsXkW

        " target="_blank">웹에서 참가</a><br />

        이 섹션을 수정하지 마시기 바랍니다.)
        """

        let event = CalendarEvent(
            id: "gsuite-teams-coexist-1",
            rawTitle: "프로젝트 킥오프",
            notes: rawNotes
        )

        // 1. 화상회의 버튼은 Teams 정상 감지
        #expect(event.meetingInfo?.platform == .teams)

        // 2. 웹 링크는 노션 정상 추출 (Teams 부가 링크가 아닌 사용자 참고 링크)
        #expect(event.webLink != nil)
        #expect(event.webLink?.displayHost == "notion.so")

        // 3. 본문 메모는 사용자 메모만 보존
        #expect(event.displayNotes != nil)
        #expect(event.displayNotes?.contains("프로젝트 킥오프 회의") == true)
        #expect(event.displayNotes?.contains("이 섹션을 수정하지 마시기 바랍니다") == false)
    }
}

// MARK: - 8. Apple 미리알림 연동 단위 테스트
@Suite("Reminder Integration Tests")
struct ReminderIntegrationTests {
    @Test("미리알림 아이템 모델 및 프로퍼티 검증")
    func testReminderItemProperties() {
        let calendar = Calendar.current
        let today = Date()
        let due = calendar.date(bySettingHour: 14, minute: 30, second: 0, of: today)!
        let reminder = ReminderItem(
            id: "rem-1",
            title: "약 복용",
            dueDate: due,
            listIdentifier: "health",
            listTitle: "건강",
            color: .green,
            notes: "식후 30분",
            priority: 1,
            isCompleted: false
        )

        #expect(reminder.id == "rem-1")
        #expect(reminder.title == "약 복용")
        #expect(reminder.dueDate == due)
        #expect(reminder.listIdentifier == "health")
        #expect(reminder.listTitle == "건강")
        #expect(reminder.color == .green)
        #expect(reminder.notes == "식후 30분")
        #expect(reminder.priority == 1)
        #expect(reminder.isCompleted == false)
    }

    @Test("미리알림 마커 스타일 및 심볼 검증")
    func testReminderMarkerStyles() {
        #expect(ReminderMarkerStyle.flag.symbolName == "flag.fill")
        #expect(ReminderMarkerStyle.diamond.symbolName == "diamond.fill")
        #expect(ReminderMarkerStyle.heart.symbolName == "heart.fill")
        #expect(ReminderMarkerStyle.star.symbolName == "star.fill")
        #expect(ReminderMarkerStyle.petItem.symbolName == "star.fill")

        #expect(ReminderMarkerStyle.flag.title(lang: .ko) == "기본 깃발 심볼")
        #expect(ReminderMarkerStyle.diamond.title(lang: .ko) == "다이아몬드 심볼")
        #expect(ReminderMarkerStyle.heart.title(lang: .ko) == "하트 심볼")
        #expect(ReminderMarkerStyle.star.title(lang: .ko) == "별 심볼")
        #expect(ReminderMarkerStyle.petItem.title(lang: .ko) == "펫 먹이·간식")

        #expect(ReminderMarkerStyle.flag.title(lang: .en) == "Flag Symbol (Default)")
        #expect(ReminderMarkerStyle.diamond.title(lang: .en) == "Diamond Symbol")
        #expect(ReminderMarkerStyle.petItem.title(lang: .en) == "Pet Snack")

        // 펫 종류별 먹이 이모지 매핑 검증
        #expect(ReminderMarkerStyle.petItem.snackEmoji(for: .whiteTiger) == "🥩")
        #expect(ReminderMarkerStyle.petItem.snackEmoji(for: .jindoDog) == "🦴")
        #expect(ReminderMarkerStyle.petItem.snackEmoji(for: .calicoCat) == "🐟")
        #expect(ReminderMarkerStyle.petItem.snackEmoji(for: .custom) == "⭐")
    }

    @Test("미리알림 가시 범위 판정 로직 검증")
    func testReminderVisibilityWindow() {
        let calendar = Calendar.current
        let now = Date()

        // 30분 뒤 마감 미리알림
        let dueIn30Min = calendar.date(byAdding: .minute, value: 30, to: now)!
        let item30Min = ReminderItem(title: "회의 준비", dueDate: dueIn30Min)

        // 2시간 뒤 마감 미리알림
        let dueIn120Min = calendar.date(byAdding: .minute, value: 120, to: now)!
        let item120Min = ReminderItem(title: "퇴근 보고", dueDate: dueIn120Min)

        // 마감 경과 미리알림 (과거 10분 유예 제거 및 순수 미래 구간 전용 정밀화 - ADR-65)
        let duePast5Min = calendar.date(byAdding: .minute, value: -5, to: now)!
        let itemPast5Min = ReminderItem(title: "지각 점검", dueDate: duePast5Min)

        // 15분 전 경과 미리알림 (마감 경과)
        let duePast15Min = calendar.date(byAdding: .minute, value: -15, to: now)!
        let itemPast15Min = ReminderItem(title: "오래된 알림", dueDate: duePast15Min)

        // 1. 종일 모드 (1440분 이상): 미래 항목 노출 및 마감 경과 항목 차단
        #expect(item30Min.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 1440) == true)
        #expect(item120Min.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 1440) == true)
        #expect(itemPast5Min.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 1440) == false)

        // 2. 60분 근접 모드: 60분 이내 미래 항목만 true
        #expect(item30Min.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 60) == true)
        #expect(item120Min.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 60) == false)
        #expect(itemPast5Min.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 60) == false)
        #expect(itemPast15Min.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 60) == false)
    }

    @Test("초과 일정 더 보기 L10n 포맷 검증")
    func testMoreEventsNoticeLocalization() {
        #expect(L10n.tr(.moreEventsNotice(3), lang: .ko) == "외 3건의 일정 더 보기…")
        #expect(L10n.tr(.moreEventsNotice(3), lang: .en) == "+3 more events…")
    }

    @Test("빈 제목 미리알림 생성 방어 검증")
    func testReminderEmptyTitleRejection() {
        let store = EKEventStore()
        let ekReminder = EKReminder(eventStore: store)
        ekReminder.title = "   \t\n" // 공백만 있는 제목
        
        let calendar = Calendar.current
        let comps = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: Date())
        ekReminder.dueDateComponents = comps
        
        let item = ReminderItem(from: ekReminder, calendar: calendar)
        #expect(item == nil)
    }

    @Test("날짜 전용 미리알림 파싱 및 타임라인 바 마커 차단 검증")
    func testAllDayReminderParsingAndMarkerExclusion() {
        let store = EKEventStore()
        let ekReminder = EKReminder(eventStore: store)
        ekReminder.title = "재활용 분리수거"

        let calendar = Calendar.current
        let comps = calendar.dateComponents([.year, .month, .day], from: Date())
        ekReminder.dueDateComponents = comps

        let item = ReminderItem(from: ekReminder, calendar: calendar)
        #expect(item != nil)
        #expect(item?.isAllDay == true)
        #expect(item?.title == "재활용 분리수거")

        // 바 마커 노출 차단: 날짜 전용 항목은 시간 범위 관계없이 false 반환 검증
        let now = Date()
        #expect(item?.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 1440) == false)
        #expect(item?.isWithinVisibilityWindow(currentTime: now, proximityMinutes: 60) == false)
    }

    @Test("시간 지정 미리알림 정상 식별 검증")
    func testTimedReminderParsing() {
        let store = EKEventStore()
        let ekReminder = EKReminder(eventStore: store)
        ekReminder.title = "디자인 싱크"

        let calendar = Calendar.current
        var comps = calendar.dateComponents([.year, .month, .day], from: Date())
        comps.hour = 15
        comps.minute = 30
        ekReminder.dueDateComponents = comps

        let item = ReminderItem(from: ekReminder, calendar: calendar)
        #expect(item != nil)
        #expect(item?.isAllDay == false)
        #expect(item?.title == "디자인 싱크")
    }

    @Test("미리알림 링크 3단계 안전 파싱 및 딥링크 배지 변환 검증")
    func testReminderLinkParsingAndSecurityFiltering() {
        let calendar = Calendar.current
        let due = calendar.date(byAdding: .hour, value: 1, to: Date())!

        // 1. 유해 스킴 차단 검증 (file, javascript 등 nil 반환)
        let fileReminder = ReminderItem(
            id: "rem-file",
            title: "로컬 스크립트",
            dueDate: due,
            url: URL(string: "file:///Applications/Calculator.app")
        )
        #expect(ReminderLinkParser.parse(reminder: fileReminder, language: .ko) == nil)

        let jsReminder = ReminderItem(
            id: "rem-js",
            title: "JS 인젝션",
            dueDate: due,
            notes: "참고: javascript:alert(1)"
        )
        #expect(ReminderLinkParser.parse(reminder: jsReminder, language: .ko) == nil)

        // 2. 표준 웹 링크 검증 (도메인 추출)
        let webReminder = ReminderItem(
            id: "rem-web",
            title: "노션 문서 확인",
            dueDate: due,
            url: URL(string: "https://www.notion.so/workspace/page-123")
        )
        let webInfo = ReminderLinkParser.parse(reminder: webReminder, language: .ko)
        #expect(webInfo != nil)
        #expect(webInfo?.displayText == "notion.so")
        #expect(webInfo?.iconName == "link")
        #expect(webInfo?.isUnverified == false)

        // 3. 알려진 시스템 및 생산성 딥링크 검증 (Mail, Notion, Slack 등)
        let mailReminder = ReminderItem(
            id: "rem-mail",
            title: "클라이언트 메일 회신",
            dueDate: due,
            url: URL(string: "message://%3C123456@mail.gmail.com%3E")
        )
        let mailInfoKo = ReminderLinkParser.parse(reminder: mailReminder, language: .ko)
        #expect(mailInfoKo?.displayText == "메일")
        #expect(mailInfoKo?.iconName == "envelope")
        #expect(mailInfoKo?.isUnverified == false)

        let mailInfoEn = ReminderLinkParser.parse(reminder: mailReminder, language: .en)
        #expect(mailInfoEn?.displayText == "Mail")

        let slackReminder = ReminderItem(
            id: "rem-slack",
            title: "슬랙 채널 확인",
            dueDate: due,
            url: URL(string: "slack://channel?team=T123&id=C456")
        )
        let slackInfo = ReminderLinkParser.parse(reminder: slackReminder, language: .ko)
        #expect(slackInfo?.displayText == "Slack")
        #expect(slackInfo?.iconName == "bubble.left.and.bubble.right")
        #expect(slackInfo?.isUnverified == false)

        // 4. 관리 리스트에 없는 임의의 3rd party 딥링크 (솔직한 알 수 없음 표시)
        let customReminder = ReminderItem(
            id: "rem-custom",
            title: "특정 외부 툴 작업",
            dueDate: due,
            url: URL(string: "linear://issue/ENG-101")
        )
        let linearInfo = ReminderLinkParser.parse(reminder: customReminder, language: .ko)
        #expect(linearInfo?.displayText == "Linear")
        #expect(linearInfo?.isUnverified == false)

        let unknownReminder = ReminderItem(
            id: "rem-unknown",
            title: "커스텀 툴 작업",
            dueDate: due,
            url: URL(string: "mytodoapp://task/999")
        )
        let unknownInfo = ReminderLinkParser.parse(reminder: unknownReminder, language: .ko)
        #expect(unknownInfo != nil)
        #expect(unknownInfo?.displayText == "외부 앱 (mytodoapp)")
        #expect(unknownInfo?.iconName == "arrow.up.forward.app")
        #expect(unknownInfo?.isUnverified == true)
    }

    @Test("날짜 전용 미리알림 관련 다국어 키 검증")
    func testAllDayRemindersLocalizationKeys() {
        #expect(L10n.tr(.allDayRemindersNotice(3), lang: .ko) == "할 일 3건")
        #expect(L10n.tr(.allDayRemindersNotice(3), lang: .en) == "3 tasks")
        #expect(L10n.tr(.allDayRemindersSectionTitle, lang: .ko) == "오늘의 미리알림")
        #expect(L10n.tr(.allDayRemindersSectionTitle, lang: .en) == "Today's Reminders")
        #expect(L10n.tr(.moreRemindersCount(2), lang: .ko) == "외 2개 더보기…")
        #expect(L10n.tr(.moreRemindersCount(2), lang: .en) == "+2 more…")
        #expect(L10n.tr(.todayRemindersOnlyNotice("재활용 분리수거", 0), lang: .ko) == "오늘 할 일: 재활용 분리수거")
        #expect(L10n.tr(.todayRemindersOnlyNotice("재활용 분리수거", 2), lang: .ko) == "오늘 할 일: 재활용 분리수거 외 2건")
        #expect(L10n.tr(.todayRemindersOnlyNotice("Recycling", 0), lang: .en) == "Today's Task: Recycling")
        #expect(L10n.tr(.todayRemindersOnlyNotice("Recycling", 2), lang: .en) == "Today's Tasks: Recycling +2")
    }

    @Test("미리알림 반복 주기 텍스트 다국어 포맷 검증")
    func testReminderRecurrenceText() {
        let baseDate = Date()
        let dailyItem = ReminderItem(title: "매일 운동", dueDate: baseDate, recurrenceRule: "daily")
        let weeklyItem = ReminderItem(title: "주간 회의", dueDate: baseDate, recurrenceRule: "weekly")
        let monthlyItem = ReminderItem(title: "월간 정산", dueDate: baseDate, recurrenceRule: "monthly")
        let yearlyItem = ReminderItem(title: "연간 점검", dueDate: baseDate, recurrenceRule: "yearly")
        let customItem = ReminderItem(title: "커스텀 반복", dueDate: baseDate, recurrenceRule: "custom_rule")
        let nonRecurringItem = ReminderItem(title: "단발성 할 일", dueDate: baseDate, recurrenceRule: nil)

        #expect(dailyItem.recurrenceText(isKorean: true) == "매일")
        #expect(dailyItem.recurrenceText(isKorean: false) == "Daily")

        #expect(weeklyItem.recurrenceText(isKorean: true) == "매주")
        #expect(weeklyItem.recurrenceText(isKorean: false) == "Weekly")

        #expect(monthlyItem.recurrenceText(isKorean: true) == "매월")
        #expect(monthlyItem.recurrenceText(isKorean: false) == "Monthly")

        #expect(yearlyItem.recurrenceText(isKorean: true) == "매년")
        #expect(yearlyItem.recurrenceText(isKorean: false) == "Yearly")

        #expect(customItem.recurrenceText(isKorean: true) == "반복")
        #expect(customItem.recurrenceText(isKorean: false) == "Recurring")

        #expect(nonRecurringItem.recurrenceText(isKorean: true) == nil)
        #expect(nonRecurringItem.recurrenceText(isKorean: false) == nil)
    }

    @Test("미리알림 리스트 메타데이터 모델 검증")
    func testReminderListInfoMetadata() {
        let listInfo = ReminderListInfo(
            id: "work-list-1",
            title: "업무 프로젝트",
            color: .blue,
            sourceTitle: "iCloud"
        )
        #expect(listInfo.id == "work-list-1")
        #expect(listInfo.title == "업무 프로젝트")
        #expect(listInfo.color == .blue)
        #expect(listInfo.sourceTitle == "iCloud")
    }

    @Test("커스텀 펫 프레임 수 120개 상한 일원화 검증")
    func testCustomPetFrameCountClamp() {
        let pet1 = CustomPet(name: "테스트펫", frameCount: 150)
        #expect(pet1.frameCount == NudgePetPackage.maxFrameCount)

        let pet2 = CustomPet(name: "테스트펫", frameCount: -5)
        #expect(pet2.frameCount == 0)

        let json = """
        {"id":"test-1","name":"오버플로우펫","fps":12.0,"frameCount":999,"createdAt":0}
        """.data(using: .utf8)!
        let decoded = try? JSONDecoder().decode(CustomPet.self, from: json)
        #expect(decoded?.frameCount == NudgePetPackage.maxFrameCount)
    }

    @Test("앱 정보(About) 및 릴리스 하이라이트 다국어 키 검증")
    func testAboutAndReleaseHighlightsLocalization() {
        #expect(L10n.tr(.appDescription, lang: .ko) == "화면 모서리에 머무는 오늘의 타임라인")
        #expect(L10n.tr(.appDescription, lang: .en) == "Today's schedule, quietly resting at your screen edge.")

        #expect(L10n.tr(.officialWebsite, lang: .ko) == "공식 웹사이트")
        #expect(L10n.tr(.officialWebsite, lang: .en) == "Website")
        #expect(UpdateService.websiteURL.absoluteString == "https://nudgeline.web.app/")

        #expect(L10n.tr(.aboutFeedback, lang: .ko) == "피드백 및 문의")
        #expect(L10n.tr(.aboutFeedback, lang: .en) == "Feedback & Support")

        #expect(L10n.tr(.aboutReleaseNotes, lang: .ko) == "릴리스 노트")
        #expect(L10n.tr(.aboutReleaseNotes, lang: .en) == "Release Notes")
    }
}

// MARK: - 9. 넛지 시리즈 패밀리 앱(NudgeSaver 등) 공유 IPC 계약 검증
@Suite("NudgeSeries Shared IPC Contract Tests")
struct NudgeSeriesSharedIPCContractTests {
    @Test("NudgeSeriesBridge 네임스페이스 및 특수 이벤트 일자 판정 계약 검증")
    func testNudgeSeriesBridgeEventDayContract() {
        let settings = AppSettings.shared
        let calendar = Calendar.current

        // 1) 3/25 야간 스케줄에 대한 seriesBridge 계약 검증
        var springNightComps = DateComponents()
        springNightComps.year = 2026; springNightComps.month = 3; springNightComps.day = 25; springNightComps.hour = 21
        if let springNight = calendar.date(from: springNightComps) {
            #expect(settings.seriesBridge.isSpecialEventDay(on: springNight) == true)
            // 하위 호환 포워딩 검증
            #expect(settings.isSpecialEventDay(on: springNight) == true)
        }

        // 2) 비이벤트일에 대한 seriesBridge 계약 검증
        var normalDayComps = DateComponents()
        normalDayComps.year = 2026; normalDayComps.month = 5; normalDayComps.day = 10; normalDayComps.hour = 14
        if let normalDay = calendar.date(from: normalDayComps) {
            #expect(settings.seriesBridge.isSpecialEventDay(on: normalDay) == false)
            #expect(settings.isSpecialEventDay(on: normalDay) == false)
        }
    }

    @Test("NudgeSeriesBridge 공유 상태 스냅샷 및 동기화 파이프라인 계약 검증")
    func testNudgeSeriesBridgeSnapshotAndSyncContract() {
        let settings = AppSettings.shared

        // 1) 스냅샷 생성 및 프로퍼티 계약 검증
        let snapshot = settings.seriesBridge.currentSharedSnapshot()
        #expect(snapshot.timestamp <= Date())

        // 2) 동기화 파이프라인 무결성 검증 (크래시 및 예외 없는 안전한 브로드캐스트)
        settings.seriesBridge.syncSharedEventState()
        settings.syncSharedEventState()
    }
}

// MARK: - 10. 펫 만화 말풍선 및 사전 알림 레벨 엔진 검증
@Suite("Pet Speech Bubble and Pre-Event Alert Tests")
struct PetSpeechBubbleTests {
    @Test("기본/상세 레벨별 화상회의, 미검증 링크, 취소·거절 일정 필터링 검증")
    func testEventFilteringByLevel() {
        let now = Date()
        let meetingEvent = CalendarEvent(
            id: "evt-meet",
            rawTitle: "주간 싱크",
            startDate: now.addingTimeInterval(300),
            endDate: now.addingTimeInterval(2100),
            notes: "https://meet.google.com/abc-defg-hij"
        )
        let unverifiedLinkEvent = CalendarEvent(
            id: "evt-link",
            rawTitle: "문서 리뷰",
            startDate: now.addingTimeInterval(300),
            endDate: now.addingTimeInterval(2100),
            notes: "https://example.com/spec"
        )
        let plainEvent = CalendarEvent(
            id: "evt-plain",
            rawTitle: "집중 업무",
            startDate: now.addingTimeInterval(300),
            endDate: now.addingTimeInterval(2100)
        )
        let declinedMeeting = CalendarEvent(
            id: "evt-declined",
            rawTitle: "거절한 회의",
            startDate: now.addingTimeInterval(300),
            endDate: now.addingTimeInterval(2100),
            notes: "https://zoom.us/j/123456789",
            isDeclined: true
        )

        #expect(PetSpeechBubbleEvaluator.isImportantMeeting(meetingEvent) == true)
        #expect(PetSpeechBubbleEvaluator.isImportantMeeting(unverifiedLinkEvent) == false)
        #expect(PetSpeechBubbleEvaluator.isImportantMeeting(declinedMeeting) == false)

        #expect(PetSpeechBubbleEvaluator.shouldAlertEvent(meetingEvent, level: .basic) == true)
        #expect(PetSpeechBubbleEvaluator.shouldAlertEvent(unverifiedLinkEvent, level: .basic) == false)
        #expect(PetSpeechBubbleEvaluator.shouldAlertEvent(plainEvent, level: .basic) == false)
        #expect(PetSpeechBubbleEvaluator.shouldAlertEvent(declinedMeeting, level: .basic) == false)

        #expect(PetSpeechBubbleEvaluator.shouldAlertEvent(unverifiedLinkEvent, level: .detailed) == true)
        #expect(PetSpeechBubbleEvaluator.shouldAlertEvent(plainEvent, level: .detailed) == true)
        #expect(PetSpeechBubbleEvaluator.shouldAlertEvent(declinedMeeting, level: .detailed) == false)
    }

    @Test("기본/상세 레벨별 미리알림 우선순위 필터링 및 3분 전 추가 리드타임 검증")
    func testReminderFilteringAndLeadMinutes() {
        let now = Date()
        let highReminder = ReminderItem(
            id: "rem-high",
            title: "긴급 배포 확인",
            dueDate: now.addingTimeInterval(180),
            priority: 1
        )
        let normalReminder = ReminderItem(
            id: "rem-normal",
            title: "일반 메모",
            dueDate: now.addingTimeInterval(180),
            priority: 0
        )

        #expect(PetSpeechBubbleEvaluator.shouldAlertReminder(highReminder, level: .basic) == true)
        #expect(PetSpeechBubbleEvaluator.shouldAlertReminder(normalReminder, level: .basic) == false)
        #expect(PetSpeechBubbleEvaluator.shouldAlertReminder(normalReminder, level: .detailed) == true)

        #expect(PetSpeechBubbleEvaluator.alertLeadMinutes(baseMinutes: 10, level: .basic) == [10])
        #expect(PetSpeechBubbleEvaluator.alertLeadMinutes(baseMinutes: 10, level: .detailed) == [10, 3])

        // 3분 전 시점에 상세 레벨에서 추가 알림이 발동하고, 소비 후에는 재발동하지 않는지 검증
        let firstCandidate = PetSpeechBubbleEvaluator.evaluatePreEventCandidate(
            at: now,
            events: [],
            reminders: [normalReminder, highReminder],
            enableReminders: true,
            baseLeadMinutes: 10,
            level: .detailed,
            consumedKeys: []
        )
        #expect(firstCandidate?.kind == .reminder(minutes: 3))
        #expect(firstCandidate?.matchedReminderId == "rem-high")
        #expect(firstCandidate?.triggerKey.contains("rem-high") == true)

        var consumed: Set<String> = []
        if let key = firstCandidate?.triggerKey {
            consumed.insert(key)
        }
        let secondCandidate = PetSpeechBubbleEvaluator.evaluatePreEventCandidate(
            at: now,
            events: [],
            reminders: [highReminder],
            enableReminders: true,
            baseLeadMinutes: 10,
            level: .detailed,
            consumedKeys: consumed
        )
        #expect(secondCandidate == nil)
    }

    @Test("상세 레벨 당일 첫 브리핑 시간대 및 일정 유무 분기 검증")
    func testDailyBriefingEvaluation() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 9 * 3600) ?? .current

        let morning = calendar.date(from: DateComponents(year: 2026, month: 12, day: 5, hour: 9, minute: 10))!
        let afternoon = calendar.date(from: DateComponents(year: 2026, month: 12, day: 5, hour: 14, minute: 0))!

        let upcomingEvent = CalendarEvent(
            id: "evt-1",
            rawTitle: "오후 회의",
            startDate: afternoon,
            endDate: afternoon.addingTimeInterval(1800)
        )

        #expect(
            PetSpeechBubbleEvaluator.evaluateDailyBriefing(
                at: morning,
                events: [upcomingEvent],
                level: .detailed,
                hasConsumedToday: false,
                calendar: calendar
            ) == .dailySummary(count: 1)
        )
        #expect(
            PetSpeechBubbleEvaluator.evaluateDailyBriefing(
                at: morning,
                events: [],
                level: .detailed,
                hasConsumedToday: false,
                calendar: calendar
            ) == .goodMorning
        )
        #expect(
            PetSpeechBubbleEvaluator.evaluateDailyBriefing(
                at: afternoon,
                events: [],
                level: .detailed,
                hasConsumedToday: false,
                calendar: calendar
            ) == nil
        )
        #expect(
            PetSpeechBubbleEvaluator.evaluateDailyBriefing(
                at: morning,
                events: [upcomingEvent],
                level: .basic,
                hasConsumedToday: false,
                calendar: calendar
            ) == nil
        )
    }

    @Test("말풍선 2줄 조합(무느낌표 핵심 정보 + 국가별 의성어) 및 커스텀 펫 생략 검증")
    func testSpeechBubbleMessageCompositionAndLocalization() {
        let tigerKo = PetSpeechBubbleEvaluator.makeMessage(
            kind: .meeting(minutes: 5),
            petType: .whiteTiger,
            language: .ko,
            triggerKey: "k1"
        )
        #expect(tigerKo.primaryText == "5분 후 미팅")
        #expect(tigerKo.soundText == "어흥")
        #expect(!tigerKo.primaryText.contains("!"))

        let dogEn = PetSpeechBubbleEvaluator.makeMessage(
            kind: .dailySummary(count: 3),
            petType: .jindoDog,
            language: .en,
            triggerKey: "k2"
        )
        #expect(dogEn.primaryText == "3 today")
        #expect(dogEn.soundText == "Woof")

        let customJa = PetSpeechBubbleEvaluator.makeMessage(
            kind: .updateAvailable,
            petType: .custom,
            language: .ja,
            triggerKey: "k3"
        )
        #expect(customJa.primaryText == "新バージョン")
        #expect(customJa.soundText == nil)

        for lang in AppLanguage.allCases {
            #expect(!PreEventAlertStyle.timeline.title(lang: lang).isEmpty)
            #expect(!PreEventAlertStyle.speechBubble.title(lang: lang).isEmpty)
            #expect(!PreEventAlertLevel.basic.title(lang: lang).isEmpty)
            #expect(!PreEventAlertLevel.detailed.title(lang: lang).isEmpty)
            #expect(!L10n.tr(.preEventAlertDetailedLabel, lang: lang).isEmpty)
            #expect(!L10n.tr(.preEventAlertDetailedHelp, lang: lang).isEmpty)
            #expect(!L10n.tr(.unverifiedExternalLinkAlertTitle, lang: lang).isEmpty)
            #expect(!L10n.tr(.unverifiedExternalLinkAlertMessage("customapp://open"), lang: lang).isEmpty)
            #expect(!L10n.tr(.openLinkButton, lang: lang).isEmpty)
            #expect(!L10n.tr(.petSoundTiger, lang: lang).isEmpty)
            #expect(!L10n.tr(.petSoundDog, lang: lang).isEmpty)
            #expect(!L10n.tr(.petSoundCat, lang: lang).isEmpty)
            #expect(!L10n.tr(.miniCalendarToday, lang: lang).isEmpty)
            #expect(!L10n.tr(.miniCalendarIncludeCompleted, lang: lang).isEmpty)
            #expect(!L10n.tr(.miniCalendarIncludeCompletedHelp, lang: lang).isEmpty)
        }
    }
}

@Suite("Timeline Date Preview & Mini Calendar Tests")
struct TimelineDatePreviewTests {
    @Test("달력 6주(42일) 그리드 및 yyyy-MM-dd 날짜 키 정합성 검증")
    func testMonthGridAndDayKeyGeneration() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1 // 일요일 시작
        calendar.timeZone = TimeZone(secondsFromGMT: 9 * 3600)!

        let target = calendar.date(from: DateComponents(year: 2026, month: 12, day: 8, hour: 9))!
        #expect(TimelineDatePreviewStore.dayKey(for: target, calendar: calendar) == "2026-12-08")

        let grid = TimelineDatePreviewStore.monthGridDates(for: target, calendar: calendar)
        #expect(grid.count == 42)
        // 2026-12-01은 화요일이므로 일요일 시작 기준 앞 2칸(11/29, 11/30) 포함
        #expect(TimelineDatePreviewStore.dayKey(for: grid[0], calendar: calendar) == "2026-11-29")
        #expect(TimelineDatePreviewStore.dayKey(for: grid[2], calendar: calendar) == "2026-12-01")
    }

    @Test("프리뷰 상태 머신: 오늘 선택 즉시 해제, 달력 열림 중 유지, 닫힘·호버 이탈 후 자동 복귀 검증")
    func testDatePreviewRevertTimerStateMachine() async throws {
        let store = TimelineDatePreviewStore(revertDelaySeconds: 0.08, useLiveServices: false)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!

        // 1. 오늘 날짜 선택 시 프리뷰 미진입
        store.selectDate(Date())
        #expect(store.previewDate == nil)
        #expect(store.isPreviewingDate == false)

        // 2. 달력이 열린 상태에서 다른 날짜 선택 시 복귀 카운트다운 미가동
        store.setCalendarPopoverOpen(true)
        store.selectDate(tomorrow)
        #expect(store.isPreviewingDate == true)
        #expect(store.isRevertCountdownActive == false)

        try await Task.sleep(nanoseconds: 140_000_000)
        #expect(store.isPreviewingDate == true)

        // 3. 달력이 닫혀도 엣지 바 호버 중이면 복귀 일시정지
        store.setBarHovered(true)
        store.setCalendarPopoverOpen(false)
        #expect(store.isRevertCountdownActive == false)

        try await Task.sleep(nanoseconds: 140_000_000)
        #expect(store.isPreviewingDate == true)

        // 4. 호버 이탈 시 카운트다운 시작 후 자동 복귀 (완료 항목 포함 옵션도 기본 OFF로 초기화)
        store.setIncludeCompletedReminders(true, displayedMonth: tomorrow)
        #expect(store.includeCompletedReminders == true)
        store.setBarHovered(false)
        #expect(store.isRevertCountdownActive == true)

        try await Task.sleep(nanoseconds: 160_000_000)
        #expect(store.previewDate == nil)
        #expect(store.isPreviewingDate == false)
        #expect(store.isRevertCountdownActive == false)
        #expect(store.includeCompletedReminders == false)
    }

    @Test("말풍선 우선순위(흰색 알림 > 노란색 날짜 프리뷰) 및 펫 OFF·숨김 정책 검증")
    func testPreviewBubblePriorityAndPetVisibilityPolicy() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 9 * 3600)!
        let previewDate = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10))!

        let whiteAlert = PetSpeechBubbleEvaluator.makeMessage(
            kind: .meeting(minutes: 5),
            petType: .whiteTiger,
            language: .ko,
            triggerKey: "alert_1"
        )

        // 1. 흰색 알림 말풍선이 노란색 프리뷰 말풍선보다 우선
        let prioritized = PetSpeechBubbleEvaluator.resolveDisplayedBubble(
            alertBubble: whiteAlert,
            previewDate: previewDate,
            petType: .whiteTiger,
            isPetEnabled: true,
            isPetHiddenByHover: false,
            language: .ko,
            calendar: calendar
        )
        #expect(prioritized?.tone == .alert)
        #expect(prioritized?.primaryText == "5분 후 미팅")

        // 2. 평소 프리뷰 중에는 노란색 말풍선 + 펫 의성어 노출
        let yellowWithPet = PetSpeechBubbleEvaluator.resolveDisplayedBubble(
            alertBubble: nil,
            previewDate: previewDate,
            petType: .calicoCat,
            isPetEnabled: true,
            isPetHiddenByHover: false,
            language: .ko,
            calendar: calendar
        )
        #expect(yellowWithPet?.tone == .datePreview)
        #expect(yellowWithPet?.primaryText == "12/10 (목)")
        #expect(yellowWithPet?.soundText == "야옹")

        // 3. 마우스 근접으로 펫 숨김 시 노란 말풍선도 함께 숨김
        let hiddenWhileHovered = PetSpeechBubbleEvaluator.resolveDisplayedBubble(
            alertBubble: nil,
            previewDate: previewDate,
            petType: .calicoCat,
            isPetEnabled: true,
            isPetHiddenByHover: true,
            language: .ko,
            calendar: calendar
        )
        #expect(hiddenWhileHovered == nil)

        // 4. 펫 OFF 설정 시 의성어 없는 노란색 날짜 말풍선만 단독 노출
        let standalonePetOff = PetSpeechBubbleEvaluator.resolveDisplayedBubble(
            alertBubble: nil,
            previewDate: previewDate,
            petType: .calicoCat,
            isPetEnabled: false,
            isPetHiddenByHover: true,
            language: .ko,
            calendar: calendar
        )
        #expect(standalonePetOff?.tone == .datePreview)
        #expect(standalonePetOff?.primaryText == "12/10 (목)")
        #expect(standalonePetOff?.soundText == nil)
    }

    @Test("야간 표시 범위 밖 임시 프리뷰 고정 앵커 좌표 검증")
    func testPreviewFallbackAnchorOffset() {
        #expect(OverlayPanel.previewFallbackAnchorOffset(isHorizontal: false, totalLength: 1000) == 140)
        #expect(OverlayPanel.previewFallbackAnchorOffset(isHorizontal: false, totalLength: 400) == 100)
        #expect(OverlayPanel.previewFallbackAnchorOffset(isHorizontal: true, totalLength: 1200) == 600)
    }

    @Test("내장 펫 5종 v0.5.5 16프레임 에셋 무결성 및 해상도(160x232) 검증")
    func testBuiltInPetAssetsIntegrity() {
        let assets: [(version: String, images: [NSImage])] = [
            (CatPetFrames.assetVersion, CatPetFrames.cachedImages),
            (JindoDogPetFrames.assetVersion, JindoDogPetFrames.cachedImages),
            (WhiteTigerPetFrames.assetVersion, WhiteTigerPetFrames.cachedImages),
            (MoonBearPetFrames.assetVersion, MoonBearPetFrames.cachedImages),
            (SapsareePetFrames.assetVersion, SapsareePetFrames.cachedImages)
        ]

        for asset in assets {
            #expect(asset.version == "0.5.5")
            #expect(asset.images.count == 16)
            for image in asset.images {
                let rep = image.representations.first
                #expect(rep?.pixelsWide == 160)
                #expect(rep?.pixelsHigh == 232)
            }
        }

        // 반달곰·삽살이 이름·의성어·간식 정합성 검증
        #expect(HangingPetType.moonBear.title(lang: .ko) == "반달곰")
        #expect(HangingPetType.moonBear.title(lang: .en) == "Moon Bear")
        #expect(HangingPetType.moonBear.title(lang: .ja) == "ツキノワグマ")
        #expect(L10n.tr(.petSoundBear, lang: .ko) == "크앙")
        #expect(L10n.tr(.petSoundBear, lang: .en) == "Grrr")
        #expect(ReminderMarkerStyle.petItem.snackEmoji(for: .moonBear) == "🍯")
        #expect(HangingPetType.sapsaree.title(lang: .ko) == "삽살이")
        #expect(HangingPetType.sapsaree.title(lang: .en) == "Sapsali")
        #expect(HangingPetType.sapsaree.title(lang: .ja) == "サプサル犬")
        #expect(HangingPetType.sapsaree.title(lang: .zhHans) == "萨普萨利犬")
        #expect(HangingPetType.sapsaree.title(lang: .ru) == "Сапсари")
        #expect(ReminderMarkerStyle.petItem.snackEmoji(for: .sapsaree) == "🦴")
    }

    @Test("펫 시즌 소품(산타모자) 일정 범위(12/20~12/26), 수동 선택, 에셋 및 소켓 레이아웃 검증")
    func testPetSeasonalAccessoryScheduleAndLayout() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        func makeDate(_ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
        }

        // 1. 에셋 디코딩 및 16프레임 머리 트랙 무결성
        let hatImage = PetSeasonalAccessory.santaHat.image
        #expect(hatImage != nil)
        #expect(hatImage?.representations.first?.pixelsWide == 208)
        #expect(hatImage?.representations.first?.pixelsHigh == 264)
        #expect(PetSeasonalAccessory.headTrack4x.count == 16)

        // 2. 자동 모드 12/20~12/26 경계값 판정
        #expect(PetAccessoryOption.auto.resolvedAccessory(at: makeDate(12, 19), calendar: calendar) == nil)
        #expect(PetAccessoryOption.auto.resolvedAccessory(at: makeDate(12, 20), calendar: calendar) == .santaHat)
        #expect(PetAccessoryOption.auto.resolvedAccessory(at: makeDate(12, 25), calendar: calendar) == .santaHat)
        #expect(PetAccessoryOption.auto.resolvedAccessory(at: makeDate(12, 26), calendar: calendar) == .santaHat)
        #expect(PetAccessoryOption.auto.resolvedAccessory(at: makeDate(12, 27), calendar: calendar) == nil)

        // 3. 수동 모드 (없음 / 산타모자 고정)
        #expect(PetAccessoryOption.none.resolvedAccessory(at: makeDate(12, 25), calendar: calendar) == nil)
        #expect(PetAccessoryOption.santaHat.resolvedAccessory(at: makeDate(7, 15), calendar: calendar) == .santaHat)

        // 4. 펫별 소켓 X 오프셋 반영 및 다국어 키 검증
        let frameSize = CGSize(width: 44, height: 64)
        let catLayout = PetSeasonalAccessory.santaHat.layout(for: .calicoCat, frameIndex: 0, petFrameSize: frameSize)
        let tigerLayout = PetSeasonalAccessory.santaHat.layout(for: .whiteTiger, frameIndex: 0, petFrameSize: frameSize)
        let dogLayout = PetSeasonalAccessory.santaHat.layout(for: .jindoDog, frameIndex: 0, petFrameSize: frameSize)
        #expect(tigerLayout.origin.x > catLayout.origin.x)
        #expect(dogLayout.origin.x < catLayout.origin.x)
        #expect(catLayout.origin.y == tigerLayout.origin.y)

        #expect(PetAccessoryOption.auto.title(lang: .ko) == "자동 (소품)")
        #expect(PetAccessoryOption.none.title(lang: .ko) == "없음")
        #expect(PetAccessoryOption.santaHat.title(lang: .ko) == "산타모자")
        #expect(PetAccessoryOption.auto.title(lang: .en) == "Auto (Item)")
        #expect(PetAccessoryOption.santaHat.title(lang: .en) == "Santa Hat")
    }

    @Test("노치 디스플레이 네이티브 전체화면(IINA 등) 감지 및 일반 최대화 창 오탐 방지 검증")
    func testNotchFullScreenDetection() {
        func makeWin(owner: String, pid: Int32, layer: Int, rect: CGRect) -> [String: Any] {
            [
                kCGWindowOwnerName as String: owner,
                kCGWindowOwnerPID as String: NSNumber(value: pid),
                kCGWindowLayer as String: layer,
                kCGWindowBounds as String: [
                    "X": rect.origin.x,
                    "Y": rect.origin.y,
                    "Width": rect.size.width,
                    "Height": rect.size.height
                ]
            ]
        }

        let notchBounds = CGRect(x: 0, y: 0, width: 1710, height: 1112)
        let menuBar = makeWin(owner: "Window Server", pid: 100, layer: 24, rect: CGRect(x: 0, y: 0, width: 1710, height: 38))
        let menuBarAgent = makeWin(owner: "MenuBarAgent", pid: 110, layer: 25, rect: CGRect(x: 0, y: 0, width: 1710, height: 38))
        let notchApp = makeWin(owner: "Sapphire", pid: 120, layer: 25, rect: CGRect(x: 667, y: -9, width: 376, height: 56))
        let iinaFull = makeWin(owner: "IINA", pid: 200, layer: 0, rect: CGRect(x: 0, y: 38, width: 1710, height: 1074))
        let safariMax = makeWin(owner: "Safari", pid: 300, layer: 0, rect: CGRect(x: 0, y: 38, width: 1710, height: 1074))

        // 1. 노치 디스플레이 IINA 네이티브 전체화면 (Window Server layer 24 유지 + MenuBarAgent layer 25 + 노치 확장 앱 공존) -> 숨김(true)
        #expect(OverlayPanel.detectFullScreenOcclusion(
            windowList: [notchApp, menuBarAgent, menuBar, iinaFull],
            targetBounds: notchBounds,
            visibleFrameHeight: 1073,
            safeAreaTop: 37.5,
            currentPid: 999,
            isRegularAppCheck: { _, _ in true }
        ) == true)

        // 2. 노치 디스플레이 일반 데스크톱 창 최대화 (메뉴바 + 노치 확장 앱 있음, MenuBarAgent 없음) -> 유지(false)
        #expect(OverlayPanel.detectFullScreenOcclusion(
            windowList: [notchApp, menuBar, safariMax],
            targetBounds: notchBounds,
            visibleFrameHeight: 1073,
            safeAreaTop: 37.5,
            currentPid: 999,
            isRegularAppCheck: { _, _ in true }
        ) == false)

        // 3. 비노치 디스플레이 물리 화면 전체 덮음 -> 기존대로 숨김(true)
        let stdBounds = CGRect(x: 0, y: 0, width: 1920, height: 1080)
        let stdFull = makeWin(owner: "VLC", pid: 400, layer: 0, rect: stdBounds)
        #expect(OverlayPanel.detectFullScreenOcclusion(
            windowList: [stdFull],
            targetBounds: stdBounds,
            visibleFrameHeight: 1055,
            safeAreaTop: 0,
            currentPid: 999,
            isRegularAppCheck: { _, _ in true }
        ) == true)
    }

    @Test("시간 인디케이터 국소 히트 영역 확장 및 AppKit/SwiftUI 좌표계 일치 검증")
    func testIndicatorLocalHitRegionExpansion() {
        let verticalPanel = CGSize(width: 120, height: 1000)
        let horizontalPanel = CGSize(width: 1440, height: 120)
        let thickness: CGFloat = 6.0
        let indicatorPos: CGFloat = 300.0 // SwiftUI 기준: 좌/우는 상단에서 300pt, 하단은 좌측에서 300pt

        // 1. 좌측 바: 인디케이터 돌출부(thickness + 8 = 14pt) 허용, 반경(±12pt) 바깥은 기존 6pt만 허용
        // AppKit Y = 1000 - 300 = 700
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 13.0, y: 700.0),
            panelSize: verticalPanel, barPosition: .left, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: true
        ) == true)
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 13.0, y: 300.0),
            panelSize: verticalPanel, barPosition: .left, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: false
        ) == true)
        // 인디케이터 높이 바깥(±12pt 초과)에서는 7pt도 패스스루(false)
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 7.0, y: 720.0),
            panelSize: verticalPanel, barPosition: .left, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: true
        ) == false)
        // 확장 한계(+8pt 초과 = 15pt)에서는 패스스루(false)
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 15.0, y: 700.0),
            panelSize: verticalPanel, barPosition: .left, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: true
        ) == false)

        // 2. 우측 바: panelWidth(120) - 14 = 106pt까지 인디케이터 높이에서 허용
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 107.0, y: 690.0), // swiftUIY = 310 (300 ± 12 이내)
            panelSize: verticalPanel, barPosition: .right, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: true
        ) == true)
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 107.0, y: 310.0),
            panelSize: verticalPanel, barPosition: .right, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: false
        ) == true)
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 107.0, y: 680.0), // swiftUIY = 320 (반경 초과)
            panelSize: verticalPanel, barPosition: .right, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: true
        ) == false)

        // 3. 하단 바: AppKit은 y <= 14, SwiftUI는 y >= 106 (120 - 14)
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 310.0, y: 13.0),
            panelSize: horizontalPanel, barPosition: .bottom, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: true
        ) == true)
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 310.0, y: 107.0),
            panelSize: horizontalPanel, barPosition: .bottom, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: false
        ) == true)
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 330.0, y: 13.0), // X 반경 초과
            panelSize: horizontalPanel, barPosition: .bottom, thickness: thickness,
            indicatorOffset: indicatorPos, isAppKitOrigin: true
        ) == false)

        // 4. 인디케이터 비가시(야간 범위 밖 / 날짜 프리뷰 중, nil) 시 확장 차단
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 10.0, y: 700.0),
            panelSize: verticalPanel, barPosition: .left, thickness: thickness,
            indicatorOffset: nil, isAppKitOrigin: true
        ) == false)
        // 물리 바 본체(<= 6pt)는 여전히 허용
        #expect(OverlayPanel.isPointInHitRegion(
            localPoint: CGPoint(x: 5.0, y: 700.0),
            panelSize: verticalPanel, barPosition: .left, thickness: thickness,
            indicatorOffset: nil, isAppKitOrigin: true
        ) == true)
    }

    @Test("최초 실행 온보딩 노출 정책, 3단계 전이 및 다국어 키 검증")
    func testOnboardingPolicyAndSteps() {
        // 1. 노출 정책 검증
        #expect(OnboardingLaunchPolicy.shouldShowOnboarding(hasLaunchedBefore: false, arguments: ["NudgeLine"]) == true)
        #expect(OnboardingLaunchPolicy.shouldShowOnboarding(hasLaunchedBefore: true, arguments: ["NudgeLine"]) == false)
        #expect(OnboardingLaunchPolicy.shouldShowOnboarding(hasLaunchedBefore: true, arguments: ["NudgeLine", "--onboarding"]) == true)

        // 2. 3단계 전이 및 경계 클램핑 검증
        #expect(OnboardingStep.permissions.isFirst == true)
        #expect(OnboardingStep.permissions.previous == .permissions)
        #expect(OnboardingStep.permissions.next == .position)
        #expect(OnboardingStep.position.next == .pet)
        #expect(OnboardingStep.pet.isLast == true)
        #expect(OnboardingStep.pet.next == .pet)
        #expect(OnboardingStep.pet.previous == .position)

        // 3. 핵심 온보딩 다국어 키 누락/공백 없음 검증 (11개 로케일)
        for lang in AppLanguage.allCases where lang != .system {
            #expect(!L10n.tr(.onboardingWindowTitle, lang: lang).isEmpty)
            #expect(!L10n.tr(.onboardingWelcomeTitle, lang: lang).isEmpty)
            #expect(!L10n.tr(.onboardingFinishButton, lang: lang).isEmpty)
            #expect(!L10n.tr(.onboardingReopenButton, lang: lang).isEmpty)
        }
    }

    @Test("집중 모드 필터 원본 설정 보존, 글로벌 단축키 포맷 및 nudgeline:// URL 라우터 검증")
    func testFocusFilterHotkeysAndURLRouter() {
        // 1. nudgeline:// URL Scheme 파싱 (정상 6종 + 대소문자/슬래시 정규화 + 미지원/타 스킴 차단)
        #expect(NudgeLineURLRoute.parse(URL(string: "nudgeline://refresh")!) == .refresh)
        #expect(NudgeLineURLRoute.parse(URL(string: "NUDGELINE://Toggle-Pet")!) == .togglePet)
        #expect(NudgeLineURLRoute.parse(URL(string: "nudgeline://snooze")!) == .snooze)
        #expect(NudgeLineURLRoute.parse(URL(string: "nudgeline://calendar")!) == .calendar)
        #expect(NudgeLineURLRoute.parse(URL(string: "nudgeline://settings")!) == .settings)
        #expect(NudgeLineURLRoute.parse(URL(string: "nudgeline://onboarding")!) == .onboarding)
        #expect(NudgeLineURLRoute.parse(URL(string: "nudgeline://pet?name=sapsaree")!) == .selectPet(query: "sapsaree"))
        #expect(NudgeLineURLRoute.parse(URL(string: "nudgeline://pet")!) == nil)
        #expect(NudgeLineURLRoute.parse(URL(string: "https://nudgeline.web.app/refresh")!) == nil)
        #expect(NudgeLineURLRoute.parse(URL(string: "nudgeline://unknown-cmd")!) == nil)

        // 2. 글로벌 단축키 수정키 방어 및 심볼 표시 포맷 검증
        let invalidSingleKey = GlobalHotkeyCombo(keyCode: 8, carbonModifiers: 0) // 'C' 단독
        #expect(invalidSingleKey.hasValidModifier == false)

        let validCombo = GlobalHotkeyCombo(
            keyCode: 8, // kVK_ANSI_C
            carbonModifiers: GlobalHotkeyCombo.carbonModifiers(from: [.control, .option])
        )
        #expect(validCombo.hasValidModifier == true)
        #expect(validCombo.isValidForGlobalRegistration == true)
        #expect(validCombo.displayString == "⌃⌥C")

        let cmdQ = GlobalHotkeyCombo(keyCode: 12, carbonModifiers: GlobalHotkeyCombo.carbonModifiers(from: [.command]))
        let cmdW = GlobalHotkeyCombo(keyCode: 13, carbonModifiers: GlobalHotkeyCombo.carbonModifiers(from: [.command]))
        #expect(cmdQ.isSystemReserved == true)
        #expect(cmdQ.isValidForGlobalRegistration == false)
        #expect(cmdW.isSystemReserved == true)
        #expect(cmdW.isValidForGlobalRegistration == false)

        // 3. 집중 모드 필터 적용/해제 시 사용자 원본 설정(isPetEnabled) 보존 검증
        let settings = AppSettings.shared
        let originalPetEnabled = settings.isPetEnabled
        let originalHideBar = settings.focusFilterHideTimelineBar
        let originalHidePet = settings.focusFilterHidePet
        defer {
            settings.isPetEnabled = originalPetEnabled
            settings.applyFocusFilter(hideTimelineBar: originalHideBar, hidePet: originalHidePet)
        }

        settings.applyFocusFilter(hideTimelineBar: false, hidePet: false)
        settings.isPetEnabled = true
        #expect(settings.effectiveIsPetVisible == true)

        settings.applyFocusFilter(hideTimelineBar: false, hidePet: true)
        #expect(settings.isPetEnabled == true) // 원본 설정 보존
        #expect(settings.effectiveIsPetVisible == false) // 런타임만 숨김

        settings.applyFocusFilter(hideTimelineBar: true, hidePet: false)
        #expect(settings.focusFilterHideTimelineBar == true)
        #expect(settings.effectiveIsPetVisible == true)

        settings.applyFocusFilter(hideTimelineBar: false, hidePet: false)
        #expect(settings.focusFilterHideTimelineBar == false)
        #expect(settings.effectiveIsPetVisible == true)
    }

    @Test("미니 달력 키보드 네비게이션(방향키·월 이동·오늘·확정·캘린더 열기·취소) 파서 검증")
    func testMiniCalendarKeyCommandParsing() {
        // 방향키 4종 (±1일 / ±7일)
        #expect(MiniCalendarKeyCommand.parse(keyCode: 123, charactersIgnoringModifiers: nil, modifierFlags: []) == .moveDay(-1))
        #expect(MiniCalendarKeyCommand.parse(keyCode: 124, charactersIgnoringModifiers: nil, modifierFlags: []) == .moveDay(1))
        #expect(MiniCalendarKeyCommand.parse(keyCode: 126, charactersIgnoringModifiers: nil, modifierFlags: []) == .moveDay(-7))
        #expect(MiniCalendarKeyCommand.parse(keyCode: 125, charactersIgnoringModifiers: nil, modifierFlags: []) == .moveDay(7))

        // 월 이동 (Option+좌우, [ / ])
        #expect(MiniCalendarKeyCommand.parse(keyCode: 123, charactersIgnoringModifiers: nil, modifierFlags: [.option]) == .shiftMonth(-1))
        #expect(MiniCalendarKeyCommand.parse(keyCode: 124, charactersIgnoringModifiers: nil, modifierFlags: [.option]) == .shiftMonth(1))
        #expect(MiniCalendarKeyCommand.parse(keyCode: 33, charactersIgnoringModifiers: "[", modifierFlags: []) == .shiftMonth(-1))
        #expect(MiniCalendarKeyCommand.parse(keyCode: 30, charactersIgnoringModifiers: "]", modifierFlags: []) == .shiftMonth(1))

        // 오늘 점프(T), 확정(Enter), 캘린더 열기(Cmd+Enter), 취소(Esc)
        #expect(MiniCalendarKeyCommand.parse(keyCode: 17, charactersIgnoringModifiers: "t", modifierFlags: []) == .jumpToToday)
        #expect(MiniCalendarKeyCommand.parse(keyCode: 17, charactersIgnoringModifiers: "T", modifierFlags: [.shift]) == .jumpToToday)
        #expect(MiniCalendarKeyCommand.parse(keyCode: 36, charactersIgnoringModifiers: "\r", modifierFlags: []) == .confirmAndClose)
        #expect(MiniCalendarKeyCommand.parse(keyCode: 36, charactersIgnoringModifiers: "\r", modifierFlags: [.command]) == .openCalendarApp)
        #expect(MiniCalendarKeyCommand.parse(keyCode: 53, charactersIgnoringModifiers: nil, modifierFlags: []) == .cancelAndReset)

        // 관계없는 키나 의도치 않은 수정키 조합은 무시(nil)
        #expect(MiniCalendarKeyCommand.parse(keyCode: 17, charactersIgnoringModifiers: "t", modifierFlags: [.command]) == nil)
        #expect(MiniCalendarKeyCommand.parse(keyCode: 0, charactersIgnoringModifiers: "a", modifierFlags: []) == nil)
    }

    @Test(".nudgepet 번들 라운드트립, 5단계 보안 검증 방어 및 커스텀 펫 소품 레이아웃 검증")
    func testNudgePetPackageValidationAndLayout() throws {
        // 1. 정상 라운드트립 (Export -> Import)
        let sampleFrame = try #require(CatPetFrames.cachedImages.first)
        let pet = CustomPet(
            name: "몽이",
            fps: 12.0,
            frameCount: 2,
            leftHideOffset: -20.0,
            rightHideOffset: 8.0,
            supportsAccessories: false,
            headSocketOffsetX4x: -2.5,
            headSocketOffsetY4x: 1.5,
            eyesSocketOffsetX4x: 1.0,
            eyesSocketOffsetY4x: -0.5,
            pawSocketOffsetX4x: 3.0,
            pawSocketOffsetY4x: 2.0,
            accessoryItemOffsets4x: [
                "rubberDuck": NudgePetSocketPoint(x: 1.5, y: 6.0),
                "miniSnowman": NudgePetSocketPoint(x: 0.0, y: 0.0)
            ],
            headTrack4x: [
                CustomPetHeadTrackPoint(dx: 0.0, dy: 0.0, ccwDeg: 0.0),
                CustomPetHeadTrackPoint(dx: -2.0, dy: -1.0, ccwDeg: 3.0)
            ],
            snackEmoji: "🦴",
            sound: "멍멍"
        )

        let exportedData = try NudgePetPackage.encode(pet: pet, frames: [sampleFrame, sampleFrame])
        let decoded = try NudgePetPackage.decodeAndValidate(data: exportedData)
        #expect(decoded.name == "몽이")
        #expect(decoded.fps == 12.0)
        #expect(decoded.frames.count == 2)
        #expect(decoded.supportsAccessories == false)
        #expect(decoded.headSocketOffsetX4x == -2.5)
        #expect(decoded.headSocketOffsetY4x == 1.5)
        #expect(decoded.eyesSocketOffsetX4x == 1.0)
        #expect(decoded.eyesSocketOffsetY4x == -0.5)
        #expect(decoded.pawSocketOffsetX4x == 3.0)
        #expect(decoded.pawSocketOffsetY4x == 2.0)
        #expect(decoded.accessoryItemOffsets4x["rubberDuck"] == NudgePetSocketPoint(x: 1.5, y: 6.0))
        #expect(decoded.accessoryItemOffsets4x["miniSnowman"] == nil)
        #expect(pet.effectiveSocketOffset4x(for: .rubberDuck) == CGPoint(x: -1.0, y: 7.5))
        #expect(pet.effectiveSocketOffset4x(for: .santaHat) == CGPoint(x: -2.5, y: 1.5))
        #expect(pet.effectiveSocketOffset4x(for: .nationalFlag) == CGPoint(x: 3.0, y: 2.0))
        #expect(decoded.headTrack4x.count == 2)
        #expect(decoded.snackEmoji == "🦴")
        #expect(decoded.sound == "멍멍")

        // 2. 커스텀 펫 소품 소켓 + 트랙 레이아웃 검증
        let layout0 = PetSeasonalAccessory.santaHat.layout(
            headSocketOffset4x: CGPoint(x: decoded.headSocketOffsetX4x, y: decoded.headSocketOffsetY4x),
            headTrack4x: decoded.headTrack4x,
            frameIndex: 0,
            petFrameSize: CGSize(width: 40, height: 58)
        )
        let layout1 = PetSeasonalAccessory.santaHat.layout(
            headSocketOffset4x: CGPoint(x: decoded.headSocketOffsetX4x, y: decoded.headSocketOffsetY4x),
            angleOffsetDeg: -10.0,
            headTrack4x: decoded.headTrack4x,
            frameIndex: 1,
            petFrameSize: CGSize(width: 40, height: 58)
        )
        #expect(layout1.origin.x < layout0.origin.x)
        #expect(layout1.angle == Angle.degrees(-13.0))

        // 3. 보안 검증: 미지원 스키마 버전 거부
        let badVersionPkg = NudgePetPackage(schemaVersion: 99, name: "Bad", framesBase64: ["aGVsbG8="])
        let badVersionData = try JSONEncoder().encode(badVersionPkg)
        #expect(throws: NudgePetValidationError.unsupportedSchemaVersion(99)) {
            _ = try NudgePetPackage.decodeAndValidate(data: badVersionData)
        }

        // 4. 보안 검증: 120프레임 DoS 상한 초과 거부
        let tooManyFramesPkg = NudgePetPackage(name: "TooMany", framesBase64: Array(repeating: "aGVsbG8=", count: 121))
        let tooManyFramesData = try JSONEncoder().encode(tooManyFramesPkg)
        #expect(throws: NudgePetValidationError.invalidFrameCount(121)) {
            _ = try NudgePetPackage.decodeAndValidate(data: tooManyFramesData)
        }

        // 5. 보안 검증: PNG 매직바이트 위조 거부
        let fakePngPkg = NudgePetPackage(name: "Fake", framesBase64: [Data("not-a-png".utf8).base64EncodedString()])
        let fakePngData = try JSONEncoder().encode(fakePngPkg)
        #expect(throws: NudgePetValidationError.invalidFrameImage(0)) {
            _ = try NudgePetPackage.decodeAndValidate(data: fakePngData)
        }
    }

    @Test("11개국 축하 국경일 국기 소품 자동 판정, 추모일 제외, 짧은 말풍선 명칭 및 수동 옵션 검증")
    func testNationalFlagHolidayAccessory() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        func makeDate(month: Int, day: Int) -> Date {
            cal.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
        }

        // 1. 한국 3.1절(대한독립만세) 및 광복절(8/15) 활성, 현충일(6/6 추모일) 제외
        let krMarchFirst = NationalHolidayCatalog.activeHoliday(at: makeDate(month: 3, day: 1), calendar: cal, regionCode: "KR")
        #expect(krMarchFirst?.shortTitle == "대한독립만세")
        let krLiberation = NationalHolidayCatalog.activeHoliday(at: makeDate(month: 8, day: 15), calendar: cal, regionCode: "KR")
        #expect(krLiberation?.shortTitle == "광복절")
        #expect(krLiberation?.flagEmoji == "🇰🇷")
        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(month: 6, day: 6), calendar: cal, regionCode: "KR") == nil)

        // 2. 미국(7/4), 독일(10/3), 네덜란드(4/27 활성, 5/4 추모일 제외)
        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(month: 7, day: 4), calendar: cal, regionCode: "US")?.shortTitle == "4th of July")
        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(month: 10, day: 3), calendar: cal, regionCode: "DE")?.shortTitle == "3. Oktober")
        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(month: 4, day: 27), calendar: cal, regionCode: "NL")?.shortTitle == "Koningsdag")
        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(month: 5, day: 4), calendar: cal, regionCode: "NL") == nil)

        // 3. 자동/수동 소품 해석 검증
        #expect(PetAccessoryOption.auto.resolvedAccessory(at: makeDate(month: 8, day: 15), calendar: cal, regionCode: "KR") == .nationalFlag)
        #expect(PetAccessoryOption.auto.resolvedAccessory(at: makeDate(month: 8, day: 15), calendar: cal, regionCode: "US") == nil)
        #expect(PetAccessoryOption.nationalFlag.resolvedAccessory(at: makeDate(month: 5, day: 1), calendar: cal, regionCode: "US") == .nationalFlag)
        #expect(PetAccessoryOption.none.resolvedAccessory(at: makeDate(month: 8, day: 15), calendar: cal, regionCode: "KR") == nil)

        // 4. 모든 11개국 기념일 명칭이 108pt 말풍선 1줄 한계(12자 이내)를 준수하는지 검증
        for holiday in NationalHolidayCatalog.holidays {
            #expect(!holiday.shortTitle.isEmpty && holiday.shortTitle.count <= 12)
        }

        // 5. Apple 순정 ISO 지역 기반 전 세계 국기 목록(가나다/알파벳순 전체 정렬) 검증
        let allKo = NationalHolidayCatalog.allFlagRegionCodes(language: .ko)
        #expect(allKo.count >= 200)
        #expect(Set(allKo).count == allKo.count)
        for sampleCode in ["KR", "US", "GB", "BR", "AU", "SE"] {
            #expect(allKo.contains(sampleCode))
            #expect(NationalHolidayCatalog.flagEmoji(for: sampleCode) != "🏳️")
        }

        // 6. 특수 앞발 감성 소품 5종(꽃다발·장미·벚꽃·데이지·하트) 이모지 및 렌더 스타일 매핑 검증
        #expect(NationalHolidayCatalog.specialPawCodes.count == 5)
        #expect(NationalHolidayCatalog.flagEmoji(for: "SPECIAL_BOUQUET") == "💐")
        #expect(NationalHolidayCatalog.flagEmoji(for: "SPECIAL_ROSE") == "🌹")
        #expect(NationalHolidayCatalog.flagEmoji(for: "SPECIAL_CHERRY_BLOSSOM") == "🌸")
        #expect(NationalHolidayCatalog.flagEmoji(for: "SPECIAL_BLOSSOM") == "🌼")
        #expect(NationalHolidayCatalog.flagEmoji(for: "SPECIAL_HEART") == "❤️")
        #expect(NationalHolidayCatalog.pawRenderStyle(for: "SPECIAL_BOUQUET") == .bouquet)
        #expect(NationalHolidayCatalog.pawRenderStyle(for: "SPECIAL_ROSE") == .stemVertical)
        #expect(NationalHolidayCatalog.pawRenderStyle(for: "SPECIAL_CHERRY_BLOSSOM") == .centered)
        #expect(NationalHolidayCatalog.pawRenderStyle(for: "KR") == .flagWithPole)
        #expect(NationalHolidayCatalog.isStandalonePawEmoji(for: "SPECIAL_ROSE") == true)
        #expect(NationalHolidayCatalog.isStandalonePawEmoji(for: "KR") == false)
    }

    @Test("모자(산타/갓/오리/눈사람) + 얼굴(선글라스) + 앞발(국기·소품) 3슬롯 동시 착용 및 배타 토글 검증")
    @MainActor
    func testMultiSlotAccessoryAndToggle() {
        let settings = AppSettings.shared
        let prevOption = settings.petAccessoryOption
        let prevHat = settings.manualHatAccessory
        let prevEyes = settings.manualEyesAccessory
        let prevPaw = settings.manualPawAccessory
        let prevRegion = settings.selectedFlagRegionCode
        defer {
            settings.petAccessoryOption = prevOption
            settings.manualHatAccessory = prevHat
            settings.manualEyesAccessory = prevEyes
            settings.manualPawAccessory = prevPaw
            settings.selectedFlagRegionCode = prevRegion
        }

        // 초기 상태: none
        settings.petAccessoryOption = .none
        settings.manualHatAccessory = nil
        settings.manualEyesAccessory = nil
        settings.manualPawAccessory = nil
        settings.selectedFlagRegionCode = nil

        // 1. 갓 선택 -> 모자 그룹에 갓 1개 활성
        settings.toggleManualHatAccessory(.gat)
        #expect(settings.petAccessoryOption == .custom)
        #expect(settings.resolvedPetAccessories() == [.gat])

        // 2. 작은 눈사람 선택 -> 모자 그룹 내 배타 교체
        settings.toggleManualHatAccessory(.miniSnowman)
        #expect(settings.resolvedPetAccessories() == [.miniSnowman])

        // 3. 선글라스 추가 -> 얼굴(선글라스) 아래, 모자(눈사람) 위 레이어 순서(Z-Order) 검증 + 에셋 무결성 확인
        #expect(PetSeasonalAccessory.gat.image != nil)
        #expect(PetSeasonalAccessory.sunglasses.image != nil)
        #expect(PetSeasonalAccessory.swirlGlasses.image != nil)
        settings.toggleManualEyesAccessory(.sunglasses)
        #expect(settings.resolvedPetAccessories() == [.sunglasses, .miniSnowman])

        // 3-2. 회오리 안경 선택 -> 얼굴 그룹 내 배타 교체 (머리 소품이 여전히 위 레이어)
        settings.toggleManualEyesAccessory(.swirlGlasses)
        #expect(settings.resolvedPetAccessories() == [.swirlGlasses, .miniSnowman])

        // 4. 장미(앞발) 추가 -> 3슬롯 동시 착용 (얼굴 -> 모자 -> 앞발 Z-Order) + 감성 소품 텍스트 요약 통일 검증
        settings.toggleManualFlagAccessory(regionCode: "SPECIAL_ROSE")
        #expect(settings.selectedFlagRegionCode == "SPECIAL_ROSE")
        #expect(settings.resolvedPetAccessories() == [.swirlGlasses, .miniSnowman, .nationalFlag])
        #expect(settings.accessoryMenuSummary(lang: .ko).contains("장미"))
        #expect(!settings.accessoryMenuSummary(lang: .ko).contains("🌹"))

        // 5. 눈사람 재클릭 -> 모자만 해제, 얼굴 + 앞발 유지
        settings.toggleManualHatAccessory(.miniSnowman)
        #expect(settings.resolvedPetAccessories() == [.swirlGlasses, .nationalFlag])

        // 6. 회오리 안경 재클릭 -> 얼굴 해제, 앞발 유지
        settings.toggleManualEyesAccessory(.swirlGlasses)
        #expect(settings.resolvedPetAccessories() == [.nationalFlag])

        // 7. 장미 재클릭 -> 앞발도 해제되어 none 복귀
        settings.toggleManualFlagAccessory(regionCode: "SPECIAL_ROSE")
        #expect(settings.petAccessoryOption == .none)
        #expect(settings.selectedFlagRegionCode == nil)
        #expect(settings.resolvedPetAccessories().isEmpty)
    }
}

// MARK: - 12. 사전 리팩토링 회귀 방지 및 아키텍처 계약 불변식 테스트
@Suite("Pre-Refactoring Invariant & Contract Tests")
struct RefactoringInvariantTests {

    @Test("NudgeSeries 패밀리 앱 공유 계약(SpecialEventManager ObservableObject) 컴파일 타임 잠금")
    func testNudgeSeriesObservableContractLock() {
        let observableContract: any ObservableObject = SpecialEventManager.shared
        #expect(observableContract is SpecialEventManager)
        #expect(SpecialEventManager.sharedAppGroupSuite == "group.com.rareram.nudge")
    }

    @Test("HTML 태그 제거(strippingHTMLTags) 정규식 동작 불변식 검증")
    func testStrippingHTMLTagsInvariant() {
        let raw = "Line 1<br>Line 2<br/><b>Bold</b> &amp; <i>Italic</i>\n\n\n\nLine 3"
        let cleaned = raw.strippingHTMLTags()
        #expect(cleaned == "Line 1\nLine 2\nBold & Italic\n\nLine 3")

        let plain = "  Plain meeting note  "
        #expect(plain.strippingHTMLTags() == "Plain meeting note")
    }

    @Test("전 세계 국기 코드 언어별 정렬 결정론성 및 15개국 축하 국경일 판정 검증")
    func testFlagSortingDeterminismAndExtendedHolidays() {
        let koFirst = NationalHolidayCatalog.allFlagRegionCodes(language: .ko)
        let koSecond = NationalHolidayCatalog.allFlagRegionCodes(language: .ko)
        #expect(koFirst.count >= 200)
        #expect(koFirst == koSecond)

        let enFirst = NationalHolidayCatalog.allFlagRegionCodes(language: .en)
        let enSecond = NationalHolidayCatalog.allFlagRegionCodes(language: .en)
        #expect(enFirst == enSecond)
        #expect(enFirst != koFirst)

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        func makeDate(_ m: Int, _ d: Int) -> Date {
            cal.date(from: DateComponents(year: 2026, month: m, day: d, hour: 12))!
        }

        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(6, 2), calendar: cal, regionCode: "IT")?.shortTitle == "2 Giugno")
        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(9, 7), calendar: cal, regionCode: "BR")?.shortTitle == "7 Setembro")
        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(6, 10), calendar: cal, regionCode: "PT")?.shortTitle == "10 de Junho")
        #expect(NationalHolidayCatalog.activeHoliday(at: makeDate(10, 29), calendar: cal, regionCode: "TR")?.shortTitle == "29 Ekim")
        #expect(NationalHolidayCatalog.supportedRegionCodes.count == 15)
        #expect(Set(NationalHolidayCatalog.supportedRegionCodes) == Set(NationalHolidayCatalog.holidays.map(\.regionCode)))
    }

    @Test("13개 공식 언어 메타데이터, 시스템 기본값 해석 및 언어 메뉴 정렬 불변식 검증")
    func testLanguageResolutionAndMenuOrderingInvariant() {
        let publicLangs = AppLanguage.allCases.filter { $0 != .system && !$0.isHidden }
        #expect(publicLangs.count == 13)
        #expect(!AppLanguage.system.title.isEmpty)
        #expect(!AppLanguage.system.resolvedCode.isEmpty)

        for lang in publicLangs {
            #expect(!lang.title.isEmpty)
            #expect(!L10n.tr(.settings, lang: lang).isEmpty)
        }

        let settings = AppSettings.shared
        let ordered = settings.availableLanguages(on: Date(timeIntervalSince1970: 0))
        #expect(ordered.first == .system)
        #expect(ordered.count >= 14)
        #expect(Set(ordered).count == ordered.count)
        if let deIdx = ordered.firstIndex(of: .de), let zhIdx = ordered.firstIndex(of: .zhHans) {
            #expect(deIdx < zhIdx)
        }
    }

    @Test("앞발 소품 이모지 및 렌더 스타일 매핑 불변식 검증")
    func testPawAccessoryMappingInvariant() {
        #expect(NationalHolidayCatalog.pawRenderStyle(for: "SPECIAL_BOUQUET") == .bouquet)
        #expect(NationalHolidayCatalog.pawRenderStyle(for: "SPECIAL_ROSE") == .stemVertical)
        #expect(NationalHolidayCatalog.pawRenderStyle(for: "SPECIAL_HEART") == .centered)
        #expect(NationalHolidayCatalog.pawRenderStyle(for: "KR") == .flagWithPole)
        #expect(NationalHolidayCatalog.flagEmoji(for: "KR") == "🇰🇷")
        #expect(NationalHolidayCatalog.flagEmoji(for: "SPECIAL_ROSE") == "🌹")
        #expect(BarPosition.left.bubbleArrowDirection == .left)
        #expect(BarPosition.right.bubbleArrowDirection == .right)
        #expect(BarPosition.bottom.bubbleArrowDirection == .bottom)
        #expect(AutumnLeavesEffectAsset.image(frameIndex: 0) != nil)
        #expect(CherryBlossomEffectAsset.image(frameIndex: 0) != nil)
        #expect(ThunderEffectAsset.image(frameIndex: 0) != nil)
        #expect(WinterSnowEffectAsset.image(frameIndex: 0) != nil)
    }

    @Test("업데이터 코드 서명 검증이 미서명·임시 번들을 거부하는지 검증")
    func testUpdateServiceSignatureVerificationGuard() {
        #expect(UpdateService.expectedTeamIdentifier == "UKK72XM6LB")
        let fakeBundleURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("UnsignedFakeNudgeLine_\(UUID().uuidString).app")
        try? FileManager.default.createDirectory(at: fakeBundleURL, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: fakeBundleURL) }

        #expect(UpdateService.isBundleSignedWithExpectedTeam(fakeBundleURL) == false)
        var didThrow = false
        do {
            try UpdateService.verifyDownloadedAppSignature(at: fakeBundleURL)
        } catch {
            didThrow = true
        }
        #expect(didThrow == true)
    }

    @Test("단축어 동적 NudgeLinePetQuery가 내장 5종을 반환하고 필터링하는지 검증")
    func testDynamicPetEntityQueryReturnsBuiltInsAndMatches() async throws {
        let query = NudgeLinePetQuery()
        let suggested = try await query.suggestedEntities()
        let builtInIDs = Set(suggested.filter { !$0.isCustom }.map(\.id))
        #expect(builtInIDs.count == 5)
        #expect(builtInIDs.contains("builtin:whiteTiger"))
        #expect(builtInIDs.contains("builtin:calicoCat"))

        let exact = try await query.entities(for: ["builtin:whiteTiger"])
        #expect(exact.count == 1)
        #expect(exact.first?.id == "builtin:whiteTiger")

        let matched = try await query.entities(matching: exact.first?.displayName ?? "")
        #expect(matched.contains(where: { $0.id == "builtin:whiteTiger" }))
    }

    @Test(".nudgepet 디코딩 RGBA 메모리 예산(30MB), 8MB 권장 경고, 120프레임 DoS 상한 및 IHDR 사전 차단 검증")
    func testNudgePetMemoryBudgetAndDoSGuards() throws {
        func makeSolidPNGBase64(width: Int, height: Int) throws -> String {
            let rep = NSBitmapImageRep(
                bitmapDataPlanes: nil,
                pixelsWide: width,
                pixelsHigh: height,
                bitsPerSample: 8,
                samplesPerPixel: 4,
                hasAlpha: true,
                isPlanar: false,
                colorSpaceName: .deviceRGB,
                bytesPerRow: width * 4,
                bitsPerPixel: 32
            )!
            if let ptr = rep.bitmapData {
                memset(ptr, 0, width * height * 4)
            }
            let png = try #require(rep.representation(using: .png, properties: [:]))
            return png.base64EncodedString()
        }

        // 1. 512x512 x 12장 = 12MB -> 허용 + 8MB 초과 권장 경고 플래그 true
        let png512 = try makeSolidPNGBase64(width: 512, height: 512)
        let mediumPkg = NudgePetPackage(name: "MediumPet", framesBase64: Array(repeating: png512, count: 12))
        let mediumDecoded = try NudgePetPackage.decodeAndValidate(data: try JSONEncoder().encode(mediumPkg))
        #expect(mediumDecoded.frames.count == 12)
        #expect(mediumDecoded.estimatedDecodedBytes == 512 * 512 * 4 * 12)
        #expect(mediumDecoded.exceedsRecommendedMemory == true)

        // 2. 1024x1024 x 8장 = 32MB (> 30MB) -> 메모리 예산 초과 즉시 차단
        let png1024 = try makeSolidPNGBase64(width: 1024, height: 1024)
        let heavyPkg = NudgePetPackage(name: "HeavyPet", framesBase64: Array(repeating: png1024, count: 8))
        let heavyData = try JSONEncoder().encode(heavyPkg)
        #expect(throws: NudgePetValidationError.decodedMemoryLimitExceeded(32 * 1024 * 1024)) {
            _ = try NudgePetPackage.decodeAndValidate(data: heavyData)
        }

        // 3. 16x16 x 121장 -> 120프레임 DoS 절대 상한 차단
        let png16 = try makeSolidPNGBase64(width: 16, height: 16)
        let dosPkg = NudgePetPackage(name: "DoSPet", framesBase64: Array(repeating: png16, count: 121))
        let dosData = try JSONEncoder().encode(dosPkg)
        #expect(throws: NudgePetValidationError.invalidFrameCount(121)) {
            _ = try NudgePetPackage.decodeAndValidate(data: dosData)
        }

        // 4. 위조 IHDR 대형 해상도(2048x2048) 헤더 -> 픽셀 디코딩 전 사전 차단 (Decompression Bomb 방어)
        var fakeIHDR = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]) // PNG signature
        fakeIHDR.append(contentsOf: [0x00, 0x00, 0x00, 0x0D]) // IHDR length (13)
        fakeIHDR.append(contentsOf: [0x49, 0x48, 0x44, 0x52]) // "IHDR"
        fakeIHDR.append(contentsOf: [0x00, 0x00, 0x08, 0x00]) // width = 2048
        fakeIHDR.append(contentsOf: [0x00, 0x00, 0x08, 0x00]) // height = 2048
        fakeIHDR.append(contentsOf: [0x08, 0x06, 0x00, 0x00, 0x00]) // bitDepth=8, RGBA
        let bombPkg = NudgePetPackage(name: "BombPet", framesBase64: [fakeIHDR.base64EncodedString()])
        let bombData = try JSONEncoder().encode(bombPkg)
        #expect(throws: NudgePetValidationError.frameResolutionTooLarge(0)) {
            _ = try NudgePetPackage.decodeAndValidate(data: bombData)
        }
    }

    @Test("특수 일정 키워드 매칭 및 오탐 차단 검증")
    func testSpecialScheduleKeywordMatchingAndReset() {
        #expect(SpecialEventManager.matchesSpecialScheduleKeyword(in: ["반지"]))
        #expect(SpecialEventManager.matchesSpecialScheduleKeyword(in: ["결혼반지 픽업"]))
        #expect(SpecialEventManager.matchesSpecialScheduleKeyword(in: ["커플반지 맞추기"]))
        #expect(SpecialEventManager.matchesSpecialScheduleKeyword(in: ["은반지가 예쁘다"]))
        #expect(SpecialEventManager.matchesSpecialScheduleKeyword(in: ["Pick up ring"]))
        #expect(SpecialEventManager.matchesSpecialScheduleKeyword(in: ["One Ring"]))
        #expect(SpecialEventManager.matchesSpecialScheduleKeyword(in: ["Lord of the Rings"]))
        #expect(SpecialEventManager.matchesSpecialScheduleKeyword(in: ["Ring Mom at 3pm"]))

        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["반지하 원룸 계약"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["반지층 공사"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["중반지점 통과"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["반지성주의 토론"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["반지름 계산"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["일반지식 퀴즈"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["bring snacks"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["spring planning"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["string theory"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["during meeting"]))
        #expect(!SpecialEventManager.matchesSpecialScheduleKeyword(in: ["phone ringing"]))
    }
}
