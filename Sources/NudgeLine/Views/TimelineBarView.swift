// 화면 가장자리 타임라인 바 메인 뷰 (단일 마우스 호버 센서, 일정 렌더링, 현재 시각 표시자)
import SwiftUI
import Combine
import AppKit

// MARK: - 미리알림 미리보기 마커 포인트 모델
private struct PreviewMarkerPoint: Identifiable, Sendable {
    let id: Int
    let pos: CGFloat
    let isApproaching: Bool
}

public struct TimelineBarView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var calendarService: CalendarService
    @ObservedObject var reminderService: ReminderService
    @ObservedObject var panelState: OverlayPanelState
    #if !APP_STORE
    @ObservedObject private var updateService = UpdateService.shared
    #endif
    @ObservedObject private var previewStore = TimelineDatePreviewStore.shared

    @State private var currentTime = Date()
    @State private var cachedSegments: [TimelineSegment] = []
    @State private var hoveredFocusId: String? = nil
    @State private var hoveredActiveId: String? = nil
    @State private var isBarHovered = false
    @State private var activeEffectType: EventTriggerEffectType? = nil
    @State private var activeEffectId: UUID = UUID()
    @State private var lastTriggeredEventKey: String? = nil
    @State private var lastTriggeredHourlyHour: Int = -1
    @State private var lastTriggeredEventDate: Date? = nil
    @State private var lastTriggeredHourlyDate: Date? = nil
    @State private var pulsingSegmentId: String? = nil
    @State private var pulsingReminderId: String? = nil
    @State private var consumedPreAlertKeys: Set<String> = []
    @State private var activeSpeechBubble: PetSpeechBubbleMessage? = nil
    @State private var isSpeechBubblePuffDismissing: Bool = false
    @State private var isSpeechBubbleAutoFading: Bool = false
    @State private var speechBubbleGeneration: Int = 0
    @State private var consumedSpeechKeys: Set<String> = []
    @State private var lastSpeechDismissedAt: Date? = nil
    @State private var hasShownDailyBriefingForDay: String? = nil
    #if !APP_STORE
    @State private var lastNotifiedUpdateVersion: String? = nil
    #endif
    @State private var appearedAt: Date = Date()
    @State private var isPreviewingMarker: Bool = false
    @State private var previewMarkerPositions: [PreviewMarkerPoint] = []
    @State private var previewGeneration: Int = 0

    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool {
        colorScheme == .dark
    }

    private static let clockPublisher = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    public init(
        settings: AppSettings = .shared,
        calendarService: CalendarService = .shared,
        reminderService: ReminderService = .shared,
        panelState: OverlayPanelState = OverlayPanelState()
    ) {
        self.settings = settings
        self.calendarService = calendarService
        self.reminderService = reminderService
        self.panelState = panelState
    }

    private var isPreviewingDate: Bool {
        previewStore.isPreviewingDate
    }

    private var displayedDate: Date {
        previewStore.previewDate ?? currentTime
    }

    private var displayedEvents: [CalendarEvent] {
        isPreviewingDate ? previewStore.previewEvents : calendarService.events
    }

    private var displayedTimedReminders: [ReminderItem] {
        isPreviewingDate ? previewStore.previewTimedReminders : reminderService.timedReminders
    }

    private var displayedAllDayReminders: [ReminderItem] {
        isPreviewingDate ? previewStore.previewAllDayReminders : reminderService.allDayReminders
    }

    public var body: some View {
        GeometryReader { geometry in
            let isHorizontal = settings.barPosition.isHorizontal
            let totalLength = isHorizontal ? geometry.size.width : geometry.size.height
            let currentThickness = isBarHovered && settings.expandOnHover ? settings.hoverWidth : settings.barWidth

            let dayStart = settings.startDate(for: displayedDate)
            let dayEnd = settings.endDate(for: displayedDate)
            let totalSec = max(60, dayEnd.timeIntervalSince(dayStart))

            // 현재 시각 인디케이터·펫 위치는 날짜 프리뷰 중에도 항상 실제 오늘 시각 기준으로 계산
            let todayStart = settings.startDate(for: currentTime)
            let todayEnd = settings.endDate(for: currentTime)
            let todayTotalSec = max(60, todayEnd.timeIntervalSince(todayStart))
            let timeOffset = calculateCurrentTimeOffset(
                dayStart: todayStart,
                totalSec: todayTotalSec,
                totalLength: totalLength
            )

            timelineLayers(
                totalLength: totalLength,
                currentThickness: currentThickness,
                isHorizontal: isHorizontal,
                dayStart: dayStart,
                totalSec: totalSec,
                timeOffset: timeOffset
            )
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: alignmentForPosition
            )
            .contentShape(Rectangle())
            .onReceive(NotificationCenter.default.publisher(for: .previewReminderMarker)) { _ in
                triggerMarkerPreview(
                    timeOffset: timeOffset,
                    totalLength: totalLength,
                    isHorizontal: isHorizontal,
                    dayStart: dayStart,
                    totalSec: totalSec
                )
            }
            .onContinuousHover { phase in
                handleHoverPhase(
                    phase,
                    geometry: geometry,
                    isHorizontal: isHorizontal,
                    timeOffset: timeOffset,
                    dayStart: dayStart,
                    dayEnd: dayEnd,
                    totalSec: totalSec,
                    totalLength: totalLength
                )
            }
            .animation(.spring(response: 0.18, dampingFraction: 0.85), value: isBarHovered)
        }
        .onAppear {
            appearedAt = Date()
            updateSegments()
            checkFirstLaunchWelcomeEffect()
        }
        // @Published의 willSet 방출 특성상 콜백의 신규 값을 직접 전달해 지연·누락 갱신 방지
        .onReceive(calendarService.$events) { newEvents in
            if !previewStore.isPreviewingDate {
                updateSegments(events: newEvents, targetDate: currentTime)
            }
        }
        .onReceive(previewStore.$previewDate) { newDate in
            hoveredActiveId = nil
            hoveredFocusId = nil
            if let date = newDate {
                updateSegments(events: previewStore.previewEvents, targetDate: date)
            } else {
                updateSegments(events: calendarService.events, targetDate: currentTime)
            }
        }
        .onReceive(previewStore.$previewEvents) { newEvents in
            if let date = previewStore.previewDate {
                updateSegments(events: newEvents, targetDate: date)
            }
        }
        .onReceive(settings.$startHour) { _ in updateSegments() }
        .onReceive(settings.$startMinute) { _ in updateSegments() }
        .onReceive(settings.$endHour) { _ in updateSegments() }
        .onReceive(settings.$endMinute) { _ in updateSegments() }
        .onReceive(settings.$is24HourMode) { _ in updateSegments() }
        .onReceive(Self.clockPublisher) { input in
            let wasSameDay = Calendar.current.isDate(currentTime, inSameDayAs: input)
            if !wasSameDay {
                consumedPreAlertKeys.removeAll()
                consumedSpeechKeys.removeAll()
                calendarService.fetchEvents(settings: settings)
                if settings.enableReminders {
                    // 시스템 자정 알림 지연/누락 방어: 날짜 변경 감지 시 리마인더 목록 강제 동기화
                    reminderService.fetchReminders(settings: settings)
                }
                updateSegments()
            }

            // 스누즈 만료 자동 확인
            settings.checkSnoozeExpiration(at: input)
            settings.checkSpecialExpiration(on: input)

            // 마우스 호버 중이 아닐 때는 15초마다 시간을 갱신해 유휴 상태의 렌더링 부하를 줄입니다.
            let isHovered = isBarHovered || panelState.isPetProximityHovered || settings.isPetSnoozed
            let currentSec = Int(currentTime.timeIntervalSince1970)
            let inputSec = Int(input.timeIntervalSince1970)
            if isHovered || (inputSec / 15 != currentSec / 15) || !wasSameDay {
                currentTime = input
            }

            // 정각 알림과 일정 시작 알림은 1초 단위로 정확히 확인합니다.
            checkEventContactEffect(at: input)
            checkPreEventAlert(at: input)
        }
        .onReceive(NotificationCenter.default.publisher(for: .previewEventContactEffect)) { _ in
            activeEffectType = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
                activeEffectId = UUID()
                activeEffectType = settings.eventTriggerEffectType
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .previewPreEventAlert)) { _ in
            previewPreEventAlertPulse()
        }
        .onReceive(NotificationCenter.default.publisher(for: .previewPetSpeechBubble)) { _ in
            previewPetSpeechBubble()
        }
        .onReceive(panelState.$speechBubbleDismissSignal.dropFirst()) { _ in
            dismissSpeechBubbleWithPuff()
        }
        .onReceive(panelState.$isOccludedByFullScreen) { occluded in
            if occluded {
                clearSpeechBubbleImmediately()
            }
        }
        .onReceive(settings.$language.dropFirst().removeDuplicates()) { newLang in
            guard settings.isPetEnabled,
                  !settings.isPetSnoozed,
                  !panelState.isOccludedByFullScreen,
                  !previewStore.isPreviewingDate,
                  let sound = PetSpeechBubbleEvaluator.resolvePetSound(petType: settings.selectedPetType, language: newLang),
                  !sound.isEmpty else {
                return
            }
            let msg = PetSpeechBubbleMessage(
                triggerKey: "lang_\(newLang.rawValue)_\(Int(Date().timeIntervalSince1970))",
                primaryText: sound,
                soundText: nil,
                kind: .goodMorning
            )
            presentSpeechBubble(msg, duration: 3.0)
        }
        .onReceive(settings.$isPetEnabled) { enabled in
            if !enabled {
                clearSpeechBubbleImmediately()
            }
        }
        .onReceive(settings.$focusFilterHidePet) { hidden in
            if hidden {
                clearSpeechBubbleImmediately()
            }
        }
        .onReceive(settings.$focusFilterHideTimelineBar) { hidden in
            if hidden {
                clearSpeechBubbleImmediately()
            }
        }
        .onReceive(settings.$snoozeUntil) { _ in
            if settings.isPetSnoozed {
                clearSpeechBubbleImmediately()
            }
        }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.activeSpaceDidChangeNotification)) { _ in
            // 스페이스 전환 시 진행 중인 이펙트·말풍선 정리
            activeEffectType = nil
            clearSpeechBubbleImmediately()
        }
    }

    // MARK: - 1. 뷰 빌더 및 서브 레이어 렌더링 (View Body & Renderers)
    // 타임라인 레이어 렌더링 (배경, 세그먼트, 마커, 인디케이터)
    @ViewBuilder
    private func timelineLayers(
        totalLength: CGFloat,
        currentThickness: CGFloat,
        isHorizontal: Bool,
        dayStart: Date,
        totalSec: Double,
        timeOffset: CGFloat?
    ) -> some View {
        ZStack(alignment: alignmentForPosition) {
            // 1. 타임라인 배경 트랙
            backgroundTrack(
                thickness: settings.barWidth,
                length: totalLength,
                isHorizontal: isHorizontal,
                isDark: isDark
            )

            // 2. 일정 세그먼트 렌더링
            ForEach(cachedSegments) { segment in
                renderSegment(
                    segment: segment,
                    dayStart: dayStart,
                    totalSec: totalSec,
                    totalLength: totalLength,
                    isHorizontal: isHorizontal
                )
            }

            // 2-1. 미리알림 시점 마커 렌더링: 날짜 전용 항목 배제 및 시간 지정 마커만 표시 (초슬림 바 무간섭성 보장)
            if settings.enableReminders {
                ForEach(displayedTimedReminders) { reminder in
                    renderReminder(
                        reminder: reminder,
                        dayStart: dayStart,
                        totalSec: totalSec,
                        totalLength: totalLength,
                        isHorizontal: isHorizontal
                    )
                }

                // 마커 미리보기 활성화 시 팝업 마커 렌더링
                if isPreviewingMarker {
                    renderPreviewMarker(
                        totalLength: totalLength,
                        isHorizontal: isHorizontal
                    )
                }
            }

            // 3. 현재 시각 인디케이터, 임시 프리뷰 펫 및 말풍선 (흰색 알림 > 노란색 날짜 프리뷰)
            let anchorPos: CGFloat? = timeOffset ?? (
                isPreviewingDate
                    ? OverlayPanel.previewFallbackAnchorOffset(isHorizontal: isHorizontal, totalLength: totalLength)
                    : nil
            )
            let isPetHiddenByHover = isBarHovered || panelState.isPetProximityHovered
            let displayedSpeechBubble = PetSpeechBubbleEvaluator.resolveDisplayedBubble(
                alertBubble: activeSpeechBubble,
                previewDate: previewStore.previewDate,
                petType: settings.selectedPetType,
                isPetEnabled: settings.effectiveIsPetVisible,
                isPetHiddenByHover: isPetHiddenByHover,
                language: settings.language
            )
            let isAlertBubbleVisible = activeSpeechBubble != nil

            if let pos = anchorPos {
                CurrentTimeIndicatorView(
                    settings: settings,
                    thickness: currentThickness,
                    isHorizontal: isHorizontal,
                    isBarHovered: isBarHovered,
                    isPetProximityHovered: panelState.isPetProximityHovered,
                    accentColor: settings.isPetSnoozed ? AppSettings.petSnoozeAccentColor(isDark: isDark) : settings.effectiveCurrentTimeColor(),
                    activeEffectType: activeEffectType,
                    activeEffectId: activeEffectId,
                    onEffectComplete: {
                        activeEffectType = nil
                    },
                    activeSpeechBubble: displayedSpeechBubble,
                    isSpeechBubblePuffDismissing: isAlertBubbleVisible ? isSpeechBubblePuffDismissing : false,
                    isSpeechBubbleAutoFading: isAlertBubbleVisible ? isSpeechBubbleAutoFading : false,
                    showIndicatorShape: !isPreviewingDate && timeOffset != nil,
                    forceShowPetForPreview: isPreviewingDate && settings.effectiveIsPetVisible,
                    isStandalonePreviewBubble: isPreviewingDate && !settings.effectiveIsPetVisible && !isAlertBubbleVisible,
                    indicatorPos: pos,
                    totalLength: totalLength,
                    isDark: isDark
                )
                .offset(
                    x: isHorizontal ? pos : 0,
                    y: isHorizontal ? 0 : pos
                )

                // 3-1. 인디케이터 클릭 히트 타깃 (오늘 타임라인 전용 펫 스누즈 토글, 호버 감지 반경과 1:1 일치)
                if !isPreviewingDate && timeOffset != nil {
                    let hitHalfLength = OverlayPanel.indicatorHitHalfLength
                    let hitLength = hitHalfLength * 2
                    let hitThickness = currentThickness + OverlayPanel.indicatorHitExtraThickness
                    Color.clear
                        .frame(
                            width: isHorizontal ? hitLength : hitThickness,
                            height: isHorizontal ? hitThickness : hitLength
                        )
                        .contentShape(Rectangle())
                        .offset(
                            x: isHorizontal ? pos - hitHalfLength : 0,
                            y: isHorizontal ? 0 : pos - hitHalfLength
                        )
                        .onTapGesture {
                            if settings.enablePetSnooze {
                                settings.togglePetSnooze()
                                PopoverPanel.shared.showTimeTooltip(
                                    currentTime: currentTime,
                                    timeOffset: pos,
                                    isHorizontal: isHorizontal,
                                    barPosition: settings.barPosition,
                                    settings: settings
                                )
                            }
                        }
                }
            }
        }
    }

    @ViewBuilder
    private func backgroundTrack(thickness: CGFloat, length: CGFloat, isHorizontal: Bool, isDark: Bool) -> some View {
        let lightTrackColor = Color(red: 0.14, green: 0.15, blue: 0.18).opacity(max(0.16, settings.trackOpacity))
        let darkTrackColor = Color.black.opacity(settings.trackOpacity)
        let borderStrokeColor = isDark ? Color.white.opacity(0.15) : Color.black.opacity(0.20)

        Group {
            switch settings.barStyleMode {
            case .adaptive:
                Rectangle()
                    .fill(isDark ? darkTrackColor : lightTrackColor)
                    .overlay(
                        Rectangle().stroke(borderStrokeColor, lineWidth: 0.5)
                    )

            case .dark:
                Rectangle()
                    .fill(darkTrackColor)
                    .overlay(
                        Rectangle().stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                    )

            case .light:
                Rectangle()
                    .fill(lightTrackColor)
                    .overlay(
                        Rectangle().stroke(Color.black.opacity(0.20), lineWidth: 0.5)
                    )

            case .custom:
                Rectangle()
                    .fill(settings.effectiveTrackColor().opacity(settings.trackOpacity))
                    .overlay(
                        Rectangle().stroke(borderStrokeColor, lineWidth: 0.5)
                    )
            }
        }
        .frame(
            width: isHorizontal ? length : thickness,
            height: isHorizontal ? thickness : length
        )
    }

    @ViewBuilder
    private func renderSegment(
        segment: TimelineSegment,
        dayStart: Date,
        totalSec: TimeInterval,
        totalLength: CGFloat,
        isHorizontal: Bool
    ) -> some View {
        let segOffset = calculateTimeOffset(time: segment.start, dayStart: dayStart, totalSec: totalSec, totalLength: totalLength)
        let segEndOffset = calculateTimeOffset(time: segment.end, dayStart: dayStart, totalSec: totalSec, totalLength: totalLength)
        let segLength = max(1.0, round(segEndOffset - segOffset))

        SegmentBlockView(
            segment: segment,
            settings: settings,
            hoveredFocusId: hoveredFocusId,
            length: segLength,
            isHorizontal: isHorizontal,
            currentTime: currentTime,
            disablePastDimming: isPreviewingDate,
            isPulsing: pulsingSegmentId == segment.id,
            isDark: isDark
        )
        .offset(
            x: isHorizontal ? segOffset : 0,
            y: isHorizontal ? 0 : segOffset
        )
    }

    // 투 트랙 마커 렌더링: 가시 범위 이내는 심볼/먹이 팝업, 가시 범위 밖 당일 일정은 은은한 다이아몬드 노치
    @ViewBuilder
    private func renderReminder(
        reminder: ReminderItem,
        dayStart: Date,
        totalSec: TimeInterval,
        totalLength: CGFloat,
        isHorizontal: Bool
    ) -> some View {
        let secFromStart = reminder.dueDate.timeIntervalSince(dayStart)
        let diffMinutes = reminder.dueDate.timeIntervalSince(currentTime) / 60.0
        let isPast = isPreviewingDate ? reminder.isCompleted : (diffMinutes < 0)
        let isVisible = isPreviewingDate
            ? (secFromStart >= 0 && secFromStart <= totalSec)
            : shouldShowReminder(secFromStart: secFromStart, totalSec: totalSec, diffMinutes: diffMinutes)

        if isVisible {
            let ratio = CGFloat(secFromStart / totalSec)
            let pos = round(ratio * totalLength)
            let isHovered = hoveredActiveId == "__REMINDER_\(reminder.id)__"
            let isPulsing = pulsingReminderId == reminder.id
            let isApproaching = isPreviewingDate
                || reminder.isWithinVisibilityWindow(currentTime: currentTime, proximityMinutes: settings.reminderProximityMinutes)
                || isPulsing
            let offsets = markerOffsets(pos: pos, isApproaching: isApproaching)

            ReminderMarkerView(
                reminder: reminder,
                isApproaching: isApproaching,
                isPast: isPast,
                isHovered: isHovered,
                isPulsing: isPulsing,
                enableGlow: settings.enableReminderMarkerGlow && !reminder.isCompleted,
                markerStyle: settings.reminderMarkerStyle,
                selectedPetType: settings.selectedPetType,
                barPosition: settings.barPosition,
                isHorizontal: isHorizontal,
                isDark: isDark
            )
            .opacity(reminder.isCompleted ? 0.50 : 1.0)
            .offset(x: offsets.x, y: offsets.y)
        }
    }

    // 설정 변경 시 1시간 단위 감시 범위(Ruler) 마커들을 즉시 미리보기하기 위한 렌더링 (가시 범위: 심볼, 이후: 다이아몬드 노치)
    @ViewBuilder
    private func renderPreviewMarker(
        totalLength: CGFloat,
        isHorizontal: Bool
    ) -> some View {
        let sampleColors: [Color] = [.orange, .blue, .green, .purple, .pink, .teal]

        ForEach(previewMarkerPositions) { pt in
            let offsets = markerOffsets(pos: pt.pos, isApproaching: pt.isApproaching)
            let itemColor = sampleColors[(max(1, pt.id) - 1) % sampleColors.count]
            let sampleReminder = ReminderItem(
                id: "__PREVIEW_REMINDER_\(pt.id)__",
                title: settings.language.isKorean ? "주요 마일스톤 점검" : "Milestone Review",
                dueDate: currentTime.addingTimeInterval(Double(pt.id) * 3600),
                listIdentifier: "preview_\(pt.id)",
                listTitle: settings.language.isKorean ? "미리알림" : "Reminders",
                color: itemColor,
                notes: nil,
                url: nil,
                priority: 1,
                isCompleted: false
            )

            ReminderMarkerView(
                reminder: sampleReminder,
                isApproaching: pt.isApproaching,
                isHovered: pt.id == 1,
                enableGlow: settings.enableReminderMarkerGlow,
                markerStyle: settings.reminderMarkerStyle,
                selectedPetType: settings.selectedPetType,
                barPosition: settings.barPosition,
                isHorizontal: isHorizontal,
                isDark: isDark
            )
            .offset(x: offsets.x, y: offsets.y)
            .transition(.scale.combined(with: .opacity))
        }
    }

    // MARK: - 2. 마우스 인터랙션 및 호버 처리 (Mouse Interaction & Hover)
    private func handleHoverPhase(
        _ phase: HoverPhase,
        geometry: GeometryProxy,
        isHorizontal: Bool,
        timeOffset: CGFloat?,
        dayStart: Date,
        dayEnd: Date,
        totalSec: Double,
        totalLength: CGFloat
    ) {
        switch phase {
        case .active(let location):
            // 물리 바 두께 및 현재 시각 인디케이터 국소 확장 영역 검사 (AppKit 히트 가드와 동일 기준)
            let effectiveThickness = isBarHovered && settings.expandOnHover ? settings.hoverWidth : settings.barWidth
            let activeIndicatorOffset = isPreviewingDate ? nil : timeOffset
            let isWithinPhysicalBar = OverlayPanel.isPointInHitRegion(
                localPoint: location,
                panelSize: geometry.size,
                barPosition: settings.barPosition,
                thickness: effectiveThickness,
                indicatorOffset: activeIndicatorOffset,
                isAppKitOrigin: false
            )

            guard isWithinPhysicalBar else {
                if isBarHovered {
                    isBarHovered = false
                    previewStore.setBarHovered(false)
                    hoveredActiveId = nil
                    hoveredFocusId = nil
                    PopoverPanel.shared.hide(delayed: true)
                }
                return
            }

            if !isBarHovered {
                isBarHovered = true
                previewStore.setBarHovered(true)
            }
            if activeSpeechBubble != nil && !isSpeechBubblePuffDismissing {
                dismissSpeechBubbleWithPuff()
            }
            let cursorCoord = isHorizontal ? location.x : location.y

            // 현재 시각 인디케이터 인접 감지 (12px 이내, 오늘 타임라인 전용)
            if !isPreviewingDate, let timePos = timeOffset, abs(cursorCoord - timePos) <= OverlayPanel.indicatorHitHalfLength {
                if hoveredActiveId != "__TIME_TOOLTIP__" {
                    hoveredActiveId = "__TIME_TOOLTIP__"
                    hoveredFocusId = nil
                    PopoverPanel.shared.showTimeTooltip(
                        currentTime: currentTime,
                        timeOffset: timePos,
                        isHorizontal: isHorizontal,
                        barPosition: settings.barPosition,
                        settings: settings
                    )
                }
            } else if settings.enableReminders, let reminderMatch = resolveHoveredReminder(
                at: cursorCoord,
                dayStart: dayStart,
                totalSec: totalSec,
                totalLength: totalLength
            ) {
                let markerId = "__REMINDER_\(reminderMatch.reminder.id)__"
                if hoveredActiveId != markerId {
                    hoveredActiveId = markerId
                    hoveredFocusId = nil
                    PopoverPanel.shared.showReminderTooltip(
                        reminder: reminderMatch.reminder,
                        offset: reminderMatch.pos,
                        isHorizontal: isHorizontal,
                        barPosition: settings.barPosition,
                        settings: settings
                    )
                }
            } else if !calendarService.isAuthorized() {
                // 캘린더 접근 권한이 없는 경우 설정 안내 팝오버를 띄웁니다.
                if hoveredActiveId != "__PERMISSION_NOTICE__" {
                    hoveredActiveId = "__PERMISSION_NOTICE__"
                    hoveredFocusId = nil
                    PopoverPanel.shared.showPermissionNotice(
                        cursorOffset: cursorCoord,
                        isHorizontal: isHorizontal,
                        barPosition: settings.barPosition,
                        settings: settings
                    )
                }
            } else if displayedEvents.isEmpty {
                // 일정 미등록 또는 날짜 전용 미리알림 존재 시 빈 상태/할 일 툴팁 표출
                let hasCalendars = calendarService.isAuthorized() && !calendarService.allCalendars.isEmpty
                let allDayReminders = settings.enableReminders ? displayedAllDayReminders : []
                let baseClusterId = hasCalendars ? "__EMPTY_SCHEDULE_TOOLTIP__" : "__NO_CALENDARS_TOOLTIP__"
                let reminderKeys = allDayReminders.map(\.id).sorted().joined(separator: "_")
                let dateKey = TimelineDatePreviewStore.dayKey(for: displayedDate)
                let clusterId = "\(baseClusterId)_\(dateKey)_\(reminderKeys)"
                if hoveredActiveId != clusterId {
                    hoveredActiveId = clusterId
                    hoveredFocusId = nil
                    PopoverPanel.shared.showEmptyScheduleTooltip(
                        cursorOffset: cursorCoord,
                        allDayEvents: [],
                        allDayReminders: allDayReminders,
                        outOfRangeEvents: [],
                        hasTimedEventsInRange: false,
                        hasConnectedCalendars: hasCalendars,
                        isHorizontal: isHorizontal,
                        barPosition: settings.barPosition,
                        settings: settings
                    )
                }
            } else if let resolved = resolveHoveredEvents(
                at: cursorCoord,
                allEvents: displayedEvents,
                dayStart: dayStart,
                totalSec: totalSec,
                totalLength: totalLength
            ) {
                if hoveredActiveId != resolved.activeId {
                    hoveredActiveId = resolved.activeId
                    hoveredFocusId = resolved.focusId
                    PopoverPanel.shared.show(
                        events: resolved.events,
                        allDayEvents: resolved.allDayEvents,
                        clusterId: resolved.activeId,
                        blockOffset: resolved.startOffset,
                        blockLength: resolved.length,
                        isHorizontal: isHorizontal,
                        barPosition: settings.barPosition,
                        settings: settings
                    )
                }
            } else {
                // 일정 블록 외부 호버: 종일 일정 및 날짜 전용 미리알림 상태 표시
                let allDayEvents = displayedEvents.filter { $0.isAllDay }
                let timedEvents = displayedEvents.filter { !$0.isAllDay }
                let hasTimedEventsInRange = timedEvents.contains { $0.endDate > dayStart && $0.startDate < dayEnd }
                let outOfRangeEvents = timedEvents.filter { $0.endDate <= dayStart || $0.startDate >= dayEnd }
                let allDayReminders = settings.enableReminders ? displayedAllDayReminders : []

                if !allDayEvents.isEmpty || !allDayReminders.isEmpty || (!hasTimedEventsInRange && !outOfRangeEvents.isEmpty) {
                    let allDayKeys = allDayEvents.map(\.id).sorted().joined(separator: "_")
                    let reminderKeys = allDayReminders.map(\.id).sorted().joined(separator: "_")
                    let outOfRangeKeys = outOfRangeEvents.map(\.id).sorted().joined(separator: "_")
                    let styleKey = settings.eventHoverStyle.rawValue
                    let clusterId = "__SCHEDULE_STATUS_TOOLTIP___\(allDayKeys)_\(reminderKeys)_\(outOfRangeKeys)_\(hasTimedEventsInRange)_\(styleKey)"

                    if hoveredActiveId != clusterId {
                        hoveredActiveId = clusterId
                        hoveredFocusId = nil
                        PopoverPanel.shared.showEmptyScheduleTooltip(
                            cursorOffset: cursorCoord,
                            allDayEvents: allDayEvents,
                            allDayReminders: allDayReminders,
                            outOfRangeEvents: outOfRangeEvents,
                            hasTimedEventsInRange: hasTimedEventsInRange,
                            isHorizontal: isHorizontal,
                            barPosition: settings.barPosition,
                            settings: settings
                        )
                    }
                } else if hoveredActiveId != nil {
                    hoveredActiveId = nil
                    hoveredFocusId = nil
                    PopoverPanel.shared.hide(delayed: true)
                }
            }

        case .ended:
            isBarHovered = false
            previewStore.setBarHovered(false)
            hoveredActiveId = nil
            hoveredFocusId = nil
            PopoverPanel.shared.hide(delayed: true)
        }
    }

    // 호버 커서 좌표 기반 일정 탐색 (최단 시간 일정 우선 포커스)
    private func resolveHoveredEvents(
        at coord: CGFloat,
        allEvents: [CalendarEvent],
        dayStart: Date,
        totalSec: TimeInterval,
        totalLength: CGFloat
    ) -> (events: [CalendarEvent], allDayEvents: [CalendarEvent], activeId: String, startOffset: CGFloat, length: CGFloat, focusId: String)? {
        guard totalLength > 0, totalSec > 0 else { return nil }
        let progress = max(0.0, min(1.0, coord / totalLength))
        let cursorTime = dayStart.addingTimeInterval(progress * totalSec)

        // 1. 커서 시각 포함 일정 탐색
        let matchedEvents = allEvents.filter { event in
            if event.isAllDay { return false }
            return event.startDate <= cursorTime.addingTimeInterval(30) && event.endDate >= cursorTime.addingTimeInterval(-30)
        }

        let allDayEvents = allEvents.filter { $0.isAllDay }

        if !matchedEvents.isEmpty {
            // 중첩 일정 중 소요 시간이 가장 짧은 일정을 포커스 타깃으로 선정
            let focused = matchedEvents.min(by: {
                $0.endDate.timeIntervalSince($0.startDate) < $1.endDate.timeIntervalSince($1.startDate)
            }) ?? matchedEvents[0]

            let startOffset = calculateTimeOffset(time: max(dayStart, focused.startDate), dayStart: dayStart, totalSec: totalSec, totalLength: totalLength)
            let endOffset = calculateTimeOffset(time: min(dayStart.addingTimeInterval(totalSec), focused.endDate), dayStart: dayStart, totalSec: totalSec, totalLength: totalLength)
            let length = max(4.0, round(endOffset - startOffset))

            // 시간 일정과 종일 일정을 분리하여 카드에 전달
            let activeId = matchedEvents.map(\.id).sorted().joined(separator: "+")

            return (matchedEvents, allDayEvents, activeId, startOffset, length, focused.id)
        }

        // 2. 얇은 일정 인접 호버 허용 오차 보정 (±4px)
        for event in allEvents where !event.isAllDay {
            let start = calculateTimeOffset(time: max(dayStart, event.startDate), dayStart: dayStart, totalSec: totalSec, totalLength: totalLength)
            let end = calculateTimeOffset(time: min(dayStart.addingTimeInterval(totalSec), event.endDate), dayStart: dayStart, totalSec: totalSec, totalLength: totalLength)
            if coord >= (start - 4) && coord <= (end + 4) {
                let length = max(4.0, round(end - start))
                return ([event], allDayEvents, event.id, start, length, event.id)
            }
        }

        return nil
    }

    // 커서 위치(±12px)와 일치하는 표시 마커 탐색 (접근 팝업 마커 및 잠복 다이아몬드 노치 모두 지원)
    private func resolveHoveredReminder(
        at cursorCoord: CGFloat,
        dayStart: Date,
        totalSec: TimeInterval,
        totalLength: CGFloat
    ) -> (reminder: ReminderItem, pos: CGFloat)? {
        for reminder in displayedTimedReminders {
            let sec = reminder.dueDate.timeIntervalSince(dayStart)
            let diffMinutes = reminder.dueDate.timeIntervalSince(currentTime) / 60.0
            let isVisible = isPreviewingDate
                ? (sec >= 0 && sec <= totalSec)
                : shouldShowReminder(secFromStart: sec, totalSec: totalSec, diffMinutes: diffMinutes)
            guard isVisible else {
                continue
            }

            let pos = round(CGFloat(sec / totalSec) * totalLength)
            if abs(cursorCoord - pos) <= 12 {
                return (reminder, pos)
            }
        }
        return nil
    }

    private func triggerMarkerPreview(
        timeOffset: CGFloat?,
        totalLength: CGFloat,
        isHorizontal: Bool,
        dayStart: Date,
        totalSec: TimeInterval
    ) {
        let proximitySec = Double(settings.reminderProximityMinutes * 60)
        var positions: [PreviewMarkerPoint] = []

        if totalSec > 0 {
            // 당일 종료 시점까지 1시간 단위로 순회하여 가시 범위 이내는 심볼, 그 이후는 은은한 노치로 배치
            for hour in 1...24 {
                let targetDate = currentTime.addingTimeInterval(Double(hour) * 3600)
                let secFromStart = targetDate.timeIntervalSince(dayStart)
                guard secFromStart >= 0 && secFromStart <= totalSec else { break }

                let pos = round(CGFloat(secFromStart / totalSec) * totalLength)
                let isApproaching = targetDate.timeIntervalSince(currentTime) <= proximitySec
                positions.append(PreviewMarkerPoint(id: hour, pos: pos, isApproaching: isApproaching))
            }
        }

        // 당일 종료 시각 이후라 당일 범위 내 마커가 없는 경우, 타임라인 끝단 근처에 최소 1개 배치하여 스타일 확인 보장
        if positions.isEmpty {
            let fallbackPos = min(totalLength - 12, (timeOffset ?? (totalLength * 0.5)) + 30)
            positions.append(PreviewMarkerPoint(id: 1, pos: fallbackPos, isApproaching: true))
        }

        // 1. 위치 선할당 (이동 글리치 차단)
        previewMarkerPositions = positions
        previewGeneration += 1
        let currentGen = previewGeneration

        // 2. 마커 팝업 출현 (0.0초)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
            isPreviewingMarker = true
        }

        let firstPos = positions.first?.pos ?? (totalLength * 0.5)
        let sampleReminder = ReminderItem(
            id: "__PREVIEW_REMINDER__",
            title: settings.language.isKorean ? "주요 마일스톤 점검" : "Milestone Review",
            dueDate: currentTime.addingTimeInterval(3600),
            listIdentifier: "preview",
            listTitle: settings.language.isKorean ? "미리알림" : "Reminders",
            color: .orange,
            notes: nil,
            url: nil,
            priority: 1,
            isCompleted: false
        )

        // 3. 0.4초 시차 후 가장 인접한 첫 번째 마커 상단에 풍선도움말 출현
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [self] in
            guard self.isPreviewingMarker, self.previewGeneration == currentGen else { return }
            PopoverPanel.shared.showReminderTooltip(
                reminder: sampleReminder,
                offset: firstPos,
                isHorizontal: isHorizontal,
                barPosition: settings.barPosition,
                settings: settings
            )
        }

        // 4. 3.2초 후 마커와 팝오버 동시 페이드아웃 및 정리
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) { [self] in
            guard self.previewGeneration == currentGen else { return }
            withAnimation(.easeOut(duration: 0.25)) {
                self.isPreviewingMarker = false
            }
            PopoverPanel.shared.hide(delayed: false)
        }
    }

    // MARK: - 3. 이벤트 트리거 및 시간 이펙트 (Event Triggers & Visual Effects)
    // 00초 정각 일정 시작 접점 및 매시간 정각 알림 감지 (1.0초 마이크로 이펙트 트리거)
    private func checkEventContactEffect(at time: Date) {
        guard settings.enableEventTriggerEffect, activeEffectType == nil else { return }
        // 전체화면 앱(Keynote, 동영상 등) 활성화 중에는 이펙트 발동을 억제하고 1회성 트리거 소진을 방지합니다.
        guard !panelState.isOccludedByFullScreen else { return }

        // 현재 시각이 타임라인 표시 범위 내에 있을 때만 이펙트를 트리거합니다 (인디케이터 미렌더 시 고착 방지).
        let dayStart = settings.startDate(for: time)
        let dayEnd = settings.endDate(for: time)
        guard time >= dayStart && time <= dayEnd else { return }

        let calendar = Calendar.current
        let currentHour = calendar.component(.hour, from: time)
        let minute = calendar.component(.minute, from: time)
        let second = calendar.component(.second, from: time)

        // 1. 캘린더 일정 시작 접점 알림 (최우선 순위: -0.5초 ~ +1.5초 비대칭 윈도우로 조기 발동 억제 및 타이머 지연 누락 방어)
        for event in calendarService.events where !event.isAllDay {
            let diff = time.timeIntervalSince(event.startDate)
            let eventKey = "\(event.id)_\(Int(event.startDate.timeIntervalSince1970))"
            guard diff >= -0.5 && diff <= 1.5, lastTriggeredEventKey != eventKey else { continue }

            let isCoolingDown = lastTriggeredEventDate.map { time.timeIntervalSince($0) < 180 } ?? false
            guard !isCoolingDown else { continue }

            lastTriggeredEventKey = eventKey
            lastTriggeredEventDate = time
            lastTriggeredHourlyHour = currentHour // 정각 접점 알림 발동 시 해당 시간 정각 차임 중복 억제
            triggerActiveEffect(settings.eventTriggerEffectType)
            return
        }

        // 2. 매시간 정각 알림 (00분 00초 ~ 04초 윈도우 보장)
        guard settings.enableHourlyAlertEffect, minute == 0, second <= 4,
              lastTriggeredHourlyHour != currentHour else { return }

        let isCoolingDown = lastTriggeredHourlyDate.map { time.timeIntervalSince($0) < 180 } ?? false
        guard !isCoolingDown else { return }

        lastTriggeredHourlyHour = currentHour
        lastTriggeredHourlyDate = time
        triggerActiveEffect(settings.eventTriggerEffectType)
    }

    private func triggerActiveEffect(_ type: EventTriggerEffectType) {
        guard settings.enableEventTriggerEffect else { return }
        let effectId = UUID()
        activeEffectId = effectId
        activeEffectType = type

        // 안전 타이머: 1.5초 후 동일 효과에 한해 상태 자동 초기화
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if self.activeEffectId == effectId {
                self.activeEffectType = nil
            }
        }
    }

    // 앱 최초 실행 온보딩 환영 앰비언트 이펙트 (1회성 1.0초 방전)
    private func checkFirstLaunchWelcomeEffect() {
        guard settings.enableEventTriggerEffect else { return }
        let key = "hasShownFirstLaunchWelcomeEffect"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            triggerActiveEffect(settings.eventTriggerEffectType)
        }
    }

    // 일정 시작 전 알림 (바 펄스 / 펫 말풍선)
    private func checkPreEventAlert(at time: Date) {
        guard settings.enablePreEventAlert else { return }

        switch settings.preEventAlertStyle {
        case .timeline:
            guard let candidate = PetSpeechBubbleEvaluator.evaluatePreEventCandidate(
                at: time,
                events: calendarService.events,
                reminders: reminderService.timedReminders,
                enableReminders: settings.enableReminders,
                baseLeadMinutes: settings.preEventAlertMinutes,
                level: settings.preEventAlertLevel,
                consumedKeys: consumedPreAlertKeys
            ) else {
                return
            }

            consumedPreAlertKeys.insert(candidate.triggerKey)
            // 타임라인 펄스 모드에서 다른 날짜 프리뷰 중 오늘 사전 알림이 도래하면 즉시 오늘로 복귀해 펄스 누락 방지
            if previewStore.isPreviewingDate {
                previewStore.resetToToday()
                updateSegments()
            }
            if let matchedEventId = candidate.matchedEventId,
               let matchedSegment = cachedSegments.first(where: { $0.events.contains(where: { $0.id == matchedEventId }) }) {
                triggerSegmentPulse(segmentId: matchedSegment.id)
            } else if let matchedReminderId = candidate.matchedReminderId {
                triggerReminderPulse(reminderId: matchedReminderId)
            }

        case .speechBubble:
            checkPetSpeechBubble(at: time)
        }
    }

    // 펫 말풍선 트리거 평가 (사전 알림 > 업데이트 > 국경일 > 당일 브리핑)
    private func checkPetSpeechBubble(at time: Date) {
        guard settings.effectiveIsPetVisible,
              !settings.isPetSnoozed,
              !panelState.isOccludedByFullScreen,
              !settings.focusFilterHideTimelineBar,
              activeSpeechBubble == nil else {
            return
        }

        // 타임라인 표시 범위 밖 발동 차단
        let dayStart = settings.startDate(for: time)
        let dayEnd = settings.endDate(for: time)
        guard time >= dayStart && time <= dayEnd else { return }

        // 1순위: 일정·미리알림 사전 알림
        if let candidate = PetSpeechBubbleEvaluator.evaluatePreEventCandidate(
            at: time,
            events: calendarService.events,
            reminders: reminderService.timedReminders,
            enableReminders: settings.enableReminders,
            baseLeadMinutes: settings.preEventAlertMinutes,
            level: settings.preEventAlertLevel,
            consumedKeys: consumedSpeechKeys
        ) {
            consumedSpeechKeys.insert(candidate.triggerKey)
            let message = PetSpeechBubbleEvaluator.makeMessage(
                kind: candidate.kind,
                petType: settings.selectedPetType,
                language: settings.language,
                triggerKey: candidate.triggerKey
            )
            presentSpeechBubble(message)
            return
        }

        // 보조 알림 연속 노출 방지 (15초 쿨다운)
        if let lastDismissed = lastSpeechDismissedAt, time.timeIntervalSince(lastDismissed) < 15.0 {
            return
        }

        // 2순위: 새 버전 업데이트 감지 (버전당 1회)
        #if !APP_STORE
        if case .remoteAvailable(let version, _, _, _) = updateService.updateState,
           lastNotifiedUpdateVersion != version {
            lastNotifiedUpdateVersion = version
            let message = PetSpeechBubbleEvaluator.makeMessage(
                kind: .updateAvailable,
                petType: settings.selectedPetType,
                language: settings.language,
                triggerKey: "update_\(version)"
            )
            presentSpeechBubble(message)
            return
        }
        #endif

        // 2-1순위: 자동 소품 모드일 때만 시스템 지역 축하 국경일 당일 1회 기념일 이름 말풍선 (초기 로드 2.5초 후)
        let todayKey = Self.dayKeyFormatter.string(from: time)
        if settings.petAccessoryOption == .auto,
           time.timeIntervalSince(appearedAt) >= 2.5,
           let holiday = NationalHolidayCatalog.activeHoliday(at: time) {
            let holidayKey = "holiday_\(todayKey)_\(holiday.regionCode)"
            if !consumedSpeechKeys.contains(holidayKey) {
                consumedSpeechKeys.insert(holidayKey)
                let message = PetSpeechBubbleEvaluator.makeMessage(
                    kind: .nationalHoliday(title: holiday.shortTitle),
                    petType: settings.selectedPetType,
                    language: settings.language,
                    triggerKey: holidayKey
                )
                presentSpeechBubble(message)
                return
            }
        }

        // 3순위: 당일 최초 1회 브리핑 (상세 레벨, 초기 로드 2.5초 후)
        guard settings.preEventAlertLevel == .detailed,
              calendarService.isAuthorized(),
              time.timeIntervalSince(appearedAt) >= 2.5 else {
            return
        }

        if let briefingKind = PetSpeechBubbleEvaluator.evaluateDailyBriefing(
            at: time,
            events: calendarService.events,
            level: settings.preEventAlertLevel,
            hasConsumedToday: hasShownDailyBriefingForDay == todayKey
        ) {
            hasShownDailyBriefingForDay = todayKey
            let message = PetSpeechBubbleEvaluator.makeMessage(
                kind: briefingKind,
                petType: settings.selectedPetType,
                language: settings.language,
                triggerKey: "briefing_\(todayKey)"
            )
            presentSpeechBubble(message)
        }
    }

    private func presentSpeechBubble(_ message: PetSpeechBubbleMessage, duration: TimeInterval = 5.0) {
        speechBubbleGeneration += 1
        let currentGen = speechBubbleGeneration

        isSpeechBubblePuffDismissing = false
        isSpeechBubbleAutoFading = false
        activeSpeechBubble = message
        panelState.isSpeechBubbleActive = true

        // 지정 시간 표시 후 1회 자동 소멸
        let fadeDelay = max(0.5, duration - 0.28)
        DispatchQueue.main.asyncAfter(deadline: .now() + fadeDelay) {
            guard self.speechBubbleGeneration == currentGen,
                  self.activeSpeechBubble != nil,
                  !self.isSpeechBubblePuffDismissing else {
                return
            }
            self.isSpeechBubbleAutoFading = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            guard self.speechBubbleGeneration == currentGen,
                  !self.isSpeechBubblePuffDismissing else {
                return
            }
            self.activeSpeechBubble = nil
            self.isSpeechBubbleAutoFading = false
            self.panelState.isSpeechBubbleActive = false
            self.lastSpeechDismissedAt = Date()
        }
    }

    private func dismissSpeechBubbleWithPuff() {
        guard activeSpeechBubble != nil, !isSpeechBubblePuffDismissing else { return }

        speechBubbleGeneration += 1
        let currentGen = speechBubbleGeneration
        isSpeechBubbleAutoFading = false
        isSpeechBubblePuffDismissing = true
        panelState.isSpeechBubbleActive = false

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
            guard self.speechBubbleGeneration == currentGen else { return }
            self.activeSpeechBubble = nil
            self.isSpeechBubblePuffDismissing = false
            self.lastSpeechDismissedAt = Date()
        }
    }

    private func clearSpeechBubbleImmediately() {
        speechBubbleGeneration += 1
        activeSpeechBubble = nil
        isSpeechBubblePuffDismissing = false
        isSpeechBubbleAutoFading = false
        panelState.isSpeechBubbleActive = false
    }

    private func previewPetSpeechBubble() {
        guard settings.effectiveIsPetVisible else { return }
        let sampleMessage = PetSpeechBubbleEvaluator.makeMessage(
            kind: .meeting(minutes: settings.preEventAlertMinutes),
            petType: settings.selectedPetType,
            language: settings.language,
            triggerKey: "preview_\(UUID().uuidString)"
        )
        presentSpeechBubble(sampleMessage)
    }

    private static let dayKeyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private func triggerSegmentPulse(segmentId: String) {
        withAnimation(.easeInOut(duration: 0.75).repeatCount(2, autoreverses: true)) {
            pulsingSegmentId = segmentId
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.1) {
            withAnimation(.easeOut(duration: 0.3)) {
                if pulsingSegmentId == segmentId {
                    pulsingSegmentId = nil
                }
            }
        }
    }

    private func triggerReminderPulse(reminderId: String) {
        withAnimation(.easeInOut(duration: 0.75).repeatCount(2, autoreverses: true)) {
            pulsingReminderId = reminderId
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.1) {
            withAnimation(.easeOut(duration: 0.3)) {
                if pulsingReminderId == reminderId {
                    pulsingReminderId = nil
                }
            }
        }
    }

    private func previewPreEventAlertPulse() {
        if let target = cachedSegments.first(where: { $0.end >= currentTime }) ?? cachedSegments.last {
            triggerSegmentPulse(segmentId: target.id)
        } else {
            let sampleEvent = CalendarEvent(
                id: "preview_event",
                rawTitle: "NudgeLine",
                startDate: currentTime,
                endDate: currentTime.addingTimeInterval(1800),
                isAllDay: false,
                calendarTitle: "Preview",
                defaultColor: .blue
            )
            let cluster = EventCluster(
                id: "preview_cluster",
                start: currentTime,
                end: currentTime.addingTimeInterval(1800),
                events: [sampleEvent]
            )
            let sampleSegment = TimelineSegment(
                id: "preview_segment",
                start: currentTime,
                end: currentTime.addingTimeInterval(1800),
                events: [sampleEvent],
                cluster: cluster
            )
            cachedSegments = [sampleSegment]
            triggerSegmentPulse(segmentId: sampleSegment.id)
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
                updateSegments()
            }
        }
    }

    // MARK: - 4. 타임라인 좌표 및 기하 연산 헬퍼 (Geometry & Layout Helpers)
    private func updateSegments(events: [CalendarEvent]? = nil, targetDate: Date? = nil) {
        let resolvedDate = targetDate ?? displayedDate
        let resolvedEvents = events ?? displayedEvents
        let dayStart = settings.startDate(for: resolvedDate)
        let dayEnd = settings.endDate(for: resolvedDate)
        cachedSegments = CalendarEvent.buildSegments(from: resolvedEvents, dayStart: dayStart, dayEnd: dayEnd)
    }

    private func calculateTimeOffset(time: Date, dayStart: Date, totalSec: TimeInterval, totalLength: CGFloat) -> CGFloat {
        let sec = max(0, min(totalSec, time.timeIntervalSince(dayStart)))
        let ratio = CGFloat(sec / totalSec)
        return round(ratio * totalLength)
    }

    private func calculateCurrentTimeOffset(dayStart: Date, totalSec: TimeInterval, totalLength: CGFloat) -> CGFloat? {
        let currentSec = currentTime.timeIntervalSince(dayStart)
        guard currentSec >= 0 && currentSec <= totalSec else { return nil }

        let ratio = CGFloat(currentSec / totalSec)
        return round(ratio * totalLength)
    }

    // 바 위치에 맞춘 미리알림 마커 표시 좌표 계산
    private func markerOffsets(pos: CGFloat, isApproaching: Bool) -> (x: CGFloat, y: CGFloat) {
        let size: CGFloat = isApproaching ? 8.0 : 3.0
        let half = size / 2.0
        if isApproaching {
            switch settings.barPosition {
            case .bottom:
                // 하단 바: 마커 하단 1px가 바 상단에 꽂히고 화면 위쪽으로 7px 돌출
                let x = pos - half
                let y = -settings.barWidth + 1.0
                return (x, y)
            case .left:
                // 좌측 바: 마커 좌측 1px가 바 우측에 꽂히고 화면 오른쪽(안쪽)으로 7px 돌출
                let x = settings.barWidth - 1.0
                let y = pos - half
                return (x, y)
            case .right:
                // 우측 바: 마커 우측 1px가 바 좌측에 꽂히고 화면 왼쪽(안쪽)으로 7px 돌출
                let x = -settings.barWidth + 1.0
                let y = pos - half
                return (x, y)
            }
        } else {
            // 평상시(잠복기 3px 다이아몬드 노치): 바 중심축 정렬
            switch settings.barPosition {
            case .bottom:
                let x = pos - half
                let y = -(settings.barWidth - size) / 2.0
                return (x, y)
            case .left:
                let x = (settings.barWidth - size) / 2.0
                let y = pos - half
                return (x, y)
            case .right:
                let x = -(settings.barWidth - size) / 2.0
                let y = pos - half
                return (x, y)
            }
        }
    }

    // 미리알림 마커 노출 여부 판정 (과거 흔적 지우기 설정 및 전후 대칭 표시 범위 반영)
    private func shouldShowReminder(
        secFromStart: TimeInterval,
        totalSec: TimeInterval,
        diffMinutes: Double
    ) -> Bool {
        guard secFromStart >= 0 && secFromStart <= totalSec else { return false }
        if diffMinutes < 0 {
            // 마감 시각이 지난 과거 일감
            if settings.clearPastReminderMarkers {
                return false
            }
            // 전후 대칭 롤링 윈도우: 과거 proximityMinutes 이내인 경우에만 빛 꺼진 보석으로 유지
            let proximityLimit = Double(settings.reminderProximityMinutes)
            return diffMinutes >= -proximityLimit
        } else {
            // 미래 일감: 당일 범위 내이면 노출 (다가오면 심볼, 원거리면 반짝이는 다이아몬드)
            return true
        }
    }

    private var alignmentForPosition: Alignment {
        switch settings.barPosition {
        case .left: return .topLeading
        case .right: return .topTrailing
        case .bottom: return .bottomLeading
        }
    }
}

// MARK: - 5-1. 일정 세그먼트 블록 뷰 (SegmentBlockView)
private struct SegmentBlockView: View {
    let segment: TimelineSegment
    @ObservedObject var settings: AppSettings
    let hoveredFocusId: String?
    let length: CGFloat
    let isHorizontal: Bool
    let currentTime: Date
    var disablePastDimming: Bool = false
    let isPulsing: Bool
    let isDark: Bool

    var body: some View {
        let isHovered = hoveredFocusId != nil && segment.events.contains(where: { $0.id == hoveredFocusId })
        let isPast = !disablePastDimming && settings.dimPastEvents && segment.end <= currentTime && !isPulsing
        let thickness = isPulsing ? max(settings.barWidth, 8) : (isHovered && settings.expandOnHover ? settings.hoverWidth : settings.barWidth)
        let isUltraThin = thickness <= 2
        let isInactive = segment.isInactive
        let activeEvents = segment.events.filter { !$0.isCanceledOrDeclined }
        let colors: [Color] = {
            if isInactive {
                return [Color.gray.opacity(isDark ? 0.35 : 0.45)]
            } else if !activeEvents.isEmpty {
                return activeEvents.map { $0.effectiveColor(settings: settings) }
            } else {
                return segment.events.map { $0.effectiveColor(settings: settings) }
            }
        }()
        let primaryColor = colors.first ?? .blue
        let segmentOpacity: Double = isInactive
            ? (isHovered ? 0.70 : (isDark ? 0.35 : 0.45))
            : ((isPast && !isHovered) ? (isDark ? 0.35 : 0.55) : 1.0)
        let segmentSaturation: Double = isInactive ? 0.2 : ((isPast && !isHovered) ? (isDark ? 0.35 : 0.60) : 1.0)

        Group {
            if segment.isOverlap {
                // 겹침 일정 호흡 크로스페이드 색상 전환
                if colors.count >= 2 {
                    CrossFadeOverlapView(colors: colors)
                } else {
                    primaryColor
                }
            } else {
                Rectangle()
                    .fill(primaryColor)
            }
        }
        .overlay(
            ZStack {
                if isHovered && settings.enableSegmentRim {
                    Rectangle()
                        .stroke(Color.white.opacity(0.95), lineWidth: 0.8)
                } else if !isUltraThin {
                    Rectangle()
                        .stroke(Color.white.opacity(0.18), lineWidth: 0.5)
                }

                // 일정 시작 전 알림 브리딩 펄스 글로우 오버레이
                if isPulsing {
                    Rectangle()
                        .fill(Color.white.opacity(0.35))
                }

                // 세그먼트 구분선
                if isHorizontal {
                    HStack {
                        Rectangle().fill(Color.white.opacity(0.40)).frame(width: 1)
                        Spacer()
                        Rectangle().fill(Color.white.opacity(0.40)).frame(width: 1)
                    }
                } else {
                    VStack {
                        Rectangle().fill(Color.white.opacity(0.40)).frame(height: 1)
                        Spacer()
                        Rectangle().fill(Color.white.opacity(0.40)).frame(height: 1)
                    }
                }
            }
        )
        .shadow(
            color: isPulsing ? primaryColor.opacity(1.0) : ((isHovered && settings.enableSegmentGlow) ? primaryColor.opacity(0.9) : .clear),
            radius: isPulsing ? 14 : ((isHovered && settings.enableSegmentGlow) ? 4 : 0)
        )
        .opacity(segmentOpacity)
        .saturation(segmentSaturation)
        .frame(
            width: isHorizontal ? max(1, length) : thickness,
            height: isHorizontal ? thickness : max(1, length)
        )
        .animation(.easeInOut(duration: 0.18), value: isHovered)
        .animation(.easeInOut(duration: 0.25), value: isPast)
        .animation(.easeInOut(duration: 0.35), value: isPulsing)
        .allowsHitTesting(false)
    }
}

// MARK: - 5-2. 겹침 일정 크로스페이드 색상 전환 뷰 (CrossFadeOverlapView)
private struct CrossFadeOverlapView: View {
    let colors: [Color]
    @State private var isFaded: Bool = false

    var body: some View {
        let first = colors.first ?? .blue
        let second = colors.count > 1 ? colors[1] : first

        ZStack {
            Rectangle().fill(first)
            if colors.count > 1 {
                Rectangle()
                    .fill(second)
                    .opacity(isFaded ? 1.0 : 0.0)
            }
        }
        .onAppear {
            if colors.count > 1 {
                withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                    isFaded = true
                }
            }
        }
    }
}

// MARK: - 5-3. 현재 시각 표시자 뷰 (CurrentTimeIndicatorView)
private struct CurrentTimeIndicatorView: View {
    @ObservedObject var settings: AppSettings
    let thickness: CGFloat
    let isHorizontal: Bool
    let isBarHovered: Bool
    let isPetProximityHovered: Bool
    let accentColor: Color
    let activeEffectType: EventTriggerEffectType?
    let activeEffectId: UUID
    let onEffectComplete: @MainActor () -> Void
    let activeSpeechBubble: PetSpeechBubbleMessage?
    let isSpeechBubblePuffDismissing: Bool
    let isSpeechBubbleAutoFading: Bool
    let showIndicatorShape: Bool
    let forceShowPetForPreview: Bool
    let isStandalonePreviewBubble: Bool
    let indicatorPos: CGFloat
    let totalLength: CGFloat
    let isDark: Bool
    @State private var isBreathing: Bool = false

    var body: some View {
        ZStack(alignment: alignmentForPosition) {
            // 1. 일정 알림 마이크로 이펙트 (1.0초 점멸, 펫/인디케이터 뒤쪽 레이어)
            if let effect = activeEffectType {
                EventTriggerEffectView(
                    effectType: effect,
                    isHorizontal: isHorizontal,
                    barPosition: settings.barPosition,
                    onComplete: onEffectComplete
                )
                .id(activeEffectId)
                .offset(
                    x: effectOffsetX,
                    y: effectOffsetY
                )
            }

            // 2. 기하 인디케이터 형태 (다른 날짜 프리뷰 시 비노출)
            if showIndicatorShape {
                indicatorShapeView()
            }

            // 3. 대롱대롱 펫 마스코트 및 말풍선
            if settings.effectiveIsPetVisible {
                petCompanionView(forceVisibleWhileSnoozed: forceShowPetForPreview)

                // 4. 펫 말풍선 (상단 72pt 미만 시 아래쪽 반전)
                if let bubbleMessage = activeSpeechBubble {
                    let isFlippedDown = !isHorizontal && indicatorPos < 72.0
                    let tailDirection: SpeechBubbleTailDirection = isFlippedDown ? .up : .down
                    PetSpeechBubbleView(
                        message: bubbleMessage,
                        barPosition: settings.barPosition,
                        tailDirection: tailDirection,
                        isPuffDismissing: isSpeechBubblePuffDismissing,
                        isAutoFading: isSpeechBubbleAutoFading
                    )
                    .id(bubbleMessage.triggerKey)
                    .offset(
                        x: speechBubbleOffsetX,
                        y: speechBubbleOffsetY(isFlippedDown: isFlippedDown)
                    )
                }
            } else if isStandalonePreviewBubble, let bubbleMessage = activeSpeechBubble {
                // 펫 OFF 설정 시 바 방향 꼬리를 가진 노란색 날짜 말풍선만 단독 표시
                let standaloneTail: SpeechBubbleTailDirection = {
                    switch settings.barPosition {
                    case .left: return .left
                    case .right: return .right
                    case .bottom: return .down
                    }
                }()
                PetSpeechBubbleView(
                    message: bubbleMessage,
                    barPosition: settings.barPosition,
                    tailDirection: standaloneTail,
                    isPuffDismissing: false,
                    isAutoFading: false
                )
                .id(bubbleMessage.triggerKey)
                .offset(
                    x: standaloneBubbleOffsetX,
                    y: standaloneBubbleOffsetY
                )
            }
        }
        .allowsHitTesting(false)
    }

    private var standaloneBubbleOffsetX: CGFloat {
        switch settings.barPosition {
        case .left:
            return thickness + 6.0
        case .right:
            return -(thickness + 6.0)
        case .bottom:
            let desiredOffset: CGFloat = -36.0
            let minOffset = 6.0 - indicatorPos
            let maxOffset = max(minOffset, (totalLength - 114.0) - indicatorPos)
            return max(minOffset, min(maxOffset, desiredOffset))
        }
    }

    private var standaloneBubbleOffsetY: CGFloat {
        if isHorizontal {
            return -(thickness + 6.0)
        }
        return -14.0
    }

    private var speechBubbleOffsetX: CGFloat {
        switch settings.barPosition {
        case .left:
            return 6.0
        case .right:
            return -6.0
        case .bottom:
            // 하단 바 양 끝단 X 좌표 클램핑
            let desiredOffset: CGFloat = -28.0
            let minOffset = 6.0 - indicatorPos
            let maxOffset = max(minOffset, (totalLength - 102.0) - indicatorPos)
            return max(minOffset, min(maxOffset, desiredOffset))
        }
    }

    private func speechBubbleOffsetY(isFlippedDown: Bool) -> CGFloat {
        if isHorizontal {
            return -32.0
        }
        return isFlippedDown ? 49.0 : -61.0
    }

    private var effectOffsetX: CGFloat {
        let size = EventTriggerEffectView.canvasSize
        switch settings.barPosition {
        case .left, .right:
            return 0
        case .bottom:
            return -size / 2.0
        }
    }

    private var effectOffsetY: CGFloat {
        let size = EventTriggerEffectView.canvasSize
        switch settings.barPosition {
        case .left, .right:
            return -size / 2.0
        case .bottom:
            return 0
        }
    }

    private var alignmentForPosition: Alignment {
        switch settings.barPosition {
        case .left: return .topLeading
        case .right: return .topTrailing
        case .bottom: return .bottomLeading
        }
    }

    @ViewBuilder
    private func indicatorShapeView() -> some View {
        let isLeft = settings.barPosition == .left
        let isRight = settings.barPosition == .right
        let hasRim = settings.enableIndicatorRim
        let hasGlow = settings.enableIndicatorGlow
        let rimColor = isDark ? Color.white.opacity(0.95) : Color.black.opacity(0.50)
        let ringRimColor = isDark ? Color.white.opacity(0.90) : Color.black.opacity(0.45)

        let baseShape = Group {
            switch settings.currentTimeIndicatorStyle {
            case .triangleTick:
                // 타입 3: 삼각 틱
                TriangleTickShape(position: settings.barPosition, thickness: thickness)
                    .fill(accentColor)
                    .overlay(
                        hasRim ? TriangleTickShape(position: settings.barPosition, thickness: thickness).stroke(rimColor, lineWidth: 0.8) : nil
                    )
                    .shadow(color: hasGlow ? accentColor.opacity(0.9) : .clear, radius: 4)
                    .frame(
                        width: isHorizontal ? 7 : thickness + 5,
                        height: isHorizontal ? thickness + 5 : 7
                    )
                    .offset(
                        x: isHorizontal ? -3.5 : 0,
                        y: isHorizontal ? 0 : -3.5
                    )

            case .roundDome:
                // 타입 2: 라운드 돔
                RoundDomeShape(position: settings.barPosition, thickness: thickness)
                    .fill(accentColor)
                    .overlay(
                        hasRim ? RoundDomeShape(position: settings.barPosition, thickness: thickness).stroke(rimColor, lineWidth: 0.8) : nil
                    )
                    .shadow(color: hasGlow ? accentColor.opacity(0.9) : .clear, radius: 4)
                    .frame(
                        width: isHorizontal ? 10 : thickness + 6,
                        height: isHorizontal ? thickness + 6 : 10
                    )
                    .offset(
                        x: isHorizontal ? -5.0 : 0,
                        y: isHorizontal ? 0 : -5.0
                    )

            case .block:
                // 타입 1: 돌출 블록
                Rectangle()
                    .fill(accentColor)
                    .overlay(
                        hasRim ? Rectangle().stroke(rimColor, lineWidth: 0.8) : nil
                    )
                    .shadow(color: hasGlow ? accentColor.opacity(0.9) : .clear, radius: 4)
                    .frame(
                        width: isHorizontal ? 4 : thickness + 5,
                        height: isHorizontal ? thickness + 5 : 4
                    )
                    .offset(
                        x: isHorizontal ? -2.0 : 0,
                        y: isHorizontal ? 0 : -2.0
                    )

            case .pointRing:
                // 타입 4: 포인트 링
                Circle()
                    .stroke(accentColor, lineWidth: 2.0)
                    .overlay(
                        hasRim ? Circle().stroke(ringRimColor, lineWidth: 0.6) : nil
                    )
                    .frame(width: 9, height: 9)
                    .shadow(color: hasGlow ? accentColor.opacity(0.95) : .clear, radius: 4)
                    .offset(
                        x: isHorizontal ? -4.5 : (isLeft ? (thickness / 2 - 4.5) : (isRight ? (-thickness / 2 - 4.5) : 0)),
                        y: isHorizontal ? (-thickness / 2 - 4.5) : -4.5
                    )
            }
        }

        // 스누즈 해제 후 애니메이션 잔류로 인한 투명도 간섭을 방지하기 위해 뷰 ID 및 렌더링 분기 분리
        if settings.isPetSnoozed {
            baseShape
                .opacity(isBreathing ? 1.0 : (isDark ? 0.40 : 0.60))
                .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: isBreathing)
                .id("indicator_snoozed_breathing")
                .onAppear {
                    isBreathing = true
                }
        } else {
            baseShape
                .opacity(1.0)
                .id("indicator_normal_static")
        }
    }

    @ViewBuilder
    private func petCompanionView(forceVisibleWhileSnoozed: Bool) -> some View {
        let isProximityNear = isPetProximityHovered
        switch settings.selectedPetType {
        case .calicoCat:
            InteractivePetView(
                petType: .calicoCat,
                isHorizontal: isHorizontal,
                isBarHovered: isBarHovered,
                isPetProximityHovered: isProximityNear,
                settings: settings,
                thickness: thickness,
                accentColor: accentColor,
                forceVisibleWhileSnoozed: forceVisibleWhileSnoozed
            )
        case .jindoDog:
            InteractivePetView(
                petType: .jindoDog,
                isHorizontal: isHorizontal,
                isBarHovered: isBarHovered,
                isPetProximityHovered: isProximityNear,
                settings: settings,
                thickness: thickness,
                accentColor: accentColor,
                forceVisibleWhileSnoozed: forceVisibleWhileSnoozed
            )
        case .whiteTiger:
            InteractivePetView(
                petType: .whiteTiger,
                isHorizontal: isHorizontal,
                isBarHovered: isBarHovered,
                isPetProximityHovered: isProximityNear,
                settings: settings,
                thickness: thickness,
                accentColor: accentColor,
                forceVisibleWhileSnoozed: forceVisibleWhileSnoozed
            )
        case .moonBear:
            InteractivePetView(
                petType: .moonBear,
                isHorizontal: isHorizontal,
                isBarHovered: isBarHovered,
                isPetProximityHovered: isProximityNear,
                settings: settings,
                thickness: thickness,
                accentColor: accentColor,
                forceVisibleWhileSnoozed: forceVisibleWhileSnoozed
            )
        case .sapsaree:
            InteractivePetView(
                petType: .sapsaree,
                isHorizontal: isHorizontal,
                isBarHovered: isBarHovered,
                isPetProximityHovered: isProximityNear,
                settings: settings,
                thickness: thickness,
                accentColor: accentColor,
                forceVisibleWhileSnoozed: forceVisibleWhileSnoozed
            )
        case .custom:
            if let petId = settings.selectedCustomPetId {
                InteractiveCustomPetView(
                    petId: petId,
                    isHorizontal: isHorizontal,
                    isBarHovered: isBarHovered,
                    isPetProximityHovered: isProximityNear,
                    settings: settings,
                    thickness: thickness,
                    accentColor: accentColor
                )
            } else {
                InteractivePetView(
                    petType: .whiteTiger,
                    isHorizontal: isHorizontal,
                    isBarHovered: isBarHovered,
                    isPetProximityHovered: isProximityNear,
                    settings: settings,
                    thickness: thickness,
                    accentColor: accentColor,
                    forceVisibleWhileSnoozed: forceVisibleWhileSnoozed
                )
            }
        }
    }
}

// MARK: - 5-4. 삼각 틱 Shape (TriangleTickShape)
private struct TriangleTickShape: Shape {
    let position: BarPosition
    let thickness: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        switch position {
        case .left:
            // Base at x=0..thickness, Tip points right to rect.maxX
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: thickness, y: 0))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: thickness, y: rect.maxY))
            path.addLine(to: CGPoint(x: 0, y: rect.maxY))
            path.closeSubpath()
        case .right:
            // Base at x=(rect.maxX - thickness)..rect.maxX, Tip points left to rect.minX
            path.move(to: CGPoint(x: rect.maxX, y: 0))
            path.addLine(to: CGPoint(x: rect.maxX - thickness, y: 0))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX - thickness, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        case .bottom:
            // Base at y=(rect.maxY - thickness)..rect.maxY, Tip points up to rect.minY
            path.move(to: CGPoint(x: 0, y: rect.maxY))
            path.addLine(to: CGPoint(x: 0, y: rect.maxY - thickness))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - thickness))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}

// MARK: - 5-5. 라운드 돔 Shape (RoundDomeShape)
private struct RoundDomeShape: Shape {
    let position: BarPosition
    let thickness: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        switch position {
        case .left:
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: thickness, y: 0))
            path.addQuadCurve(to: CGPoint(x: thickness, y: rect.maxY), control: CGPoint(x: rect.maxX + 2, y: rect.midY))
            path.addLine(to: CGPoint(x: 0, y: rect.maxY))
            path.closeSubpath()
        case .right:
            path.move(to: CGPoint(x: rect.maxX, y: 0))
            path.addLine(to: CGPoint(x: rect.maxX - thickness, y: 0))
            path.addQuadCurve(to: CGPoint(x: rect.maxX - thickness, y: rect.maxY), control: CGPoint(x: rect.minX - 2, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        case .bottom:
            path.move(to: CGPoint(x: 0, y: rect.maxY))
            path.addLine(to: CGPoint(x: 0, y: rect.maxY - thickness))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY - thickness), control: CGPoint(x: rect.midX, y: rect.minY - 2))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}

// MARK: - 5-6. 미리알림 시점 마커 뷰 (ReminderMarkerView)
// 바 밖으로 꽂힌 마커 심볼 또는 펫 먹이 렌더링
private struct ReminderMarkerView: View {
    let reminder: ReminderItem
    let isApproaching: Bool
    var isPast: Bool = false
    let isHovered: Bool
    var isPulsing: Bool = false
    let enableGlow: Bool
    let markerStyle: ReminderMarkerStyle
    let selectedPetType: HangingPetType
    let barPosition: BarPosition
    let isHorizontal: Bool
    let isDark: Bool

    private var rotationAngle: Double {
        guard markerStyle == .flag else { return 0.0 }
        switch barPosition {
        case .bottom: return 0.0
        case .left: return 90.0
        case .right: return -90.0
        }
    }

    var body: some View {
        if isApproaching {
            if markerStyle == .petItem {
                Text(markerStyle.snackEmoji(for: selectedPetType))
                    .font(.system(size: 11.0))
                    .shadow(color: (enableGlow || isPulsing) ? reminder.color.opacity(0.95) : Color.clear, radius: isPulsing ? 6.0 : 2.5)
                    .shadow(color: (enableGlow || isPulsing) ? reminder.color.opacity(0.7) : Color.clear, radius: isPulsing ? 3.0 : 1.2)
                    .shadow(color: Color.black.opacity(isDark ? 0.6 : 0.3), radius: 0.6, x: 0, y: 0.5)
                    .rotationEffect(.degrees(rotationAngle))
                    .fixedSize()
                    .frame(width: 8, height: 8)
                    .scaleEffect(isPulsing ? 1.65 : (isHovered ? 1.25 : 1.0))
                    .animation(.spring(response: 0.35, dampingFraction: 0.65), value: isApproaching)
                    .animation(.easeInOut(duration: 0.15), value: isHovered)
                    .animation(.easeInOut(duration: 0.35), value: isPulsing)
                    .allowsHitTesting(false)
            } else {
                Image(systemName: markerStyle.symbolName)
                    .font(.system(size: 8.0, weight: .bold))
                    .foregroundStyle(reminder.color)
                    .shadow(color: (enableGlow || isPulsing) ? reminder.color.opacity(0.95) : Color.clear, radius: isPulsing ? 6.0 : 2.5)
                    .shadow(color: (enableGlow || isPulsing) ? reminder.color.opacity(0.7) : Color.clear, radius: isPulsing ? 3.0 : 1.2)
                    .shadow(color: Color.black.opacity(isDark ? 0.7 : 0.4), radius: 0.6, x: 0, y: 0.5)
                    .rotationEffect(.degrees(rotationAngle))
                    .frame(width: 8, height: 8)
                    .scaleEffect(isPulsing ? 1.65 : (isHovered ? 1.25 : 1.0))
                    .animation(.spring(response: 0.35, dampingFraction: 0.65), value: isApproaching)
                    .animation(.easeInOut(duration: 0.15), value: isHovered)
                    .animation(.easeInOut(duration: 0.35), value: isPulsing)
                    .allowsHitTesting(false)
            }
        } else {
            // 평상시(원거리 다이아몬드) 또는 지난 과거 흔적(빛 꺼진 무광 보석)
            ZStack {
                if !isPast {
                    Circle()
                        .fill(reminder.color.opacity(enableGlow ? 0.55 : 0.2))
                        .frame(width: enableGlow ? 5.5 : 4.0, height: enableGlow ? 5.5 : 4.0)
                        .blur(radius: enableGlow ? 1.0 : 0.5)
                }

                RoundedRectangle(cornerRadius: 0.8)
                    .fill(isPast ? reminder.color.opacity(isDark ? 0.40 : 0.45) : reminder.color)
                    .frame(width: 2.5, height: 2.5)
                    .rotationEffect(.degrees(45))
                    .overlay(
                        RoundedRectangle(cornerRadius: 0.8)
                            .stroke(
                                isPast
                                    ? (isDark ? Color.white.opacity(0.20) : Color.black.opacity(0.25))
                                    : Color.white.opacity(enableGlow ? 0.8 : 0.4),
                                lineWidth: 0.4
                            )
                            .rotationEffect(.degrees(45))
                    )
            }
            .scaleEffect(isHovered ? 1.25 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: isApproaching)
            .animation(.easeInOut(duration: 0.15), value: isHovered)
            .allowsHitTesting(false)
        }
    }
}


