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
    }
}
