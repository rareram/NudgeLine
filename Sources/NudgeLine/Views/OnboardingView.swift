// 최초 실행 3단계 온보딩 위저드 (권한 안내 -> 바 위치 선택 -> 마스코트 펫 선택)
import AppKit
import EventKit
import SwiftUI

// MARK: - 1. 온보딩 단계 및 노출 정책 모델
public enum OnboardingStep: Int, CaseIterable, Identifiable, Sendable {
    case permissions = 0
    case position = 1
    case pet = 2

    public var id: Int { rawValue }
    public var isFirst: Bool { self == .permissions }
    public var isLast: Bool { self == .pet }

    public var next: OnboardingStep {
        OnboardingStep(rawValue: rawValue + 1) ?? .pet
    }

    public var previous: OnboardingStep {
        OnboardingStep(rawValue: rawValue - 1) ?? .permissions
    }
}

public enum OnboardingLaunchPolicy {
    public static let hasLaunchedBeforeKey = "hasLaunchedBefore"
    public static let launchArgument = "--onboarding"

    /// 신규 설치(최초 실행)이거나 `--onboarding` 실행 인자가 전달된 경우 온보딩을 표시합니다.
    public static func shouldShowOnboarding(
        hasLaunchedBefore: Bool,
        arguments: [String] = CommandLine.arguments
    ) -> Bool {
        if arguments.contains(launchArgument) {
            return true
        }
        return !hasLaunchedBefore
    }
}

// MARK: - 2. 온보딩 윈도우 컨트롤러
public final class OnboardingWindowController: NSWindowController, NSWindowDelegate {
    public static let shared = OnboardingWindowController()

    fileprivate final class StepState: ObservableObject {
        @Published var currentStep: OnboardingStep = .permissions
    }

    private let stepState = StepState()

    private init() {
        let settings = AppSettings.shared
        let rootView = OnboardingView(
            settings: settings,
            calendarService: CalendarService.shared,
            reminderService: ReminderService.shared,
            stepState: stepState,
            onFinish: { [weak stepState] in
                _ = stepState
                OnboardingWindowController.shared.completeAndClose()
            }
        )

        let hostingController = NSHostingController(rootView: rootView)
        let window = NSWindow(contentViewController: hostingController)
        window.styleMask = [.titled, .closable]
        window.title = L10n.tr(.onboardingWindowTitle, lang: settings.language)
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.setContentSize(NSSize(width: 480, height: 420))
        window.center()

        super.init(window: window)
        window.delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func show(resetStep: Bool = true) {
        if resetStep {
            stepState.currentStep = .permissions
        }
        CalendarService.shared.checkAuthorizationStatus()
        ReminderService.shared.checkAuthorizationStatus()
        window?.title = L10n.tr(.onboardingWindowTitle, lang: AppSettings.shared.language)
        window?.center()
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    public func completeAndClose() {
        UserDefaults.standard.set(true, forKey: OnboardingLaunchPolicy.hasLaunchedBeforeKey)
        window?.close()
    }

    public func windowWillClose(_ notification: Notification) {
        UserDefaults.standard.set(true, forKey: OnboardingLaunchPolicy.hasLaunchedBeforeKey)
    }
}

// MARK: - 3. 3단계 온보딩 SwiftUI 뷰
private struct OnboardingView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var calendarService: CalendarService
    @ObservedObject var reminderService: ReminderService
    @ObservedObject var stepState: OnboardingWindowController.StepState
    let onFinish: () -> Void

    private static let builtInPets: [HangingPetType] = [
        .calicoCat, .jindoDog, .whiteTiger, .moonBear, .sapsaree
    ]

    var body: some View {
        VStack(spacing: 0) {
            // 상단 3단계 진행 표시기
            stepIndicator
                .padding(.top, 14)
                .padding(.bottom, 12)

            // 단계별 본문
            Group {
                switch stepState.currentStep {
                case .permissions:
                    permissionsStepView
                case .position:
                    positionStepView
                case .pet:
                    petStepView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 28)

            Divider()

            // 하단 네비게이션 버튼 바
            navigationFooter
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
        }
        .frame(width: 480, height: 420)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    // MARK: - 상단 진행 표시기
    private var stepIndicator: some View {
        HStack(spacing: 8) {
            ForEach(OnboardingStep.allCases) { step in
                Capsule()
                    .fill(step == stepState.currentStep ? Color.accentColor : Color.secondary.opacity(0.28))
                    .frame(width: step == stepState.currentStep ? 24 : 8, height: 6)
                    .animation(.easeInOut(duration: 0.2), value: stepState.currentStep)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(stepState.currentStep.rawValue + 1) / \(OnboardingStep.allCases.count)")
    }

    // MARK: - Step 1: 환영 및 권한 안내
    private var permissionsStepView: some View {
        let lang = settings.language
        let calendarGranted = calendarService.isAuthorized(status: calendarService.authorizationStatus)
        let remindersGranted = reminderService.isAuthorized(status: reminderService.authorizationStatus)

        return VStack(spacing: 14) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: 56, height: 56)

            VStack(spacing: 4) {
                Text(L10n.tr(.onboardingWelcomeTitle, lang: lang))
                    .font(.system(size: 17, weight: .bold))
                    .multilineTextAlignment(.center)

                Text(L10n.tr(.onboardingWelcomeSubtitle, lang: lang))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 10) {
                permissionCard(
                    icon: "calendar",
                    iconColor: .red,
                    title: L10n.tr(.onboardingCalendarTitle, lang: lang),
                    description: L10n.tr(.onboardingCalendarDesc, lang: lang),
                    isGranted: calendarGranted,
                    action: {
                        handleCalendarPermissionRequest()
                    }
                )

                permissionCard(
                    icon: "checklist",
                    iconColor: .orange,
                    title: L10n.tr(.onboardingRemindersTitle, lang: lang),
                    description: L10n.tr(.onboardingRemindersDesc, lang: lang),
                    isGranted: remindersGranted,
                    action: {
                        handleRemindersPermissionRequest()
                    }
                )
            }
            .padding(.top, 4)

            HStack(spacing: 5) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Text(L10n.tr(.onboardingPrivacyNote, lang: lang))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 2)
        }
    }

    private func permissionCard(
        icon: String,
        iconColor: Color,
        title: String,
        description: String,
        isGranted: Bool,
        action: @escaping () -> Void
    ) -> some View {
        let lang = settings.language
        return HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(iconColor)
                .frame(width: 34, height: 34)
                .background(iconColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Text(description)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            if isGranted {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                    Text(L10n.tr(.onboardingGrantedBadge, lang: lang))
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(.green)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green.opacity(0.12))
                .clipShape(Capsule())
            } else {
                Button(L10n.tr(.onboardingAllowButton, lang: lang), action: action)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(nsColor: .controlBackgroundColor))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private func handleCalendarPermissionRequest() {
        let status = EKEventStore.authorizationStatus(for: .event)
        if status == .denied || status == .restricted {
            CalendarService.openPrivacySettings()
        } else {
            calendarService.requestAccess()
        }
    }

    private func handleRemindersPermissionRequest() {
        settings.enableReminders = true
        let status = EKEventStore.authorizationStatus(for: .reminder)
        if status == .denied || status == .restricted {
            ReminderService.openPrivacySettings()
        } else {
            reminderService.requestAccess()
        }
    }

    // MARK: - Step 2: 타임라인 바 위치 선택
    private var positionStepView: some View {
        let lang = settings.language
        return VStack(spacing: 18) {
            VStack(spacing: 4) {
                Text(L10n.tr(.onboardingPositionTitle, lang: lang))
                    .font(.system(size: 17, weight: .bold))
                    .multilineTextAlignment(.center)
                Text(L10n.tr(.onboardingPositionSubtitle, lang: lang))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 10)

            HStack(spacing: 14) {
                ForEach(BarPosition.allCases) { pos in
                    positionOptionCard(for: pos)
                }
            }
            .padding(.top, 6)

            Spacer(minLength: 0)
        }
    }

    private func positionOptionCard(for position: BarPosition) -> some View {
        let isSelected = settings.barPosition == position
        return Button(action: {
            settings.barPosition = position
        }) {
            VStack(spacing: 10) {
                // 미니 모니터 다이어그램
                ZStack {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(Color(nsColor: .underPageBackgroundColor))
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .stroke(isSelected ? Color.accentColor : Color.primary.opacity(0.18), lineWidth: isSelected ? 2 : 1)
                        )

                    // 미니 노치
                    VStack {
                        Capsule()
                            .fill(Color.primary.opacity(0.25))
                            .frame(width: 20, height: 3)
                            .padding(.top, 2)
                        Spacer()
                    }

                    // 바 위치 하이라이트
                    Group {
                        switch position {
                        case .left:
                            HStack {
                                Capsule()
                                    .fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.55))
                                    .frame(width: 5)
                                    .padding(.vertical, 6)
                                    .padding(.leading, 3)
                                Spacer()
                            }
                        case .right:
                            HStack {
                                Spacer()
                                Capsule()
                                    .fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.55))
                                    .frame(width: 5)
                                    .padding(.vertical, 6)
                                    .padding(.trailing, 3)
                            }
                        case .bottom:
                            VStack {
                                Spacer()
                                Capsule()
                                    .fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.55))
                                    .frame(height: 5)
                                    .padding(.horizontal, 6)
                                    .padding(.bottom, 3)
                            }
                        }
                    }
                }
                .frame(width: 112, height: 74)

                Text(position.title(lang: settings.language))
                    .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.accentColor : Color.primary)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.accentColor.opacity(0.10) : Color(nsColor: .controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Step 3: 마스코트 펫 선택 & 시작
    private var petStepView: some View {
        let lang = settings.language
        let columns = [
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10)
        ]

        return VStack(spacing: 12) {
            Text(L10n.tr(.onboardingPetTitle, lang: lang))
                .font(.system(size: 17, weight: .bold))
                .multilineTextAlignment(.center)
                .padding(.top, 4)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(Self.builtInPets) { pet in
                    petOptionCard(pet: pet)
                }
                barOnlyOptionCard
            }

            HStack(spacing: 6) {
                Image(systemName: "menubar.rectangle")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.accentColor)
                Text(L10n.tr(.onboardingMenuBarTip, lang: lang))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.accentColor.opacity(0.08))
            )
            .padding(.top, 2)
        }
    }

    private func petOptionCard(pet: HangingPetType) -> some View {
        let isSelected = settings.isPetEnabled && settings.selectedPetType == pet
        let thumbnail = previewImage(for: pet)

        return Button(action: {
            settings.isPetEnabled = true
            settings.selectedPetType = pet
        }) {
            VStack(spacing: 4) {
                if let thumbnail {
                    Image(nsImage: thumbnail)
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 44, height: 52)
                } else {
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 22))
                        .frame(width: 44, height: 52)
                }

                Text(pet.title(lang: settings.language))
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.accentColor : Color.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color.accentColor.opacity(0.10) : Color(nsColor: .controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isSelected ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var barOnlyOptionCard: some View {
        let isSelected = !settings.isPetEnabled
        return Button(action: {
            settings.isPetEnabled = false
        }) {
            VStack(spacing: 4) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                    .frame(width: 44, height: 52)

                Text(L10n.tr(.onboardingPetNone, lang: settings.language))
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.accentColor : Color.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color.accentColor.opacity(0.10) : Color(nsColor: .controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isSelected ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func previewImage(for pet: HangingPetType) -> NSImage? {
        switch pet {
        case .calicoCat:  return CatPetFrames.cachedImages.first
        case .jindoDog:   return JindoDogPetFrames.cachedImages.first
        case .whiteTiger: return WhiteTigerPetFrames.cachedImages.first
        case .moonBear:   return MoonBearPetFrames.cachedImages.first
        case .sapsaree:   return SapsareePetFrames.cachedImages.first
        case .custom:     return nil
        }
    }

    // MARK: - 하단 네비게이션 버튼 바
    private var navigationFooter: some View {
        let lang = settings.language
        return HStack {
            if stepState.currentStep.isFirst {
                Button(L10n.tr(.onboardingSkipButton, lang: lang)) {
                    onFinish()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            } else {
                Button(L10n.tr(.onboardingBackButton, lang: lang)) {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        stepState.currentStep = stepState.currentStep.previous
                    }
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            if stepState.currentStep.isLast {
                Button(L10n.tr(.onboardingFinishButton, lang: lang)) {
                    onFinish()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            } else {
                Button(L10n.tr(.onboardingNextButton, lang: lang)) {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        stepState.currentStep = stepState.currentStep.next
                    }
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
    }
}
