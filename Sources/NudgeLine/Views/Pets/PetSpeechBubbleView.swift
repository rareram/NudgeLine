// 펫 말풍선 뷰 및 사전 알림 평가 엔진
import SwiftUI

// MARK: - 1. 말풍선 대사 유형 및 메시지 모델
public enum PetSpeechBubbleTone: Equatable, Sendable {
    case alert       // 오늘 사전 알림·브리핑·업데이트 (흰색)
    case datePreview // 다른 날짜 타임라인 프리뷰 안내 (노란색)
}

public enum PetSpeechBubbleKind: Equatable, Sendable {
    case meeting(minutes: Int)
    case event(minutes: Int)
    case reminder(minutes: Int)
    case dailySummary(count: Int)
    case goodMorning
    case updateAvailable
    case datePreview(dateText: String)
    case nationalHoliday(title: String)
}

public struct PetSpeechBubbleMessage: Equatable, Identifiable, Sendable {
    public let id: UUID
    public let triggerKey: String
    public let primaryText: String
    public let soundText: String?
    public let kind: PetSpeechBubbleKind
    public let tone: PetSpeechBubbleTone

    public init(
        id: UUID = UUID(),
        triggerKey: String,
        primaryText: String,
        soundText: String?,
        kind: PetSpeechBubbleKind,
        tone: PetSpeechBubbleTone = .alert
    ) {
        self.id = id
        self.triggerKey = triggerKey
        self.primaryText = primaryText
        self.soundText = soundText
        self.kind = kind
        self.tone = tone
    }
}

public struct PreEventTriggerCandidate: Equatable, Sendable {
    public let triggerKey: String
    public let kind: PetSpeechBubbleKind
    public let matchedEventId: String?
    public let matchedReminderId: String?

    public init(
        triggerKey: String,
        kind: PetSpeechBubbleKind,
        matchedEventId: String?,
        matchedReminderId: String? = nil
    ) {
        self.triggerKey = triggerKey
        self.kind = kind
        self.matchedEventId = matchedEventId
        self.matchedReminderId = matchedReminderId
    }
}

// MARK: - 2. 사전 알림 및 말풍선 트리거 순수 평가 엔진
public enum PetSpeechBubbleEvaluator {
    /// 공식 화상회의 링크 포함 여부 판정 (미검증 일반 링크 및 취소·거절·종일 일정 제외)
    public static func isImportantMeeting(_ event: CalendarEvent) -> Bool {
        guard !event.isAllDay, !event.isCanceledOrDeclined else { return false }
        guard let meeting = event.meetingInfo else { return false }
        return meeting.platform != .unverified
    }

    /// 알림 레벨에 따른 캘린더 일정 알림 대상 판정
    public static func shouldAlertEvent(_ event: CalendarEvent, level: PreEventAlertLevel) -> Bool {
        guard !event.isAllDay, !event.isCanceledOrDeclined else { return false }
        switch level {
        case .basic:
            return isImportantMeeting(event)
        case .detailed:
            return true
        }
    }

    /// 알림 레벨에 따른 시간 지정 미리알림 대상 판정
    public static func shouldAlertReminder(_ reminder: ReminderItem, level: PreEventAlertLevel) -> Bool {
        guard !reminder.isAllDay, !reminder.isCompleted else { return false }
        switch level {
        case .basic:
            return reminder.priority > 0
        case .detailed:
            return true
        }
    }

    /// 레벨별 사전 알림 리드타임 목록 (기본: 설정값 1회, 상세: 설정값 + 3분 전 추가)
    public static func alertLeadMinutes(baseMinutes: Int, level: PreEventAlertLevel) -> [Int] {
        let clampedBase = max(1, baseMinutes)
        switch level {
        case .basic:
            return [clampedBase]
        case .detailed:
            return clampedBase == 3 ? [3] : [clampedBase, 3]
        }
    }

    /// 현재 시각 기준 ±2.5초 내 최우선 사전 알림 후보 1건 선정 (회의 > 우선 미리알림 > 일반 일정 > 일반 미리알림)
    public static func evaluatePreEventCandidate(
        at time: Date,
        events: [CalendarEvent],
        reminders: [ReminderItem],
        enableReminders: Bool,
        baseLeadMinutes: Int,
        level: PreEventAlertLevel,
        consumedKeys: Set<String>
    ) -> PreEventTriggerCandidate? {
        let leadMinutesList = alertLeadMinutes(baseMinutes: baseLeadMinutes, level: level)
        var best: (priority: Int, lead: Int, candidate: PreEventTriggerCandidate)?

        for leadMin in leadMinutesList {
            let targetSec = Double(leadMin * 60)

            for event in events where shouldAlertEvent(event, level: level) {
                let remainingSec = event.startDate.timeIntervalSince(time)
                guard abs(remainingSec - targetSec) <= 2.5 else { continue }

                let key = "pre_evt_\(event.id)_\(Int(event.startDate.timeIntervalSince1970))_\(leadMin)"
                guard !consumedKeys.contains(key) else { continue }

                let isMeeting = isImportantMeeting(event)
                let rank = isMeeting ? 0 : 2
                let kind: PetSpeechBubbleKind = isMeeting ? .meeting(minutes: leadMin) : .event(minutes: leadMin)
                let candidate = PreEventTriggerCandidate(triggerKey: key, kind: kind, matchedEventId: event.id)

                if let current = best {
                    if rank < current.priority || (rank == current.priority && leadMin < current.lead) {
                        best = (rank, leadMin, candidate)
                    }
                } else {
                    best = (rank, leadMin, candidate)
                }
            }

            if enableReminders {
                for reminder in reminders where shouldAlertReminder(reminder, level: level) {
                    let remainingSec = reminder.dueDate.timeIntervalSince(time)
                    guard abs(remainingSec - targetSec) <= 2.5 else { continue }

                    let key = "pre_rem_\(reminder.id)_\(Int(reminder.dueDate.timeIntervalSince1970))_\(leadMin)"
                    guard !consumedKeys.contains(key) else { continue }

                    let rank = reminder.priority > 0 ? 1 : 3
                    let candidate = PreEventTriggerCandidate(
                        triggerKey: key,
                        kind: .reminder(minutes: leadMin),
                        matchedEventId: nil,
                        matchedReminderId: reminder.id
                    )

                    if let current = best {
                        if rank < current.priority || (rank == current.priority && leadMin < current.lead) {
                            best = (rank, leadMin, candidate)
                        }
                    } else {
                        best = (rank, leadMin, candidate)
                    }
                }
            }
        }

        return best?.candidate
    }

    /// 상세 레벨 당일 최초 브리핑 판정 (남은 일정 수 우선, 0건이면 오전 인사)
    public static func evaluateDailyBriefing(
        at time: Date,
        events: [CalendarEvent],
        level: PreEventAlertLevel,
        hasConsumedToday: Bool,
        calendar: Calendar = .current
    ) -> PetSpeechBubbleKind? {
        guard level == .detailed, !hasConsumedToday else { return nil }

        let activeRemaining = events.filter { event in
            !event.isCanceledOrDeclined && (event.isAllDay || event.endDate > time)
        }
        if !activeRemaining.isEmpty {
            return .dailySummary(count: activeRemaining.count)
        }

        let hour = calendar.component(.hour, from: time)
        return hour < 12 ? .goodMorning : nil
    }

    /// 말풍선 2줄 텍스트(핵심 정보 + 펫 의성어) 조합
    public static func makeMessage(
        kind: PetSpeechBubbleKind,
        petType: HangingPetType,
        language: AppLanguage,
        triggerKey: String
    ) -> PetSpeechBubbleMessage {
        let primaryText: String
        switch kind {
        case .meeting(let minutes):
            primaryText = L10n.tr(.bubbleMeetingIn(minutes), lang: language)
        case .event(let minutes):
            primaryText = L10n.tr(.bubbleEventIn(minutes), lang: language)
        case .reminder(let minutes):
            primaryText = L10n.tr(.bubbleReminderIn(minutes), lang: language)
        case .dailySummary(let count):
            primaryText = L10n.tr(.bubbleTodayCount(count), lang: language)
        case .goodMorning:
            primaryText = L10n.tr(.bubbleGoodMorning, lang: language)
        case .updateAvailable:
            primaryText = L10n.tr(.bubbleNewUpdate, lang: language)
        case .datePreview(let dateText):
            primaryText = dateText
        case .nationalHoliday(let title):
            primaryText = title
        }

        let soundText = resolvePetSound(petType: petType, language: language)

        let tone: PetSpeechBubbleTone
        if case .datePreview = kind {
            tone = .datePreview
        } else {
            tone = .alert
        }

        return PetSpeechBubbleMessage(
            triggerKey: triggerKey,
            primaryText: primaryText,
            soundText: soundText,
            kind: kind,
            tone: tone
        )
    }

    /// 선택된 펫 및 언어 기준 의성어 문자열 반환 (의성어가 없는 커스텀 펫은 nil)
    public static func resolvePetSound(petType: HangingPetType, language: AppLanguage) -> String? {
        switch petType {
        case .whiteTiger:
            return L10n.tr(.petSoundTiger, lang: language)
        case .jindoDog, .sapsaree:
            return L10n.tr(.petSoundDog, lang: language)
        case .calicoCat:
            return L10n.tr(.petSoundCat, lang: language)
        case .moonBear:
            return L10n.tr(.petSoundBear, lang: language)
        case .custom:
            if let petId = AppSettings.shared.selectedCustomPetId,
               let customPet = CustomPetService.shared.customPets.first(where: { $0.id == petId }),
               !customPet.sound.isEmpty {
                return customPet.sound
            }
            return nil
        }
    }

    /// 날짜 프리뷰 말풍선 1줄 텍스트 포맷팅 (예: 한국어 12/10 (목), 일본어 12/10(木), 영문 Thu 12/10)
    public static func formatPreviewDateText(
        _ date: Date,
        language: AppLanguage,
        calendar: Calendar = .current
    ) -> String {
        let code = language.resolvedCode
        // [Thread-Safety] DateFormatter는 비스레드안전 타입이므로 병렬 테스트·멀티스레드 안전을 위해 의도적으로 호출별 생성 유지
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: code == "sindarin" ? "en" : code)

        switch code {
        case "ko":
            formatter.dateFormat = "M/d (E)"
        case "ja", "zh-Hans", "zh-Hant":
            formatter.dateFormat = "M/d(E)"
        default:
            formatter.setLocalizedDateFormatFromTemplate("EMd")
        }
        return formatter.string(from: date)
    }

    /// 현재 표시할 말풍선 우선순위 및 펫 비노출(OFF/숨김) 정책 판정
    /// 우선순위: 흰색 알림 말풍선(5초) > 노란색 날짜 프리뷰 말풍선(유지)
    public static func resolveDisplayedBubble(
        alertBubble: PetSpeechBubbleMessage?,
        previewDate: Date?,
        petType: HangingPetType,
        isPetEnabled: Bool,
        isPetHiddenByHover: Bool,
        language: AppLanguage,
        calendar: Calendar = .current
    ) -> PetSpeechBubbleMessage? {
        if let alert = alertBubble {
            return alert
        }

        guard let date = previewDate else { return nil }

        // 펫 활성 상태에서 마우스 근접·바 호버로 펫이 숨으면 노란 말풍선도 함께 숨기고 복귀 시 재노출
        if isPetEnabled && isPetHiddenByHover {
            return nil
        }

        let dateText = formatPreviewDateText(date, language: language, calendar: calendar)
        let triggerKey = "date_preview_\(TimelineDatePreviewStore.dayKey(for: date, calendar: calendar))"

        if isPetEnabled {
            return makeMessage(
                kind: .datePreview(dateText: dateText),
                petType: petType,
                language: language,
                triggerKey: triggerKey
            )
        }

        // 펫 OFF 설정 시 캐릭터 없이 노란 날짜 말풍선(1줄)만 단독 표시
        return PetSpeechBubbleMessage(
            triggerKey: triggerKey,
            primaryText: dateText,
            soundText: nil,
            kind: .datePreview(dateText: dateText),
            tone: .datePreview
        )
    }
}

// MARK: - 3. 말풍선 도형 및 꼬리 방향
public enum SpeechBubbleTailDirection: Sendable {
    case down  // 기본: 펫 머리 위 또는 하단 바 단독 (꼬리가 아래를 향함)
    case up    // 상단 경계 반전: 펫 아래쪽 (꼬리가 위를 향함)
    case left  // 좌측 바 펫 OFF 단독 (꼬리가 왼쪽 바를 향함)
    case right // 우측 바 펫 OFF 단독 (꼬리가 오른쪽 바를 향함)
}

private struct ClassicComicBubbleShape: Shape {
    let tailDirection: SpeechBubbleTailDirection
    let tailAnchorRatio: CGFloat
    let cornerRadius: CGFloat = 8.5
    let tailHeight: CGFloat = 6.5
    let tailHalfWidth: CGFloat = 4.5

    func path(in rect: CGRect) -> Path {
        let bodyLeft = tailDirection == .left ? rect.minX + tailHeight : rect.minX
        let bodyRight = tailDirection == .right ? rect.maxX - tailHeight : rect.maxX
        let bodyTop = tailDirection == .up ? rect.minY + tailHeight : rect.minY
        let bodyBottom = tailDirection == .down ? rect.maxY - tailHeight : rect.maxY
        let bodyRect = CGRect(
            x: bodyLeft,
            y: bodyTop,
            width: max(12, bodyRight - bodyLeft),
            height: max(12, bodyBottom - bodyTop)
        )

        let r = min(cornerRadius, min(bodyRect.width, bodyRect.height) / 2.0)
        let minTailX = bodyRect.minX + r + tailHalfWidth + 1.0
        let maxTailX = bodyRect.maxX - r - tailHalfWidth - 1.0
        let tailCenterX = max(minTailX, min(maxTailX, bodyRect.minX + bodyRect.width * tailAnchorRatio))
        let minTailY = bodyRect.minY + r + tailHalfWidth + 1.0
        let maxTailY = bodyRect.maxY - r - tailHalfWidth - 1.0
        let tailCenterY = max(minTailY, min(maxTailY, bodyRect.midY))

        var path = Path()

        // 꼬리 이음새 단절 방지를 위한 단일 연속 경로
        path.move(to: CGPoint(x: bodyRect.minX + r, y: bodyRect.minY))

        if tailDirection == .up {
            path.addLine(to: CGPoint(x: tailCenterX - tailHalfWidth, y: bodyRect.minY))
            path.addLine(to: CGPoint(x: tailCenterX, y: rect.minY))
            path.addLine(to: CGPoint(x: tailCenterX + tailHalfWidth, y: bodyRect.minY))
        }

        path.addLine(to: CGPoint(x: bodyRect.maxX - r, y: bodyRect.minY))
        path.addArc(
            center: CGPoint(x: bodyRect.maxX - r, y: bodyRect.minY + r),
            radius: r,
            startAngle: .degrees(-90),
            endAngle: .degrees(0),
            clockwise: false
        )

        if tailDirection == .right {
            path.addLine(to: CGPoint(x: bodyRect.maxX, y: tailCenterY - tailHalfWidth))
            path.addLine(to: CGPoint(x: rect.maxX, y: tailCenterY))
            path.addLine(to: CGPoint(x: bodyRect.maxX, y: tailCenterY + tailHalfWidth))
        }

        path.addLine(to: CGPoint(x: bodyRect.maxX, y: bodyRect.maxY - r))
        path.addArc(
            center: CGPoint(x: bodyRect.maxX - r, y: bodyRect.maxY - r),
            radius: r,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )

        if tailDirection == .down {
            path.addLine(to: CGPoint(x: tailCenterX + tailHalfWidth, y: bodyRect.maxY))
            path.addLine(to: CGPoint(x: tailCenterX, y: rect.maxY))
            path.addLine(to: CGPoint(x: tailCenterX - tailHalfWidth, y: bodyRect.maxY))
        }

        path.addLine(to: CGPoint(x: bodyRect.minX + r, y: bodyRect.maxY))
        path.addArc(
            center: CGPoint(x: bodyRect.minX + r, y: bodyRect.maxY - r),
            radius: r,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )

        if tailDirection == .left {
            path.addLine(to: CGPoint(x: bodyRect.minX, y: tailCenterY + tailHalfWidth))
            path.addLine(to: CGPoint(x: rect.minX, y: tailCenterY))
            path.addLine(to: CGPoint(x: bodyRect.minX, y: tailCenterY - tailHalfWidth))
        }

        path.addLine(to: CGPoint(x: bodyRect.minX, y: bodyRect.minY + r))
        path.addArc(
            center: CGPoint(x: bodyRect.minX + r, y: bodyRect.minY + r),
            radius: r,
            startAngle: .degrees(180),
            endAngle: .degrees(270),
            clockwise: false
        )

        path.closeSubpath()
        return path
    }
}

// MARK: - 4. 마우스 근접 구름 입자 소멸 파라미터
private struct CloudPuffSpec: Identifiable {
    let id: Int
    let dx: CGFloat
    let dy: CGFloat
    let diameter: CGFloat
}

private let speechBubblePuffSpecs: [CloudPuffSpec] = [
    CloudPuffSpec(id: 0, dx: -24, dy: -11, diameter: 11),
    CloudPuffSpec(id: 1, dx: -10, dy: -16, diameter: 13),
    CloudPuffSpec(id: 2, dx:  10, dy: -15, diameter: 12),
    CloudPuffSpec(id: 3, dx:  25, dy:  -9, diameter: 10),
    CloudPuffSpec(id: 4, dx: -22, dy:   8, diameter: 10),
    CloudPuffSpec(id: 5, dx:  -6, dy:  13, diameter: 12),
    CloudPuffSpec(id: 6, dx:  12, dy:  12, diameter: 11),
    CloudPuffSpec(id: 7, dx:  24, dy:   7, diameter: 9)
]

// MARK: - 5. 펫 말풍선 뷰 (PetSpeechBubbleView)
public struct PetSpeechBubbleView: View {
    public let message: PetSpeechBubbleMessage
    public let barPosition: BarPosition
    public let tailDirection: SpeechBubbleTailDirection
    public let isPuffDismissing: Bool
    public let isAutoFading: Bool

    @State private var hasAppeared: Bool = false
    @State private var puffExpanded: Bool = false

    public init(
        message: PetSpeechBubbleMessage,
        barPosition: BarPosition,
        tailDirection: SpeechBubbleTailDirection,
        isPuffDismissing: Bool,
        isAutoFading: Bool
    ) {
        self.message = message
        self.barPosition = barPosition
        self.tailDirection = tailDirection
        self.isPuffDismissing = isPuffDismissing
        self.isAutoFading = isAutoFading
    }

    private var tailAnchorRatio: CGFloat {
        switch barPosition {
        case .left: return 0.28
        case .right: return 0.72
        case .bottom: return 0.50
        }
    }

    public var body: some View {
        ZStack {
            bubbleBody
                .opacity(bubbleOpacity)
                .scaleEffect(bubbleScale, anchor: tailScaleAnchor)
                .blur(radius: isPuffDismissing ? 2.2 : 0.0)
                .offset(y: isAutoFading ? -4.0 : 0.0)
                .animation(.spring(response: 0.24, dampingFraction: 0.72), value: hasAppeared)
                .animation(.easeOut(duration: 0.16), value: isPuffDismissing)
                .animation(.easeOut(duration: 0.28), value: isAutoFading)

            if isPuffDismissing {
                ZStack {
                    ForEach(speechBubblePuffSpecs) { spec in
                        Circle()
                            .fill(Color.white.opacity(0.95))
                            .overlay(
                                Circle()
                                    .stroke(Color(white: 0.25).opacity(0.22), lineWidth: 0.7)
                            )
                            .frame(width: spec.diameter, height: spec.diameter)
                            .shadow(color: Color.black.opacity(0.14), radius: 2, x: 0, y: 1)
                            .offset(
                                x: puffExpanded ? spec.dx : spec.dx * 0.18,
                                y: puffExpanded ? spec.dy : spec.dy * 0.18
                            )
                            .scaleEffect(puffExpanded ? 1.38 : 0.55)
                            .opacity(puffExpanded ? 0.0 : 0.96)
                            .blur(radius: puffExpanded ? 1.8 : 0.0)
                    }
                }
                .onAppear {
                    withAnimation(.easeOut(duration: 0.36)) {
                        puffExpanded = true
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            hasAppeared = true
        }
    }

    private var bubbleFillColor: Color {
        switch message.tone {
        case .alert:
            return Color.white.opacity(0.97)
        case .datePreview:
            return Color(red: 1.0, green: 0.94, blue: 0.66).opacity(0.98)
        }
    }

    private var bubbleBody: some View {
        let shape = ClassicComicBubbleShape(
            tailDirection: tailDirection,
            tailAnchorRatio: tailAnchorRatio
        )

        return VStack(spacing: 1.0) {
            Text(message.primaryText)
                .font(.system(size: 10.0, weight: .bold))
                .foregroundStyle(Color(white: 0.11))
                .lineLimit(1)
                .minimumScaleFactor(0.82)

            if let sound = message.soundText, !sound.isEmpty {
                Text(sound)
                    .font(.system(size: 8.5, weight: .semibold))
                    .foregroundStyle(Color(white: 0.44))
                    .lineLimit(1)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.leading, tailDirection == .left ? 13.5 : 8.0)
        .padding(.trailing, tailDirection == .right ? 13.5 : 8.0)
        .padding(.top, tailDirection == .up ? 11.5 : 5.0)
        .padding(.bottom, tailDirection == .down ? 11.5 : 5.0)
        .frame(minWidth: 54.0, maxWidth: 108.0)
        .fixedSize(horizontal: true, vertical: true)
        .background(
            shape
                .fill(bubbleFillColor)
        )
        .overlay(
            shape
                .stroke(Color(white: 0.14).opacity(0.88), lineWidth: 1.2)
        )
        .shadow(color: Color.black.opacity(0.22), radius: 2.5, x: 0, y: 1.5)
    }

    private var bubbleOpacity: Double {
        if isPuffDismissing || isAutoFading { return 0.0 }
        return hasAppeared ? 1.0 : 0.0
    }

    private var bubbleScale: CGFloat {
        if isPuffDismissing { return 1.12 }
        return hasAppeared ? 1.0 : 0.72
    }

    private var tailScaleAnchor: UnitPoint {
        switch tailDirection {
        case .down:
            return UnitPoint(x: tailAnchorRatio, y: 1.0)
        case .up:
            return UnitPoint(x: tailAnchorRatio, y: 0.0)
        case .left:
            return UnitPoint(x: 0.0, y: 0.5)
        case .right:
            return UnitPoint(x: 1.0, y: 0.5)
        }
    }
}
