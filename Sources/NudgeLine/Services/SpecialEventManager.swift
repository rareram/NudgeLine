// 스케줄 기반 특수 이벤트 및 넛지 시리즈 간 공유 상태 관리자
import Foundation

// MARK: - 1. 스케줄 활성 시간 범위 규격 (Schedule Time Window)
public enum SpecialEventScheduleWindow: Sendable, Equatable {
    /// 특정 월/일 종일 (00:00:00 ~ 23:59:59)
    case allDay(month: Int, day: Int)
    /// 특정 월/일 저녁부터 익일 아침까지 (기본: 19:00 ~ 익일 07:00)
    case overnight(month: Int, day: Int, startHour: Int = 19, endHour: Int = 7)
    /// 특정 월/일 ~ 특정 월/일 기간 범위 (종일)
    case dateRange(startMonth: Int, startDay: Int, endMonth: Int, endDay: Int)
    /// 상시 비활성화 (개발/테스트/유휴용)
    case disabled

    /// 기준 시각의 스케줄 활성 여부 판정
    public func isActive(at date: Date = Date(), calendar: Calendar = Calendar.current) -> Bool {
        switch self {
        case .disabled:
            return false

        case .allDay(let m, let d):
            let comps = calendar.dateComponents([.month, .day], from: date)
            return comps.month == m && comps.day == d

        case .overnight(let m, let d, let startHour, let endHour):
            let comps = calendar.dateComponents([.month, .day, .hour], from: date)
            guard let month = comps.month, let day = comps.day, let hour = comps.hour else { return false }

            // 1) 당일 야간 윈도우 (m월 d일 startHour시 ~ 23시 59분)
            if month == m && day == d && hour >= startHour {
                return true
            }
            // 2) 익일 아침 윈도우 (m월 d+1일 00시 ~ endHour시 이전)
            if let prevDay = calendar.date(byAdding: .day, value: -1, to: date) {
                let prevComps = calendar.dateComponents([.month, .day], from: prevDay)
                if prevComps.month == m && prevComps.day == d && hour < endHour {
                    return true
                }
            }
            return false

        case .dateRange(let sm, let sd, let em, let ed):
            let comps = calendar.dateComponents([.month, .day], from: date)
            guard let month = comps.month, let day = comps.day else { return false }
            let currentMD = month * 100 + day
            let startMD = sm * 100 + sd
            let endMD = em * 100 + ed
            if startMD <= endMD {
                return currentMD >= startMD && currentMD <= endMD
            } else {
                // 연말에서 연초로 이어지는 구간(Cross-Year, 예: 12/25 ~ 01/05) 지원
                return currentMD >= startMD || currentMD <= endMD
            }
        }
    }
}

// MARK: - 2. 모듈형 특수 이벤트 묶음 규격 (Event Bundle Model)
public struct SpecialEventDefinition: Identifiable, Sendable {
    /// 이벤트 묶음 고유 식별자 (예: "special_event_1")
    public let id: String
    /// 이벤트 활성 시간 윈도우 목록 (다중 일자 묶음)
    public let schedules: [SpecialEventScheduleWindow]
    /// 해당 이벤트 발동 시 히든 로케일 해금 여부
    public let unlocksHiddenLanguage: Bool
    /// 연동 비주얼 효과 키 (옵션)
    public let customEffectKey: String?

    public init(
        id: String,
        schedules: [SpecialEventScheduleWindow],
        unlocksHiddenLanguage: Bool = false,
        customEffectKey: String? = nil
    ) {
        self.id = id
        self.schedules = schedules
        self.unlocksHiddenLanguage = unlocksHiddenLanguage
        self.customEffectKey = customEffectKey
    }

    /// 등록된 스케줄 윈도우 중 활성 여부 확인
    public func isActive(at date: Date = Date(), calendar: Calendar = Calendar.current) -> Bool {
        return schedules.contains { $0.isActive(at: date, calendar: calendar) }
    }
}

// MARK: - 3. 넛지 시리즈 간 공유 이벤트 상태 규격 (NudgeSeries Shared State)
public struct NudgeSeriesSharedEventState: Codable, Sendable, Equatable {
    /// 현재 활성화된 특수 이벤트 ID (비활성 시 nil)
    public let activeEventId: String?
    /// 연동 비주얼 효과 키 (예: "special_badge_glow", "paw_prints")
    public let customEffectKey: String?
    /// 기본 특수 세션(아이콘 7회 클릭 발자국 등) 활성화 여부
    public let isSpecialSessionUnlocked: Bool
    /// 현재 시점의 히든 언어 활성화 가능 여부
    public let isHiddenLanguageAvailable: Bool
    /// 세션 초기화(파괴) 여부
    public let isSessionDismissed: Bool
    /// 상태 스냅샷 생성 시각
    public let timestamp: Date

    public init(
        activeEventId: String?,
        customEffectKey: String?,
        isSpecialSessionUnlocked: Bool,
        isHiddenLanguageAvailable: Bool,
        isSessionDismissed: Bool,
        timestamp: Date = Date()
    ) {
        self.activeEventId = activeEventId
        self.customEffectKey = customEffectKey
        self.isSpecialSessionUnlocked = isSpecialSessionUnlocked
        self.isHiddenLanguageAvailable = isHiddenLanguageAvailable
        self.isSessionDismissed = isSessionDismissed
        self.timestamp = timestamp
    }
}

// MARK: - 4. 특수 이벤트 총괄 레지스트리 (SpecialEventManager)
// [NudgeSeries-Contract] NudgeSaver 등 패밀리 앱 공유 상태 확장을 위해 ObservableObject 채택 유지
public final class SpecialEventManager: ObservableObject, @unchecked Sendable {
    public static let shared = SpecialEventManager()

    /// 넛지 시리즈 공유 App Group 식별자 및 Darwin Notification 이름
    public static let sharedAppGroupSuite = "group.com.rareram.nudge"
    public static let sharedStorageKey = "nudge_series_shared_event_state"
    public static let sharedNotificationName = "com.rareram.nudge.eventStateChanged"

    /// 등록된 특수 이벤트 묶음 목록
    public var registeredEvents: [SpecialEventDefinition] = [
        // 시즌별 특수 이벤트 묶음 1
        SpecialEventDefinition(
            id: "special_event_1",
            schedules: [
                .overnight(month: 3, day: 25, startHour: 7, endHour: 7),
                .overnight(month: 9, day: 22, startHour: 7, endHour: 7),
                .overnight(month: 1, day: 3, startHour: 7, endHour: 7)
            ],
            unlocksHiddenLanguage: true,
            customEffectKey: "special_badge_glow"
        )
    ]

    private static let scheduleKeywordPatterns: [NSRegularExpression] = {
        let patterns = [
            "반지(?=$|[^가-힣]|(?:으로|에서|부터|까지|이랑|가|는|를|의|에|로|도|와|과|만|야|랑)(?=$|[^가-힣]))",
            "\\brings?\\b"
        ]
        return patterns.compactMap { try? NSRegularExpression(pattern: $0, options: [.caseInsensitive]) }
    }()

    public static func matchesSpecialScheduleKeyword(in texts: [String]) -> Bool {
        for text in texts where !text.isEmpty {
            let range = NSRange(text.startIndex..<text.endIndex, in: text)
            for regex in scheduleKeywordPatterns {
                if regex.firstMatch(in: text, options: [], range: range) != nil {
                    return true
                }
            }
        }
        return false
    }

    public static func isNightVisualWindow(at date: Date = Date(), calendar: Calendar = Calendar.current) -> Bool {
        let hour = calendar.component(.hour, from: date)
        return hour >= 19 || hour < 7
    }

    public static func nextMorningBoundary(from date: Date = Date(), calendar: Calendar = Calendar.current) -> Date {
        let hour = calendar.component(.hour, from: date)
        let baseDay = hour >= 7 ? (calendar.date(byAdding: .day, value: 1, to: date) ?? date) : date
        return calendar.date(bySettingHour: 7, minute: 0, second: 0, of: baseDay) ?? date
    }

    private init() {}

    /// 기준 시각 기준 활성 이벤트 묶음 목록 반환
    public func activeEvents(at date: Date = Date(), calendar: Calendar = Calendar.current) -> [SpecialEventDefinition] {
        return registeredEvents.filter { $0.isActive(at: date, calendar: calendar) }
    }

    /// 기준 시각의 히든 로케일 활성화 여부 판정
    public func isHiddenLanguageUnlocked(at date: Date = Date(), calendar: Calendar = Calendar.current) -> Bool {
        return activeEvents(at: date, calendar: calendar).contains { $0.unlocksHiddenLanguage }
    }

    /// 패밀리 앱 공유용 최신 상태 스냅샷 생성
    public func createSharedSnapshot(
        at date: Date = Date(),
        isSpecialSessionUnlocked: Bool = false,
        isSessionDismissed: Bool = false,
        calendar: Calendar = Calendar.current
    ) -> NudgeSeriesSharedEventState {
        let active = activeEvents(at: date, calendar: calendar).first
        let isLangAvailable = (!isSessionDismissed) && isHiddenLanguageUnlocked(at: date, calendar: calendar)
        let effectKey = active?.customEffectKey ?? (isSpecialSessionUnlocked ? "paw_prints" : nil)

        return NudgeSeriesSharedEventState(
            activeEventId: active?.id,
            customEffectKey: effectKey,
            isSpecialSessionUnlocked: isSpecialSessionUnlocked,
            isHiddenLanguageAvailable: isLangAvailable,
            isSessionDismissed: isSessionDismissed,
            timestamp: date
        )
    }

    /// App Group 상태 저장 및 Darwin Notification 브로드캐스트
    public func broadcastSharedState(_ snapshot: NudgeSeriesSharedEventState) {
        let defaults = UserDefaults(suiteName: Self.sharedAppGroupSuite) ?? UserDefaults.standard
        if let encoded = try? JSONEncoder().encode(snapshot) {
            defaults.set(encoded, forKey: Self.sharedStorageKey)
        }

        // Darwin Notification Center를 통한 프로세스 간 실시간 알림 발송
        let notificationName = CFNotificationName(Self.sharedNotificationName as CFString)
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), notificationName, nil, nil, true)
    }
}
