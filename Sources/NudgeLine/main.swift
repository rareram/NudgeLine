// Dock 아이콘 없는 백그라운드 보조(Accessory) 앱 진입점
import AppKit

// 중복 실행 방어: 프로덕션(Direct/MAS) 간 상호 배타 단일 실행, Dev 빌드는 독립 실행 유지
let bundleId = Bundle.main.bundleIdentifier ?? "com.rareram.NudgeLine"
let currentPid = getpid()
let exclusiveBundleIds: [String] = bundleId.hasSuffix(".dev")
    ? [bundleId]
    : ["com.rareram.NudgeLine", "com.rareram.NudgeLine.mas"]

if let runningInstance = exclusiveBundleIds
    .flatMap({ NSRunningApplication.runningApplications(withBundleIdentifier: $0) })
    .first(where: { $0.processIdentifier != currentPid && !$0.isTerminated }) {
    runningInstance.activate()
    exit(0)
}

// macOS Accessory 앱 실행 라이프사이클 구동
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
