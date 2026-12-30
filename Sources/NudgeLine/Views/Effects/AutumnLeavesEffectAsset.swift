// 가을 낙엽(Maple Leaf) 16프레임 알림 이펙트 에셋 (Resources/Assets/effects/autumn)
import AppKit
import Foundation

public enum AutumnLeavesEffectAsset {
    public static let frameCount: Int = 16
    private static let lock = NSLock()
    private nonisolated(unsafe) static var decodedCache: [Int: NSImage] = [:]

    public static func image(frameIndex: Int) -> NSImage? {
        guard frameIndex >= 0 && frameIndex < frameCount else { return nil }
        lock.lock()
        defer { lock.unlock() }
        if let cached = decodedCache[frameIndex] {
            return cached
        }
        let rel = String(format: "effects/autumn/frame_%02d.png", frameIndex)
        guard let img = AssetBundleLoader.loadImage(relativePath: rel) else { return nil }
        decodedCache[frameIndex] = img
        return img
    }
}
