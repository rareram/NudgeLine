import Foundation
import AppKit
import Security

// GitHub 릴리스 확인, 인앱 백그라운드 다운로드 및 무손실 자가 교체 서비스
public final class UpdateService: NSObject, ObservableObject, URLSessionDownloadDelegate, NSWindowDelegate, @unchecked Sendable {
    public static let shared = UpdateService()

    public static let websiteURL = URL(string: "https://nudgeline.web.app/")!
    public static let repoURL = URL(string: "https://github.com/rareram/NudgeLine")!
    public static let releasesURL = URL(string: "https://github.com/rareram/NudgeLine/releases")!
    public static let latestReleaseAPI = URL(string: "https://api.github.com/repos/rareram/NudgeLine/releases/latest")!

    public static let expectedTeamIdentifier = "UKK72XM6LB"

    /// [Security Verification Guard] GitHub 공식 릴리스 및 에셋 다운로드 호스트 화이트리스트 검증 (사용자 콘텐츠 호스트 배제한 정확 호스트 매칭)
    public static func isTrustedDownloadHost(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        return host == "github.com" ||
               host == "objects.githubusercontent.com" ||
               host == "release-assets.githubusercontent.com"
    }

    /// [Security Verification Guard] 다운로드된 앱 번들의 Apple 코드 서명 유효성, Team ID 및 번들 ID 검증
    public static func verifyDownloadedAppSignature(
        at appURL: URL,
        expectedTeamID: String = expectedTeamIdentifier,
        expectedBundleID: String? = nil
    ) throws {
        var staticCode: SecStaticCode?
        let createStatus = SecStaticCodeCreateWithPath(appURL as CFURL, SecCSFlags(), &staticCode)
        guard createStatus == errSecSuccess, let code = staticCode else {
            throw NSError(
                domain: "UpdateError",
                code: 5,
                userInfo: [NSLocalizedDescriptionKey: "Failed to inspect code signature of downloaded update (status: \(createStatus))."]
            )
        }

        let identifierClause: String
        if let expectedBundleID,
           expectedBundleID == "com.rareram.NudgeLine" || expectedBundleID == "com.rareram.NudgeLine.dev" {
            identifierClause = "identifier \"\(expectedBundleID)\""
        } else {
            identifierClause = "(identifier \"com.rareram.NudgeLine\" or identifier \"com.rareram.NudgeLine.dev\")"
        }
        let requirementString = "anchor apple generic and certificate leaf[subject.OU] = \"\(expectedTeamID)\" and \(identifierClause)"
        var requirement: SecRequirement?
        let reqStatus = SecRequirementCreateWithString(requirementString as CFString, SecCSFlags(), &requirement)
        guard reqStatus == errSecSuccess, let validRequirement = requirement else {
            throw NSError(
                domain: "UpdateError",
                code: 5,
                userInfo: [NSLocalizedDescriptionKey: "Failed to construct code signature requirement (status: \(reqStatus))."]
            )
        }

        let flags = SecCSFlags(rawValue: kSecCSCheckAllArchitectures | kSecCSCheckNestedCode)
        let verifyStatus = SecStaticCodeCheckValidity(code, flags, validRequirement)
        guard verifyStatus == errSecSuccess else {
            throw NSError(
                domain: "UpdateError",
                code: 5,
                userInfo: [NSLocalizedDescriptionKey: "Code signature or Team ID verification failed for downloaded update (status: \(verifyStatus))."]
            )
        }
    }

    /// 현재 실행 중인 앱이 정식 Apple Developer ID(Team ID)로 서명되어 있는지 판별
    public static func isBundleSignedWithExpectedTeam(_ appURL: URL, expectedTeamID: String = expectedTeamIdentifier) -> Bool {
        return (try? verifyDownloadedAppSignature(at: appURL, expectedTeamID: expectedTeamID)) != nil
    }

    public enum UpdateState: Equatable, Sendable {
        case idle
        case remoteAvailable(version: String, url: URL, zipURL: URL?, releaseNotes: String? = nil)
        case downloading(version: String, progress: Double)
    }

    @Published public private(set) var updateState: UpdateState = .idle

    public struct ReleaseInfo: Sendable, Equatable {
        public let version: String
        public let url: URL
        public let zipURL: URL?
        public let releaseNotes: String?

        public init(version: String, url: URL, zipURL: URL? = nil, releaseNotes: String? = nil) {
            self.version = version
            self.url = url
            self.zipURL = zipURL
            self.releaseNotes = releaseNotes
        }
    }

    // 인앱 다운로드 진행 상태 UI 컴포넌트
    private var activeDownloadSession: URLSession?
    private var activeDownloadTask: URLSessionDownloadTask?
    private var activeTaskId: Int?
    private var currentJobId: UUID?
    private var isCancelled: Bool = false
    private var progressWindow: NSWindow?
    private var progressIndicator: NSProgressIndicator?
    private var statusLabel: NSTextField?
    private var percentLabel: NSTextField?

    private override init() {
        super.init()
    }

    // MARK: - 1. 원격 GitHub Releases 비동기 조회
    public func fetchLatestRelease(completion: @escaping @MainActor @Sendable (Result<ReleaseInfo, Error>) -> Void) {
        var request = URLRequest(url: Self.latestReleaseAPI)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 10.0

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }

            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                let code = (response as? HTTPURLResponse)?.statusCode ?? -1
                DispatchQueue.main.async { completion(.failure(NSError(domain: "UpdateError", code: code, userInfo: [NSLocalizedDescriptionKey: "GitHub API request failed with status code \(code)."]))) }
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tagName = json["tag_name"] as? String else {
                DispatchQueue.main.async { completion(.failure(URLError(.cannotParseResponse))) }
                return
            }

            let version = tagName.trimmingCharacters(in: CharacterSet(charactersIn: "vV"))
            let releaseUrl = (json["html_url"] as? String).flatMap { URL(string: $0) } ?? Self.releasesURL
            let releaseNotes = (json["body"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)

            // Release Assets 중 NudgeLine.zip 우선(없으면 첫 .zip) 다운로드 URL 추출 및 신뢰 호스트 검증
            let zipAssets = (json["assets"] as? [[String: Any]])?
                .compactMap { asset -> (name: String, url: URL)? in
                    guard let name = asset["name"] as? String, name.hasSuffix(".zip"),
                          let downloadStr = asset["browser_download_url"] as? String,
                          let url = URL(string: downloadStr),
                          Self.isTrustedDownloadHost(url) else { return nil }
                    return (name, url)
                } ?? []
            let zipDownloadURL = (zipAssets.first(where: { $0.name == "NudgeLine.zip" }) ?? zipAssets.first)?.url

            let info = ReleaseInfo(version: version, url: releaseUrl, zipURL: zipDownloadURL, releaseNotes: releaseNotes)
            DispatchQueue.main.async {
                let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1"
                let currentBuild = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "0"
                if Self.isNewerVersion(latest: version, current: currentVersion, currentBuild: currentBuild) {
                    self.updateState = .remoteAvailable(version: version, url: releaseUrl, zipURL: zipDownloadURL, releaseNotes: releaseNotes)
                }
                completion(.success(info))
            }
        }.resume()
    }

    // MARK: - 2. 시맨틱 버전 비교 및 릴리스 노트 추출 유틸리티
    public static func localizedReleaseNotes(_ rawNotes: String, isKorean: Bool) -> String {
        let trimmed = rawNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        let targetHeaders = isKorean
            ? ["주요 변경 사항", "[ko]"]
            : ["What's New", "Key Highlights", "[en]"]

        let lines = trimmed.components(separatedBy: .newlines)
        var capturing = false
        var capturedLines: [String] = []

        for line in lines {
            let clean = line.trimmingCharacters(in: .whitespaces)

            // 다른 언어 섹션 헤더 또는 중복 커밋 제목 줄을 만나면 수집 종료
            if let headerTitle = extractMarkdownHeaderTitle(from: clean) {
                if capturing {
                    break
                }
                if targetHeaders.contains(headerTitle) {
                    capturing = true
                }
                continue
            }

            if capturing {
                if isConventionalCommitHeaderLine(clean) {
                    break
                }
                capturedLines.append(line)
            }
        }

        let extracted = capturedLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        let resolved = extracted.isEmpty ? trimmed : extracted
        return resolved.replacingOccurrences(of: "**", with: "")
    }

    private static func extractMarkdownHeaderTitle(from trimmedLine: String) -> String? {
        if trimmedLine.hasPrefix("### ") {
            return String(trimmedLine.dropFirst(4)).trimmingCharacters(in: .whitespaces)
        }
        if trimmedLine.hasPrefix("## ") {
            return String(trimmedLine.dropFirst(3)).trimmingCharacters(in: .whitespaces)
        }
        return nil
    }

    private static let conventionalCommitPrefixes: [String] = [
        "feat:", "feat(", "fix:", "fix(", "refactor:", "refactor(",
        "chore:", "chore(", "docs:", "docs(", "perf:", "perf("
    ]

    private static func isConventionalCommitHeaderLine(_ trimmedLine: String) -> Bool {
        return conventionalCommitPrefixes.contains { trimmedLine.hasPrefix($0) }
    }

    public static func isNewerVersion(latest: String, current: String, currentBuild: String) -> Bool {
        let latestParts = latest.split(separator: ".").compactMap { Int($0) }
        var currentParts = current.split(separator: ".").compactMap { Int($0) }
        if currentParts.count == 2, let build = Int(currentBuild) {
            currentParts.append(build)
        }
        let maxCount = max(latestParts.count, currentParts.count)
        for i in 0..<maxCount {
            let l = i < latestParts.count ? latestParts[i] : 0
            let c = i < currentParts.count ? currentParts[i] : 0
            if l > c { return true }
            if l < c { return false }
        }
        return false
    }

    // MARK: - 3. 인앱 원클릭 다운로드 및 자동 설치 파이프라인
    public func startInAppDownload(release: ReleaseInfo) {
        #if APP_STORE
        // App Store 환경에서는 시스템 App Store 또는 릴리스 페이지로 이동
        NSWorkspace.shared.open(Self.releasesURL)
        #else
        guard let zipURL = release.zipURL, Self.isTrustedDownloadHost(zipURL) else {
            // ZIP 에셋이 없거나 신뢰할 수 없는 호스트인 경우 브라우저로 릴리스 페이지 오픈 폴백
            NSWorkspace.shared.open(Self.releasesURL)
            return
        }

        // 기존 진행 중인 다운로드 세션 및 작업 정리 후 신규 작업 식별자 발급
        cleanupDownloadSession(cancelPending: true)
        let jobId = UUID()
        self.currentJobId = jobId
        self.isCancelled = false

        self.updateState = .downloading(version: release.version, progress: 0.0)

        showProgressUI(version: release.version)

        let sessionConfig = URLSessionConfiguration.default
        let session = URLSession(configuration: sessionConfig, delegate: self, delegateQueue: OperationQueue.main)
        let task = session.downloadTask(with: zipURL)
        self.activeDownloadSession = session
        self.activeTaskId = task.taskIdentifier
        self.activeDownloadTask = task
        task.resume()
        #endif
    }

    // 네이티브 진행률 플로팅 윈도우 표시
    private func showProgressUI(version: String) {
        progressWindow?.close()

        let width: CGFloat = 360
        let height: CGFloat = 130
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: width, height: height),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = L10n.tr(.updateWindowTitle)
        window.center()
        window.isReleasedWhenClosed = false
        window.level = .floating
        window.delegate = self

        let contentView = NSView(frame: NSRect(x: 0, y: 0, width: width, height: height))
        contentView.wantsLayer = true

        let iconView = NSImageView(frame: NSRect(x: 18, y: height - 58, width: 44, height: 44))
        if let appIcon = NSImage(named: NSImage.applicationIconName) ?? NSApp.applicationIconImage {
            iconView.image = appIcon
        } else {
            let config = NSImage.SymbolConfiguration(pointSize: 32, weight: .regular)
            iconView.image = NSImage(systemSymbolName: "arrow.down.circle.fill", accessibilityDescription: "Updating")?.withSymbolConfiguration(config)
        }
        contentView.addSubview(iconView)

        let titleLabel = NSTextField(labelWithString: L10n.tr(.downloadingUpdate(version)))
        titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
        titleLabel.frame = NSRect(x: 72, y: height - 36, width: width - 88, height: 18)
        contentView.addSubview(titleLabel)
        self.statusLabel = titleLabel

        let pIndicator = NSProgressIndicator(frame: NSRect(x: 72, y: height - 62, width: width - 148, height: 14))
        pIndicator.isIndeterminate = false
        pIndicator.minValue = 0.0
        pIndicator.maxValue = 100.0
        pIndicator.doubleValue = 0.0
        contentView.addSubview(pIndicator)
        self.progressIndicator = pIndicator

        let pctLabel = NSTextField(labelWithString: "0%")
        pctLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular)
        pctLabel.alignment = .right
        pctLabel.textColor = NSColor.secondaryLabelColor
        pctLabel.frame = NSRect(x: width - 70, y: height - 64, width: 52, height: 16)
        contentView.addSubview(pctLabel)
        self.percentLabel = pctLabel

        let cancelButton = NSButton(title: L10n.tr(.cancelButton), target: self, action: #selector(cancelDownload))
        cancelButton.bezelStyle = .rounded
        cancelButton.frame = NSRect(x: width - 90, y: 12, width: 74, height: 26)
        contentView.addSubview(cancelButton)

        window.contentView = contentView
        self.progressWindow = window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    public func windowShouldClose(_ sender: NSWindow) -> Bool {
        if sender === progressWindow, currentJobId != nil, !isCancelled {
            cancelDownload()
            return false
        }
        return true
    }

    @objc private func cancelDownload() {
        isCancelled = true
        currentJobId = nil
        cleanupDownloadSession(cancelPending: true)
        progressWindow?.close()
        progressWindow = nil
        updateState = .idle
    }

    // 다운로드 세션 델리게이트 강한 참조 해제 및 상태 초기화
    private func cleanupDownloadSession(cancelPending: Bool) {
        if cancelPending {
            activeDownloadTask?.cancel()
            activeDownloadSession?.invalidateAndCancel()
        } else {
            activeDownloadSession?.finishTasksAndInvalidate()
        }
        activeDownloadTask = nil
        activeTaskId = nil
        activeDownloadSession = nil
    }

    // MARK: - 4. URLSessionDownloadDelegate 이벤트 수신
    // GitHub -> CDN 리다이렉트 시 목적지 호스트의 화이트리스트 일치 여부 검증 (위조 호스트 다운로드 차단)
    public func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        if let targetURL = request.url, Self.isTrustedDownloadHost(targetURL) {
            completionHandler(request)
        } else {
            completionHandler(nil)
        }
    }

    public func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        guard downloadTask.taskIdentifier == activeTaskId, totalBytesExpectedToWrite > 0 else { return }
        let progress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
        let percent = Int(progress * 100)

        DispatchQueue.main.async { [weak self] in
            guard let self = self, !self.isCancelled, downloadTask.taskIdentifier == self.activeTaskId else { return }
            self.progressIndicator?.doubleValue = progress * 100.0
            self.percentLabel?.stringValue = "\(percent)%"
        }
    }

    public func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        #if !APP_STORE
        guard !isCancelled, let jobId = currentJobId, downloadTask.taskIdentifier == activeTaskId else {
            try? FileManager.default.removeItem(at: location)
            return
        }

        // 최종 HTTP 응답 코드 및 리다이렉트 완료 후 최종 URL 호스트 검증
        if let httpResponse = downloadTask.response as? HTTPURLResponse {
            guard (200...299).contains(httpResponse.statusCode),
                  let finalURL = httpResponse.url,
                  Self.isTrustedDownloadHost(finalURL) else {
                cleanupDownloadSession(cancelPending: false)
                try? FileManager.default.removeItem(at: location)
                DispatchQueue.main.async { [weak self] in
                    self?.progressWindow?.close()
                    self?.progressWindow = nil
                    self?.handleUpdateFailure(error: URLError(.badServerResponse))
                }
                return
            }
        }

        let targetJobId = jobId
        cleanupDownloadSession(cancelPending: false)
        let uniqueId = UUID().uuidString
        let tempZipURL = FileManager.default.temporaryDirectory.appendingPathComponent("nudgeline_pkg_\(uniqueId).zip")
        let extractDir = FileManager.default.temporaryDirectory.appendingPathComponent("nudgeline_extract_\(uniqueId)")

        // 콜백 반환 시 임시 파일이 삭제되므로 동기 스코프에서 안전한 경로로 즉시 이동
        do {
            if FileManager.default.fileExists(atPath: tempZipURL.path) {
                try FileManager.default.removeItem(at: tempZipURL)
            }
            try FileManager.default.moveItem(at: location, to: tempZipURL)
        } catch {
            DispatchQueue.main.async { [weak self] in
                self?.progressWindow?.close()
                self?.progressWindow = nil
                self?.handleUpdateFailure(error: error)
            }
            return
        }

        DispatchQueue.main.async { [weak self] in
            guard let self = self, !self.isCancelled, self.currentJobId == targetJobId else {
                try? FileManager.default.removeItem(at: tempZipURL)
                return
            }
            self.statusLabel?.stringValue = L10n.tr(.installingAndRestarting)
            self.progressIndicator?.isIndeterminate = true
            self.progressIndicator?.startAnimation(nil)
            self.percentLabel?.stringValue = ""
        }

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self, !self.isCancelled, self.currentJobId == targetJobId else {
                try? FileManager.default.removeItem(at: tempZipURL)
                try? FileManager.default.removeItem(at: extractDir)
                return
            }
            do {
                if FileManager.default.fileExists(atPath: extractDir.path) {
                    try FileManager.default.removeItem(at: extractDir)
                }
                try FileManager.default.createDirectory(at: extractDir, withIntermediateDirectories: true)

                // macOS ditto를 사용하여 권한과 코드 서명을 100% 무손실 보존하며 압축 해제
                let unzipProcess = Process()
                unzipProcess.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
                unzipProcess.arguments = ["-xk", tempZipURL.path, extractDir.path]
                try unzipProcess.run()
                unzipProcess.waitUntilExit()

                guard unzipProcess.terminationStatus == 0 else {
                    throw NSError(domain: "UpdateError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to extract package via ditto."])
                }

                // 압축 해제된 폴더 내 NudgeLine.app 패키지 무결성 검증
                let extractedAppURL = extractDir.appendingPathComponent("NudgeLine.app")
                guard FileManager.default.fileExists(atPath: extractedAppURL.path) else {
                    throw NSError(domain: "UpdateError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Extracted update is missing NudgeLine.app bundle."])
                }

                // 번들 ID(Prod/Dev 교차 교체 차단) 및 실행 파일 유효성 검증
                let infoPlistURL = extractedAppURL.appendingPathComponent("Contents/Info.plist")
                let currentBundleId = Bundle.main.bundleIdentifier
                let allowedBundleIds: Set<String> = (currentBundleId == "com.rareram.NudgeLine" || currentBundleId == "com.rareram.NudgeLine.dev")
                    ? [currentBundleId!]
                    : ["com.rareram.NudgeLine", "com.rareram.NudgeLine.dev"]
                guard let data = try? Data(contentsOf: infoPlistURL),
                      let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
                      let bundleId = plist["CFBundleIdentifier"] as? String,
                      allowedBundleIds.contains(bundleId) else {
                    throw NSError(domain: "UpdateError", code: 3, userInfo: [NSLocalizedDescriptionKey: "Invalid or mismatched bundle identifier in update package."])
                }

                let execURL = extractedAppURL.appendingPathComponent("Contents/MacOS/NudgeLine")
                guard FileManager.default.fileExists(atPath: execURL.path) else {
                    throw NSError(domain: "UpdateError", code: 4, userInfo: [NSLocalizedDescriptionKey: "Extracted update is missing executable binary."])
                }

                // 코드 서명 체인 및 Team ID 무결성 검증 (정식 Developer ID 서명본은 동일 Team ID·번들 ID 강제, 로컬 ad-hoc 빌드는 기본 무결성만 확인)
                if Self.isBundleSignedWithExpectedTeam(Bundle.main.bundleURL) {
                    try Self.verifyDownloadedAppSignature(at: extractedAppURL, expectedBundleID: currentBundleId)
                } else {
                    var staticCode: SecStaticCode?
                    guard SecStaticCodeCreateWithPath(extractedAppURL as CFURL, SecCSFlags(), &staticCode) == errSecSuccess,
                          let code = staticCode,
                          SecStaticCodeCheckValidity(code, SecCSFlags(), nil) == errSecSuccess else {
                        throw NSError(domain: "UpdateError", code: 5, userInfo: [NSLocalizedDescriptionKey: "Downloaded update failed basic code signature integrity check."])
                    }
                }

                // 타깃 설치 경로 확인
                var targetAppPath = Bundle.main.bundleURL.path
                if !targetAppPath.hasSuffix(".app") {
                    targetAppPath = "/Applications/NudgeLine.app"
                }

                // 백업 보존 및 롤백 지원 백그라운드 교체 스크립트 (구 PID 종료 대기 + 위치 인자 전달로 셸 주입 방어)
                let currentPID = String(ProcessInfo.processInfo.processIdentifier)
                let shellScript = """
                TARGET="$1"
                SOURCE="$2"
                EXTRACT="$3"
                TEMPZIP="$4"
                OLDPID="$5"
                BACKUP="${TARGET}.old"

                i=0
                while kill -0 "$OLDPID" 2>/dev/null && [ "$i" -lt 30 ]; do
                    sleep 0.1
                    i=$((i + 1))
                done

                rm -rf "$BACKUP"
                if [ -d "$TARGET" ]; then
                    if ! mv "$TARGET" "$BACKUP"; then
                        rm -rf "$EXTRACT" "$TEMPZIP"
                        /usr/bin/osascript -e 'display alert "NudgeLine" message "Update installation failed. Keeping the current version." as warning' 2>/dev/null || true
                        /usr/bin/open "$TARGET" 2>/dev/null || true
                        exit 1
                    fi
                fi

                if /usr/bin/ditto "$SOURCE" "$TARGET"; then
                    rm -rf "$BACKUP"
                    /usr/bin/open "$TARGET"
                else
                    if [ -d "$BACKUP" ] && mv "$BACKUP" "$TARGET"; then
                        /usr/bin/osascript -e 'display alert "NudgeLine" message "Update installation failed. Previous version restored." as warning' 2>/dev/null || true
                        /usr/bin/open "$TARGET" 2>/dev/null || true
                    else
                        /usr/bin/osascript -e 'display alert "NudgeLine" message "Update installation failed. Please reinstall NudgeLine from GitHub Releases." as critical' 2>/dev/null || true
                    fi
                fi

                rm -rf "$EXTRACT" "$TEMPZIP"
                """

                DispatchQueue.main.async {
                    guard !self.isCancelled, self.currentJobId == targetJobId else {
                        try? FileManager.default.removeItem(at: tempZipURL)
                        try? FileManager.default.removeItem(at: extractDir)
                        return
                    }

                    self.progressWindow?.close()
                    self.progressWindow = nil

                    let relaunchProcess = Process()
                    relaunchProcess.executableURL = URL(fileURLWithPath: "/bin/sh")
                    relaunchProcess.arguments = ["-c", shellScript, "sh", targetAppPath, extractedAppURL.path, extractDir.path, tempZipURL.path, currentPID]

                    do {
                        try relaunchProcess.run()
                        NSApp.terminate(nil)
                    } catch {
                        self.handleUpdateFailure(error: error)
                    }
                }
            } catch {
                // 패키지 검증 또는 교체 실패 시 임시 아티팩트 잔여물 즉시 정리
                try? FileManager.default.removeItem(at: tempZipURL)
                try? FileManager.default.removeItem(at: extractDir)
                DispatchQueue.main.async {
                    self.progressWindow?.close()
                    self.progressWindow = nil
                    self.handleUpdateFailure(error: error)
                }
            }
        }
        #endif
    }

    public func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if task.taskIdentifier == activeTaskId {
            cleanupDownloadSession(cancelPending: false)
        }
        guard let error = error else { return }
        if (error as NSError).code == NSURLErrorCancelled { return }

        DispatchQueue.main.async { [weak self] in
            self?.progressWindow?.close()
            self?.progressWindow = nil
            self?.handleUpdateFailure(error: error)
        }
    }

    private func handleUpdateFailure(error: Error) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = L10n.tr(.inAppUpdateFailed)
        alert.informativeText = "\(error.localizedDescription)\n\n\(L10n.tr(.viewRelease))?"
        alert.alertStyle = .warning
        alert.addButton(withTitle: L10n.tr(.viewRelease))
        alert.addButton(withTitle: L10n.tr(.cancelButton))

        let resp = alert.runModal()
        if resp == .alertFirstButtonReturn {
            // 임의 URL 스킴 실행 공격 방지를 위해 고정된 공식 releasesURL로 브라우저 오픈
            NSWorkspace.shared.open(Self.releasesURL)
        }
    }

    // MARK: - 5. 프로세스 단순 재기동 (Relaunch)
    public func restartApp() {
        #if APP_STORE
        // App Store 환경에서는 프로세스 자가 실행이 금지됨
        #else
        let bundleURL = Bundle.main.bundleURL
        let currentPID = String(ProcessInfo.processInfo.processIdentifier)
        let relaunchScript = """
        i=0
        while kill -0 "$2" 2>/dev/null && [ "$i" -lt 20 ]; do
            sleep 0.1
            i=$((i + 1))
        done
        /usr/bin/open "$1"
        """
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/sh")
        task.arguments = ["-c", relaunchScript, "sh", bundleURL.path, currentPID]
        try? task.run()
        NSApplication.shared.terminate(nil)
        #endif
    }
}
