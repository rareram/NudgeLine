// 화면 가장자리 상주 플로팅 NSPanel 및 마우스 무간섭 패스스루 제어
import AppKit
import SwiftUI
import Combine

// MARK: - 1. 다중 디스플레이 격리 상태 모델 (OverlayPanelState)
public final class OverlayPanelState: ObservableObject {
    @Published public var isPetProximityHovered: Bool = false
    @Published public var isOccludedByFullScreen: Bool = false
    @Published public var isSpeechBubbleActive: Bool = false
    @Published public var speechBubbleDismissSignal: Int = 0
    public init() {}
}

// MARK: - 2. 화면 가장자리 플로팅 패널 본체 (OverlayPanel)
public final class OverlayPanel: NSPanel {
    private let targetScreen: NSScreen
    private let settings: AppSettings
    public let panelState = OverlayPanelState()
    private var cancellables = Set<AnyCancellable>()
    private var lastMouseLoc: NSPoint = .zero

    public init(screen: NSScreen, settings: AppSettings) {
        self.targetScreen = screen
        self.settings = settings

        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        self.level = .floating
        self.collectionBehavior = settings.hideOnFullScreen ? [.canJoinAllSpaces, .stationary, .ignoresCycle] : [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        self.sharingType = settings.hideOnScreenShare ? .none : .readOnly
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = false
        self.ignoresMouseEvents = false
        self.acceptsMouseMovedEvents = true

        let rootView = TimelineBarView(
            settings: settings,
            calendarService: CalendarService.shared,
            panelState: panelState
        )
        let hostingView = EdgePassthroughHostingView(rootView: rootView, settings: settings)
        self.contentView = hostingView

        updateFrame()
        observeNotifications()
    }

    deinit {
        cleanup()
    }

    // 패널 파기 시 리소스 명시적 정리
    public func cleanup() {
        cancellables.removeAll()
    }
}

// MARK: - 3. 모니터 기준 프레임 배치 연산 (Layout & Frame)
extension OverlayPanel {
    // 대상 디스플레이 기준 패널 프레임 크기 및 위치 재계산
    public func updateFrame() {
        let screen = targetScreen
        let visibleFrame = screen.visibleFrame
        let fullFrame = screen.frame
        let maxThickness: CGFloat = max(settings.barWidth, settings.hoverWidth)
        let panelThickness: CGFloat = max(maxThickness + EventTriggerEffectView.canvasSize - 10.0, EventTriggerEffectView.canvasSize)

        let newFrame: NSRect
        switch settings.barPosition {
        case .left:
            newFrame = NSRect(
                x: fullFrame.minX,
                y: visibleFrame.minY,
                width: panelThickness,
                height: visibleFrame.height
            )
        case .right:
            newFrame = NSRect(
                x: fullFrame.maxX - panelThickness,
                y: visibleFrame.minY,
                width: panelThickness,
                height: visibleFrame.height
            )
        case .bottom:
            newFrame = NSRect(
                x: visibleFrame.minX,
                y: fullFrame.minY,
                width: visibleFrame.width,
                height: panelThickness
            )
        }

        if self.frame != newFrame {
            self.setFrame(newFrame, display: true)
        }
    }
}

// MARK: - 4. 마우스 감지 및 클릭 통과 처리 (Mouse Proximity & Hit Testing)
extension OverlayPanel {
    /// 표시 시간 범위 밖(야간 등)에서 프리뷰 펫·말풍선이 배치되는 고정 앵커 오프셋
    public static func previewFallbackAnchorOffset(isHorizontal: Bool, totalLength: CGFloat) -> CGFloat {
        if isHorizontal {
            return round(totalLength * 0.5)
        }
        return round(min(totalLength * 0.25, 140.0))
    }

    public static let indicatorHitExtraThickness: CGFloat = 8.0
    public static let indicatorHitHalfLength: CGFloat = 12.0

    /// 현재 시각 인디케이터의 SwiftUI 기준 오프셋(세로 바는 상단 기준 Y, 가로 바는 좌측 기준 X)을 계산합니다.
    /// 날짜 프리뷰 중이거나 표시 시간 범위 밖이면 nil을 반환합니다.
    public static func currentIndicatorOffset(
        at now: Date,
        settings: AppSettings,
        panelSize: CGSize,
        isPreviewingDate: Bool
    ) -> CGFloat? {
        guard !isPreviewingDate else { return nil }
        let dayStart = settings.startDate(for: now)
        let dayEnd = settings.endDate(for: now)
        let totalSec = max(60, dayEnd.timeIntervalSince(dayStart))
        let curSec = now.timeIntervalSince(dayStart)
        guard curSec >= 0 && curSec <= totalSec else { return nil }
        let totalLength = settings.barPosition.isHorizontal ? panelSize.width : panelSize.height
        return CGFloat(curSec / totalSec) * totalLength
    }

    /// 패널 로컬 좌표가 바 본체 또는 현재 시각 인디케이터 국소 확장 영역에 포함되는지 판정합니다.
    public static func isPointInHitRegion(
        localPoint: CGPoint,
        panelSize: CGSize,
        barPosition: BarPosition,
        thickness: CGFloat,
        indicatorOffset: CGFloat?,
        isAppKitOrigin: Bool
    ) -> Bool {
        guard localPoint.x >= 0, localPoint.x <= panelSize.width,
              localPoint.y >= 0, localPoint.y <= panelSize.height else {
            return false
        }

        let isHorizontal = barPosition.isHorizontal
        let swiftUIY = isAppKitOrigin ? (panelSize.height - localPoint.y) : localPoint.y
        let cursorAlongBar = isHorizontal ? localPoint.x : swiftUIY

        let hitThickness: CGFloat
        if let indicatorOffset, abs(cursorAlongBar - indicatorOffset) <= indicatorHitHalfLength {
            hitThickness = thickness + indicatorHitExtraThickness
        } else {
            hitThickness = thickness
        }

        switch barPosition {
        case .left:
            return localPoint.x <= hitThickness
        case .right:
            return localPoint.x >= (panelSize.width - hitThickness)
        case .bottom:
            return isAppKitOrigin
                ? (localPoint.y <= hitThickness)
                : (localPoint.y >= (panelSize.height - hitThickness))
        }
    }

    /// [Zero-Interference AppKit Handler] 마우스가 화면 가장자리 에지 바를 벗어나면 즉시 이벤트를 통과시켜 타 앱 간섭 방지
    public func handleMouseMoved(at mouseLoc: NSPoint) {
        // 전체화면 또는 집중 모드 숨김 상태일 때는 마우스 이벤트를 완전히 통과시킵니다.
        if panelState.isOccludedByFullScreen || settings.focusFilterHideTimelineBar {
            if !self.ignoresMouseEvents {
                self.ignoresMouseEvents = true
            }
            return
        }

        if mouseLoc == lastMouseLoc { return }
        lastMouseLoc = mouseLoc
        let panelRect = self.frame
        let now = Date()
        let isPreviewingDate = TimelineDatePreviewStore.shared.isPreviewingDate
        let indicatorOffset = Self.currentIndicatorOffset(
            at: now,
            settings: settings,
            panelSize: panelRect.size,
            isPreviewingDate: isPreviewingDate
        )

        // 1. 마우스가 실제 타임라인 바 또는 인디케이터 국소 영역 안에 있는지 확인
        let effectiveThickness = settings.expandOnHover ? max(settings.barWidth, settings.hoverWidth) : settings.barWidth
        let localPoint = CGPoint(x: mouseLoc.x - panelRect.minX, y: mouseLoc.y - panelRect.minY)
        let isInsideBar = Self.isPointInHitRegion(
            localPoint: localPoint,
            panelSize: panelRect.size,
            barPosition: settings.barPosition,
            thickness: effectiveThickness,
            indicatorOffset: indicatorOffset,
            isAppKitOrigin: true
        )

        // 바 바깥 영역에서는 마우스 이벤트를 무시하여 뒤쪽 창이 클릭되도록 합니다.
        if isInsideBar {
            if self.ignoresMouseEvents {
                self.ignoresMouseEvents = false
            }
        } else {
            if !self.ignoresMouseEvents {
                self.ignoresMouseEvents = true
            }
        }

        // 2. 펫 캐릭터 주변에 마우스가 오면 숨김 애니메이션을 동작시킵니다.
        guard settings.effectiveIsPetVisible else {
            if panelState.isPetProximityHovered {
                panelState.isPetProximityHovered = false
            }
            return
        }

        let isHorizontal = settings.barPosition.isHorizontal
        let totalLength = isHorizontal ? panelRect.width : panelRect.height
        let anchorOffset: CGFloat?
        if let indicatorOffset {
            anchorOffset = indicatorOffset
        } else if isPreviewingDate {
            let dayStart = settings.startDate(for: now)
            let dayEnd = settings.endDate(for: now)
            let totalSec = max(60, dayEnd.timeIntervalSince(dayStart))
            let curSec = now.timeIntervalSince(dayStart)
            if curSec >= 0 && curSec <= totalSec {
                anchorOffset = CGFloat(curSec / totalSec) * totalLength
            } else {
                anchorOffset = Self.previewFallbackAnchorOffset(isHorizontal: isHorizontal, totalLength: totalLength)
            }
        } else {
            anchorOffset = nil
        }

        if let anchorOffset {

            let petScreenPoint: CGPoint
            switch settings.barPosition {
            case .left:
                let petY = panelRect.maxY - anchorOffset
                let petX = panelRect.minX + 22.0
                petScreenPoint = CGPoint(x: petX, y: petY)
            case .right:
                let petY = panelRect.maxY - anchorOffset
                let petX = panelRect.maxX - 22.0
                petScreenPoint = CGPoint(x: petX, y: petY)
            case .bottom:
                let petX = panelRect.minX + anchorOffset
                let petY = panelRect.minY + 16.0
                petScreenPoint = CGPoint(x: petX, y: petY)
            }

            let dist = hypot(mouseLoc.x - petScreenPoint.x, mouseLoc.y - petScreenPoint.y)
            let isNear = dist <= 64.0

            if panelState.isPetProximityHovered != isNear {
                panelState.isPetProximityHovered = isNear
            }

            // 흰색 일회성 알림 말풍선 영역 마우스 접근 시 구름 확산 소멸 시그널 발송
            if panelState.isSpeechBubbleActive {
                let isFlippedDown = !isHorizontal && (panelRect.maxY - petScreenPoint.y) < 72.0
                let bubbleCenter: CGPoint
                switch settings.barPosition {
                case .left:
                    let bx = panelRect.minX + 52.0
                    let by = isFlippedDown ? (petScreenPoint.y - 68.0) : (petScreenPoint.y + 42.0)
                    bubbleCenter = CGPoint(x: bx, y: by)
                case .right:
                    let bx = panelRect.maxX - 52.0
                    let by = isFlippedDown ? (petScreenPoint.y - 68.0) : (petScreenPoint.y + 42.0)
                    bubbleCenter = CGPoint(x: bx, y: by)
                case .bottom:
                    let bx = max(panelRect.minX + 52.0, min(panelRect.maxX - 52.0, petScreenPoint.x))
                    let by = panelRect.minY + 58.0
                    bubbleCenter = CGPoint(x: bx, y: by)
                }

                let isNearBubble = abs(mouseLoc.x - bubbleCenter.x) <= 58.0 && abs(mouseLoc.y - bubbleCenter.y) <= 34.0
                if isNear || isNearBubble {
                    panelState.isSpeechBubbleActive = false
                    panelState.speechBubbleDismissSignal += 1
                }
            }
        } else {
            if panelState.isPetProximityHovered {
                panelState.isPetProximityHovered = false
            }
        }
    }
}

// MARK: - 5. 시스템 및 설정 알림 구독 (Combine Observers)
extension OverlayPanel {
    private func observeNotifications() {
        NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateFrame()
            }
            .store(in: &cancellables)

        settings.$barPosition
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateFrame()
            }
            .store(in: &cancellables)

        settings.$barWidth
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateFrame()
            }
            .store(in: &cancellables)

        settings.$hoverWidth
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateFrame()
            }
            .store(in: &cancellables)

        settings.$hideOnScreenShare
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hide in
                self?.sharingType = hide ? .none : .readOnly
            }
            .store(in: &cancellables)

        settings.$hideOnFullScreen
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hide in
                self?.collectionBehavior = hide ? [.canJoinAllSpaces, .stationary, .ignoresCycle] : [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
            }
            .store(in: &cancellables)

        settings.$focusFilterHideTimelineBar
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.applyPanelVisibility()
            }
            .store(in: &cancellables)
    }

    private func applyPanelVisibility() {
        let shouldHide = panelState.isOccludedByFullScreen || settings.focusFilterHideTimelineBar
        if shouldHide {
            if self.alphaValue != 0.0 {
                self.alphaValue = 0.0
                self.ignoresMouseEvents = true
                PopoverPanel.shared.hide(delayed: false)
            }
        } else {
            if self.alphaValue != 1.0 {
                self.alphaValue = 1.0
                self.ignoresMouseEvents = false
            }
        }
    }
}

// MARK: - 6. 몰입형 전체화면 및 프레젠테이션 이중 감지 엔진 (Dual Full-Screen Detection)
extension OverlayPanel {
    // AppKit 화면 좌표계를 CoreGraphics 전역 좌표계(Quartz, 좌상단 원점, Y축 하향)로 변환
    private var cgScreenBounds: CGRect {
        let primaryHeight = NSScreen.screens.first?.frame.height ?? targetScreen.frame.height
        return CGRect(
            x: targetScreen.frame.minX,
            y: primaryHeight - targetScreen.frame.maxY,
            width: targetScreen.frame.width,
            height: targetScreen.frame.height
        )
    }

    // 주입받은 시스템 윈도우 목록 기반 해당 모니터 전체화면 및 프레젠테이션 판정
    public func updateFullScreenState(windowList: [[String: Any]], currentPid: pid_t) {
        guard settings.hideOnFullScreen else {
            if self.panelState.isOccludedByFullScreen {
                self.panelState.isOccludedByFullScreen = false
            }
            applyPanelVisibility()
            return
        }

        let isOccluded = Self.detectFullScreenOcclusion(
            windowList: windowList,
            targetBounds: self.cgScreenBounds,
            visibleFrameHeight: targetScreen.visibleFrame.height,
            safeAreaTop: targetScreen.safeAreaInsets.top,
            currentPid: currentPid
        )

        if self.panelState.isOccludedByFullScreen != isOccluded {
            self.panelState.isOccludedByFullScreen = isOccluded
        }

        applyPanelVisibility()
    }

    // 노치 디스플레이 메뉴바 숨김 여부를 결합한 전체화면 판정 순수 함수
    public static func detectFullScreenOcclusion(
        windowList: [[String: Any]],
        targetBounds: CGRect,
        visibleFrameHeight: CGFloat,
        safeAreaTop: CGFloat,
        currentPid: pid_t,
        isRegularAppCheck: ((pid_t, String) -> Bool)? = nil
    ) -> Bool {
        let regularAppChecker = isRegularAppCheck ?? Self.defaultIsRegularApp
        var onScreenCoveringApps = Set<String>()
        var hasFullScreenLayer = false
        var hasVisibleMenuBar = false
        var maxCoveringHeight: CGFloat = 0.0

        for win in windowList {
            let owner = win[kCGWindowOwnerName as String] as? String ?? ""
            let pid = (win[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value ?? 0
            let layer = win[kCGWindowLayer as String] as? Int ?? 0
            guard pid != currentPid else { continue }

            // 가상 디스플레이 백그라운드 스트리밍/캡처 유틸리티 제외
            let isVirtualDisplayUtility = owner.contains("Tab Display") || owner.contains("AnyDisplay") || owner.contains("DuetDisplay") || owner.contains("AirPlay")
            guard !isVirtualDisplayUtility else { continue }

            guard let boundsDict = win[kCGWindowBounds as String] as? [String: Any],
                  let winBounds = CGRect(dictionaryRepresentation: boundsDict as CFDictionary) else { continue }

            // 해당 모니터 상단의 시스템 메뉴바(layer 24) 가시 여부 확인 (노치 전체화면과 일반 최대화 구분)
            if owner == "Window Server" && layer == 24 && winBounds.height > 10.0 && winBounds.intersects(targetBounds) {
                hasVisibleMenuBar = true
                continue
            }

            let isRegularApp = regularAppChecker(pid, owner)

            // 현재 담당 모니터와 교차하는 전체화면 전용 특수 레이어 감지 (크롬 툴바: 26, 종료 배너: 999, 노치 전체화면 MenuBarAgent: 25)
            let isSpecialFullScreenLayer = ((layer == 26 || layer == 999) && owner != "Window Server") || (owner == "MenuBarAgent" && layer == 25)
            if isSpecialFullScreenLayer, winBounds.intersects(targetBounds) {
                hasFullScreenLayer = true
            }

            // 현재 담당 모니터 화면 안에 떠 있는 화면 크기 창 감지
            guard layer == 0, isRegularApp,
                  winBounds.minX >= targetBounds.minX - 15.0, winBounds.minX < targetBounds.maxX,
                  winBounds.width >= targetBounds.width - 25.0,
                  winBounds.height >= visibleFrameHeight - 25.0 else {
                continue
            }

            onScreenCoveringApps.insert(owner)
            if winBounds.height > maxCoveringHeight {
                maxCoveringHeight = winBounds.height
            }
        }

        // 1. 특수 오버레이 레이어 기반 전체화면 (툴바 26 / 종료 배너 999 등)
        let hasFullScreenOverlay = (onScreenCoveringApps.count == 1) && hasFullScreenLayer

        // 2. 물리 화면 전체 덮음 (비노치 디스플레이 및 슬라이드쇼 등)
        let isFullDisplayCovered = (maxCoveringHeight >= targetBounds.height - 5.0)

        // 3. 노치 디스플레이 네이티브 전체화면 (노치 아래 전체 덮음 + 시스템 메뉴바 숨김)
        let isNotchFullScreen = (safeAreaTop > 0) && !hasVisibleMenuBar && (onScreenCoveringApps.count == 1) && (maxCoveringHeight >= targetBounds.height - safeAreaTop - 5.0)

        return hasFullScreenOverlay || isFullDisplayCovered || isNotchFullScreen
    }

    private static func defaultIsRegularApp(pid: pid_t, owner: String) -> Bool {
        let runningApp = NSRunningApplication(processIdentifier: pid)
        return (runningApp?.activationPolicy == .regular) || (owner == "Google Chrome" || owner == "IINA" || owner == "Microsoft PowerPoint" || owner == "Keynote")
    }
}

// MARK: - 7. 화면 가장자리 마우스 패스스루 NSHostingView (EdgePassthroughHostingView)
private final class EdgePassthroughHostingView<Content: View>: NSHostingView<Content>, NSMenuItemValidation {
    private let settings: AppSettings

    init(rootView: Content, settings: AppSettings) {
        self.settings = settings
        super.init(rootView: rootView)
    }

    @MainActor required dynamic init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @MainActor required dynamic init(rootView: Content) {
        self.settings = .shared
        super.init(rootView: rootView)
    }

    // 물리 바 두께 이외 영역의 마우스 클릭을 하위 앱으로 관통
    override func hitTest(_ point: NSPoint) -> NSView? {
        if isHitInBar(windowPoint: point) {
            return self
        }
        return nil
    }

    // 바 본체 및 인디케이터 국소 확장 영역 판정 (윈도우 좌표계 기준, AppKit 좌하단 원점)
    private func isHitInBar(windowPoint: NSPoint) -> Bool {
        let thickness = settings.expandOnHover ? max(settings.barWidth, settings.hoverWidth) : settings.barWidth
        let indicatorOffset = OverlayPanel.currentIndicatorOffset(
            at: Date(),
            settings: settings,
            panelSize: bounds.size,
            isPreviewingDate: TimelineDatePreviewStore.shared.isPreviewingDate
        )
        return OverlayPanel.isPointInHitRegion(
            localPoint: windowPoint,
            panelSize: bounds.size,
            barPosition: settings.barPosition,
            thickness: thickness,
            indicatorOffset: indicatorOffset,
            isAppKitOrigin: true
        )
    }

    // 메뉴 아이템 항상 활성화 유효성 검증
    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        return true
    }

    // 마우스 우클릭 시 네이티브 컨텍스트 메뉴 표시 (Option 키 조합 시 재시작 옵션 노출)
    override func menu(for event: NSEvent) -> NSMenu? {
        guard isHitInBar(windowPoint: event.locationInWindow) else { return nil }

        let menu = NSMenu()
        menu.autoenablesItems = false

        let settingsItem = NSMenuItem(title: L10n.tr(.settings, lang: settings.language), action: #selector(openSettings(_:)), keyEquivalent: ",")
        settingsItem.target = self
        settingsItem.isEnabled = true
        menu.addItem(settingsItem)

        let refreshItem = NSMenuItem(title: L10n.tr(.refresh, lang: settings.language), action: #selector(refreshAction(_:)), keyEquivalent: "r")
        refreshItem.target = self
        refreshItem.isEnabled = true
        menu.addItem(refreshItem)

        menu.addItem(NSMenuItem.separator())

        #if !APP_STORE
        // Option(⌥) 키 조합 시 고급 탈출구로 '재시작' 옵션 노출
        if event.modifierFlags.contains(.option) {
            let restartItem = NSMenuItem(title: L10n.tr(.restart, lang: settings.language), action: #selector(restartApp(_:)), keyEquivalent: "")
            restartItem.target = self
            restartItem.isEnabled = true
            menu.addItem(restartItem)

            menu.addItem(NSMenuItem.separator())
        }
        #endif

        let quitItem = NSMenuItem(title: L10n.tr(.quit, lang: settings.language), action: #selector(quitApp(_:)), keyEquivalent: "q")
        quitItem.target = self
        quitItem.isEnabled = true
        menu.addItem(quitItem)

        return menu
    }

    override func rightMouseDown(with event: NSEvent) {
        if let menu = self.menu(for: event) {
            NSMenu.popUpContextMenu(menu, with: event, for: self)
        } else {
            super.rightMouseDown(with: event)
        }
    }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 {
            openSettings(nil)
        } else {
            super.mouseDown(with: event)
        }
    }

    @objc private func openSettings(_ sender: Any?) {
        (NSApp.delegate as? AppDelegate)?.openSettings()
    }

    @objc private func refreshAction(_ sender: Any?) {
        (NSApp.delegate as? AppDelegate)?.refreshAction()
    }

    @objc private func restartApp(_ sender: Any?) {
        (NSApp.delegate as? AppDelegate)?.restartApp()
    }

    @objc private func quitApp(_ sender: Any?) {
        NSApplication.shared.terminate(nil)
    }
}
