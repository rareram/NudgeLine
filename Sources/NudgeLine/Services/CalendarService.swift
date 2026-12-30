// EventKit 기반 시스템 캘린더 연동 및 실시간 일정 동기화 서비스
import Foundation
import EventKit
import SwiftUI
import Combine
import AppKit

// MARK: - 1. 캘린더 메타데이터 모델
public struct CalendarInfo: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let defaultColor: Color
    public let sourceTitle: String
}

public struct CalendarSourceGroup: Identifiable, Sendable {
    public let id: String
    public let title: String
    public var calendars: [CalendarInfo]
}

// MARK: - 2. 캘린더 동기화 서비스 본체 (CalendarService)
public final class CalendarService: ObservableObject {
    public static let shared = CalendarService()

    internal let eventStore = EKEventStore()
    internal let eventStoreQueue = DispatchQueue(label: "com.nudgeline.eventStoreQueue", qos: .userInitiated)
    private var cancellables = Set<AnyCancellable>()
    private var isSleeping: Bool = false

    @Published public private(set) var authorizationStatus: EKAuthorizationStatus = .notDetermined
    @Published public private(set) var events: [CalendarEvent] = []
    @Published public private(set) var sourceGroups: [CalendarSourceGroup] = []

    /// 연동된 전체 캘린더 목록 (편의 접근자)
    public var allCalendars: [CalendarInfo] {
        sourceGroups.flatMap(\.calendars)
    }

    private init() {
        let initialStatus = EKEventStore.authorizationStatus(for: .event)
        self.authorizationStatus = initialStatus
        setupEventStoreObserver()
    }
}

// MARK: - 3. 캘린더 접근 권한(TCC) 관리
extension CalendarService {
    // 캘린더 TCC 권한 상태 갱신 (권한 획득 시 데이터 자동 로드 및 원격 동기화)
    public func checkAuthorizationStatus() {
        let previousStatus = self.authorizationStatus
        let currentStatus = EKEventStore.authorizationStatus(for: .event)
        self.authorizationStatus = currentStatus

        let wasAuthorized = (previousStatus == .fullAccess || previousStatus.rawValue == 3)
        let isNowAuthorized = (currentStatus == .fullAccess || currentStatus.rawValue == 3)

        // 권한이 새로 부여된 경우에만 캐시 리셋 및 전체 데이터 초기 로드
        if isNowAuthorized && !wasAuthorized {
            eventStoreQueue.async { [weak self] in
                guard let self = self else { return }
                self.eventStore.reset()
                self.refreshSources()
                self.loadCalendars()
                self.fetchEvents()
            }
        } else if !isNowAuthorized && wasAuthorized {
            DispatchQueue.main.async { [weak self] in
                self?.events = []
                self?.sourceGroups = []
            }
        }
    }

    public func isAuthorized(status: EKAuthorizationStatus? = nil) -> Bool {
        let currentStatus = EKEventStore.authorizationStatus(for: .event)
        if status == nil && self.authorizationStatus != currentStatus {
            DispatchQueue.main.async { [weak self] in
                self?.checkAuthorizationStatus()
            }
        }
        let st = status ?? currentStatus
        return st == .fullAccess || st.rawValue == 3
    }

    // macOS 14+ Full Access 권한 요청
    public func requestAccess() {
        eventStore.requestFullAccessToEvents { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.checkAuthorizationStatus()
            }
        }
    }

    // macOS 시스템 설정 개인정보 보호 > 캘린더 화면 딥링크 오픈
    public static func openPrivacySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") {
            NSWorkspace.shared.open(url)
        }
    }
}

// MARK: - 4. 캘린더 목록 및 일정 비동기 조회 (Data Fetching)
extension CalendarService {
    // 원격 캘린더 계정(iCloud, Google, Exchange 등) 동기화 요청 (백그라운드 비동기)
    public func refreshSources() {
        guard isAuthorized() else { return }
        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            self.eventStore.refreshSourcesIfNecessary()
        }
    }

    // 등록된 모든 캘린더 목록 및 소스 계정별 그룹 로드
    public func loadCalendars() {
        guard isAuthorized() else { return }

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            let allCalendars = self.eventStore.calendars(for: .event)
            var grouped: [String: (sourceTitle: String, calendars: [CalendarInfo])] = [:]

            for cal in allCalendars {
                let srcId = cal.source?.sourceIdentifier ?? "local"
                let rawTitle = cal.source?.title
                let srcTitle: String
                if let raw = rawTitle, !raw.isEmpty {
                    srcTitle = raw
                } else {
                    srcTitle = L10n.tr(.otherSource)
                }

                let color: Color
                if let cg = cal.cgColor {
                    color = Color(cgColor: cg)
                } else {
                    color = .blue
                }

                let info = CalendarInfo(
                    id: cal.calendarIdentifier,
                    title: cal.title,
                    defaultColor: color,
                    sourceTitle: srcTitle
                )

                if grouped[srcId] != nil {
                    grouped[srcId]?.calendars.append(info)
                } else {
                    grouped[srcId] = (sourceTitle: srcTitle, calendars: [info])
                }
            }

            let sortedGroups = grouped.map { (key, val) in
                CalendarSourceGroup(
                    id: key,
                    title: val.sourceTitle,
                    calendars: val.calendars.sorted(by: { $0.title.localizedCompare($1.title) == .orderedAscending })
                )
            }.sorted(by: { $0.title.localizedCompare($1.title) == .orderedAscending })

            DispatchQueue.main.async {
                self.sourceGroups = sortedGroups
            }
        }
    }

    // 지정 기준일(당일) 활성 캘린더 이벤트 비동기 조회
    public func fetchEvents(for baseDate: Date = Date(), settings: AppSettings = .shared) {
        guard isAuthorized() else { return }

        // 메인 스레드 가시성 스냅샷으로 데이터 레이스 차단
        let visibilitySnapshot = settings.calendarVisibility
        let showDeclined = settings.showDeclinedEvents

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            let calendar = Calendar.current
            let startOfDay = calendar.startOfDay(for: baseDate)
            guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return }

            let activeCalendars = self.eventStore.calendars(for: .event).filter { cal in
                visibilitySnapshot[cal.calendarIdentifier] ?? true
            }
            // EventKit은 빈 배열을 전체 캘린더로 해석하므로 모두 숨김 시 조기 반환
            guard !activeCalendars.isEmpty else {
                DispatchQueue.main.async {
                    self.events = []
                    AppSettings.shared.hasSpecialCalendarKeyword = false
                }
                return
            }

            let predicate = self.eventStore.predicateForEvents(withStart: startOfDay, end: endOfDay, calendars: activeCalendars)
            let rawEvents = self.eventStore.events(matching: predicate)

            let filtered = rawEvents.compactMap { ekEvent -> CalendarEvent? in
                let event = CalendarEvent(from: ekEvent)
                if !showDeclined && event.isCanceledOrDeclined {
                    return nil
                }
                return event
            }.sorted { $0.startDate < $1.startDate }

            DispatchQueue.main.async {
                self.events = filtered
                let texts = filtered.flatMap { [$0.rawTitle, $0.notes ?? ""] }
                AppSettings.shared.hasSpecialCalendarKeyword = SpecialEventManager.matchesSpecialScheduleKeyword(in: texts)
            }
        }
    }

    // 오늘 실시간 배열과 격리된 특정 날짜 일정 On-demand 조회
    public func fetchEvents(
        on targetDate: Date,
        settings: AppSettings = .shared,
        completion: @escaping ([CalendarEvent]) -> Void
    ) {
        guard isAuthorized() else {
            DispatchQueue.main.async { completion([]) }
            return
        }

        let visibilitySnapshot = settings.calendarVisibility
        let showDeclined = settings.showDeclinedEvents

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            let calendar = Calendar.current
            let startOfDay = calendar.startOfDay(for: targetDate)
            guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
                DispatchQueue.main.async { completion([]) }
                return
            }

            let activeCalendars = self.eventStore.calendars(for: .event).filter { cal in
                visibilitySnapshot[cal.calendarIdentifier] ?? true
            }
            guard !activeCalendars.isEmpty else {
                DispatchQueue.main.async { completion([]) }
                return
            }

            let predicate = self.eventStore.predicateForEvents(withStart: startOfDay, end: endOfDay, calendars: activeCalendars)
            let rawEvents = self.eventStore.events(matching: predicate)

            let filtered = rawEvents.compactMap { ekEvent -> CalendarEvent? in
                let event = CalendarEvent(from: ekEvent)
                if !showDeclined && event.isCanceledOrDeclined {
                    return nil
                }
                return event
            }.sorted { $0.startDate < $1.startDate }

            DispatchQueue.main.async {
                completion(filtered)
            }
        }
    }

    // 미니 달력 표시 구간(전후 주 포함) 내 활성 일정이 존재하는 날짜 키(yyyy-MM-dd) 집합 조회
    public func fetchBusyDayKeys(
        in rangeStart: Date,
        end rangeEnd: Date,
        settings: AppSettings = .shared,
        completion: @escaping (Set<String>) -> Void
    ) {
        guard isAuthorized() else {
            DispatchQueue.main.async { completion([]) }
            return
        }

        let visibilitySnapshot = settings.calendarVisibility
        let showDeclined = settings.showDeclinedEvents

        eventStoreQueue.async { [weak self] in
            guard let self = self else { return }
            let calendar = Calendar.current
            let activeCalendars = self.eventStore.calendars(for: .event).filter { cal in
                visibilitySnapshot[cal.calendarIdentifier] ?? true
            }
            guard !activeCalendars.isEmpty else {
                DispatchQueue.main.async { completion([]) }
                return
            }

            let predicate = self.eventStore.predicateForEvents(withStart: rangeStart, end: rangeEnd, calendars: activeCalendars)
            let rawEvents = self.eventStore.events(matching: predicate)

            var keys = Set<String>()
            for ekEvent in rawEvents {
                let event = CalendarEvent(from: ekEvent)
                if !showDeclined && event.isCanceledOrDeclined { continue }

                // 다일·종일 일정이 걸친 날짜를 빠짐없이 표시하기 위해 시작일~종료일 순회
                let clampedStart = max(rangeStart, calendar.startOfDay(for: event.startDate))
                let effectiveEnd = event.endDate > event.startDate ? event.endDate.addingTimeInterval(-1) : event.startDate
                let clampedEnd = min(rangeEnd.addingTimeInterval(-1), calendar.startOfDay(for: effectiveEnd))

                var cursor = clampedStart
                while cursor <= clampedEnd {
                    keys.insert(TimelineDatePreviewStore.dayKey(for: cursor, calendar: calendar))
                    guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
                    cursor = next
                }
            }

            DispatchQueue.main.async {
                completion(keys)
            }
        }
    }
}

// MARK: - 5. 시스템 알림 및 백그라운드 동기화 옵저버 (Combine Observers)
extension CalendarService {
    // 캘린더 데이터 변경 및 절전/복귀 이벤트를 감시합니다.
    private func setupEventStoreObserver() {
        // 1. 시스템 캘린더 DB 변경 감지 (연쇄 변경 알림 폭주 방어: 300ms 디바운스 적용)
        NotificationCenter.default.publisher(for: .EKEventStoreChanged, object: nil)
            .receive(on: DispatchQueue.main)
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, !self.isSleeping else { return }
                self.loadCalendars()
                self.fetchEvents()
            }
            .store(in: &cancellables)

        // 2. 캘린더 가시성 설정 변경 시 디바운스 갱신
        AppSettings.shared.$calendarVisibility
            .map { _ in () }
            .debounce(for: .milliseconds(150), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, !self.isSleeping else { return }
                self.fetchEvents()
            }
            .store(in: &cancellables)

        // 2-1. 거절/취소 일정 표시 설정 변경 시 갱신
        AppSettings.shared.$showDeclinedEvents
            .map { _ in () }
            .debounce(for: .milliseconds(150), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, !self.isSleeping else { return }
                self.fetchEvents()
            }
            .store(in: &cancellables)

        // 3. 5분마다 정기적으로 일정을 보조 갱신합니다.
        Timer.publish(every: 300, on: .main, in: .default)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, !self.isSleeping else { return }
                self.fetchEvents()
            }
            .store(in: &cancellables)

        // 4. 날짜가 바뀌면(자정) 오늘 기준 일정을 다시 불러옵니다.
        NotificationCenter.default.publisher(for: .NSCalendarDayChanged, object: nil)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, !self.isSleeping else { return }
                self.refreshSources()
                self.loadCalendars()
                self.fetchEvents()
            }
            .store(in: &cancellables)

        // 5. 화면이 꺼지거나 절전 모드로 들어가면 팝오버를 닫고 갱신을 멈춥니다.
        let wsCenter = NSWorkspace.shared.notificationCenter
        Publishers.Merge(
            wsCenter.publisher(for: NSWorkspace.willSleepNotification),
            wsCenter.publisher(for: NSWorkspace.screensDidSleepNotification)
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.isSleeping = true
            PopoverPanel.shared.hide()
        }
        .store(in: &cancellables)

        // 6. 절전 모드에서 깨어나면 즉시 캘린더 일정을 새로고침합니다.
        Publishers.Merge(
            wsCenter.publisher(for: NSWorkspace.didWakeNotification),
            wsCenter.publisher(for: NSWorkspace.screensDidWakeNotification)
        )
        .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
        .sink { [weak self] _ in
            guard let self = self else { return }
            self.isSleeping = false
            self.refreshSources()
            self.loadCalendars()
            self.fetchEvents()
        }
        .store(in: &cancellables)

        // 7. 시스템 설정 등 외부에서 돌아왔을 때 TCC 권한 변경 상태 즉시 재확인
        NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.checkAuthorizationStatus()
            }
            .store(in: &cancellables)
    }
}
