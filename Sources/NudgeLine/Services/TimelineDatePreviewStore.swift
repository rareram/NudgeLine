// 엣지 타임라인 임시 날짜 프리뷰 상태 및 3초 자동 복귀 타이머 관리 스토어
import Foundation
import Combine

public final class TimelineDatePreviewStore: ObservableObject {
    public static let shared = TimelineDatePreviewStore()

    @Published public private(set) var previewDate: Date? = nil
    @Published public private(set) var previewEvents: [CalendarEvent] = []
    @Published public private(set) var previewReminders: [ReminderItem] = []
    @Published public private(set) var isCalendarPopoverOpen: Bool = false
    @Published public private(set) var busyDayKeys: Set<String> = []
    @Published public private(set) var isRevertCountdownActive: Bool = false
    @Published public private(set) var includeCompletedReminders: Bool = false

    public var isPreviewingDate: Bool {
        previewDate != nil
    }

    public var previewTimedReminders: [ReminderItem] {
        previewReminders.filter { !$0.isAllDay }
    }

    public var previewAllDayReminders: [ReminderItem] {
        previewReminders.filter { $0.isAllDay }
    }

    public let revertDelaySeconds: TimeInterval
    private let useLiveServices: Bool
    private var isBarHovered: Bool = false
    private var isCardHovered: Bool = false
    // 연속 날짜·월 전환 및 완료 리마인더 토글 시 지연 도착한 이전 비동기 응답 폐기용 세대 카운터
    private var previewGeneration: Int = 0
    private var reminderPreviewGeneration: Int = 0
    private var busyKeysGeneration: Int = 0
    private var revertWorkItem: DispatchWorkItem?
    private var cancellables = Set<AnyCancellable>()

    public init(revertDelaySeconds: TimeInterval = 3.0, useLiveServices: Bool = true) {
        self.revertDelaySeconds = max(0.0, revertDelaySeconds)
        self.useLiveServices = useLiveServices

        if useLiveServices {
            NotificationCenter.default.publisher(for: .NSCalendarDayChanged, object: nil)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in
                    self?.resetToToday()
                }
                .store(in: &cancellables)
        }
    }

    // MARK: - 1. 날짜 키 및 6주 달력 범위 순수 유틸리티
    public static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 0
        let m = comps.month ?? 0
        let d = comps.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    /// 지정 월의 6주(42일) 달력 그리드 날짜 배열 생성
    public static func monthGridDates(for monthDate: Date, calendar: Calendar = .current) -> [Date] {
        let comps = calendar.dateComponents([.year, .month], from: monthDate)
        guard let firstOfMonth = calendar.date(from: comps) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth)
        let leadingOffset = (firstWeekday - calendar.firstWeekday + 7) % 7
        guard let gridStart = calendar.date(byAdding: .day, value: -leadingOffset, to: firstOfMonth) else { return [] }

        return (0..<42).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: gridStart)
        }
    }

    // MARK: - 2. 날짜 선택 및 복귀 제어
    public func selectDate(
        _ date: Date,
        calendar: Calendar = .current,
        settings: AppSettings = .shared
    ) {
        let normalized = calendar.startOfDay(for: date)
        if calendar.isDateInToday(normalized) {
            resetToToday()
            return
        }

        cancelRevertTimer()
        // 날짜 전환 시 이전 프리뷰 항목을 먼저 비워 잔상 방지
        if !previewEvents.isEmpty {
            previewEvents = []
        }
        if !previewReminders.isEmpty {
            previewReminders = []
        }
        previewDate = normalized
        previewGeneration += 1
        reminderPreviewGeneration += 1
        let currentGen = previewGeneration
        let currentReminderGen = reminderPreviewGeneration
        let includeCompleted = includeCompletedReminders

        if useLiveServices {
            CalendarService.shared.fetchEvents(on: normalized, settings: settings) { [weak self] events in
                guard let self = self, self.previewGeneration == currentGen else { return }
                self.previewEvents = events
            }
            ReminderService.shared.fetchReminders(
                on: normalized,
                includeCompleted: includeCompleted,
                settings: settings
            ) { [weak self] reminders in
                guard let self = self, self.reminderPreviewGeneration == currentReminderGen else { return }
                self.previewReminders = reminders
            }
        }

        // 달력이 닫힌 상태에서 날짜가 직접 지정된 경우에도 복귀 타이머 즉시 반영
        evaluateRevertTimer()
    }

    public func setIncludeCompletedReminders(
        _ include: Bool,
        displayedMonth: Date,
        calendar: Calendar = .current,
        settings: AppSettings = .shared
    ) {
        guard includeCompletedReminders != include else { return }
        includeCompletedReminders = include

        if isCalendarPopoverOpen {
            loadBusyDayKeys(for: displayedMonth, calendar: calendar, settings: settings)
        }

        if let activeDate = previewDate, useLiveServices {
            reminderPreviewGeneration += 1
            let currentReminderGen = reminderPreviewGeneration
            ReminderService.shared.fetchReminders(
                on: activeDate,
                includeCompleted: include,
                settings: settings
            ) { [weak self] reminders in
                guard let self = self, self.reminderPreviewGeneration == currentReminderGen else { return }
                self.previewReminders = reminders
            }
        }
    }

    public func setCalendarPopoverOpen(
        _ isOpen: Bool,
        displayedMonth: Date? = nil,
        settings: AppSettings = .shared
    ) {
        isCalendarPopoverOpen = isOpen

        if isOpen {
            cancelRevertTimer()
            // 완료 이력 조회 비용 방지를 위해 새 달력 세션 진입 시 기본값(OFF) 복원
            if !isPreviewingDate && includeCompletedReminders {
                includeCompletedReminders = false
            }
            loadBusyDayKeys(for: displayedMonth ?? previewDate ?? Date(), settings: settings)
        } else {
            busyKeysGeneration += 1
            if !busyDayKeys.isEmpty {
                busyDayKeys = []
            }
            if !isPreviewingDate && includeCompletedReminders {
                includeCompletedReminders = false
            }
            evaluateRevertTimer()
        }
    }

    public func loadBusyDayKeys(
        for monthDate: Date,
        calendar: Calendar = .current,
        settings: AppSettings = .shared
    ) {
        guard useLiveServices else { return }
        let gridDates = Self.monthGridDates(for: monthDate, calendar: calendar)
        guard let first = gridDates.first,
              let last = gridDates.last,
              let rangeEnd = calendar.date(byAdding: .day, value: 1, to: last) else {
            return
        }

        busyKeysGeneration += 1
        let currentGen = busyKeysGeneration
        let includeCompleted = includeCompletedReminders
        var calendarKeys = Set<String>()
        var reminderKeys = Set<String>()

        CalendarService.shared.fetchBusyDayKeys(in: first, end: rangeEnd, settings: settings) { [weak self] keys in
            guard let self = self, self.busyKeysGeneration == currentGen else { return }
            calendarKeys = keys
            self.busyDayKeys = calendarKeys.union(reminderKeys)
        }

        ReminderService.shared.fetchBusyDayKeys(
            in: first,
            end: rangeEnd,
            includeCompleted: includeCompleted,
            settings: settings
        ) { [weak self] keys in
            guard let self = self, self.busyKeysGeneration == currentGen else { return }
            reminderKeys = keys
            self.busyDayKeys = calendarKeys.union(reminderKeys)
        }
    }

    public func setBarHovered(_ hovered: Bool) {
        guard isBarHovered != hovered else { return }
        isBarHovered = hovered
        evaluateRevertTimer()
    }

    public func setCardHovered(_ hovered: Bool) {
        guard isCardHovered != hovered else { return }
        isCardHovered = hovered
        evaluateRevertTimer()
    }

    public func removeCompletedPreviewReminder(id: String) {
        guard previewReminders.contains(where: { $0.id == id }) else { return }
        previewReminders.removeAll { $0.id == id }
    }

    public func resetToToday() {
        cancelRevertTimer()
        previewGeneration += 1
        reminderPreviewGeneration += 1
        if previewDate != nil {
            previewDate = nil
        }
        if !previewEvents.isEmpty {
            previewEvents = []
        }
        if !previewReminders.isEmpty {
            previewReminders = []
        }
        // 오늘 복귀 시 완료 포함 옵션을 초기화해 다음 조회 부하 방지
        if !isCalendarPopoverOpen && includeCompletedReminders {
            includeCompletedReminders = false
        }
    }

    // MARK: - 3. 3초 자동 복귀 타이머 상태 머신
    private func evaluateRevertTimer() {
        guard previewDate != nil else {
            cancelRevertTimer()
            return
        }

        // 달력이 열려 있거나 바·카드에 호버 중이면 복귀 타이머 일시정지
        if isCalendarPopoverOpen || isBarHovered || isCardHovered {
            cancelRevertTimer()
            return
        }

        scheduleRevertTimer()
    }

    private func scheduleRevertTimer() {
        cancelRevertTimer()
        if revertDelaySeconds <= 0 {
            resetToToday()
            return
        }

        isRevertCountdownActive = true
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            guard !self.isCalendarPopoverOpen, !self.isBarHovered, !self.isCardHovered else { return }
            self.resetToToday()
        }
        revertWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + revertDelaySeconds, execute: workItem)
    }

    private func cancelRevertTimer() {
        revertWorkItem?.cancel()
        revertWorkItem = nil
        if isRevertCountdownActive {
            isRevertCountdownActive = false
        }
    }
}
