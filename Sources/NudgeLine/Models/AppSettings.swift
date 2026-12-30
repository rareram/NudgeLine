// 앱 전역 설정 모델 및 UserDefaults 영속화 관리
import Foundation
import SwiftUI
import AppKit
import Combine

// MARK: - 1. 환경설정 열거형 모델 (Enums)
public enum EventHoverStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case card = "card"                       // 액션 카드 (클래식)
    case liquidGlassCard = "liquidGlassCard" // 액션 카드 (리퀴드 글래스)
    case simpleInfo = "simpleInfo"           // 요약 말풍선 (초경량)

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .card: return L10n.tr(.styleActionCard, lang: lang)
        case .liquidGlassCard: return L10n.tr(.styleLiquidGlassCard, lang: lang)
        case .simpleInfo: return L10n.tr(.styleSummaryBubble, lang: lang)
        }
    }

    public func renderer() -> EventHoverStyleRenderer {
        switch self {
        case .card, .liquidGlassCard: return DetailCardHoverRenderer()
        case .simpleInfo: return SimpleInfoHoverRenderer()
        }
    }
}

public enum EventCardTheme: String, Codable, CaseIterable, Identifiable, Sendable {
    case adaptive = "adaptive"       // 시스템 테마 (자동)
    case dark = "dark"               // 다크
    case light = "light"             // 라이트

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .adaptive: return L10n.tr(.styleAdaptive, lang: lang)
        case .dark: return L10n.tr(.styleDark, lang: lang)
        case .light: return L10n.tr(.styleLight, lang: lang)
        }
    }

    public func isDark(for colorScheme: ColorScheme) -> Bool {
        switch self {
        case .adaptive:
            return colorScheme == .dark
        case .dark:
            return true
        case .light:
            return false
        }
    }
}

public enum CurrentTimeIndicatorStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case triangleTick = "triangleTick" // 삼각 틱 (타입 3)
    case roundDome = "roundDome"       // 라운드 돔 (타입 2)
    case block = "block"               // 돌출 블록 (타입 1)
    case pointRing = "pointRing"       // 포인트 링 (타입 4)

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .triangleTick: return L10n.tr(.styleTriangleTick, lang: lang)
        case .roundDome: return L10n.tr(.styleRoundDome, lang: lang)
        case .block: return L10n.tr(.styleBlock, lang: lang)
        case .pointRing: return L10n.tr(.stylePointRing, lang: lang)
        }
    }
}

public enum HangingPetType: String, Codable, CaseIterable, Identifiable, Sendable {
    case calicoCat   = "calicoCat"   // 삼색고양이
    case jindoDog    = "jindoDog"    // 진도백구
    case whiteTiger  = "whiteTiger"  // 백호 (기본 펫)
    case moonBear    = "moonBear"    // 반달곰
    case sapsaree    = "sapsaree"    // 삽살이
    case custom      = "custom"      // 사용자 설정 펫

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .calicoCat: return L10n.tr(.styleHangingCat, lang: lang)
        case .jindoDog: return L10n.tr(.styleHangingDog, lang: lang)
        case .whiteTiger: return L10n.tr(.styleHangingWhiteTiger, lang: lang)
        case .moonBear: return L10n.tr(.styleHangingMoonBear, lang: lang)
        case .sapsaree: return L10n.tr(.styleHangingSapsaree, lang: lang)
        case .custom: return L10n.tr(.styleCustomPet, lang: lang)
        }
    }
}

public enum PetHideStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case tailPeek = "tailPeek"       // 왼쪽으로 숨기 (꼬리 살랑)
    case headPeek = "headPeek"       // 오른쪽으로 숨기 (머리 빼꼼)
    case pop      = "pop"            // 없어지기 (팝/소멸)
    case vortex   = "vortex"         // 없어지기 (회오리)
    case squish   = "squish"         // 없어지기 (슬라임)
    case smoke    = "smoke"          // 없어지기 (연기)

    public static var allCases: [PetHideStyle] {
        [.tailPeek, .headPeek, .pop, .vortex, .squish, .smoke]
    }

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .tailPeek: return L10n.tr(.hideStyleTailPeek, lang: lang)
        case .headPeek: return L10n.tr(.hideStyleHeadPeek, lang: lang)
        case .pop:      return L10n.tr(.hideStylePop, lang: lang)
        case .vortex:   return L10n.tr(.hideStyleVortex, lang: lang)
        case .squish:   return L10n.tr(.hideStyleSquish, lang: lang)
        case .smoke:    return L10n.tr(.hideStyleSmoke, lang: lang)
        }
    }
}

public enum EventTriggerEffectType: String, Codable, CaseIterable, Identifiable, Sendable {
    case cherry  = "cherry"          // 체리 블라섬 (Cherry Blossom)
    case thunder = "thunder"         // 네온 썬더 (Neon Thunder)
    case autumn  = "autumn"          // 메이플 리프 (Maple Leaf)
    case winter  = "winter"          // 스노우 플러리 (Snow Flurry)

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .cherry:  return L10n.tr(.effectCherry, lang: lang)
        case .thunder: return L10n.tr(.effectThunder, lang: lang)
        case .autumn:  return L10n.tr(.effectAutumn, lang: lang)
        case .winter:  return L10n.tr(.effectWinter, lang: lang)
        }
    }

    public func image(frameIndex: Int) -> NSImage? {
        switch self {
        case .cherry:  return CherryBlossomEffectAsset.image(frameIndex: frameIndex)
        case .thunder: return ThunderEffectAsset.image(frameIndex: frameIndex)
        case .autumn:  return AutumnLeavesEffectAsset.image(frameIndex: frameIndex)
        case .winter:  return WinterSnowEffectAsset.image(frameIndex: frameIndex)
        }
    }
}

public enum PreEventAlertStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case timeline = "timeline"           // 타임라인 바 펄스
    case speechBubble = "speechBubble"   // 펫 말풍선

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .timeline:     return L10n.tr(.preEventAlertStyleTimeline, lang: lang)
        case .speechBubble: return L10n.tr(.preEventAlertStyleBubble, lang: lang)
        }
    }
}

public enum PreEventAlertLevel: String, Codable, CaseIterable, Identifiable, Sendable {
    case basic = "basic"         // 기본 (중요·회의)
    case detailed = "detailed"   // 상세 (전체·3분 전 추가)

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .basic:    return L10n.tr(.preEventAlertLevelBasic, lang: lang)
        case .detailed: return L10n.tr(.preEventAlertLevelDetailed, lang: lang)
        }
    }
}

public enum BarStyleMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case adaptive = "adaptive"       // 시스템 테마 (자동)
    case dark = "dark"               // 다크
    case light = "light"             // 라이트
    case custom = "custom"           // 사용자 정의 색상

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .adaptive: return L10n.tr(.styleAdaptive, lang: lang)
        case .dark: return L10n.tr(.styleDark, lang: lang)
        case .light: return L10n.tr(.styleLight, lang: lang)
        case .custom: return L10n.tr(.styleCustom, lang: lang)
        }
    }
}

public enum BarPosition: String, Codable, CaseIterable, Identifiable, Sendable {
    case left = "left"               // 화면 좌측
    case right = "right"             // 화면 우측
    case bottom = "bottom"           // 화면 하단

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .left: return L10n.tr(.positionLeft, lang: lang)
        case .right: return L10n.tr(.positionRight, lang: lang)
        case .bottom: return L10n.tr(.positionBottom, lang: lang)
        }
    }

    public var isHorizontal: Bool {
        return self == .bottom
    }
}

public enum PreferredMapService: String, Codable, CaseIterable, Identifiable, Sendable {
    case apple         = "apple"
    case google        = "google"
    case openStreetMap = "openstreetmap"
    case naver         = "naver"
    case kakao         = "kakao"

    public var id: String { rawValue }

    public static func availableCases(for language: AppLanguage) -> [PreferredMapService] {
        if language.isKorean {
            return [.apple, .google, .openStreetMap, .naver, .kakao]
        } else {
            return [.apple, .google, .openStreetMap]
        }
    }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .apple:         return L10n.tr(.mapServiceApple, lang: lang)
        case .google:        return L10n.tr(.mapServiceGoogle, lang: lang)
        case .openStreetMap: return L10n.tr(.mapServiceOpenStreetMap, lang: lang)
        case .naver:         return L10n.tr(.mapServiceNaver, lang: lang)
        case .kakao:         return L10n.tr(.mapServiceKakao, lang: lang)
        }
    }

    public func url(for location: String) -> URL? {
        let trimmed = location.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        // 쿼리 파라미터 및 경로 구분자(&, =, ?, +, /)를 안전하게 이스케이프하기 위한 캐릭터셋
        var safeQuerySet = CharacterSet.urlQueryAllowed
        safeQuerySet.remove(charactersIn: "&=?+/")
        guard let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: safeQuerySet) else {
            return nil
        }
        switch self {
        case .apple:
            return URL(string: "maps://?q=\(encoded)") ?? URL(string: "https://maps.apple.com/?q=\(encoded)")
        case .google:
            return URL(string: "https://www.google.com/maps/search/?api=1&query=\(encoded)")
        case .openStreetMap:
            return URL(string: "https://www.openstreetmap.org/search?query=\(encoded)")
        case .naver:
            return URL(string: "https://map.naver.com/v5/search/\(encoded)")
        case .kakao:
            return URL(string: "https://map.kakao.com/link/search/\(encoded)")
        }
    }
}

public enum ReminderMarkerStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case flag = "flag"         // 깃발 심볼 (기본)
    case diamond = "diamond"   // 다이아몬드 심볼
    case heart = "heart"       // 하트 심볼
    case star = "star"         // 별 심볼
    case petItem = "petItem"   // 펫 먹이·간식

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .flag: return L10n.tr(.reminderStyleFlag, lang: lang)
        case .diamond: return L10n.tr(.reminderStyleDiamond, lang: lang)
        case .heart: return L10n.tr(.reminderStyleHeart, lang: lang)
        case .star: return L10n.tr(.reminderStyleStar, lang: lang)
        case .petItem: return L10n.tr(.reminderStylePetItem, lang: lang)
        }
    }

    public var symbolName: String {
        switch self {
        case .flag: return "flag.fill"
        case .diamond: return "diamond.fill"
        case .heart: return "heart.fill"
        case .star: return "star.fill"
        case .petItem: return "star.fill"
        }
    }

    // 펫 종류에 따른 먹이 이모지
    public func snackEmoji(for petType: HangingPetType) -> String {
        switch petType {
        case .whiteTiger: return "🥩"
        case .jindoDog, .sapsaree: return "🦴"
        case .calicoCat: return "🐟"
        case .moonBear: return "🍯"
        case .custom:
            if let petId = AppSettings.shared.selectedCustomPetId,
               let customPet = CustomPetService.shared.customPets.first(where: { $0.id == petId }),
               !customPet.snackEmoji.isEmpty {
                return customPet.snackEmoji
            }
            return "⭐"
        }
    }
}

// MARK: - 2. 앱 전역 설정 저장소 본체 (AppSettings)
public final class AppSettings: ObservableObject {
    public static let shared = AppSettings()

    // MARK: 2-1. UserDefaults 저장소 키
    private enum Keys {
        static let language = "settings_language"
        static let preferredMapService = "settings_preferred_map_service"
        static let eventHoverStyle = "settings_event_hover_style"
        static let eventCardTheme = "settings_event_card_theme"
        static let cardOpacity = "settings_card_opacity"
        static let barPosition = "settings_bar_position"
        static let showOnAllScreens = "settings_show_on_all_screens"
        static let startHour = "settings_start_hour"
        static let startMinute = "settings_start_minute"
        static let endHour = "settings_end_hour"
        static let endMinute = "settings_end_minute"
        static let is24HourMode = "settings_is_24hour_mode"
        static let barWidth = "settings_bar_width"
        static let expandOnHover = "settings_expand_on_hover"
        static let hoverWidth = "settings_hover_width"
        static let calendarVisibility = "settings_calendar_visibility"
        static let calendarCustomColors = "settings_calendar_custom_colors"
        static let barStyleMode = "settings_bar_style_mode"
        static let trackColorHex = "settings_track_color_hex"
        static let trackOpacity = "settings_track_opacity"
        static let currentTimeColorHex = "settings_current_time_color_hex"
        static let currentTimeIndicatorStyle = "settings_current_time_indicator_style"
        static let enableIndicatorRim = "settings_enable_indicator_rim"
        static let enableIndicatorGlow = "settings_enable_indicator_glow"
        static let enablePreEventAlert = "settings_enable_pre_event_alert"
        static let preEventAlertStyle = "settings_pre_event_alert_style"
        static let preEventAlertLevel = "settings_pre_event_alert_level"
        static let preEventAlertMinutes = "settings_pre_event_alert_minutes"
        static let enableEventTriggerEffect = "settings_enable_event_trigger_effect"
        static let enableHourlyAlertEffect = "settings_enable_hourly_alert_effect"
        static let eventTriggerEffectType = "settings_event_trigger_effect_type"
        static let isPetEnabled = "settings_is_pet_enabled"
        static let globalHotkeys = "settings_global_hotkeys"
        static let selectedPetType = "settings_selected_pet_type"
        static let selectedCustomPetId = "settings_selected_custom_pet_id"
        static let petHideStyle = "settings_pet_hide_style"
        static let petAccessoryOption = "settings_pet_accessory_option"
        static let manualHatAccessory = "settings_manual_hat_accessory"
        static let manualEyesAccessory = "settings_manual_eyes_accessory"
        static let manualPawAccessory = "settings_manual_paw_accessory"
        static let selectedFlagRegionCode = "settings_selected_flag_region_code"
        static let enableSegmentRim = "settings_enable_segment_rim"
        static let enableSegmentGlow = "settings_enable_segment_glow"
        static let dimPastEvents = "settings_dim_past_events"
        static let showDeclinedEvents = "settings_show_declined_events"
        static let hideOnScreenShare = "settings_hide_on_screen_share"
        static let hideOnFullScreen = "settings_hide_on_full_screen"
        static let enableURLScheme = "settings_enable_url_scheme"
        static let enableReminders = "settings_enable_reminders"
        static let reminderProximityMinutes = "settings_reminder_proximity_minutes"
        static let reminderMarkerStyle = "settings_reminder_marker_style"
        static let enableReminderMarkerGlow = "settings_enable_reminder_marker_glow"
        static let clearPastReminderMarkers = "settings_clear_past_reminder_markers"
        static let reminderVisibility = "settings_reminder_visibility"
        static let enablePetSnooze = "settings_enable_pet_snooze"
        static let petSnoozeDurationMinutes = "settings_pet_snooze_duration_minutes"
    }

    private let defaults = UserDefaults.standard

    // MARK: 2-2. 관찰 가능한 상태 프로퍼티 (@Published)
    @Published public var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: Keys.language)
            // 비한국어 환경으로 전환 시 한국 전용 지도 서비스가 선택되어 있으면 Apple 지도로 자동 정규화
            if !language.isKorean && (preferredMapService == .naver || preferredMapService == .kakao) {
                preferredMapService = .apple
            }
        }
    }

    @Published public var preferredMapService: PreferredMapService {
        didSet { defaults.set(preferredMapService.rawValue, forKey: Keys.preferredMapService) }
    }

    public var effectivePreferredMapService: PreferredMapService {
        if !language.isKorean && (preferredMapService == .naver || preferredMapService == .kakao) {
            return .apple
        }
        return preferredMapService
    }

    @Published public var eventHoverStyle: EventHoverStyle {
        didSet { defaults.set(eventHoverStyle.rawValue, forKey: Keys.eventHoverStyle) }
    }

    @Published public var eventCardTheme: EventCardTheme {
        didSet { defaults.set(eventCardTheme.rawValue, forKey: Keys.eventCardTheme) }
    }

    @Published public var cardOpacity: Double {
        didSet { defaults.set(cardOpacity, forKey: Keys.cardOpacity) }
    }

    @Published public var currentTimeIndicatorStyle: CurrentTimeIndicatorStyle {
        didSet { defaults.set(currentTimeIndicatorStyle.rawValue, forKey: Keys.currentTimeIndicatorStyle) }
    }

    @Published public var enableIndicatorRim: Bool {
        didSet { defaults.set(enableIndicatorRim, forKey: Keys.enableIndicatorRim) }
    }

    @Published public var enableIndicatorGlow: Bool {
        didSet { defaults.set(enableIndicatorGlow, forKey: Keys.enableIndicatorGlow) }
    }

    @Published public var enableEventTriggerEffect: Bool {
        didSet { defaults.set(enableEventTriggerEffect, forKey: Keys.enableEventTriggerEffect) }
    }

    @Published public var enableHourlyAlertEffect: Bool {
        didSet { defaults.set(enableHourlyAlertEffect, forKey: Keys.enableHourlyAlertEffect) }
    }

    @Published public var eventTriggerEffectType: EventTriggerEffectType {
        didSet { defaults.set(eventTriggerEffectType.rawValue, forKey: Keys.eventTriggerEffectType) }
    }

    @Published public var isPetEnabled: Bool {
        didSet { defaults.set(isPetEnabled, forKey: Keys.isPetEnabled) }
    }

    @Published public var selectedPetType: HangingPetType {
        didSet { defaults.set(selectedPetType.rawValue, forKey: Keys.selectedPetType) }
    }

    @Published public var petHideStyle: PetHideStyle {
        didSet { defaults.set(petHideStyle.rawValue, forKey: Keys.petHideStyle) }
    }

    @Published public var petAccessoryOption: PetAccessoryOption {
        didSet { defaults.set(petAccessoryOption.rawValue, forKey: Keys.petAccessoryOption) }
    }

    @Published public var manualHatAccessory: PetSeasonalAccessory? {
        didSet { defaults.set(manualHatAccessory?.rawValue, forKey: Keys.manualHatAccessory) }
    }

    @Published public var manualEyesAccessory: PetSeasonalAccessory? {
        didSet { defaults.set(manualEyesAccessory?.rawValue, forKey: Keys.manualEyesAccessory) }
    }

    @Published public var manualPawAccessory: PetSeasonalAccessory? {
        didSet { defaults.set(manualPawAccessory?.rawValue, forKey: Keys.manualPawAccessory) }
    }

    /// 수동 국기 선택 국가 코드 (nil이면 macOS 시스템 지역 자동)
    @Published public var selectedFlagRegionCode: String? {
        didSet { defaults.set(selectedFlagRegionCode, forKey: Keys.selectedFlagRegionCode) }
    }

    public var effectiveFlagRegionCode: String? {
        selectedFlagRegionCode ?? NationalHolidayCatalog.currentRegionCode
    }

    public func resolvedPetAccessories(
        at date: Date = Date(),
        calendar: Calendar = Calendar.current
    ) -> [PetSeasonalAccessory] {
        petAccessoryOption.resolvedAccessories(
            at: date,
            calendar: calendar,
            regionCode: effectiveFlagRegionCode,
            manualHat: manualHatAccessory,
            manualEyes: manualEyesAccessory,
            manualPaw: manualPawAccessory
        )
    }

    public func toggleManualHatAccessory(_ accessory: PetSeasonalAccessory) {
        guard accessory.slot == .hat else { return }
        if petAccessoryOption != .custom {
            manualHatAccessory = accessory
            manualEyesAccessory = nil
            manualPawAccessory = (petAccessoryOption == .nationalFlag) ? .nationalFlag : nil
            petAccessoryOption = .custom
        } else if manualHatAccessory == accessory {
            manualHatAccessory = nil
            if manualEyesAccessory == nil && manualPawAccessory == nil {
                petAccessoryOption = .none
            }
        } else {
            manualHatAccessory = accessory
        }
    }

    public func toggleManualEyesAccessory(_ accessory: PetSeasonalAccessory) {
        guard accessory.slot == .eyes else { return }
        if petAccessoryOption != .custom {
            manualHatAccessory = (petAccessoryOption == .santaHat) ? .santaHat : nil
            manualEyesAccessory = accessory
            manualPawAccessory = (petAccessoryOption == .nationalFlag) ? .nationalFlag : nil
            petAccessoryOption = .custom
        } else if manualEyesAccessory == accessory {
            manualEyesAccessory = nil
            if manualHatAccessory == nil && manualPawAccessory == nil {
                petAccessoryOption = .none
            }
        } else {
            manualEyesAccessory = accessory
        }
    }

    public func toggleManualFlagAccessory(regionCode: String? = nil) {
        if let regionCode {
            if petAccessoryOption == .custom && manualPawAccessory == .nationalFlag && selectedFlagRegionCode == regionCode {
                manualPawAccessory = nil
                selectedFlagRegionCode = nil
                if manualHatAccessory == nil && manualEyesAccessory == nil {
                    petAccessoryOption = .none
                }
                return
            }
            selectedFlagRegionCode = regionCode
            if petAccessoryOption != .custom {
                manualHatAccessory = (petAccessoryOption == .santaHat) ? .santaHat : nil
                manualEyesAccessory = nil
                petAccessoryOption = .custom
            }
            manualPawAccessory = .nationalFlag
            return
        }

        // 시스템 지역 국기 토글
        if petAccessoryOption != .custom {
            manualHatAccessory = (petAccessoryOption == .santaHat) ? .santaHat : nil
            manualEyesAccessory = nil
            selectedFlagRegionCode = nil
            manualPawAccessory = .nationalFlag
            petAccessoryOption = .custom
        } else if manualPawAccessory == .nationalFlag && selectedFlagRegionCode == nil {
            manualPawAccessory = nil
            if manualHatAccessory == nil && manualEyesAccessory == nil {
                petAccessoryOption = .none
            }
        } else {
            selectedFlagRegionCode = nil
            manualPawAccessory = .nationalFlag
        }
    }

    public func accessoryMenuSummary(lang: AppLanguage) -> String {
        switch petAccessoryOption {
        case .auto:
            return L10n.tr(.petAccessoryAuto, lang: lang)
        case .none:
            return L10n.tr(.petAccessoryNone, lang: lang)
        case .santaHat:
            return L10n.tr(.petAccessorySantaHat, lang: lang)
        case .nationalFlag:
            return "\(NationalHolidayCatalog.flagEmoji(for: effectiveFlagRegionCode)) \(L10n.tr(.petAccessoryFlag, lang: lang))"
        case .custom:
            var parts: [String] = []
            if let hat = manualHatAccessory {
                parts.append(hat.title(lang: lang))
            }
            if let eyes = manualEyesAccessory {
                parts.append(eyes.title(lang: lang))
            }
            if manualPawAccessory == .nationalFlag {
                let code = effectiveFlagRegionCode
                if let code, NationalHolidayCatalog.isStandalonePawEmoji(for: code) {
                    parts.append(NationalHolidayCatalog.localizedSpecialPawName(for: code, language: lang))
                } else {
                    parts.append(NationalHolidayCatalog.flagEmoji(for: code))
                }
            }
            return parts.isEmpty ? L10n.tr(.petAccessoryNone, lang: lang) : parts.joined(separator: " · ")
        }
    }

    @Published public var selectedCustomPetId: String? {
        didSet { defaults.set(selectedCustomPetId, forKey: Keys.selectedCustomPetId) }
    }

    // macOS 집중 모드 필터 런타임 오버라이드 (영속 저장하지 않아 집중 모드 종료 시 원본 설정 100% 보존)
    @Published public var focusFilterHideTimelineBar: Bool = false
    @Published public var focusFilterHidePet: Bool = false

    public var effectiveIsPetVisible: Bool {
        isPetEnabled && !focusFilterHidePet
    }

    public func applyFocusFilter(hideTimelineBar: Bool, hidePet: Bool) {
        if focusFilterHideTimelineBar != hideTimelineBar {
            focusFilterHideTimelineBar = hideTimelineBar
        }
        if focusFilterHidePet != hidePet {
            focusFilterHidePet = hidePet
        }
    }

    // 글로벌 단축키 설정 (기본값 미지정으로 타 앱 충돌 방지)
    @Published public var globalHotkeys: [GlobalHotkeyAction: GlobalHotkeyCombo] = [:] {
        didSet { saveGlobalHotkeys() }
    }

    public func hotkey(for action: GlobalHotkeyAction) -> GlobalHotkeyCombo? {
        globalHotkeys[action]
    }

    public func setHotkey(_ combo: GlobalHotkeyCombo?, for action: GlobalHotkeyAction) {
        if let combo, combo.isValidForGlobalRegistration {
            // 동일 단축키가 다른 액션에 이미 지정되어 있으면 충돌 방지를 위해 기존 바인딩 해제
            for (existingAction, existingCombo) in globalHotkeys where existingAction != action && existingCombo == combo {
                globalHotkeys.removeValue(forKey: existingAction)
            }
            globalHotkeys[action] = combo
        } else if combo == nil {
            globalHotkeys.removeValue(forKey: action)
        }
        GlobalHotkeyService.shared.registerAll(from: self)
    }

    private func saveGlobalHotkeys() {
        var rawDict: [String: GlobalHotkeyCombo] = [:]
        for (action, combo) in globalHotkeys {
            rawDict[action.rawValue] = combo
        }
        if let data = try? JSONEncoder().encode(rawDict) {
            defaults.set(data, forKey: Keys.globalHotkeys)
        }
    }

    // 로컬 개발 빌드 판별 (Bundle ID 접미사 및 컴파일 플래그)
    public var isDevBuild: Bool {
        #if LOCAL_DEV
        return true
        #else
        return Bundle.main.bundleIdentifier?.hasSuffix(".dev") ?? false
        #endif
    }

    @Published public var barStyleMode: BarStyleMode {
        didSet { defaults.set(barStyleMode.rawValue, forKey: Keys.barStyleMode) }
    }

    @Published public var trackColorHex: String {
        didSet { defaults.set(trackColorHex, forKey: Keys.trackColorHex) }
    }

    @Published public var trackOpacity: Double {
        didSet { defaults.set(trackOpacity, forKey: Keys.trackOpacity) }
    }

    @Published public var currentTimeColorHex: String {
        didSet { defaults.set(currentTimeColorHex, forKey: Keys.currentTimeColorHex) }
    }

    @Published public var barPosition: BarPosition {
        didSet { defaults.set(barPosition.rawValue, forKey: Keys.barPosition) }
    }

    @Published public var showOnAllScreens: Bool {
        didSet { defaults.set(showOnAllScreens, forKey: Keys.showOnAllScreens) }
    }

    @Published public var hideOnScreenShare: Bool {
        didSet { defaults.set(hideOnScreenShare, forKey: Keys.hideOnScreenShare) }
    }

    @Published public var hideOnFullScreen: Bool {
        didSet { defaults.set(hideOnFullScreen, forKey: Keys.hideOnFullScreen) }
    }
    @Published public var enableURLScheme: Bool {
        didSet { defaults.set(enableURLScheme, forKey: Keys.enableURLScheme) }
    }

    @Published public var startHour: Int {
        didSet { defaults.set(startHour, forKey: Keys.startHour) }
    }

    @Published public var startMinute: Int {
        didSet { defaults.set(startMinute, forKey: Keys.startMinute) }
    }

    @Published public var endHour: Int {
        didSet { defaults.set(endHour, forKey: Keys.endHour) }
    }

    @Published public var endMinute: Int {
        didSet { defaults.set(endMinute, forKey: Keys.endMinute) }
    }

    @Published public var is24HourMode: Bool {
        didSet { defaults.set(is24HourMode, forKey: Keys.is24HourMode) }
    }

    @Published public var barWidth: CGFloat {
        didSet { defaults.set(Double(barWidth), forKey: Keys.barWidth) }
    }

    @Published public var expandOnHover: Bool {
        didSet { defaults.set(expandOnHover, forKey: Keys.expandOnHover) }
    }

    @Published public var hoverWidth: CGFloat {
        didSet { defaults.set(Double(hoverWidth), forKey: Keys.hoverWidth) }
    }

    @Published public var calendarVisibility: [String: Bool] {
        didSet { defaults.set(calendarVisibility, forKey: Keys.calendarVisibility) }
    }

    @Published public var calendarCustomColors: [String: String] {
        didSet { defaults.set(calendarCustomColors, forKey: Keys.calendarCustomColors) }
    }

    @Published public var enableSegmentRim: Bool {
        didSet { defaults.set(enableSegmentRim, forKey: Keys.enableSegmentRim) }
    }

    @Published public var enableSegmentGlow: Bool {
        didSet { defaults.set(enableSegmentGlow, forKey: Keys.enableSegmentGlow) }
    }

    @Published public var dimPastEvents: Bool {
        didSet { defaults.set(dimPastEvents, forKey: Keys.dimPastEvents) }
    }

    @Published public var showDeclinedEvents: Bool {
        didSet { defaults.set(showDeclinedEvents, forKey: Keys.showDeclinedEvents) }
    }

    @Published public var enablePreEventAlert: Bool {
        didSet { defaults.set(enablePreEventAlert, forKey: Keys.enablePreEventAlert) }
    }

    @Published public var preEventAlertStyle: PreEventAlertStyle {
        didSet { defaults.set(preEventAlertStyle.rawValue, forKey: Keys.preEventAlertStyle) }
    }

    @Published public var preEventAlertLevel: PreEventAlertLevel {
        didSet { defaults.set(preEventAlertLevel.rawValue, forKey: Keys.preEventAlertLevel) }
    }

    @Published public var preEventAlertMinutes: Int {
        didSet { defaults.set(preEventAlertMinutes, forKey: Keys.preEventAlertMinutes) }
    }

    @Published public var enableReminders: Bool {
        didSet { defaults.set(enableReminders, forKey: Keys.enableReminders) }
    }

    @Published public var reminderProximityMinutes: Int {
        didSet { defaults.set(reminderProximityMinutes, forKey: Keys.reminderProximityMinutes) }
    }

    @Published public var reminderMarkerStyle: ReminderMarkerStyle {
        didSet { defaults.set(reminderMarkerStyle.rawValue, forKey: Keys.reminderMarkerStyle) }
    }

    @Published public var enableReminderMarkerGlow: Bool {
        didSet { defaults.set(enableReminderMarkerGlow, forKey: Keys.enableReminderMarkerGlow) }
    }

    @Published public var clearPastReminderMarkers: Bool {
        didSet { defaults.set(clearPastReminderMarkers, forKey: Keys.clearPastReminderMarkers) }
    }

    @Published public var reminderVisibility: [String: Bool] {
        didSet { defaults.set(reminderVisibility, forKey: Keys.reminderVisibility) }
    }

    @Published public var enablePetSnooze: Bool {
        didSet { defaults.set(enablePetSnooze, forKey: Keys.enablePetSnooze) }
    }

    @Published public var petSnoozeDurationMinutes: Int {
        didSet { defaults.set(petSnoozeDurationMinutes, forKey: Keys.petSnoozeDurationMinutes) }
    }

    @Published public var isSpecialSessionUnlocked: Bool = false {
        didSet { syncSharedEventState() }
    }
    @Published public var isSpecialSessionDismissedTonight: Bool = false {
        didSet { syncSharedEventState() }
    }
    @Published public var hasSpecialCalendarKeyword: Bool = false {
        didSet {
            updateSpecialKeywordCarryover()
            syncSharedEventState()
        }
    }
    @Published public var hasSpecialReminderKeyword: Bool = false {
        didSet {
            updateSpecialKeywordCarryover()
            syncSharedEventState()
        }
    }
    @Published public private(set) var specialBoundaryTick: Int = 0
    private var specialKeywordCarryoverUntil: Date? = nil
    private var lastSpecialActiveState: Bool = false

    private func updateSpecialKeywordCarryover(now: Date = Date(), calendar: Calendar = Calendar.current) {
        let hour = calendar.component(.hour, from: now)
        if hasSpecialCalendarKeyword || hasSpecialReminderKeyword {
            if hour >= 7 {
                specialKeywordCarryoverUntil = SpecialEventManager.nextMorningBoundary(from: now, calendar: calendar)
            }
        } else if hour >= 7 {
            specialKeywordCarryoverUntil = nil
        }
    }

    public func isSpecialScheduleKeywordActive(on date: Date = Date(), calendar: Calendar = Calendar.current) -> Bool {
        let hour = calendar.component(.hour, from: date)
        if hour >= 7 {
            return hasSpecialCalendarKeyword || hasSpecialReminderKeyword
        }
        if let until = specialKeywordCarryoverUntil {
            return date < until
        }
        return false
    }

    // MARK: - 넛지 시리즈 공유 인터페이스 (Series Bridge)
    /// 패밀리 앱 연동 전용 브릿지 네임스페이스
    public var seriesBridge: NudgeSeriesBridge {
        NudgeSeriesBridge(settings: self)
    }

    /// [NudgeSeries IPC Bridge] 패밀리 앱 공유 상태 동기화
    public func syncSharedEventState(at date: Date = Date()) {
        seriesBridge.syncSharedEventState(at: date)
    }

    /// [NudgeSeries IPC Bridge] 패밀리 앱 질의용 특수 이벤트 일자 판정
    public func isSpecialEventDay(on date: Date = Date()) -> Bool {
        return seriesBridge.isSpecialEventDay(on: date)
    }

    public func isSpecialLanguageAvailable(on date: Date = Date(), calendar: Calendar = Calendar.current) -> Bool {
        guard !isSpecialSessionDismissedTonight else { return false }
        return isSpecialScheduleKeywordActive(on: date, calendar: calendar)
            || SpecialEventManager.shared.isHiddenLanguageUnlocked(at: date, calendar: calendar)
    }

    public func isSpecialNightEffectActive(on date: Date = Date(), calendar: Calendar = Calendar.current) -> Bool {
        isSpecialLanguageAvailable(on: date, calendar: calendar)
            && SpecialEventManager.isNightVisualWindow(at: date, calendar: calendar)
    }

    /// [Background Lifecycle Guard] 1초 타이머에서 호출되어 07:00 경계 만료 시 시스템 언어 및 상태 자동 복구
    public func checkSpecialExpiration(on date: Date = Date(), calendar: Calendar = Calendar.current) {
        let isActiveNow = isSpecialLanguageAvailable(on: date, calendar: calendar)
        if language.isHidden && !isActiveNow {
            language = .system
        }
        if isActiveNow != lastSpecialActiveState {
            lastSpecialActiveState = isActiveNow
            specialBoundaryTick += 1
        }
    }

    /// 세션 상태 초기화 및 기본 언어 복귀
    public func resetSpecialSession() {
        isSpecialSessionDismissedTonight = true
        specialKeywordCarryoverUntil = nil
        language = .system
    }

    /// 현재 시점에 노출 가능한 언어 목록 반환 (시스템 기본값 고정 + en_US 기준 라틴→키릴→CJK 고정 정렬)
    public func availableLanguages(on date: Date = Date()) -> [AppLanguage] {
        let latinFirstLocale = Locale(identifier: "en_US")
        let standard = AppLanguage.allCases
            .filter { $0 != .system && !$0.isHidden }
            .sorted { lhs, rhs in
                let cmp = lhs.title.compare(rhs.title, options: [.caseInsensitive, .numeric], locale: latinFirstLocale)
                return cmp == .orderedSame ? (lhs.rawValue < rhs.rawValue) : (cmp == .orderedAscending)
            }
        var result: [AppLanguage] = [.system]
        if isSpecialLanguageAvailable(on: date) {
            result.append(.sindarin)
        }
        result.append(contentsOf: standard)
        return result
    }

    @Published public var snoozeUntil: Date? = nil

    public var isPetSnoozed: Bool {
        guard enablePetSnooze, let until = snoozeUntil else { return false }
        return until > Date()
    }

    public var remainingSnoozeMinutes: Int {
        guard let until = snoozeUntil else { return 0 }
        let remainingSec = until.timeIntervalSinceNow
        guard remainingSec > 0 else { return 0 }
        return max(1, Int(ceil(remainingSec / 60.0)))
    }

    /// [Background Lifecycle Guard] 스누즈 잔여 시간 비율 (0.0 ~ 1.0) 계산 (타임라인 바 원형 게이지용)
    public var remainingSnoozeRatio: Double {
        guard let until = snoozeUntil else { return 0.0 }
        let totalSec = Double(max(1, petSnoozeDurationMinutes)) * 60.0
        let remainingSec = until.timeIntervalSinceNow
        guard remainingSec > 0 else { return 0.0 }
        return min(1.0, max(0.0, remainingSec / totalSec))
    }

    public func togglePetSnooze() {
        guard enablePetSnooze else { return }
        if isPetSnoozed {
            snoozeUntil = nil
        } else {
            snoozeUntil = Date().addingTimeInterval(Double(petSnoozeDurationMinutes) * 60.0)
        }
    }

    /// [Background Lifecycle Guard] 1초 타이머에서 호출되어 스누즈 만료 시 펫 상태 자동 복구
    public func checkSnoozeExpiration(at date: Date = Date()) {
        guard let until = snoozeUntil else { return }
        if date >= until {
            snoozeUntil = nil
        }
    }

    // MARK: 2-3. 초기화 (UserDefaults 영속 데이터 로드 및 마이그레이션)
    private init() {
        let savedLang = defaults.string(forKey: Keys.language) ?? AppLanguage.system.rawValue
        let resolvedLang = AppLanguage(rawValue: savedLang) ?? .system
        self.language = resolvedLang

        let savedMapService = defaults.string(forKey: Keys.preferredMapService) ?? PreferredMapService.apple.rawValue
        let loadedMapService = PreferredMapService(rawValue: savedMapService) ?? .apple
        if !resolvedLang.isKorean && (loadedMapService == .naver || loadedMapService == .kakao) {
            self.preferredMapService = .apple
        } else {
            self.preferredMapService = loadedMapService
        }

        let savedHoverStyle = defaults.string(forKey: Keys.eventHoverStyle) ?? EventHoverStyle.card.rawValue
        self.eventHoverStyle = EventHoverStyle(rawValue: savedHoverStyle) ?? .card

        let savedCardTheme = defaults.string(forKey: Keys.eventCardTheme) ?? EventCardTheme.adaptive.rawValue
        self.eventCardTheme = EventCardTheme(rawValue: savedCardTheme) ?? .adaptive

        let savedOpacity = defaults.double(forKey: Keys.cardOpacity)
        self.cardOpacity = savedOpacity > 0 ? savedOpacity : 0.30

        let savedBarStyle = defaults.string(forKey: Keys.barStyleMode) ?? BarStyleMode.adaptive.rawValue
        self.barStyleMode = BarStyleMode(rawValue: savedBarStyle) ?? .adaptive

        self.trackColorHex = defaults.string(forKey: Keys.trackColorHex) ?? "#000000"
        let savedTrackOpacity = defaults.double(forKey: Keys.trackOpacity)
        self.trackOpacity = savedTrackOpacity > 0 ? savedTrackOpacity : 0.20

        self.currentTimeColorHex = defaults.string(forKey: Keys.currentTimeColorHex) ?? "#FF3B30"

        let savedIndicatorStyle = defaults.string(forKey: Keys.currentTimeIndicatorStyle) ?? CurrentTimeIndicatorStyle.triangleTick.rawValue
        self.currentTimeIndicatorStyle = CurrentTimeIndicatorStyle(rawValue: savedIndicatorStyle) ?? .triangleTick

        self.enableIndicatorRim = defaults.object(forKey: Keys.enableIndicatorRim) != nil ? defaults.bool(forKey: Keys.enableIndicatorRim) : false
        self.enableIndicatorGlow = defaults.object(forKey: Keys.enableIndicatorGlow) != nil ? defaults.bool(forKey: Keys.enableIndicatorGlow) : false

        self.enableEventTriggerEffect = defaults.object(forKey: Keys.enableEventTriggerEffect) != nil ? defaults.bool(forKey: Keys.enableEventTriggerEffect) : false
        self.enableHourlyAlertEffect = defaults.bool(forKey: Keys.enableHourlyAlertEffect)
        let savedEffectType = defaults.string(forKey: Keys.eventTriggerEffectType) ?? EventTriggerEffectType.cherry.rawValue
        self.eventTriggerEffectType = EventTriggerEffectType(rawValue: savedEffectType) ?? .cherry

        let savedPetType = defaults.string(forKey: Keys.selectedPetType) ?? HangingPetType.whiteTiger.rawValue
        let loadedPetType: HangingPetType
        if savedPetType == "cat" {
            loadedPetType = .calicoCat
        } else if savedPetType == "dog" {
            loadedPetType = .jindoDog
        } else {
            loadedPetType = HangingPetType(rawValue: savedPetType) ?? .whiteTiger
        }
        self.selectedPetType = loadedPetType
        self.isPetEnabled = defaults.object(forKey: Keys.isPetEnabled) != nil ? defaults.bool(forKey: Keys.isPetEnabled) : true

        let savedCustomPetId = defaults.string(forKey: Keys.selectedCustomPetId) ?? ""
        self.selectedCustomPetId = savedCustomPetId

        let savedPetHideStyle = defaults.string(forKey: Keys.petHideStyle) ?? ""
        if let loadedHideStyle = PetHideStyle(rawValue: savedPetHideStyle) {
            self.petHideStyle = loadedHideStyle
        } else {
            self.petHideStyle = .tailPeek
            defaults.set(PetHideStyle.tailPeek.rawValue, forKey: Keys.petHideStyle)
        }

        let savedAccessory = defaults.string(forKey: Keys.petAccessoryOption) ?? ""
        self.petAccessoryOption = PetAccessoryOption(rawValue: savedAccessory) ?? .auto

        if let rawHat = defaults.string(forKey: Keys.manualHatAccessory) {
            self.manualHatAccessory = PetSeasonalAccessory(rawValue: rawHat)
        } else {
            self.manualHatAccessory = nil
        }

        if let rawEyes = defaults.string(forKey: Keys.manualEyesAccessory) {
            self.manualEyesAccessory = PetSeasonalAccessory(rawValue: rawEyes)
        } else {
            self.manualEyesAccessory = nil
        }

        if let rawPaw = defaults.string(forKey: Keys.manualPawAccessory) {
            self.manualPawAccessory = PetSeasonalAccessory(rawValue: rawPaw)
        } else {
            self.manualPawAccessory = nil
        }

        self.selectedFlagRegionCode = defaults.string(forKey: Keys.selectedFlagRegionCode)

        let savedPosition = defaults.string(forKey: Keys.barPosition) ?? BarPosition.left.rawValue
        self.barPosition = BarPosition(rawValue: savedPosition) ?? .left

        self.showOnAllScreens = defaults.bool(forKey: Keys.showOnAllScreens)
        self.hideOnScreenShare = defaults.object(forKey: Keys.hideOnScreenShare) != nil ? defaults.bool(forKey: Keys.hideOnScreenShare) : true
        self.hideOnFullScreen = defaults.object(forKey: Keys.hideOnFullScreen) != nil ? defaults.bool(forKey: Keys.hideOnFullScreen) : true
        self.enableURLScheme = defaults.object(forKey: Keys.enableURLScheme) != nil ? defaults.bool(forKey: Keys.enableURLScheme) : true

        let sHour = defaults.object(forKey: Keys.startHour) != nil ? defaults.integer(forKey: Keys.startHour) : 9
        self.startHour = max(0, min(23, sHour))

        let sMin = defaults.object(forKey: Keys.startMinute) != nil ? defaults.integer(forKey: Keys.startMinute) : 0
        self.startMinute = max(0, min(59, sMin))

        let eHour = defaults.object(forKey: Keys.endHour) != nil ? defaults.integer(forKey: Keys.endHour) : 18
        self.endHour = max(0, min(23, eHour))

        let eMin = defaults.object(forKey: Keys.endMinute) != nil ? defaults.integer(forKey: Keys.endMinute) : 0
        self.endMinute = max(0, min(59, eMin))

        self.is24HourMode = defaults.object(forKey: Keys.is24HourMode) != nil ? defaults.bool(forKey: Keys.is24HourMode) : true

        let savedBarWidth = defaults.double(forKey: Keys.barWidth)
        self.barWidth = savedBarWidth > 0 ? savedBarWidth : 2.0

        self.expandOnHover = defaults.object(forKey: Keys.expandOnHover) != nil ? defaults.bool(forKey: Keys.expandOnHover) : true

        let savedHoverWidth = defaults.double(forKey: Keys.hoverWidth)
        self.hoverWidth = savedHoverWidth > 0 ? savedHoverWidth : 3.0

        self.calendarVisibility = (defaults.dictionary(forKey: Keys.calendarVisibility) as? [String: Bool]) ?? [:]
        self.calendarCustomColors = (defaults.dictionary(forKey: Keys.calendarCustomColors) as? [String: String]) ?? [:]

        self.enableSegmentRim = defaults.object(forKey: Keys.enableSegmentRim) != nil ? defaults.bool(forKey: Keys.enableSegmentRim) : false
        self.enableSegmentGlow = defaults.object(forKey: Keys.enableSegmentGlow) != nil ? defaults.bool(forKey: Keys.enableSegmentGlow) : false
        self.dimPastEvents = defaults.object(forKey: Keys.dimPastEvents) != nil ? defaults.bool(forKey: Keys.dimPastEvents) : false
        self.showDeclinedEvents = defaults.object(forKey: Keys.showDeclinedEvents) != nil ? defaults.bool(forKey: Keys.showDeclinedEvents) : true
        self.enablePreEventAlert = defaults.object(forKey: Keys.enablePreEventAlert) != nil ? defaults.bool(forKey: Keys.enablePreEventAlert) : false
        let savedPreAlertStyle = defaults.string(forKey: Keys.preEventAlertStyle) ?? PreEventAlertStyle.speechBubble.rawValue
        self.preEventAlertStyle = PreEventAlertStyle(rawValue: savedPreAlertStyle) ?? .speechBubble
        let savedPreAlertLevel = defaults.string(forKey: Keys.preEventAlertLevel) ?? PreEventAlertLevel.basic.rawValue
        self.preEventAlertLevel = PreEventAlertLevel(rawValue: savedPreAlertLevel) ?? .basic
        self.preEventAlertMinutes = defaults.object(forKey: Keys.preEventAlertMinutes) != nil ? defaults.integer(forKey: Keys.preEventAlertMinutes) : 5

        self.enableReminders = defaults.bool(forKey: Keys.enableReminders)

        if let hotkeyData = defaults.data(forKey: Keys.globalHotkeys),
           let decoded = try? JSONDecoder().decode([String: GlobalHotkeyCombo].self, from: hotkeyData) {
            var loaded: [GlobalHotkeyAction: GlobalHotkeyCombo] = [:]
            for (rawKey, combo) in decoded {
                if let action = GlobalHotkeyAction(rawValue: rawKey), combo.isValidForGlobalRegistration {
                    loaded[action] = combo
                }
            }
            self.globalHotkeys = loaded
        }
        let savedReminderProximity = defaults.integer(forKey: Keys.reminderProximityMinutes)
        self.reminderProximityMinutes = savedReminderProximity > 0 ? savedReminderProximity : 60
        let savedMarkerStyle = defaults.string(forKey: Keys.reminderMarkerStyle) ?? ReminderMarkerStyle.flag.rawValue
        self.reminderMarkerStyle = ReminderMarkerStyle(rawValue: savedMarkerStyle) ?? .flag
        self.enableReminderMarkerGlow = defaults.object(forKey: Keys.enableReminderMarkerGlow) != nil ? defaults.bool(forKey: Keys.enableReminderMarkerGlow) : true
        self.clearPastReminderMarkers = defaults.object(forKey: Keys.clearPastReminderMarkers) != nil ? defaults.bool(forKey: Keys.clearPastReminderMarkers) : true
        self.reminderVisibility = (defaults.dictionary(forKey: Keys.reminderVisibility) as? [String: Bool]) ?? [:]

        self.enablePetSnooze = defaults.object(forKey: Keys.enablePetSnooze) != nil ? defaults.bool(forKey: Keys.enablePetSnooze) : true
        let savedSnoozeDuration = defaults.integer(forKey: Keys.petSnoozeDurationMinutes)
        self.petSnoozeDurationMinutes = savedSnoozeDuration > 0 ? savedSnoozeDuration : 10

        self.isSpecialSessionUnlocked = false
        self.isSpecialSessionDismissedTonight = false
        self.hasSpecialCalendarKeyword = false
        self.hasSpecialReminderKeyword = false
    }
}

// MARK: - 3. 캘린더 가시성 및 사용자 지정 색상 관리
extension AppSettings {
    public func isCalendarVisible(id: String) -> Bool {
        return calendarVisibility[id] ?? true
    }

    public func setCalendarVisible(id: String, visible: Bool) {
        calendarVisibility[id] = visible
    }

    public func isReminderListVisible(id: String) -> Bool {
        return reminderVisibility[id] ?? true
    }

    public func setReminderListVisible(id: String, visible: Bool) {
        reminderVisibility[id] = visible
    }

    public func customColor(for id: String) -> Color? {
        guard let hex = calendarCustomColors[id] else { return nil }
        return Color(hex: hex)
    }

    public func effectiveCurrentTimeColor() -> Color {
        return Color(hex: currentTimeColorHex) ?? .red
    }

    public func effectiveTrackColor() -> Color {
        return Color(hex: trackColorHex) ?? .black
    }

    // 펫 스누즈(일시 숨김) 테마 색상 (다크 모드: 고발광 스카이블루, 라이트 모드: 고대비 딥 로열블루)
    public static func petSnoozeAccentColor(isDark: Bool) -> Color {
        isDark
            ? Color(red: 0.35, green: 0.58, blue: 0.98) // 다크모드: 어두운 배경 위 고시인성 스카이블루
            : Color(red: 0.08, green: 0.42, blue: 0.92) // 라이트모드: 흰색/밝은 배경 위 고대비 딥 로열블루
    }

    // MARK: - 시맨틱 특수 테마 색상 토큰 (Special Theme Tokens)
    public static let specialGoldPrimary = Color(red: 1.0, green: 0.84, blue: 0.0)
    public static let specialGoldText = Color(nsColor: NSColor(name: nil) { appearance in
        let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        return isDark
            ? NSColor(red: 0.92, green: 0.76, blue: 0.12, alpha: 1.0)
            : NSColor(red: 0.55, green: 0.36, blue: 0.02, alpha: 1.0)
    })
    public static let specialGlowOrange = Color(red: 1.0, green: 0.35, blue: 0.0)

    public func setCustomColor(for id: String, color: Color?) {
        if let color = color, let hex = color.toHex() {
            calendarCustomColors[id] = hex
        } else {
            calendarCustomColors.removeValue(forKey: id)
        }
    }
}

// MARK: - 4. 타임라인 날짜 및 시간 범위 계산 헬퍼
extension AppSettings {
    public func startDate(for baseDate: Date = Date()) -> Date {
        let calendar = Calendar.current
        if is24HourMode {
            return calendar.startOfDay(for: baseDate)
        }
        var comps = calendar.dateComponents([.year, .month, .day], from: baseDate)
        comps.hour = startHour
        comps.minute = startMinute
        comps.second = 0
        return calendar.date(from: comps) ?? calendar.startOfDay(for: baseDate)
    }

    public func endDate(for baseDate: Date = Date()) -> Date {
        let calendar = Calendar.current
        if is24HourMode {
            let start = calendar.startOfDay(for: baseDate)
            return calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86400)
        }
        var comps = calendar.dateComponents([.year, .month, .day], from: baseDate)
        comps.hour = endHour
        comps.minute = endMinute
        comps.second = 0
        let date = calendar.date(from: comps) ?? baseDate
        let start = startDate(for: baseDate)
        if date <= start {
            return start.addingTimeInterval(3600 * 8)
        }
        return date
    }
}

// MARK: - 5. SwiftUI Color <-> 16진수 HEX 변환 유틸리티
public extension Color {
    init?(hex: String) {
        var cleanHex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanHex.hasPrefix("#") {
            cleanHex.removeFirst()
        }
        guard cleanHex.count == 6 || cleanHex.count == 8 else { return nil }

        var intVal: UInt64 = 0
        guard Scanner(string: cleanHex).scanHexInt64(&intVal) else { return nil }

        let r, g, b, a: Double
        if cleanHex.count == 6 {
            r = Double((intVal >> 16) & 0xFF) / 255.0
            g = Double((intVal >> 8) & 0xFF) / 255.0
            b = Double(intVal & 0xFF) / 255.0
            a = 1.0
        } else {
            r = Double((intVal >> 24) & 0xFF) / 255.0
            g = Double((intVal >> 16) & 0xFF) / 255.0
            b = Double((intVal >> 8) & 0xFF) / 255.0
            a = Double(intVal & 0xFF) / 255.0
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    func toHex() -> String? {
        guard let components = NSColor(self).usingColorSpace(.sRGB) else { return nil }
        let r = Int(round(components.redComponent * 255.0))
        let g = Int(round(components.greenComponent * 255.0))
        let b = Int(round(components.blueComponent * 255.0))
        return String(format: "#%02X%02X%02X", r, g, b)
    }

    // 다크/라이트 모드별 색상 명암 대비 보정
    func adjustedForContrast(isDark: Bool, factor: CGFloat = 0.72) -> Color {
        guard let nsColor = NSColor(self).usingColorSpace(.sRGB) else { return self }
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        nsColor.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        if isDark {
            // 다크 모드: 어두운 배경 위 시인성 확보 (명도 상향)
            let darkB = max(0.92, min(1.0, b * 1.35))
            let darkS = max(0.35, min(0.65, s * 0.80))
            return Color(nsColor: NSColor(hue: h, saturation: darkS, brightness: darkB, alpha: a))
        } else {
            // 라이트 모드: 밝은 배경 위 가독성 확보 (명도 톤다운)
            return Color(nsColor: NSColor(hue: h, saturation: min(1.0, s * 1.15), brightness: b * factor, alpha: a))
        }
    }
}

// MARK: - 6. 넛지 시리즈 패밀리 앱 연동 브릿지 (NudgeSeriesBridge)
/// NudgeLine과 패밀리 앱 간 상태·이벤트 공유 네임스페이스
public struct NudgeSeriesBridge {
    private let settings: AppSettings

    public init(settings: AppSettings) {
        self.settings = settings
    }

    /// [NudgeSeries IPC Bridge] 특정 일자의 특수 이벤트 활성 여부 판정
    public func isSpecialEventDay(on date: Date = Date()) -> Bool {
        SpecialEventManager.shared.isHiddenLanguageUnlocked(at: date)
    }

    /// [NudgeSeries IPC Bridge] App Group 기록 및 Darwin Notification 브로드캐스트
    public func syncSharedEventState(at date: Date = Date()) {
        let snapshot = SpecialEventManager.shared.createSharedSnapshot(
            at: date,
            isSpecialSessionUnlocked: settings.isSpecialSessionUnlocked,
            isSessionDismissed: settings.isSpecialSessionDismissedTonight
        )
        SpecialEventManager.shared.broadcastSharedState(snapshot)
    }

    /// [NudgeSeries IPC Bridge] 현재 공유 상태 스냅샷 조회
    public func currentSharedSnapshot(at date: Date = Date()) -> NudgeSeriesSharedEventState {
        SpecialEventManager.shared.createSharedSnapshot(
            at: date,
            isSpecialSessionUnlocked: settings.isSpecialSessionUnlocked,
            isSessionDismissed: settings.isSpecialSessionDismissedTonight
        )
    }
}
