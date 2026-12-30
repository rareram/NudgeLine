// macOS 단축어(Shortcuts), Siri, 집중 모드 필터(SetFocusFilterIntent) 연동을 위한 AppIntents 설정
import Foundation
import AppIntents

public extension Notification.Name {
    static let openMiniCalendarFromIntent = Notification.Name("NudgeLineOpenMiniCalendarFromIntent")
    static let openNudgePetFile = Notification.Name("NudgeLineOpenNudgePetFile")
}

// MARK: - 1. NudgeLine 일정 새로고침 인텐트 (Refresh Schedule)
public struct RefreshNudgeLineIntent: AppIntent {
    public static var title: LocalizedStringResource = "Refresh NudgeLine Schedule"
    public static var description = IntentDescription("Refreshes today's calendar events and reminders on the NudgeLine timeline bar.")
    public static var openAppWhenRun: Bool = false

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult {
        CalendarService.shared.refreshSources()
        CalendarService.shared.loadCalendars()
        CalendarService.shared.fetchEvents()
        if AppSettings.shared.enableReminders && ReminderService.shared.isAuthorized() {
            ReminderService.shared.loadReminderLists()
            ReminderService.shared.fetchReminders()
        }
        return .result()
    }
}

// MARK: - 2. 펫 마스코트 표시/숨김 토글 인텐트 (Toggle Pet Visibility)
public struct TogglePetVisibilityIntent: AppIntent {
    public static var title: LocalizedStringResource = "Toggle NudgeLine Pet Visibility"
    public static var description = IntentDescription("Toggles the visibility of the pet companion on the timeline bar.")
    public static var openAppWhenRun: Bool = false

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult {
        AppSettings.shared.isPetEnabled.toggle()
        return .result()
    }
}

// MARK: - 3. 펫 스누즈(잠시 숨김) 토글 인텐트 (Toggle Pet Snooze)
public struct TogglePetSnoozeIntent: AppIntent {
    public static var title: LocalizedStringResource = "Toggle NudgeLine Pet Snooze"
    public static var description = IntentDescription("Temporarily snoozes or wakes the mascot pet on the timeline bar.")
    public static var openAppWhenRun: Bool = false

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult {
        AppSettings.shared.togglePetSnooze()
        return .result()
    }
}

// MARK: - 4. 미니 달력 열기/닫기 인텐트 (Open Mini Calendar)
public struct OpenMiniCalendarIntent: AppIntent {
    public static var title: LocalizedStringResource = "Open NudgeLine Mini Calendar"
    public static var description = IntentDescription("Opens or closes the NudgeLine mini calendar popover from the menu bar.")
    public static var openAppWhenRun: Bool = false

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(name: .openMiniCalendarFromIntent, object: nil)
        return .result()
    }
}

// MARK: - 4-2. 펫 전환용 동적 AppEntity, EntityQuery 및 단축어 인텐트
public struct NudgeLinePetEntity: AppEntity, Identifiable, Sendable, Hashable {
    public static let builtinPrefix = "builtin:"
    public static let customPrefix = "custom:"

    public let id: String
    public let displayName: String
    public let isCustom: Bool

    public init(id: String, displayName: String, isCustom: Bool) {
        self.id = id
        self.displayName = displayName
        self.isCustom = isCustom
    }

    public init(builtIn type: HangingPetType, language: AppLanguage = .en) {
        self.id = Self.builtinPrefix + type.rawValue
        self.displayName = type.title(lang: language)
        self.isCustom = false
    }

    public init(custom pet: CustomPet) {
        self.id = Self.customPrefix + pet.id
        self.displayName = pet.name
        self.isCustom = true
    }

    public static var typeDisplayRepresentation: TypeDisplayRepresentation = "NudgeLine Pet"
    public static var defaultQuery = NudgeLinePetQuery()

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(displayName)")
    }

    /// 현재 설치된 내장 5종 + 커스텀 펫 목록을 단축어 피커 엔티티로 구성
    @MainActor
    public static func allAvailableEntities(settings: AppSettings = .shared) -> [NudgeLinePetEntity] {
        let lang = settings.language
        let builtIns = HangingPetType.allCases
            .filter { $0 != .custom }
            .map { NudgeLinePetEntity(builtIn: $0, language: lang) }
        let customs = CustomPetService.shared.customPets
            .map { NudgeLinePetEntity(custom: $0) }
        return builtIns + customs
    }

    /// URL Scheme (`nudgeline://pet?name=...` / `id=...`) 및 단축어 펫 매칭 공용 헬퍼
    @MainActor
    @discardableResult
    public static func selectPet(matching query: String, settings: AppSettings = .shared) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        let lower = trimmed.lowercased()

        // 1. 커스텀 펫 ID 또는 이름 매칭
        if let custom = CustomPetService.shared.customPets.first(where: {
            $0.id.lowercased() == lower || $0.name.lowercased() == lower
        }) {
            settings.selectedCustomPetId = custom.id
            settings.selectedPetType = .custom
            settings.isPetEnabled = true
            return true
        }

        // 2. 내장 펫 rawValue 또는 표시명(현재 언어/영어/한국어) 매칭
        for pet in HangingPetType.allCases where pet != .custom {
            let candidates = [
                pet.rawValue.lowercased(),
                pet.title(lang: settings.language).lowercased(),
                pet.title(lang: .en).lowercased(),
                pet.title(lang: .ko).lowercased()
            ]
            if candidates.contains(lower) {
                settings.selectedPetType = pet
                settings.isPetEnabled = true
                return true
            }
        }
        return false
    }
}

public struct NudgeLinePetQuery: EntityStringQuery, Sendable {
    public init() {}

    public func entities(for identifiers: [String]) async throws -> [NudgeLinePetEntity] {
        let all = await NudgeLinePetEntity.allAvailableEntities()
        let idSet = Set(identifiers)
        return all.filter { idSet.contains($0.id) }
    }

    public func entities(matching string: String) async throws -> [NudgeLinePetEntity] {
        let all = await NudgeLinePetEntity.allAvailableEntities()
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return all }
        return all.filter { $0.displayName.localizedCaseInsensitiveContains(trimmed) }
    }

    public func suggestedEntities() async throws -> [NudgeLinePetEntity] {
        return await NudgeLinePetEntity.allAvailableEntities()
    }
}

public struct SetNudgeLinePetIntent: AppIntent {
    public static var title: LocalizedStringResource = "Set NudgeLine Pet"
    public static var description = IntentDescription("Switches the active mascot pet on the NudgeLine timeline bar to a built-in or custom pet.")
    public static var openAppWhenRun: Bool = false

    @Parameter(title: "Pet")
    public var pet: NudgeLinePetEntity

    public static var parameterSummary: some ParameterSummary {
        Summary("Set NudgeLine pet to \(\.$pet)")
    }

    public init() {}

    public init(pet: NudgeLinePetEntity) {
        self.pet = pet
    }

    @MainActor
    public func perform() async throws -> some IntentResult {
        let settings = AppSettings.shared
        if pet.id.hasPrefix(NudgeLinePetEntity.customPrefix) {
            let customId = String(pet.id.dropFirst(NudgeLinePetEntity.customPrefix.count))
            if CustomPetService.shared.customPets.contains(where: { $0.id == customId }) {
                settings.selectedCustomPetId = customId
                settings.selectedPetType = .custom
                settings.isPetEnabled = true
                return .result()
            }
        } else if pet.id.hasPrefix(NudgeLinePetEntity.builtinPrefix) {
            let raw = String(pet.id.dropFirst(NudgeLinePetEntity.builtinPrefix.count))
            if let builtIn = HangingPetType(rawValue: raw), builtIn != .custom {
                settings.selectedPetType = builtIn
                settings.isPetEnabled = true
                return .result()
            }
        }
        _ = NudgeLinePetEntity.selectPet(matching: pet.displayName, settings: settings)
        return .result()
    }
}

// MARK: - 5. macOS 집중 모드 필터 (SetFocusFilterIntent, MAS 100% 호환)
public struct NudgeLineFocusFilter: SetFocusFilterIntent {
    public static var title: LocalizedStringResource = "Set NudgeLine Focus Filter"
    public static var description: IntentDescription? = IntentDescription("Automatically hide the timeline bar or mascot pet while this Focus is active.")

    @Parameter(title: "Hide Timeline Bar", default: false)
    public var hideTimelineBar: Bool

    @Parameter(title: "Hide Mascot Pet", default: false)
    public var hidePet: Bool

    public init() {}

    public var displayRepresentation: DisplayRepresentation {
        if hideTimelineBar {
            return DisplayRepresentation(
                title: "Hide Timeline Bar",
                subtitle: "Timeline bar and pet hidden during Focus"
            )
        } else if hidePet {
            return DisplayRepresentation(
                title: "Hide Mascot Pet",
                subtitle: "Timeline bar visible, pet hidden during Focus"
            )
        } else {
            return DisplayRepresentation(
                title: "Show Timeline Bar & Pet",
                subtitle: "Default NudgeLine visibility"
            )
        }
    }

    @MainActor
    public func perform() async throws -> some IntentResult {
        AppSettings.shared.applyFocusFilter(
            hideTimelineBar: hideTimelineBar,
            hidePet: hidePet
        )
        return .result()
    }
}

// MARK: - 6. 단축어 앱 기본 프리셋 프로바이더 (AppShortcutsProvider)
public struct NudgeLineShortcuts: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: RefreshNudgeLineIntent(),
            phrases: [
                "Refresh \(.applicationName)",
                "Reload \(.applicationName) schedule",
                "\(.applicationName) 새로고침",
                "\(.applicationName) 일정 동기화"
            ],
            shortTitle: "Refresh Schedule",
            systemImageName: "arrow.clockwise"
        )
        AppShortcut(
            intent: TogglePetVisibilityIntent(),
            phrases: [
                "Toggle \(.applicationName) pet",
                "\(.applicationName) 펫 토글"
            ],
            shortTitle: "Toggle Pet",
            systemImageName: "pawprint"
        )
        AppShortcut(
            intent: TogglePetSnoozeIntent(),
            phrases: [
                "Snooze \(.applicationName) pet",
                "\(.applicationName) 펫 숨기기",
                "\(.applicationName) 스누즈"
            ],
            shortTitle: "Snooze Pet",
            systemImageName: "moon.zzz"
        )
        AppShortcut(
            intent: OpenMiniCalendarIntent(),
            phrases: [
                "Open \(.applicationName) calendar",
                "\(.applicationName) 미니 달력 열기"
            ],
            shortTitle: "Mini Calendar",
            systemImageName: "calendar"
        )
        AppShortcut(
            intent: SetNudgeLinePetIntent(),
            phrases: [
                "Change \(.applicationName) pet",
                "Switch \(.applicationName) pet",
                "\(.applicationName) 펫 변경"
            ],
            shortTitle: "Set Pet",
            systemImageName: "pawprint.fill"
        )
    }
}
