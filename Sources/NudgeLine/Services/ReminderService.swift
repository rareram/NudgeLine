// EventKit 기반 시스템 미리알림(Reminders) 연동 및 실시간 동기화 서비스
import Foundation
import EventKit
import SwiftUI
import Combine
import AppKit

public final class ReminderService: ObservableObject {
    public static let shared = ReminderService()

    private var eventStore: EKEventStore {
        CalendarService.shared.eventStore
    }
    private var eventStoreQueue: DispatchQueue {
        CalendarService.shared.eventStoreQueue
    }
    private var cancellables = Set<AnyCancellable>()
    private var isSleeping: Bool = false
    private var fetchGeneration: Int = 0

    @Published public private(set) var authorizationStatus: EKAuthorizationStatus = .notDetermined
    @Published public private(set) var reminders: [ReminderItem] = []
    @Published public private(set) var reminderLists: [ReminderListInfo] = []

    public var timedReminders: [ReminderItem] {
        reminders.filter { !$0.isAllDay }
    }

    public var allDayReminders: [ReminderItem] {
        reminders.filter { $0.isAllDay }
    }

    private init() {
        let initialStatus = EKEventStore.authorizationStatus(for: .reminder)
        self.authorizationStatus = initialStatus
        setupEventStoreObserver()
    }
}

// MARK: - 1. 미리알림 접근 권한(TCC) 관리
extension ReminderService {
    public func checkAuthorizationStatus() {
        let previousStatus = self.authorizationStatus
        let currentStatus = EKEventStore.authorizationStatus(for: .reminder)
        self.authorizationStatus = currentStatus

        let wasAuthorized = (previousStatus == .fullAccess || previousStatus.rawValue == 3)
        let isNowAuthorized = (currentStatus == .fullAccess || currentStatus.rawValue == 3)

        // 권한이 새로 부여된 경우에만 캐시 리셋 및 전체 데이터 초기 로드
        if isNowAuthorized && !wasAuthorized {
            eventStoreQueue.async { [weak self] in
                guard let self = self else { return }
                self.eventStore.reset()
                self.refreshSources()
                self.loadReminderLists()
                // fetchGeneration 동시성 데이터 레이스 방어: 메인 스레드 호출 일원화
                DispatchQueue.main.async {
                    self.fetchReminders()
                }
            }
        } else if !isNowAuthorized && wasAuthorized {
            DispatchQueue.main.async { [weak self] in
                self?.reminders = []
                self?.reminderLists = []
            }
        }
    }

    public func isAuthorized(status: EKAuthorizationStatus? = nil) -> Bool {
        let currentStatus = EKEventStore.authorizationStatus(for: .reminder)
        if status == nil && self.authorizationStatus != currentStatus {
            DispatchQueue.main.async { [weak self] in
                self?.checkAuthorizationStatus()
            }
        }
        let st = status ?? currentStatus
        return st == .fullAccess || st.rawValue == 3
    }

    public func requestAccess() {
        if #available(macOS 14.0, *) {
            eventStore.requestFullAccessToReminders { [weak self] _, _ in
                DispatchQueue.main.async {
                    self?.checkAuthorizationStatus()
                }
            }
        } else {
            eventStore.requestAccess(to: .reminder) { [weak self] _, _ in
                DispatchQueue.main.async {
                    self?.checkAuthorizationStatus()
                }
            }
        }
    }

    public static func openPrivacySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Reminders") {
            NSWorkspace.shared.open(url)
        }
    }
}

// MARK: - 2. 미리알림 목록 및 데이터 비동기 조회 (Data Fetching)
extension ReminderService {
    public func refreshSources() {
        guard isAuthorized() else { return }
        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            self.eventStore.refreshSourcesIfNecessary()
        }
    }

    public func loadReminderLists() {
        guard isAuthorized() else { return }

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            let calendars = self.eventStore.calendars(for: .reminder)
            let listInfos = calendars.map { cal -> ReminderListInfo in
                let srcTitle: String
                if let rawTitle = cal.source?.title, !rawTitle.isEmpty {
                    srcTitle = rawTitle
                } else {
                    srcTitle = L10n.tr(.otherSource)
                }
                let color: Color
                if let cg = cal.cgColor {
                    color = Color(cgColor: cg)
                } else {
                    color = .orange
                }
                return ReminderListInfo(
                    id: cal.calendarIdentifier,
                    title: cal.title,
                    color: color,
                    sourceTitle: srcTitle
                )
            }.sorted { $0.title.localizedCompare($1.title) == .orderedAscending }

            DispatchQueue.main.async {
                self.reminderLists = listInfos
            }
        }
    }

    public func fetchReminders(for baseDate: Date = Date(), settings: AppSettings = .shared) {
        fetchGeneration += 1
        let currentGeneration = fetchGeneration

        guard settings.enableReminders, isAuthorized() else {
            DispatchQueue.main.async {
                if !self.reminders.isEmpty {
                    self.reminders = []
                }
                settings.hasSpecialReminderKeyword = false
            }
            return
        }

        let visibilitySnapshot = settings.reminderVisibility

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            let calendar = Calendar.current

            let allCalendars = self.eventStore.calendars(for: .reminder)
            let activeCalendars = allCalendars.filter { cal in
                visibilitySnapshot[cal.calendarIdentifier] ?? true
            }

            guard !activeCalendars.isEmpty else {
                DispatchQueue.main.async {
                    guard self.fetchGeneration == currentGeneration else { return }
                    self.reminders = []
                    settings.hasSpecialReminderKeyword = false
                }
                return
            }

            // EventKit의 날짜 범위 쿼리는 종일 미리알림(시간 컴포넌트 부재 및 UTC 간주)을 XPC 레벨에서 누락시키는 결함이 있으므로,
            // 전체 미완료 알림을 조회한 후 로컬 타임존 기준으로 당일 항목만 정밀 필터링합니다.
            let predicate = self.eventStore.predicateForIncompleteReminders(
                withDueDateStarting: nil,
                ending: nil,
                calendars: activeCalendars
            )

            self.eventStore.fetchReminders(matching: predicate) { [weak self] ekReminders in
                guard let self = self else { return }
                let items = (ekReminders ?? [])
                    .compactMap { ReminderItem(from: $0, calendar: calendar) }
                    .filter { calendar.isDate($0.dueDate, inSameDayAs: baseDate) }
                    .sorted { $0.dueDate < $1.dueDate }

                DispatchQueue.main.async {
                    guard self.fetchGeneration == currentGeneration, settings.enableReminders else { return }
                    self.reminders = items
                    let texts = items.flatMap { [$0.title, $0.notes ?? ""] }
                    settings.hasSpecialReminderKeyword = SpecialEventManager.matchesSpecialScheduleKeyword(in: texts)
                }
            }
        }
    }

    // 오늘 실시간 배열과 격리된 특정 날짜 미리알림 On-demand 조회
    public func fetchReminders(
        on targetDate: Date,
        includeCompleted: Bool = false,
        settings: AppSettings = .shared,
        completion: @escaping ([ReminderItem]) -> Void
    ) {
        guard settings.enableReminders, isAuthorized() else {
            DispatchQueue.main.async { completion([]) }
            return
        }

        let visibilitySnapshot = settings.reminderVisibility

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            let calendar = Calendar.current
            let activeCalendars = self.eventStore.calendars(for: .reminder).filter { cal in
                visibilitySnapshot[cal.calendarIdentifier] ?? true
            }
            guard !activeCalendars.isEmpty else {
                DispatchQueue.main.async { completion([]) }
                return
            }

            let group = DispatchGroup()
            var incompleteRaw: [EKReminder] = []
            var completedRaw: [EKReminder] = []

            let incompletePredicate = self.eventStore.predicateForIncompleteReminders(
                withDueDateStarting: nil,
                ending: nil,
                calendars: activeCalendars
            )
            group.enter()
            self.eventStore.fetchReminders(matching: incompletePredicate) { ekReminders in
                incompleteRaw = ekReminders ?? []
                group.leave()
            }

            if includeCompleted {
                // 누적 완료 이력 전체 스캔 부하 방지를 위해 대상 날짜 전후 30일 완료 범위로 제한 조회
                let startOfDay = calendar.startOfDay(for: targetDate)
                let completedStart = calendar.date(byAdding: .day, value: -30, to: startOfDay)
                let completedEnd = calendar.date(byAdding: .day, value: 31, to: startOfDay)
                let completedPredicate = self.eventStore.predicateForCompletedReminders(
                    withCompletionDateStarting: completedStart,
                    ending: completedEnd,
                    calendars: activeCalendars
                )
                group.enter()
                self.eventStore.fetchReminders(matching: completedPredicate) { ekReminders in
                    completedRaw = ekReminders ?? []
                    group.leave()
                }
            }

            group.notify(queue: self.eventStoreQueue) {
                var seenIds = Set<String>()
                var merged: [ReminderItem] = []

                for ekReminder in incompleteRaw + completedRaw {
                    guard let item = ReminderItem(from: ekReminder, calendar: calendar, includeCompleted: includeCompleted),
                          calendar.isDate(item.dueDate, inSameDayAs: targetDate),
                          seenIds.insert(item.id).inserted else {
                        continue
                    }
                    merged.append(item)
                }

                merged.sort { $0.dueDate < $1.dueDate }
                DispatchQueue.main.async {
                    completion(merged)
                }
            }
        }
    }

    // 미니 달력 표시 구간 내 마감일이 존재하는 미리알림 날짜 키 집합 조회 (옵션 시 ±30일 완료 항목 포함)
    public func fetchBusyDayKeys(
        in rangeStart: Date,
        end rangeEnd: Date,
        includeCompleted: Bool = false,
        settings: AppSettings = .shared,
        completion: @escaping (Set<String>) -> Void
    ) {
        guard settings.enableReminders, isAuthorized() else {
            DispatchQueue.main.async { completion([]) }
            return
        }

        let visibilitySnapshot = settings.reminderVisibility

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            let calendar = Calendar.current
            let activeCalendars = self.eventStore.calendars(for: .reminder).filter { cal in
                visibilitySnapshot[cal.calendarIdentifier] ?? true
            }
            guard !activeCalendars.isEmpty else {
                DispatchQueue.main.async { completion([]) }
                return
            }

            let group = DispatchGroup()
            var incompleteRaw: [EKReminder] = []
            var completedRaw: [EKReminder] = []

            let incompletePredicate = self.eventStore.predicateForIncompleteReminders(
                withDueDateStarting: nil,
                ending: nil,
                calendars: activeCalendars
            )
            group.enter()
            self.eventStore.fetchReminders(matching: incompletePredicate) { ekReminders in
                incompleteRaw = ekReminders ?? []
                group.leave()
            }

            if includeCompleted {
                let completedStart = calendar.date(byAdding: .day, value: -30, to: rangeStart)
                let completedEnd = calendar.date(byAdding: .day, value: 30, to: rangeEnd)
                let completedPredicate = self.eventStore.predicateForCompletedReminders(
                    withCompletionDateStarting: completedStart,
                    ending: completedEnd,
                    calendars: activeCalendars
                )
                group.enter()
                self.eventStore.fetchReminders(matching: completedPredicate) { ekReminders in
                    completedRaw = ekReminders ?? []
                    group.leave()
                }
            }

            group.notify(queue: self.eventStoreQueue) {
                var keys = Set<String>()
                for ekReminder in incompleteRaw + completedRaw {
                    guard let item = ReminderItem(from: ekReminder, calendar: calendar, includeCompleted: includeCompleted) else { continue }
                    guard item.dueDate >= rangeStart && item.dueDate < rangeEnd else { continue }
                    keys.insert(TimelineDatePreviewStore.dayKey(for: item.dueDate, calendar: calendar))
                }
                DispatchQueue.main.async {
                    completion(keys)
                }
            }
        }
    }

    // 원클릭 완료 처리: 낙관적 UI 갱신 및 EventKit DB 비동기 커밋 (실패 시 원복 재동기화)
    public func completeReminder(id: String) {
        DispatchQueue.main.async { [weak self] in
            self?.reminders.removeAll { $0.id == id }
            TimelineDatePreviewStore.shared.removeCompletedPreviewReminder(id: id)
        }

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            guard let item = self.eventStore.calendarItem(withIdentifier: id) as? EKReminder else {
                // 식별자 조회 실패 시 UI 롤백: 로컬 리스트 재동기화로 유실 항목 복구
                DispatchQueue.main.async { self.fetchReminders() }
                return
            }
            item.isCompleted = true
            item.completionDate = Date()
            do {
                try self.eventStore.save(item, commit: true)
            } catch {
                // EventKit DB 저장 실패 시 UI 복구: 최신 DB 상태 재조회로 낙관적 삭제 원복
                DispatchQueue.main.async { self.fetchReminders() }
            }
        }
    }
}

// MARK: - 3. 시스템 및 환경설정 변경 옵저버 등록
extension ReminderService {
    private func setupEventStoreObserver() {
        // DB 변경 이벤트 폭주 방지를 위해 300ms 디바운스 후 갱신
        NotificationCenter.default.publisher(for: .EKEventStoreChanged, object: nil)
            .receive(on: DispatchQueue.main)
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, !self.isSleeping, AppSettings.shared.enableReminders else { return }
                self.loadReminderLists()
                self.fetchReminders()
            }
            .store(in: &cancellables)

        // 연동 해제 시 메모리를 비우고, 활성화 시 최신 데이터 재조회
        AppSettings.shared.$enableReminders
            .receive(on: DispatchQueue.main)
            .sink { [weak self] enabled in
                guard let self = self else { return }
                if enabled {
                    self.checkAuthorizationStatus()
                    self.loadReminderLists()
                    self.fetchReminders()
                } else {
                    self.fetchGeneration += 1
                    self.reminders = []
                }
            }
            .store(in: &cancellables)

        // 체크박스 연속 조작 시 중복 조회를 방지하기 위해 150ms 디바운스 적용
        AppSettings.shared.$reminderVisibility
            .map { _ in () }
            .debounce(for: .milliseconds(150), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, !self.isSleeping, AppSettings.shared.enableReminders else { return }
                self.fetchReminders()
            }
            .store(in: &cancellables)

        // 자정 경과 시 오늘 기준 미리알림 목록과 당일 데이터를 자동 갱신
        NotificationCenter.default.publisher(for: .NSCalendarDayChanged, object: nil)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, !self.isSleeping, AppSettings.shared.enableReminders else { return }
                self.refreshSources()
                self.loadReminderLists()
                self.fetchReminders()
            }
            .store(in: &cancellables)

        // 절전 모드 진입 시 쿼리를 중단하고, 복귀 시 최신 데이터로 동기화
        let wsCenter = NSWorkspace.shared.notificationCenter
        Publishers.Merge(
            wsCenter.publisher(for: NSWorkspace.willSleepNotification),
            wsCenter.publisher(for: NSWorkspace.screensDidSleepNotification)
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.isSleeping = true
        }
        .store(in: &cancellables)

        Publishers.Merge(
            wsCenter.publisher(for: NSWorkspace.didWakeNotification),
            wsCenter.publisher(for: NSWorkspace.screensDidWakeNotification)
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            guard let self = self else { return }
            self.isSleeping = false
            if AppSettings.shared.enableReminders {
                self.fetchReminders()
            }
        }
        .store(in: &cancellables)

        // 외부 시스템 설정에서 권한을 변경하고 복귀했을 때 즉시 반영
        NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                if AppSettings.shared.enableReminders {
                    self.checkAuthorizationStatus()
                }
            }
            .store(in: &cancellables)
    }
}
