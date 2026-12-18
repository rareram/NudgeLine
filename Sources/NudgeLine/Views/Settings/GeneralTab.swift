// 환경설정 탭 5: 일반 설정 (언어, 지도 앱, 로그인 자동 실행, 화면 공유·전체화면 숨김, 글로벌 단축키, 앱 정보)
import AppKit
import Combine
import SwiftUI

struct GeneralTab: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject private var launchHelper = LaunchAtLoginHelper.shared
    @State private var updateStatus: UpdateCheckStatus = .idle
    @State private var logoClickCount: Int = 0
    @State private var lastLogoClickTime: Date = .distantPast
    @State private var showPawPrints: Bool = false
    @State private var logoBounce: Bool = false
    @State private var pawPrints: [PawPrintItem] = []
    @State private var sessionToast: String? = nil
    @State private var isSpecialBadgeGlowing: Bool = false
    @State private var now: Date = Date()
    private static let periodicTimer = Timer.publish(every: 10, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 12) {
            // 앱 정보 헤더
            VStack(spacing: 6) {
                if let appIcon = NSImage(named: "AppIcon") ?? NSApp.applicationIconImage {
                    Image(nsImage: appIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 56, height: 56)
                        .scaleEffect(logoBounce ? 1.2 : 1.0)
                        .rotationEffect(.degrees(logoBounce ? 12 : 0))
                        .contentShape(Rectangle())
                        .onTapGesture {
                            handleLogoClick()
                        }
                }

                Text(settings.isDevBuild ? "NudgeLine (Dev)" : "NudgeLine")
                    .font(.title3)
                    .fontWeight(.bold)

                let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1"
                let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "60"
                HStack(spacing: 6) {
                    Text("Version \(appVersion) (Build \(buildNumber))\(settings.isDevBuild ? " [DEV]" : "")")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    #if !APP_STORE
                    Text("·")
                        .font(.caption)
                        .foregroundStyle(.tertiary)

                    updateCheckView(currentVersion: appVersion, currentBuild: buildNumber)
                    #endif
                }

                Text(L10n.tr(.appDescription, lang: settings.language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.top, 2)
                    .padding(.bottom, 6)

                if let toast = sessionToast {
                    Text(toast)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppSettings.specialGoldText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(AppSettings.specialGoldPrimary.opacity(0.15))
                        .clipShape(Capsule())
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.top, 4)

            // 시스템 환경설정 폼
            Form {
                Section(header: Text(L10n.tr(.systemPreferencesSection, lang: settings.language)).fontWeight(.semibold)) {
                    LabeledContent(L10n.tr(.languageLabel, lang: settings.language)) {
                        HStack(spacing: 8) {
                            Picker("", selection: $settings.language) {
                                ForEach(settings.availableLanguages(on: now), id: \.self) { lang in
                                    Text(lang.title).tag(lang)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .fixedSize()

                            if settings.language.isHidden {
                                Button(action: handleSpecialBadgeClick) {
                                    HStack(spacing: 4) {
                                        Circle()
                                            .strokeBorder(AppSettings.specialGoldPrimary, lineWidth: 2)
                                            .frame(width: 10, height: 10)
                                            .shadow(color: (isSpecialBadgeGlowing ? AppSettings.specialGlowOrange : AppSettings.specialGoldPrimary).opacity(isSpecialBadgeGlowing ? 1.0 : 0.35), radius: isSpecialBadgeGlowing ? 6 : 2)
                                            .scaleEffect(isSpecialBadgeGlowing ? 1.2 : 0.95)
                                        Text(L10n.tr(.oneRingBadgeTitle, lang: settings.language))
                                            .font(.system(size: 10, weight: .semibold))
                                            .foregroundStyle(AppSettings.specialGoldText)
                                    }
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(AppSettings.specialGoldPrimary.opacity(isSpecialBadgeGlowing ? 0.22 : 0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                                }
                                .buttonStyle(.plain)
                                .help(L10n.tr(.oneRingBadgeHelp, lang: settings.language))
                                .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isSpecialBadgeGlowing)
                                .onAppear {
                                    withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                                        isSpecialBadgeGlowing = true
                                    }
                                }
                            }

                            Spacer()
                        }
                    }

                    LabeledContent(L10n.tr(.preferredMapServiceLabel, lang: settings.language)) {
                        HStack {
                            Picker("", selection: $settings.preferredMapService) {
                                ForEach(PreferredMapService.availableCases(for: settings.language)) { service in
                                    Text(service.title(lang: settings.language)).tag(service)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .fixedSize()
                            Spacer()
                        }
                    }

                    Toggle(L10n.tr(.launchAtLogin, lang: settings.language), isOn: Binding(
                        get: { launchHelper.isEnabled },
                        set: { launchHelper.setEnabled($0) }
                    ))

                    Toggle(L10n.tr(.showOnAllScreens, lang: settings.language), isOn: $settings.showOnAllScreens)

                    Toggle(L10n.tr(.hideOnScreenShareLabel, lang: settings.language), isOn: $settings.hideOnScreenShare)

                    Toggle(L10n.tr(.hideOnFullScreenLabel, lang: settings.language), isOn: $settings.hideOnFullScreen)
                }

                Divider().opacity(0.4).padding(.vertical, 4)

                Section(header: Text(L10n.tr(.hotkeysSectionTitle, lang: settings.language)).fontWeight(.semibold)) {
                    HotkeyRecorderRow(
                        label: L10n.tr(.hotkeyMiniCalendarLabel, lang: settings.language),
                        action: .toggleMiniCalendar,
                        settings: settings
                    )
                    HotkeyRecorderRow(
                        label: L10n.tr(.hotkeyPetSnoozeLabel, lang: settings.language),
                        action: .togglePetSnooze,
                        settings: settings
                    )
                    HotkeyRecorderRow(
                        label: L10n.tr(.hotkeyRefreshLabel, lang: settings.language),
                        action: .refreshSchedule,
                        settings: settings
                    )
                }
            }
            .formStyle(.columns)
            .padding(.horizontal, 16)
            .padding(.vertical, 4)

            // 특정 조건 만족 시 노출되는 상태 안내 카드
            if settings.isSpecialNoticeVisible(on: now) {
                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.cyan)
                        Text(L10n.tr(.specialNoticeRunes, lang: settings.language))
                            .font(.system(size: 11, weight: .medium, design: .serif))
                            .italic()
                            .foregroundStyle(Color.primary.opacity(0.85))
                    }
                    Text(L10n.tr(.moriaGateDaytimeNotice, lang: settings.language))
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(nsColor: .controlBackgroundColor).opacity(0.6))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.cyan.opacity(0.35), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 16)
                .padding(.top, 2)
            }

            // 하단 크레딧 및 종료
            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    Link(L10n.tr(.officialWebsite, lang: settings.language), destination: UpdateService.websiteURL)
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Link(L10n.tr(.githubRepo, lang: settings.language), destination: UpdateService.repoURL)
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Button(L10n.tr(.onboardingReopenButton, lang: settings.language)) {
                        OnboardingWindowController.shared.show(resetStep: true)
                    }
                    .buttonStyle(.link)
                }
                .font(.system(size: 11))

                Text(L10n.tr(.creditsOriginal, lang: settings.language))
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)

                Button(role: .destructive, action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    Text(L10n.tr(.quit, lang: settings.language))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.red)
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(.top, 6)
            .padding(.bottom, 8)
        }
        .background {
            if showPawPrints {
                GeometryReader { geo in
                    ForEach(pawPrints) { item in
                        Image(systemName: "pawprint.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: item.size, height: item.size)
                            .foregroundStyle(Color.primary)
                            .opacity(item.opacity)
                            .rotationEffect(item.angle)
                            .position(x: geo.size.width * item.xRatio, y: geo.size.height * item.yRatio)
                    }
                }
                .allowsHitTesting(false)
                .transition(.opacity)
            }
        }
        .onReceive(Self.periodicTimer) { input in
            self.now = input
            settings.checkSpecialExpiration(on: input)
        }
        .onChange(of: settings.language) { _, newLang in
            if newLang.isHidden {
                isSpecialBadgeGlowing = false
                DispatchQueue.main.async {
                    withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                        isSpecialBadgeGlowing = true
                    }
                }
            }
        }
    }
}

// MARK: - 2. 업데이트 확인 상태 모델 및 뷰 (Update Check Model & Views)
enum UpdateCheckStatus: Equatable {
    case idle
    case checking
    case upToDate
    case newVersion(UpdateService.ReleaseInfo)
    case failed
}

#if !APP_STORE
extension GeneralTab {
    @ViewBuilder
    func updateCheckView(currentVersion: String, currentBuild: String) -> some View {
        HStack(spacing: 4) {
            switch updateStatus {
            case .idle:
                Button(action: { checkForUpdates(currentVersion: currentVersion, currentBuild: currentBuild) }) {
                    Text(L10n.tr(.checkForUpdates, lang: settings.language))
                        .font(.caption)
                }
                .buttonStyle(.link)

            case .checking:
                ProgressView()
                    .controlSize(.mini)
                Text(L10n.tr(.checkingForUpdates, lang: settings.language))
                    .font(.caption)
                    .foregroundStyle(.secondary)

            case .upToDate:
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.caption)
                Text(L10n.tr(.upToDate, lang: settings.language))
                    .font(.caption)
                    .foregroundStyle(.secondary)

            case .newVersion(let release):
                HStack(spacing: 5) {
                    Text(L10n.tr(.newVersionAvailable(release.version), lang: settings.language))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.primary)

                    if release.zipURL != nil {
                        Button(action: {
                            UpdateService.shared.startInAppDownload(release: release)
                        }) {
                            Text(L10n.tr(.updateNowInApp, lang: settings.language))
                                .font(.caption.weight(.semibold))
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.mini)
                    } else {
                        Link(L10n.tr(.viewRelease, lang: settings.language), destination: release.url)
                            .font(.caption)
                    }
                }

            case .failed:
                Text(L10n.tr(.checkUpdateFailed, lang: settings.language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button(action: { checkForUpdates(currentVersion: currentVersion, currentBuild: currentBuild) }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 10))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func checkForUpdates(currentVersion: String, currentBuild: String) {
        updateStatus = .checking
        UpdateService.shared.fetchLatestRelease { result in
            switch result {
            case .success(let release):
                if UpdateService.isNewerVersion(latest: release.version, current: currentVersion, currentBuild: currentBuild) {
                    self.updateStatus = .newVersion(release)
                } else {
                    self.updateStatus = .upToDate
                }
            case .failure:
                self.updateStatus = .failed
            }
        }
    }
}
#endif

private struct PawPrintItem: Identifiable {
    let id: Int
    let xRatio: CGFloat
    let yRatio: CGFloat
    let size: CGFloat
    let angle: Angle
    let opacity: Double
}

extension GeneralTab {
    private func handleLogoClick() {
        let now = Date()
        if now.timeIntervalSince(lastLogoClickTime) > 1.5 {
            logoClickCount = 1
        } else {
            logoClickCount += 1
        }
        lastLogoClickTime = now

        if logoClickCount >= 7 {
            logoClickCount = 0
            settings.isSpecialSessionUnlocked = true
            pawPrints = generatePawPrints()
            NotificationCenter.default.post(name: .previewEventContactEffect, object: nil)

            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                logoBounce = true
            }
            withAnimation(.easeIn(duration: 0.5)) {
                showPawPrints = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    logoBounce = false
                }
            }
        }
    }

    // 세션 상태 초기화 및 기본 언어 복귀
    private func handleSpecialBadgeClick() {
        settings.resetSpecialSession()
        withAnimation {
            sessionToast = L10n.tr(.ringDestroyedToast, lang: settings.language)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            withAnimation {
                sessionToast = nil
            }
        }
    }

    private func generatePawPrints() -> [PawPrintItem] {
        var prints: [PawPrintItem] = []

        let spots: [(x: CGFloat, y: CGFloat, angle: Double)] = [
            (0.16, 0.20, -35),
            (0.28, 0.14, -10),
            (0.82, 0.18, 45),
            (0.70, 0.28, 65),
            (0.38, 0.40, -75),
            (0.54, 0.48, 20),
            (0.68, 0.56, -45),
            (0.15, 0.62, 85),
            (0.25, 0.76, 35),
            (0.85, 0.68, -115),
            (0.72, 0.84, -85),
            (0.44, 0.82, -15),
            (0.32, 0.08, -50),
            (0.66, 0.10, 30)
        ]

        for (index, spot) in spots.enumerated() {
            let randomX = spot.x + CGFloat.random(in: -0.04...0.04)
            let randomY = spot.y + CGFloat.random(in: -0.04...0.04)
            let size = CGFloat.random(in: 50...100)
            let opacity = Double.random(in: 0.20...0.35)
            let angle = Angle.degrees(spot.angle + Double.random(in: -30...30))

            prints.append(PawPrintItem(
                id: index,
                xRatio: min(max(randomX, 0.06), 0.94),
                yRatio: min(max(randomY, 0.06), 0.94),
                size: size,
                angle: angle,
                opacity: opacity
            ))
        }

        return prints
    }
}

// MARK: - 4. 글로벌 단축키 녹음 행 (HotkeyRecorderRow)
private struct HotkeyRecorderRow: View {
    let label: String
    let action: GlobalHotkeyAction
    @ObservedObject var settings: AppSettings

    @State private var isRecording: Bool = false
    @State private var keyMonitor: Any?

    var body: some View {
        let currentCombo = settings.hotkey(for: action)
        let lang = settings.language

        LabeledContent(label) {
            HStack(spacing: 6) {
                Button(action: {
                    if isRecording {
                        stopRecording()
                    } else {
                        startRecording()
                    }
                }) {
                    Text(buttonTitle(currentCombo: currentCombo, lang: lang))
                        .font(.system(size: 11, weight: isRecording ? .semibold : .medium, design: currentCombo != nil && !isRecording ? .monospaced : .default))
                        .foregroundStyle(isRecording ? Color.accentColor : (currentCombo != nil ? Color.primary : Color.secondary))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(isRecording ? Color.accentColor.opacity(0.12) : Color(nsColor: .controlBackgroundColor))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(isRecording ? Color.accentColor : Color.primary.opacity(0.15), lineWidth: 1)
                                )
                        )
                }
                .buttonStyle(.plain)

                if currentCombo != nil && !isRecording {
                    Button(action: {
                        settings.setHotkey(nil, for: action)
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help(L10n.tr(.hotkeyClearHelp, lang: lang))
                    .accessibilityLabel(L10n.tr(.hotkeyClearHelp, lang: lang))
                }

                Spacer()
            }
        }
        .onDisappear {
            stopRecording()
        }
    }

    private func buttonTitle(currentCombo: GlobalHotkeyCombo?, lang: AppLanguage) -> String {
        if isRecording {
            return L10n.tr(.hotkeyRecording, lang: lang)
        }
        if let currentCombo {
            return currentCombo.displayString
        }
        return L10n.tr(.hotkeyNotSet, lang: lang)
    }

    private func startRecording() {
        stopRecording()
        isRecording = true
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            // Esc(keyCode 53) 누르면 녹음 취소
            if event.keyCode == 53 {
                stopRecording()
                return nil
            }
            let modifiers = GlobalHotkeyCombo.carbonModifiers(from: event.modifierFlags)
            let combo = GlobalHotkeyCombo(keyCode: UInt32(event.keyCode), carbonModifiers: modifiers)
            if combo.hasValidModifier {
                settings.setHotkey(combo, for: action)
                stopRecording()
                return nil
            }
            return nil
        }
    }

    private func stopRecording() {
        isRecording = false
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }
}
