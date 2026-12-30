// 내장 PNG 리소스(Assets/pets, Assets/effects, Assets/accessories) 공통 번들 로더
import AppKit
import Foundation

public enum AssetBundleLoader {
    /// 앱 번들(Bundle.main) 우선, SPM 테스트/실행 시 Bundle.module 폴백으로 Assets 루트 디렉터리 탐색
    private static let assetsRootURL: URL? = {
        if let mainRes = Bundle.main.resourceURL {
            let candidate = mainRes.appendingPathComponent("Assets", isDirectory: true)
            if FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
        }
        #if SWIFT_PACKAGE
        if let moduleRes = Bundle.module.resourceURL {
            let candidate = moduleRes.appendingPathComponent("Assets", isDirectory: true)
            if FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
        }
        #endif
        return nil
    }()

    /// 상대 경로(예: "accessories/gat.png")의 PNG를 NSImage로 로드
    public static func loadImage(relativePath: String) -> NSImage? {
        guard let root = assetsRootURL else { return nil }
        let fileURL = root.appendingPathComponent(relativePath, isDirectory: false)
        return NSImage(contentsOf: fileURL)
    }

    /// 디렉터리(예: "pets/cat")의 frame_00.png .. frame_{count-1}.png 시퀀스를 일괄 로드
    public static func loadFrames(directory: String, count: Int) -> [NSImage] {
        guard count > 0 else { return [] }
        var images: [NSImage] = []
        images.reserveCapacity(count)
        for index in 0..<count {
            let rel = String(format: "%@/frame_%02d.png", directory, index)
            if let img = loadImage(relativePath: rel) {
                images.append(img)
            }
        }
        return images
    }
}
