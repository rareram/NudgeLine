// 메뉴바 왼클릭 읽기 전용 미니 달력 팝오버 (타임라인 날짜 선택기)
import SwiftUI
import AppKit

public struct MiniCalendarPopoverView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var previewStore: TimelineDatePreviewStore
    #if !APP_STORE
    @ObservedObject private var updateService = UpdateService.shared
    #endif
    let onOpenSettings: () -> Void
    let onOpenUpdate: () -> Void
    let onClose: () -> Void

    @State private var displayedMonth: Date
    @State private var keyMonitor: Any?
    @Environment(\.colorScheme) private var colorScheme

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)

    public init(
        settings: AppSettings = .shared,
        previewStore: TimelineDatePreviewStore = .shared,
        onOpenSettings: @escaping () -> Void,
        onOpenUpdate: @escaping () -> Void = {},
        onClose: @escaping () -> Void
    ) {
        self.settings = settings
        self.previewStore = previewStore
        self.onOpenSettings = onOpenSettings
        self.onOpenUpdate = onOpenUpdate
        self.onClose = onClose
        _displayedMonth = State(initialValue: previewStore.previewDate ?? Date())
    }

    private var isDark: Bool {
        colorScheme == .dark
    }

    private var displayLocale: Locale {
        let code = settings.language.resolvedCode
        return Locale(identifier: code == "sindarin" ? "en" : code)
    }

    private var calendar: Calendar {
        var cal = Calendar.current
        cal.locale = displayLocale
        return cal
    }

    private var monthTitleText: String {
        let formatter = DateFormatter()
        formatter.locale = displayLocale
        formatter.setLocalizedDateFormatFromTemplate("yMMMM")
        return formatter.string(from: displayedMonth)
    }

    private var weekdaySymbols: [String] {
        let raw = calendar.veryShortWeekdaySymbols
        guard raw.count == 7 else { return raw }
        let startIndex = max(0, min(6, calendar.firstWeekday - 1))
        return Array(raw[startIndex...] + raw[..<startIndex])
    }

    private var isShowingCurrentMonth: Bool {
        calendar.isDate(displayedMonth, equalTo: Date(), toGranularity: .month)
    }

    private var canJumpToToday: Bool {
        !isShowingCurrentMonth || previewStore.isPreviewingDate
    }

    public var body: some View {
        let gridDates = TimelineDatePreviewStore.monthGridDates(for: displayedMonth, calendar: calendar)

        VStack(spacing: 8) {
            headerBar
            weekdayHeader
            dateGrid(gridDates)
            if settings.enableReminders {
                completedFilterToggle
            }
            Divider()
                .opacity(0.6)
            footerBar
            #if !APP_STORE
            if case .remoteAvailable(let version, _, _, _) = updateService.updateState {
                updateBannerButton(version: version)
            }
            #endif
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(width: 236)
        .onAppear {
            let base = previewStore.previewDate ?? Date()
            displayedMonth = base
            previewStore.loadBusyDayKeys(for: base, calendar: calendar, settings: settings)
            installKeyMonitor()
        }
        .onDisappear {
            removeKeyMonitor()
        }
        .onChange(of: displayedMonth) { _, newMonth in
            previewStore.loadBusyDayKeys(for: newMonth, calendar: calendar, settings: settings)
        }
    }

    // MARK: - 1. 월 이동 및 오늘 복귀 헤더
    private var headerBar: some View {
        HStack(spacing: 4) {
            Button(action: { shiftMonth(by: -1) }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 22, height: 22)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)

            Text(monthTitleText)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .frame(maxWidth: .infinity)

            Button(action: { shiftMonth(by: 1) }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 22, height: 22)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)

            Button(action: jumpToToday) {
                Text(L10n.tr(.miniCalendarToday, lang: settings.language))
                    .font(.system(size: 10.5, weight: .medium))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2.5)
                    .background(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(canJumpToToday ? Color.accentColor.opacity(isDark ? 0.24 : 0.14) : Color.primary.opacity(0.05))
                    )
                    .foregroundStyle(canJumpToToday ? Color.accentColor : Color.secondary.opacity(0.6))
            }
            .buttonStyle(.plain)
            .disabled(!canJumpToToday)
        }
    }

    // MARK: - 2. 요일 행
    private var weekdayHeader: some View {
        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(height: 16)
            }
        }
    }

    // MARK: - 3. 6주 날짜 그리드 (일정 유무 음영/외곽선 표시)
    private func dateGrid(_ dates: [Date]) -> some View {
        let cal = calendar
        return LazyVGrid(columns: columns, spacing: 3) {
            ForEach(dates, id: \.self) { date in
                dayCell(for: date, calendar: cal)
            }
        }
    }

    private func dayCell(for date: Date, calendar cal: Calendar) -> some View {
        let dayNumber = cal.component(.day, from: date)
        let isInCurrentMonth = cal.isDate(date, equalTo: displayedMonth, toGranularity: .month)
        let isToday = cal.isDateInToday(date)
        let isSelectedPreview = previewStore.previewDate.map { cal.isDate($0, inSameDayAs: date) } ?? false
        let dayKey = TimelineDatePreviewStore.dayKey(for: date, calendar: cal)
        let hasItems = previewStore.busyDayKeys.contains(dayKey)

        return Button(action: { handleDateTap(date, isInCurrentMonth: isInCurrentMonth) }) {
            Text("\(dayNumber)")
                .font(.system(size: 11.5, weight: (isSelectedPreview || isToday) ? .bold : (hasItems ? .semibold : .regular)))
                .monospacedDigit()
                .frame(maxWidth: .infinity)
                .frame(height: 24)
                .foregroundStyle(cellForegroundColor(
                    isSelectedPreview: isSelectedPreview,
                    isToday: isToday,
                    isInCurrentMonth: isInCurrentMonth
                ))
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(cellBackgroundColor(
                            isSelectedPreview: isSelectedPreview,
                            isToday: isToday,
                            hasItems: hasItems,
                            isInCurrentMonth: isInCurrentMonth
                        ))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(
                            cellBorderColor(
                                isSelectedPreview: isSelectedPreview,
                                isToday: isToday,
                                hasItems: hasItems,
                                isInCurrentMonth: isInCurrentMonth
                            ),
                            lineWidth: isToday && !isSelectedPreview ? 1.2 : 0.8
                        )
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - 4. 하단 완료 미리알림 토글 및 바로가기 유틸리티 바 (읽기 전용 유지)
    private var completedFilterToggle: some View {
        Toggle(isOn: Binding(
            get: { previewStore.includeCompletedReminders },
            set: { newValue in
                previewStore.setIncludeCompletedReminders(
                    newValue,
                    displayedMonth: displayedMonth,
                    calendar: calendar,
                    settings: settings
                )
            }
        )) {
            Text(L10n.tr(.miniCalendarIncludeCompleted, lang: settings.language))
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .toggleStyle(.checkbox)
        .controlSize(.small)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 1)
        .help(L10n.tr(.miniCalendarIncludeCompletedHelp, lang: settings.language))
    }

    private var footerBar: some View {
        HStack(spacing: 8) {
            Button(action: openCalendarApp) {
                Image(systemName: "calendar")
                    .font(.system(size: 12.5, weight: .medium))
                    .frame(width: 24, height: 22)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .help(L10n.tr(.openCalendarApp, lang: settings.language))

            Button(action: openRemindersApp) {
                Image(systemName: "checklist")
                    .font(.system(size: 12.5, weight: .medium))
                    .frame(width: 24, height: 22)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .help(L10n.tr(.openRemindersApp, lang: settings.language))

            Spacer()

            Button(action: openSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 12.5, weight: .medium))
                    .frame(width: 24, height: 22)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .help(L10n.tr(.settings, lang: settings.language))
        }
    }

    #if !APP_STORE
    // 새 버전 감지 시 메뉴바 왼클릭 동선에서 바로 업데이트를 실행하는 1줄 배너
    private func updateBannerButton(version: String) -> some View {
        Button(action: triggerUpdate) {
            HStack(spacing: 5) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 11.5, weight: .semibold))
                Text(L10n.tr(.newVersionAvailableMenu(version), lang: settings.language))
                    .font(.system(size: 10.5, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.80)
            }
            .foregroundStyle(Color(red: 0.12, green: 0.62, blue: 1.0))
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color(red: 0.12, green: 0.62, blue: 1.0).opacity(isDark ? 0.18 : 0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(Color(red: 0.12, green: 0.62, blue: 1.0).opacity(0.35), lineWidth: 0.8)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func triggerUpdate() {
        onClose()
        onOpenUpdate()
    }
    #endif

    // MARK: - 5. 셀 테마 색상 계산 및 액션
    private func cellForegroundColor(isSelectedPreview: Bool, isToday: Bool, isInCurrentMonth: Bool) -> Color {
        if isSelectedPreview {
            return Color(white: 0.12)
        }
        if isToday {
            return .white
        }
        return isInCurrentMonth ? .primary : Color.secondary.opacity(0.45)
    }

    private func cellBackgroundColor(isSelectedPreview: Bool, isToday: Bool, hasItems: Bool, isInCurrentMonth: Bool) -> Color {
        if isSelectedPreview {
            // 노란색 프리뷰 말풍선과 톤을 맞춘 앰버-옐로우 선택 강조
            return Color(red: 1.0, green: 0.88, blue: 0.42).opacity(0.95)
        }
        if isToday {
            return Color.accentColor.opacity(isDark ? 0.85 : 0.90)
        }
        if hasItems {
            let alpha = isInCurrentMonth ? (isDark ? 0.14 : 0.08) : (isDark ? 0.06 : 0.04)
            return Color.primary.opacity(alpha)
        }
        return .clear
    }

    private func cellBorderColor(isSelectedPreview: Bool, isToday: Bool, hasItems: Bool, isInCurrentMonth: Bool) -> Color {
        if isSelectedPreview {
            return Color(red: 0.72, green: 0.56, blue: 0.08).opacity(0.85)
        }
        if isToday {
            return Color.white.opacity(isDark ? 0.28 : 0.20)
        }
        if hasItems {
            let alpha = isInCurrentMonth ? (isDark ? 0.26 : 0.18) : (isDark ? 0.12 : 0.08)
            return Color.primary.opacity(alpha)
        }
        return .clear
    }

    private func shiftMonth(by delta: Int) {
        if let shifted = calendar.date(byAdding: .month, value: delta, to: displayedMonth) {
            displayedMonth = shifted
        }
    }

    private func jumpToToday() {
        displayedMonth = Date()
        previewStore.resetToToday()
    }

    private func handleDateTap(_ date: Date, isInCurrentMonth: Bool) {
        if !isInCurrentMonth {
            displayedMonth = date
        }
        previewStore.selectDate(date, calendar: calendar, settings: settings)
    }

    private func openCalendarApp() {
        let targetDate = previewStore.previewDate ?? Date()
        onClose()
        CalendarAppLauncher.open(date: targetDate)
    }

    private func openRemindersApp() {
        onClose()
        if let url = URL(string: "x-apple-reminderkit://") {
            NSWorkspace.shared.open(url)
        }
    }

    private func openSettings() {
        onClose()
        onOpenSettings()
    }

    // MARK: - 6. 키보드 네비게이션 (방향키 라이브 프리뷰, 월 이동, 오늘/확정/취소)
    private func installKeyMonitor() {
        removeKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard let command = MiniCalendarKeyCommand.parse(
                keyCode: event.keyCode,
                charactersIgnoringModifiers: event.charactersIgnoringModifiers,
                modifierFlags: event.modifierFlags
            ) else {
                return event
            }
            handleKeyCommand(command)
            return nil
        }
    }

    private func removeKeyMonitor() {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }

    private func handleKeyCommand(_ command: MiniCalendarKeyCommand) {
        switch command {
        case .moveDay(let delta):
            moveSelectedDate(by: delta)
        case .shiftMonth(let delta):
            shiftMonth(by: delta)
        case .jumpToToday:
            jumpToToday()
        case .confirmAndClose:
            onClose()
        case .openCalendarApp:
            openCalendarApp()
        case .cancelAndReset:
            previewStore.resetToToday()
            onClose()
        }
    }

    private func moveSelectedDate(by days: Int) {
        let base = previewStore.previewDate ?? Date()
        guard let target = calendar.date(byAdding: .day, value: days, to: base) else { return }
        if !calendar.isDate(target, equalTo: displayedMonth, toGranularity: .month) {
            displayedMonth = target
        }
        previewStore.selectDate(target, calendar: calendar, settings: settings)
    }
}

// MARK: - 7. 미니 달력 키보드 명령 순수 파서
public enum MiniCalendarKeyCommand: Equatable, Sendable {
    case moveDay(Int)
    case shiftMonth(Int)
    case jumpToToday
    case confirmAndClose
    case openCalendarApp
    case cancelAndReset

    public static func parse(
        keyCode: UInt16,
        charactersIgnoringModifiers: String?,
        modifierFlags: NSEvent.ModifierFlags
    ) -> MiniCalendarKeyCommand? {
        let relevantModifiers = modifierFlags.intersection([.command, .option, .control, .shift])

        switch keyCode {
        case 123: // Left Arrow
            if relevantModifiers == .option { return .shiftMonth(-1) }
            if relevantModifiers.isEmpty { return .moveDay(-1) }
            return nil
        case 124: // Right Arrow
            if relevantModifiers == .option { return .shiftMonth(1) }
            if relevantModifiers.isEmpty { return .moveDay(1) }
            return nil
        case 126: // Up Arrow
            return relevantModifiers.isEmpty ? .moveDay(-7) : nil
        case 125: // Down Arrow
            return relevantModifiers.isEmpty ? .moveDay(7) : nil
        case 36, 76: // Return / Numpad Enter
            if relevantModifiers == .command { return .openCalendarApp }
            if relevantModifiers.isEmpty { return .confirmAndClose }
            return nil
        case 53: // Escape
            return relevantModifiers.isEmpty ? .cancelAndReset : nil
        default:
            break
        }

        guard relevantModifiers.isEmpty || relevantModifiers == .shift,
              let ch = charactersIgnoringModifiers?.lowercased() else {
            return nil
        }

        switch ch {
        case "t":
            return .jumpToToday
        case "[":
            return .shiftMonth(-1)
        case "]":
            return .shiftMonth(1)
        default:
            return nil
        }
    }
}
