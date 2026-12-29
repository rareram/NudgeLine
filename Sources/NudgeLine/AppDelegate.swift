// 앱 라이프사이클, 메뉴바 상태 아이템, 멀티 디스플레이 오버레이 패널 관리
import AppKit
import SwiftUI
import Combine
import Darwin

public final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private var overlayPanels: [OverlayPanel] = []
    private var statusItem: NSStatusItem?
    private var statusMenu: NSMenu?
    private var miniCalendarPopover: NSPopover?
    private var popoverDismissMonitor: Any?
    private var cancellables = Set<AnyCancellable>()
    private var globalMouseMonitor: Any?
    private var localMouseMonitor: Any?
    private var presentationCheckTimer: Timer?

    private let settings = AppSettings.shared
    private let calendarService = CalendarService.shared
    private let reminderService = ReminderService.shared

    // MARK: - 1. 앱 라이프사이클 (Application Lifecycle)
    public func applicationDidFinishLaunching(_ notification: Notification) {
        // 런치패드/Spotlight 노출 및 실행 후 Dock 아이콘 숨김 (.accessory)
        NSApp.setActivationPolicy(.accessory)
        // 메뉴바 상주 앱이 유휴 상태 자동 종료 대상으로 정리되지 않도록 선언
        ProcessInfo.processInfo.disableAutomaticTermination("Menu bar timeline agent")
        ProcessInfo.processInfo.disableSuddenTermination()

        setupStatusItem()
        setupOverlayPanels()
        observeDataChanges()

        startGlobalMouseTracking()
        startPresentationTracking()
        scheduleBurstChecks()
        setupGlobalHotkeys()
        syncCurrentFocusFilter()

        let shouldShowOnboarding = OnboardingLaunchPolicy.shouldShowOnboarding(
            hasLaunchedBefore: UserDefaults.standard.bool(forKey: OnboardingLaunchPolicy.hasLaunchedBeforeKey)
        )

        // 캘린더 접근 권한 확인 및 초기 1회 즉시 데이터 로드
        // 최초 실행 온보딩이 예정된 경우, 1단계 안내 후 사용자가 직접 허용하도록 시스템 팝업을 지연합니다.
        if calendarService.isAuthorized() {
            calendarService.loadCalendars()
            calendarService.fetchEvents(settings: settings)
        } else if !shouldShowOnboarding {
            calendarService.requestAccess()
        }

        // 미리알림 설정 활성화 시 초기 권한 상태 확인 및 데이터 로드
        if settings.enableReminders {
            reminderService.checkAuthorizationStatus()
            if reminderService.isAuthorized() {
                reminderService.loadReminderLists()
                reminderService.fetchReminders()
            }
        }

        // 백그라운드에서 최신 릴리스 존재 여부를 조용히 확인합니다.
        checkLatestReleaseSilently()

        // 최초 실행(또는 --onboarding 인자 전달 시) 3단계 시작 가이드를 열어줍니다.
        if shouldShowOnboarding {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                OnboardingWindowController.shared.show(resetStep: true)
            }
        }
    }

    // AppIntents 백그라운드 조회(linkd) 후 유휴 유예 만료로 전달되는 자동 Quit AppleEvent만 선별 차단
    public func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if let event = NSAppleEventManager.shared().currentAppleEvent {
            // 시스템 로그아웃·재시동·종료 요청은 즉시 허용
            if event.attributeDescriptor(forKeyword: AEKeyword(kAEQuitReason)) != nil {
                return .terminateNow
            }
            if let senderPID = event.attributeDescriptor(forKeyword: AEKeyword(keySenderPIDAttr))?.int32Value,
               senderPID > 0,
               Self.processName(for: pid_t(senderPID)) == "linkd" {
                return .terminateCancel
            }
        }
        return .terminateNow
    }

    private static func processName(for pid: pid_t) -> String? {
        var buffer = [CChar](repeating: 0, count: 256)
        let length = proc_name(pid, &buffer, UInt32(buffer.count))
        guard length > 0 else { return nil }
        let bytes = buffer.prefix(Int(length)).map { UInt8(bitPattern: $0) }
        return String(decoding: bytes, as: UTF8.self)
    }

    public func applicationWillTerminate(_ notification: Notification) {
        GlobalHotkeyService.shared.unregisterAll()
        stopPopoverDismissMonitor()
        stopGlobalMouseTracking()
        stopPresentationTracking()
        overlayPanels.forEach { $0.cleanup() }
    }

    // nudgeline:// URL Scheme 및 Finder .nudgepet 더블클릭 수신 라우팅
    public func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            if url.isFileURL && url.pathExtension.lowercased() == NudgePetPackage.fileExtension {
                openNudgePetImporter(with: url)
                continue
            }
            guard settings.enableURLScheme, let route = NudgeLineURLRoute.parse(url) else { continue }
            handleURLRoute(route)
        }
    }

    private func openNudgePetImporter(with fileURL: URL) {
        CustomPetService.shared.pendingImportFileURL = fileURL
        SettingsWindowController.shared.tabManager.selectedTab = .appearance
        openSettings()
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .openNudgePetFile, object: fileURL)
        }
    }

    private func setupGlobalHotkeys() {
        GlobalHotkeyService.shared.onAction = { [weak self] action in
            self?.handleHotkeyAction(action)
        }
        GlobalHotkeyService.shared.registerAll(from: settings)
        NudgeLineShortcuts.updateAppShortcutParameters()

        NotificationCenter.default.publisher(for: .openMiniCalendarFromIntent)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.toggleMiniCalendarFromAction()
            }
            .store(in: &cancellables)
    }

    private func syncCurrentFocusFilter() {
        Task { @MainActor in
            if let current = try? await NudgeLineFocusFilter.current {
                AppSettings.shared.applyFocusFilter(
                    hideTimelineBar: current.hideTimelineBar,
                    hidePet: current.hidePet
                )
            }
        }
    }

    private func handleHotkeyAction(_ action: GlobalHotkeyAction) {
        switch action {
        case .toggleMiniCalendar:
            toggleMiniCalendarFromAction()
        case .togglePetSnooze:
            settings.togglePetSnooze()
        case .refreshSchedule:
            refreshAction()
        }
    }

    private func handleURLRoute(_ route: NudgeLineURLRoute) {
        switch route {
        case .refresh:
            refreshAction()
        case .togglePet:
            settings.isPetEnabled.toggle()
        case .snooze:
            settings.togglePetSnooze()
        case .calendar:
            toggleMiniCalendarFromAction()
        case .settings:
            openSettings()
        case .onboarding:
            OnboardingWindowController.shared.show(resetStep: true)
        case .selectPet(let query):
            Task { @MainActor in
                NudgeLinePetEntity.selectPet(matching: query, settings: self.settings)
            }
        }
    }

    private func toggleMiniCalendarFromAction() {
        guard let button = statusItem?.button else { return }
        toggleMiniCalendarPopover(relativeTo: button)
    }
}

// MARK: - 2. 메뉴바 상태 아이템 구성 (Status Item & Menu)
extension AppDelegate {
    private func setupStatusItem() {
        if statusItem == nil {
            statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        }
        guard let button = statusItem?.button else { return }

        #if !APP_STORE
        let hasUpdate: Bool
        let updateVersion: String?
        if case .remoteAvailable(let version, _, _, _) = UpdateService.shared.updateState {
            hasUpdate = true
            updateVersion = version
        } else {
            hasUpdate = false
            updateVersion = nil
        }
        #else
        let hasUpdate = false
        let updateVersion: String? = nil
        #endif

        let hasSpecialBadge = !hasUpdate && settings.isSpecialLanguageAvailable()
        if let img = createStatusItemImage(hasUpdate: hasUpdate, hasSpecialBadge: hasSpecialBadge) {
            button.image = img
            button.title = ""
        } else {
            button.image = nil
            button.title = "NudgeLine"
        }

        if let version = updateVersion {
            button.toolTip = (settings.isDevBuild ? "NudgeLine (Dev)" : "NudgeLine") + " - \(L10n.tr(.newVersionAvailable(version), lang: settings.language))"
        } else {
            button.toolTip = settings.isDevBuild ? "NudgeLine (Dev)" : "NudgeLine"
        }

        let menu = NSMenu()

        // 1. 환경설정
        let prefsItem = NSMenuItem(title: L10n.tr(.settings, lang: settings.language), action: #selector(openSettings), keyEquivalent: ",")
        menu.addItem(prefsItem)

        // 2. 새로 고침
        let refreshItem = NSMenuItem(title: L10n.tr(.refresh, lang: settings.language), action: #selector(refreshAction), keyEquivalent: "r")
        menu.addItem(refreshItem)

        #if !APP_STORE
        menu.addItem(NSMenuItem.separator())

        // 3. 업데이트 섹션
        if case .remoteAvailable(let version, _, _, _) = UpdateService.shared.updateState {
            let updateTitle = L10n.tr(.newVersionAvailableMenu(version), lang: settings.language)
            let updateItem = NSMenuItem(title: updateTitle, action: #selector(handleUpdateAction), keyEquivalent: "")
            menu.addItem(updateItem)
        } else {
            // 평상시: 업데이트 확인
            let checkUpdateItem = NSMenuItem(title: L10n.tr(.checkForUpdates, lang: settings.language), action: #selector(checkForUpdatesAction), keyEquivalent: "")
            menu.addItem(checkUpdateItem)
        }
        #endif

        menu.addItem(NSMenuItem.separator())

        // 4. 앱 정보
        let aboutTitle = L10n.tr(.aboutApp, lang: settings.language)
        let aboutItem = NSMenuItem(title: aboutTitle, action: #selector(openAboutPanel), keyEquivalent: "")
        menu.addItem(aboutItem)

        // 5. 종료
        let quitItem = NSMenuItem(title: L10n.tr(.quit, lang: settings.language), action: #selector(quitApp), keyEquivalent: "q")
        menu.addItem(quitItem)

        // 왼클릭은 미니 달력 팝오버, 우클릭(Ctrl+클릭)은 기존 컨텍스트 메뉴로 분리
        self.statusMenu = menu
        statusItem?.menu = nil
        button.target = self
        button.action = #selector(handleStatusItemClick(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    @objc private func handleStatusItemClick(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        let isRightClick = event?.type == .rightMouseUp || (event?.modifierFlags.contains(.control) == true)

        if isRightClick {
            closeMiniCalendarPopover()
            guard let menu = statusMenu else { return }
            // deprecated된 popUpMenu 대신 일시 할당·해제로 우클릭 메뉴 표시 후 왼클릭 액션 유지
            statusItem?.menu = menu
            sender.performClick(nil)
            statusItem?.menu = nil
            return
        }

        toggleMiniCalendarPopover(relativeTo: sender)
    }

    private func toggleMiniCalendarPopover(relativeTo button: NSStatusBarButton) {
        if let popover = miniCalendarPopover, popover.isShown {
            closeMiniCalendarPopover()
            return
        }

        let popover = miniCalendarPopover ?? makeMiniCalendarPopover()
        miniCalendarPopover = popover
        applyMiniCalendarAppearance(to: popover)
        TimelineDatePreviewStore.shared.setCalendarPopoverOpen(true, settings: settings)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        NSApp.activate(ignoringOtherApps: true)
        popover.contentViewController?.view.window?.makeKey()
        startPopoverDismissMonitor()
    }

    private func makeMiniCalendarPopover() -> NSPopover {
        let popover = NSPopover()
        popover.behavior = .transient
        popover.animates = true
        popover.delegate = self
        applyMiniCalendarAppearance(to: popover)

        let view = MiniCalendarPopoverView(
            settings: settings,
            previewStore: TimelineDatePreviewStore.shared,
            onOpenSettings: { [weak self] in
                self?.openSettings()
            },
            onOpenUpdate: { [weak self] in
                #if !APP_STORE
                self?.handleUpdateAction()
                #endif
            },
            onClose: { [weak self] in
                self?.closeMiniCalendarPopover()
            }
        )
        popover.contentViewController = NSHostingController(rootView: view)
        return popover
    }

    private func closeMiniCalendarPopover() {
        miniCalendarPopover?.performClose(nil)
    }

    // 액션 카드 테마 설정(자동/다크/라이트)과 미니 달력 팝오버 외관 동기화
    private func applyMiniCalendarAppearance(to popover: NSPopover?) {
        guard let popover = popover else { return }
        switch settings.eventCardTheme {
        case .adaptive:
            popover.appearance = nil
        case .dark:
            popover.appearance = NSAppearance(named: .darkAqua)
        case .light:
            popover.appearance = NSAppearance(named: .aqua)
        }
    }

    public func popoverDidClose(_ notification: Notification) {
        stopPopoverDismissMonitor()
        TimelineDatePreviewStore.shared.setCalendarPopoverOpen(false, settings: settings)
    }

    // .accessory 비활성 상태에서도 외부 앱 클릭 시 미니 달력 팝오버가 즉시 닫히도록 열림 구간 한정 감시
    private func startPopoverDismissMonitor() {
        stopPopoverDismissMonitor()
        popoverDismissMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            DispatchQueue.main.async {
                self?.closeMiniCalendarPopover()
            }
        }
    }

    private func stopPopoverDismissMonitor() {
        if let monitor = popoverDismissMonitor {
            NSEvent.removeMonitor(monitor)
            popoverDismissMonitor = nil
        }
    }

    // MARK: - 메뉴바 상태 아이콘 생성 (새 버전 감지 시 우상단 파란색 다이아몬드 뱃지 합성)
    private func createStatusItemImage(hasUpdate: Bool, hasSpecialBadge: Bool = false) -> NSImage? {
        let baseConfig = NSImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        guard let baseSymbol = NSImage(systemSymbolName: "calendar.day.timeline.leading", accessibilityDescription: "NudgeLine")?.withSymbolConfiguration(baseConfig) else {
            return nil
        }

        guard hasUpdate || hasSpecialBadge else {
            baseSymbol.isTemplate = true
            return baseSymbol
        }

        let symbolSize = baseSymbol.size
        let canvasSize = NSSize(width: ceil(symbolSize.width), height: 18.0)

        let composite = NSImage(size: canvasSize, flipped: false) { _ in
            let isDarkMenu = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let symbolColor: NSColor = isDarkMenu ? .white : NSColor(white: 0.12, alpha: 1.0)
            let tintedConfig = baseConfig.applying(NSImage.SymbolConfiguration(paletteColors: [symbolColor]))
            let tintedSymbol = NSImage(systemSymbolName: "calendar.day.timeline.leading", accessibilityDescription: "NudgeLine")?.withSymbolConfiguration(tintedConfig) ?? baseSymbol

            let symbolRect = NSRect(
                x: round((canvasSize.width - symbolSize.width) / 2.0),
                y: round((canvasSize.height - symbolSize.height) / 2.0),
                width: symbolSize.width,
                height: symbolSize.height
            )
            tintedSymbol.draw(in: symbolRect, from: .zero, operation: .sourceOver, fraction: 1.0)

            if hasUpdate {
                let diamondRadius: CGFloat = 4.0
                let centerX = canvasSize.width - diamondRadius - 1.0
                let centerY = canvasSize.height - diamondRadius - 1.0

                let diamondPath = NSBezierPath()
                diamondPath.move(to: NSPoint(x: centerX, y: centerY + diamondRadius))
                diamondPath.line(to: NSPoint(x: centerX + diamondRadius, y: centerY))
                diamondPath.line(to: NSPoint(x: centerX, y: centerY - diamondRadius))
                diamondPath.line(to: NSPoint(x: centerX - diamondRadius, y: centerY))
                diamondPath.close()

                if let ctx = NSGraphicsContext.current {
                    ctx.saveGraphicsState()
                    ctx.compositingOperation = .clear
                    diamondPath.lineWidth = 3.2
                    diamondPath.stroke()
                    ctx.restoreGraphicsState()
                }

                let vibrantBlue = NSColor(displayP3Red: 0.12, green: 0.68, blue: 1.0, alpha: 1.0)
                vibrantBlue.setFill()
                diamondPath.fill()

                NSColor.white.setStroke()
                diamondPath.lineWidth = 1.3
                diamondPath.stroke()
            } else {
                let ringDiameter: CGFloat = 7.4
                let ringRect = NSRect(
                    x: canvasSize.width - ringDiameter - 1.5,
                    y: canvasSize.height - ringDiameter - 1.5,
                    width: ringDiameter,
                    height: ringDiameter
                )
                let ringPath = NSBezierPath(ovalIn: ringRect)

                if let ctx = NSGraphicsContext.current {
                    ctx.saveGraphicsState()
                    ctx.compositingOperation = .clear
                    ringPath.lineWidth = 3.4
                    ringPath.stroke()
                    ctx.restoreGraphicsState()
                }

                NSColor(displayP3Red: 0.56, green: 0.36, blue: 0.04, alpha: 0.95).setStroke()
                ringPath.lineWidth = 2.6
                ringPath.stroke()

                NSColor(displayP3Red: 0.99, green: 0.80, blue: 0.20, alpha: 1.0).setStroke()
                ringPath.lineWidth = 1.7
                ringPath.stroke()

                let highlightPath = NSBezierPath()
                highlightPath.appendArc(
                    withCenter: NSPoint(x: ringRect.midX, y: ringRect.midY),
                    radius: ringDiameter / 2.0,
                    startAngle: 40.0,
                    endAngle: 145.0,
                    clockwise: false
                )
                NSColor(displayP3Red: 1.0, green: 0.96, blue: 0.72, alpha: 0.92).setStroke()
                highlightPath.lineWidth = 0.7
                highlightPath.lineCapStyle = .round
                highlightPath.stroke()
            }

            return true
        }

        composite.isTemplate = false
        return composite
    }
}

// MARK: - 3. 오버레이 패널 윈도우 관리 (Overlay Panels Setup)
extension AppDelegate {
    private func setupOverlayPanels() {
        overlayPanels.forEach { panel in
            panel.cleanup()
            panel.orderOut(nil)
            panel.close()
        }
        overlayPanels.removeAll()

        let allScreens = settings.showOnAllScreens
            ? NSScreen.screens
            : [NSScreen.main ?? NSScreen.screens.first].compactMap { $0 }
        let validScreens = allScreens.filter { $0.frame.width > 100 && $0.frame.height > 100 }

        for screen in validScreens {
            let panel = OverlayPanel(screen: screen, settings: settings)
            panel.orderFrontRegardless()
            overlayPanels.append(panel)
        }

        // 패널 생성 직후 마우스 호버 상태 및 전체화면 은폐 즉시 동기화
        dispatchMouseMoved()
        scheduleBurstChecks()
    }
}

// MARK: - 4. 시스템/디스플레이 변경 감시 (Combine Observers)
extension AppDelegate {
    private func observeDataChanges() {
        // 다중 디스플레이 표시 여부 변경 감지
        settings.$showOnAllScreens
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.setupOverlayPanels()
            }
            .store(in: &cancellables)

        // 디스플레이 연결/해제 및 해상도 변경 알림 수신
        NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.setupOverlayPanels()
            }
            .store(in: &cancellables)

        // 전체화면 은폐 옵션 변경 즉시 반영
        settings.$hideOnFullScreen
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.scheduleBurstChecks()
            }
            .store(in: &cancellables)

        // 스페이스 및 활성 앱 전환 시 전체화면 은폐 감지
        let wsCenter = NSWorkspace.shared.notificationCenter
        Publishers.Merge(
            wsCenter.publisher(for: NSWorkspace.activeSpaceDidChangeNotification),
            wsCenter.publisher(for: NSWorkspace.didActivateApplicationNotification)
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.scheduleBurstChecks()
        }
        .store(in: &cancellables)

        // 절전 진입 시 모니터링 중단으로 이벤트 소모 차단
        Publishers.Merge(
            wsCenter.publisher(for: NSWorkspace.willSleepNotification),
            wsCenter.publisher(for: NSWorkspace.screensDidSleepNotification)
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.stopGlobalMouseTracking()
            self?.stopPresentationTracking()
        }
        .store(in: &cancellables)

        // 절전 해제 시 모니터링 복구 및 화면 상태 재검사
        Publishers.Merge(
            wsCenter.publisher(for: NSWorkspace.didWakeNotification),
            wsCenter.publisher(for: NSWorkspace.screensDidWakeNotification)
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.startGlobalMouseTracking()
            self?.startPresentationTracking()
            self?.scheduleBurstChecks()
        }
        .store(in: &cancellables)

        // 다국어 설정 변경 시 메뉴 항목 재생성
        settings.$language
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.setupStatusItem()
            }
            .store(in: &cancellables)

        Publishers.Merge4(
            settings.$hasSpecialCalendarKeyword.removeDuplicates().map { _ in () },
            settings.$hasSpecialReminderKeyword.removeDuplicates().map { _ in () },
            settings.$isSpecialSessionDismissedTonight.removeDuplicates().map { _ in () },
            settings.$specialBoundaryTick.removeDuplicates().map { _ in () }
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.setupStatusItem()
        }
        .store(in: &cancellables)

        // 액션 카드 테마 변경 시 미니 달력 팝오버 외관 즉시 반영
        settings.$eventCardTheme
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.applyMiniCalendarAppearance(to: self?.miniCalendarPopover)
            }
            .store(in: &cancellables)

        #if !APP_STORE
        // 업데이트 상태 변경 시 메뉴바 상태 항목 실시간 갱신
        UpdateService.shared.$updateState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.setupStatusItem()
            }
            .store(in: &cancellables)

        // 절전 모드 복귀 시 백그라운드 릴리스 검사
        NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didWakeNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.checkLatestReleaseSilently()
            }
            .store(in: &cancellables)

        // 24시간(86400초) 주기 백그라운드 릴리스 검사
        Timer.publish(every: 86400, on: .main, in: .default)
            .autoconnect()
            .sink { [weak self] _ in
                self?.checkLatestReleaseSilently()
            }
            .store(in: &cancellables)
        #endif
    }
}

// MARK: - 5. 메뉴바 및 단축키 액션 핸들러 (Actions)
extension AppDelegate {
    // 원격 캘린더 및 미리알림 동기화 신호 전송 및 로컬 일정 즉시 새로고침
    @objc public func refreshAction() {
        CalendarService.shared.refreshSources()
        CalendarService.shared.loadCalendars()
        CalendarService.shared.fetchEvents()
        if settings.enableReminders {
            ReminderService.shared.refreshSources()
            ReminderService.shared.loadReminderLists()
            ReminderService.shared.fetchReminders()
        }
    }

    // 환경설정 단일 윈도우 인스턴스 오픈
    @objc public func openSettings() {
        SettingsWindowController.shared.showSettings()
    }

    // 앱 정보(About) 윈도우 표시
    @objc public func openAboutPanel() {
        AboutWindowController.shared.show()
    }

    #if !APP_STORE
    // 새 버전 릴리스 웹페이지 오픈 또는 인앱 다운로드 실행
    @objc public func handleUpdateAction() {
        if case .remoteAvailable(let version, let url, let zipURL, let notes) = UpdateService.shared.updateState {
            let release = UpdateService.ReleaseInfo(version: version, url: url, zipURL: zipURL, releaseNotes: notes)
            if release.zipURL != nil {
                let alert = NSAlert()
                alert.messageText = "NudgeLine"
                let newVersionMsg = L10n.tr(.newVersionAvailable(release.version), lang: settings.language)

                var details = ""
                if let rawNotes = release.releaseNotes, !rawNotes.isEmpty {
                    details = UpdateService.localizedReleaseNotes(rawNotes, isKorean: settings.language.isKorean)
                }

                if details.isEmpty {
                    alert.informativeText = newVersionMsg
                } else {
                    alert.informativeText = "\(newVersionMsg)\n\n\(details)"
                }

                alert.alertStyle = .informational
                alert.addButton(withTitle: L10n.tr(.updateNowInApp, lang: settings.language))
                alert.addButton(withTitle: L10n.tr(.viewRelease, lang: settings.language))
                alert.addButton(withTitle: L10n.tr(.cancelButton, lang: settings.language))

                let resp = alert.runModal()
                if resp == .alertFirstButtonReturn {
                    UpdateService.shared.startInAppDownload(release: release)
                } else if resp == .alertSecondButtonReturn {
                    NSWorkspace.shared.open(release.url)
                }
            } else {
                NSWorkspace.shared.open(release.url)
            }
        } else {
            NSWorkspace.shared.open(UpdateService.releasesURL)
        }
    }

    // 수동 업데이트 확인 액션
    @objc public func checkForUpdatesAction() {
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1"
        let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "60"

        UpdateService.shared.fetchLatestRelease { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let release):
                if UpdateService.isNewerVersion(latest: release.version, current: appVersion, currentBuild: buildNumber) {
                    self.setupStatusItem()
                    self.handleUpdateAction()
                } else {
                    self.setupStatusItem()
                    let alert = NSAlert()
                    alert.messageText = "NudgeLine"
                    alert.informativeText = "\(L10n.tr(.upToDate, lang: self.settings.language))\n(Version \(appVersion), Build \(buildNumber))"
                    alert.alertStyle = .informational
                    alert.addButton(withTitle: L10n.tr(.okButton, lang: self.settings.language))
                    alert.runModal()
                }
            case .failure:
                let alert = NSAlert()
                alert.messageText = "NudgeLine"
                alert.informativeText = L10n.tr(.checkUpdateFailed, lang: self.settings.language)
                alert.alertStyle = .warning
                alert.addButton(withTitle: L10n.tr(.okButton, lang: self.settings.language))
                alert.runModal()
            }
        }
    }
    #endif

    // 앱을 종료하고 0.3초 뒤 새 프로세스로 다시 실행합니다.
    @objc public func restartApp() {
        UpdateService.shared.restartApp()
    }

    @objc public func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}

// MARK: - 6. 백그라운드 릴리스 업데이트 검사
extension AppDelegate {
    private func checkLatestReleaseSilently() {
        #if !APP_STORE
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1"
        let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "60"

        UpdateService.shared.fetchLatestRelease { [weak self] result in
            guard let self = self, case .success(let release) = result else { return }
            if UpdateService.isNewerVersion(latest: release.version, current: appVersion, currentBuild: buildNumber) {
                self.setupStatusItem()
            }
        }
        #endif
    }
}

// MARK: - 7. 중앙 마우스 트래킹 및 전체화면 감지
extension AppDelegate {
    // 전역 및 로컬 마우스 이벤트 감시 등록
    private func startGlobalMouseTracking() {
        stopGlobalMouseTracking()
        let mask: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .leftMouseDown, .rightMouseDown]
        globalMouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] _ in
            DispatchQueue.main.async {
                self?.dispatchMouseMoved()
            }
        }
        localMouseMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            self?.dispatchMouseMoved()
            return event
        }
        dispatchMouseMoved()
    }

    // 마우스 이벤트 감시 해제
    private func stopGlobalMouseTracking() {
        if let monitor = globalMouseMonitor {
            NSEvent.removeMonitor(monitor)
            globalMouseMonitor = nil
        }
        if let monitor = localMouseMonitor {
            NSEvent.removeMonitor(monitor)
            localMouseMonitor = nil
        }
    }

    // 모든 패널에 현재 마우스 좌표 일괄 전송
    private func dispatchMouseMoved() {
        let mouseLoc = NSEvent.mouseLocation
        for panel in overlayPanels {
            panel.handleMouseMoved(at: mouseLoc)
        }
    }

    // 5초 주기 전체화면 검사 타이머 가동
    private func startPresentationTracking() {
        stopPresentationTracking()
        let timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.checkFullScreenAcrossPanels()
        }
        RunLoop.main.add(timer, forMode: .common)
        presentationCheckTimer = timer
    }

    // 전체화면 검사 타이머 해제
    private func stopPresentationTracking() {
        presentationCheckTimer?.invalidate()
        presentationCheckTimer = nil
    }

    // 스페이스 및 앱 전환 시 즉각 반영 위한 버스트 검사
    private func scheduleBurstChecks() {
        checkFullScreenAcrossPanels()
        let delays: [Double] = [0.1, 0.3, 0.5]
        for delay in delays {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.checkFullScreenAcrossPanels()
            }
        }
    }

    // 시스템 윈도우 목록 1회 조회 후 각 패널 전체화면 여부 갱신
    private func checkFullScreenAcrossPanels() {
        let currentPid = NSRunningApplication.current.processIdentifier
        guard settings.hideOnFullScreen else {
            for panel in overlayPanels {
                panel.updateFullScreenState(windowList: [], currentPid: currentPid)
            }
            return
        }

        let windowList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        for panel in overlayPanels {
            panel.updateFullScreenState(windowList: windowList, currentPid: currentPid)
        }
    }
}
