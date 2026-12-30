// 환경설정 탭 5: 일반 설정 (언어, 지도 앱, 로그인 자동 실행, 화면 공유·전체화면 숨김, 글로벌 단축키, 앱 정보)
import AppKit
import Combine
import SwiftUI

struct GeneralTab: View {
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject var settings: AppSettings
    @ObservedObject private var launchHelper = LaunchAtLoginHelper.shared
    @State private var updateStatus: UpdateCheckStatus = .idle
    @State private var logoClickCount: Int = 0
    @State private var lastLogoClickTime: Date = .distantPast
    @State private var showPawPrints: Bool = false
    @State private var logoBounce: Bool = false
    @State private var pawPrints: [PawPrintItem] = []
    @State private var isShowingDismissOverlay: Bool = false
    @State private var isDismissAppeared: Bool = false
    @State private var isDismissFalling: Bool = false
    @State private var isSpecialBadgeGlowing: Bool = false
    @StateObject private var urlSchemePanelController = URLSchemeInfoPanelController()
    @State private var urlSchemeAnchorView: NSView? = nil
    @State private var activeRecordingAction: GlobalHotkeyAction? = nil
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
            }
            .padding(.top, 4)

            // 시스템 환경설정 폼
            Form {
                Section(header: Text(L10n.tr(.systemPreferencesSection, lang: settings.language)).fontWeight(.semibold)) {
                    LabeledContent(L10n.tr(.languageLabel, lang: settings.language)) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Picker("", selection: $settings.language) {
                                    ForEach(settings.availableLanguages(on: now), id: \.self) { lang in
                                        Text(lang.title).tag(lang)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .fixedSize()

                                if settings.isSpecialLanguageAvailable(on: now) {
                                    let isNight = settings.isSpecialNightEffectActive(on: now)
                                    let badgeLabel: String = {
                                        if settings.language.isHidden {
                                            return "Cast it into the fire"
                                        }
                                        return isNight ? "Mellon" : "When the moonlight shines..."
                                    }()

                                    Button(action: {
                                        if settings.language.isHidden {
                                            handleSpecialBadgeClick()
                                        } else {
                                            settings.language = .sindarin
                                        }
                                    }) {
                                        HStack(spacing: 4) {
                                            Circle()
                                                .strokeBorder(
                                                    AppSettings.specialGoldPrimary.opacity(isNight ? 1.0 : 0.75),
                                                    lineWidth: isNight ? 2 : 1.7
                                                )
                                                .frame(width: 10, height: 10)
                                                .shadow(
                                                    color: isNight
                                                        ? (isSpecialBadgeGlowing ? AppSettings.specialGlowOrange : AppSettings.specialGoldPrimary).opacity(isSpecialBadgeGlowing ? 1.0 : 0.35)
                                                        : .clear,
                                                    radius: isNight ? (isSpecialBadgeGlowing ? 6 : 2) : 0
                                                )
                                                .scaleEffect(isNight ? (isSpecialBadgeGlowing ? 1.2 : 0.95) : 1.0)
                                            Text(badgeLabel)
                                                .font(.system(size: 10, weight: .semibold))
                                                .foregroundStyle(isNight ? AppSettings.specialGoldText : Color.secondary)
                                                .lineLimit(1)
                                        }
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(
                                            AppSettings.specialGoldPrimary.opacity(
                                                isNight ? (isSpecialBadgeGlowing ? 0.22 : 0.08) : 0.07
                                            )
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 4))
                                    }
                                    .buttonStyle(.plain)
                                    .help(settings.language.isHidden ? L10n.tr(.oneRingBadgeHelp, lang: settings.language) : "Ennyn Durin Aran Moria: pedo mellon a minno.")
                                    .animation(isNight ? .easeInOut(duration: 0.6).repeatForever(autoreverses: true) : nil, value: isSpecialBadgeGlowing)
                                    .onAppear {
                                        if isNight {
                                            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                                                isSpecialBadgeGlowing = true
                                            }
                                        }
                                    }
                                }

                                Spacer()
                            }

                            if settings.isSpecialNightEffectActive(on: now) {
                                Text("Ennyn Durin Aran Moria: pedo mellon a minno.")
                                    .font(.system(size: 10, weight: .medium, design: .serif))
                                    .italic()
                                    .foregroundStyle(AppSettings.specialGoldText.opacity(0.9))
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                            }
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

                    Toggle(isOn: $settings.enableURLScheme) {
                        HStack(spacing: 6) {
                            Text(L10n.tr(.urlSchemeEnableLabel, lang: settings.language))
                            Image(systemName: "info.circle")
                                .font(.system(size: 12))
                                .foregroundStyle(urlSchemePanelController.isVisible ? .primary : .secondary)
                                .padding(.horizontal, 2)
                                .contentShape(Rectangle())
                                .background(URLSchemeAnchorReader(anchorView: $urlSchemeAnchorView))
                                .onHover { hovering in
                                    urlSchemePanelController.setTriggerHovering(
                                        hovering,
                                        anchorView: urlSchemeAnchorView,
                                        language: settings.language,
                                        isDarkTheme: colorScheme == .dark
                                    )
                                }
                                .onTapGesture {
                                    urlSchemePanelController.toggle(
                                        anchorView: urlSchemeAnchorView,
                                        language: settings.language,
                                        isDarkTheme: colorScheme == .dark
                                    )
                                }
                        }
                    }
                }

                Divider().opacity(0.4).padding(.vertical, 4)

                Section(header: Text(L10n.tr(.hotkeysSectionTitle, lang: settings.language)).fontWeight(.semibold)) {
                    HotkeyRecorderRow(
                        label: L10n.tr(.hotkeyMiniCalendarLabel, lang: settings.language),
                        action: .toggleMiniCalendar,
                        settings: settings,
                        activeRecordingAction: $activeRecordingAction
                    )
                    HotkeyRecorderRow(
                        label: L10n.tr(.hotkeyPetSnoozeLabel, lang: settings.language),
                        action: .togglePetSnooze,
                        settings: settings,
                        activeRecordingAction: $activeRecordingAction
                    )
                    HotkeyRecorderRow(
                        label: L10n.tr(.hotkeyRefreshLabel, lang: settings.language),
                        action: .refreshSchedule,
                        settings: settings,
                        activeRecordingAction: $activeRecordingAction
                    )
                }
            }
            .formStyle(.columns)
            .padding(.horizontal, 16)
            .padding(.vertical, 4)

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
        .overlay {
            if isShowingDismissOverlay {
                ZStack {
                    RadialGradient(
                        colors: [
                            AppSettings.specialGlowOrange.opacity(isDismissFalling ? 0.0 : (isDismissAppeared ? 0.28 : 0.0)),
                            AppSettings.specialGoldPrimary.opacity(isDismissFalling ? 0.0 : (isDismissAppeared ? 0.10 : 0.0)),
                            Color.clear
                        ],
                        center: .bottom,
                        startRadius: 10,
                        endRadius: 210
                    )

                    VStack(spacing: 6) {
                        Circle()
                            .strokeBorder(AppSettings.specialGoldPrimary, lineWidth: 3)
                            .frame(width: 26, height: 26)
                            .shadow(color: AppSettings.specialGlowOrange.opacity(0.85), radius: 8)

                        Text("My Precious! Oh my Precious!")
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .italic()
                            .foregroundStyle(AppSettings.specialGoldText)
                            .shadow(color: Color.black.opacity(0.45), radius: 4, y: 1)
                            .shadow(color: AppSettings.specialGlowOrange.opacity(0.55), radius: 8)

                        Text("Gollum...")
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .italic()
                            .foregroundStyle(AppSettings.specialGoldText.opacity(0.85))
                            .shadow(color: Color.black.opacity(0.40), radius: 3, y: 1)
                    }
                    .offset(y: isDismissFalling ? 115 : 0)
                    .scaleEffect(isDismissFalling ? 0.42 : (isDismissAppeared ? 1.0 : 0.90))
                    .opacity(isDismissFalling ? 0.0 : (isDismissAppeared ? 1.0 : 0.0))
                    .blur(radius: isDismissFalling ? 5.0 : 0.0)
                }
                .allowsHitTesting(false)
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
        .onDisappear {
            urlSchemePanelController.hideImmediately()
        }
    }
}

// MARK: - 2. URL 스킴 정보 리퀴드 글래스 패널 (URL Scheme Info Glass Panel)
private struct URLSchemeAnchorReader: NSViewRepresentable {
    @Binding var anchorView: NSView?

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if anchorView !== view {
                anchorView = view
            }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        if anchorView !== nsView {
            DispatchQueue.main.async {
                anchorView = nsView
            }
        }
    }
}

@MainActor
private final class URLSchemeInfoPanelController: ObservableObject {
    @Published private(set) var isVisible: Bool = false

    private var panel: NSPanel?
    private weak var attachedParentWindow: NSWindow?
    private var isHoveringTrigger: Bool = false
    private var isHoveringPanel: Bool = false
    private var closeWorkItem: DispatchWorkItem?

    func setTriggerHovering(_ hovering: Bool, anchorView: NSView?, language: AppLanguage, isDarkTheme: Bool) {
        isHoveringTrigger = hovering
        if hovering {
            closeWorkItem?.cancel()
            show(anchorView: anchorView, language: language, isDarkTheme: isDarkTheme)
        } else {
            scheduleCloseIfNeeded()
        }
    }

    func toggle(anchorView: NSView?, language: AppLanguage, isDarkTheme: Bool) {
        if isVisible {
            hideImmediately()
        } else {
            closeWorkItem?.cancel()
            show(anchorView: anchorView, language: language, isDarkTheme: isDarkTheme)
        }
    }

    private func setPanelHovering(_ hovering: Bool) {
        isHoveringPanel = hovering
        if hovering {
            closeWorkItem?.cancel()
        } else {
            scheduleCloseIfNeeded()
        }
    }

    private func scheduleCloseIfNeeded() {
        closeWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self, !self.isHoveringTrigger, !self.isHoveringPanel else { return }
            self.hideImmediately()
        }
        closeWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: workItem)
    }

    private func show(anchorView: NSView?, language: AppLanguage, isDarkTheme: Bool) {
        guard let anchorView, let parentWindow = anchorView.window else { return }

        let contentView = URLSchemeInfoPopoverView(
            language: language,
            isDarkTheme: isDarkTheme,
            onHoverChange: { [weak self] hovering in
                self?.setPanelHovering(hovering)
            }
        )
        let hostingView = NSHostingView(rootView: contentView)
        hostingView.layoutSubtreeIfNeeded()
        let targetSize = hostingView.fittingSize

        let panel = ensurePanel()
        panel.appearance = parentWindow.effectiveAppearance
        panel.contentView = hostingView
        panel.setContentSize(targetSize)

        let anchorInWindow = anchorView.convert(anchorView.bounds, to: nil)
        let anchorOnScreen = parentWindow.convertToScreen(anchorInWindow)
        let screenFrame = (parentWindow.screen ?? NSScreen.main)?.visibleFrame
            ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        var originX = anchorOnScreen.maxX + 10
        if originX + targetSize.width > screenFrame.maxX - 12 {
            originX = max(screenFrame.minX + 12, anchorOnScreen.minX - targetSize.width - 10)
        }

        var originY = anchorOnScreen.midY - targetSize.height / 2
        originY = min(max(originY, screenFrame.minY + 12), screenFrame.maxY - targetSize.height - 12)

        panel.setFrameOrigin(NSPoint(x: round(originX), y: round(originY)))

        if attachedParentWindow !== parentWindow {
            attachedParentWindow?.removeChildWindow(panel)
            parentWindow.addChildWindow(panel, ordered: .above)
            attachedParentWindow = parentWindow
        }

        panel.orderFront(nil)
        isVisible = true
    }

    func hideImmediately() {
        closeWorkItem?.cancel()
        closeWorkItem = nil
        isHoveringTrigger = false
        isHoveringPanel = false
        if let panel {
            attachedParentWindow?.removeChildWindow(panel)
            attachedParentWindow = nil
            panel.orderOut(nil)
        }
        isVisible = false
    }

    private func ensurePanel() -> NSPanel {
        if let panel {
            return panel
        }
        let panel = NSPanel(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.isReleasedWhenClosed = false
        self.panel = panel
        return panel
    }
}

// MARK: - 3. URL 스킴 정보 카드 뷰 및 업데이트 확인 모델 (URL Scheme Info View & Update Check)
private struct URLSchemeInfoPopoverView: View {
    let language: AppLanguage
    let isDarkTheme: Bool
    let onHoverChange: (Bool) -> Void
    @State private var copiedCommand: String? = nil
    @State private var hoveredCommand: String? = nil

    private var commands: [(url: String, description: String)] {
        [
            ("nudgeline://refresh", L10n.tr(.urlSchemeCmdRefresh, lang: language)),
            ("nudgeline://toggle-pet", L10n.tr(.urlSchemeCmdTogglePet, lang: language)),
            ("nudgeline://snooze", L10n.tr(.urlSchemeCmdSnooze, lang: language)),
            ("nudgeline://calendar", L10n.tr(.urlSchemeCmdCalendar, lang: language)),
            ("nudgeline://settings", L10n.tr(.urlSchemeCmdSettings, lang: language)),
            ("nudgeline://pet?name=whiteTiger", L10n.tr(.urlSchemeCmdPet, lang: language))
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(L10n.tr(.urlSchemePopoverTitle, lang: language))
                    .font(.system(size: 12.5, weight: .semibold))
                Text(L10n.tr(.urlSchemePopoverSubtitle, lang: language))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 2) {
                ForEach(commands, id: \.url) { item in
                    let isCopied = copiedCommand == item.url
                    let isHovered = hoveredCommand == item.url
                    Button(action: { copyCommand(item.url) }) {
                        HStack(spacing: 12) {
                            Text(item.url)
                                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                                .frame(width: 242, alignment: .leading)

                            Text(isCopied ? L10n.tr(.urlSchemeCopiedFeedback, lang: language) : item.description)
                                .font(.system(size: 11))
                                .foregroundStyle(isCopied ? Color.green : Color.secondary)
                                .lineLimit(1)

                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3.5)
                        .background(
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(
                                    isCopied
                                        ? Color.green.opacity(0.12)
                                        : (isHovered ? Color.primary.opacity(0.08) : Color.clear)
                                )
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .onHover { hovering in
                        if hovering {
                            hoveredCommand = item.url
                        } else if hoveredCommand == item.url {
                            hoveredCommand = nil
                        }
                    }
                }
            }

            Divider().opacity(0.45)

            HStack(spacing: 8) {
                Image(systemName: "squares.leading.rectangle")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Text(L10n.tr(.urlSchemeShortcutsNotice, lang: language))
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Button(L10n.tr(.urlSchemeOpenShortcutsButton, lang: language)) {
                    if let url = URL(string: "shortcuts://") {
                        NSWorkspace.shared.open(url)
                    }
                }
                .controlSize(.small)
            }
        }
        .padding(14)
        .frame(width: 484)
        .modifier(LiquidGlassSurface(cornerRadius: 14, isDarkTheme: isDarkTheme))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(isDarkTheme ? Color.white.opacity(0.16) : Color.black.opacity(0.10), lineWidth: 0.5)
                .allowsHitTesting(false)
        )
        .onHover { hovering in
            onHoverChange(hovering)
        }
    }

    private func copyCommand(_ command: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(command, forType: .string)
        copiedCommand = command
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            if copiedCommand == command {
                copiedCommand = nil
            }
        }
    }
}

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
        isShowingDismissOverlay = true
        isDismissAppeared = false
        isDismissFalling = false

        withAnimation(.easeOut(duration: 0.35)) {
            isDismissAppeared = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.40) {
            withAnimation(.timingCurve(0.75, 0.0, 1.0, 0.25, duration: 2.2)) {
                isDismissFalling = true
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.65) {
            isShowingDismissOverlay = false
            isDismissAppeared = false
            isDismissFalling = false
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
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject var settings: AppSettings
    @Binding var activeRecordingAction: GlobalHotkeyAction?

    @State private var keyMonitor: Any?

    private var isRecording: Bool {
        activeRecordingAction == action
    }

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
        .onChange(of: activeRecordingAction) { _, newAction in
            if newAction != action {
                removeKeyMonitor()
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
        removeKeyMonitor()
        activeRecordingAction = action
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard activeRecordingAction == action else { return event }
            // Esc(keyCode 53) 누르면 녹음 취소
            if event.keyCode == 53 {
                stopRecording()
                return nil
            }
            let modifiers = GlobalHotkeyCombo.carbonModifiers(from: event.modifierFlags)
            let combo = GlobalHotkeyCombo(keyCode: UInt32(event.keyCode), carbonModifiers: modifiers)
            if combo.isValidForGlobalRegistration {
                settings.setHotkey(combo, for: action)
                stopRecording()
                return nil
            }
            // 시스템 예약 단축키(⌘Q, ⌘W 등)는 저장하지 않고 녹음 종료 후 시스템에 전달
            if combo.isSystemReserved {
                stopRecording()
                return event
            }
            return event
        }
    }

    private func stopRecording() {
        if activeRecordingAction == action {
            activeRecordingAction = nil
        }
        removeKeyMonitor()
    }

    private func removeKeyMonitor() {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }
}
