// 얼굴 소품 에셋 — 선글라스(240x85) & 회오리 안경(240x124) (Resources/Assets/accessories/)
import AppKit

public enum EyewearAccessoryAsset {
    public static let cachedSunglassesImage: NSImage? = {
        AssetBundleLoader.loadImage(relativePath: "accessories/sunglasses.png")
    }()

    public static let cachedSwirlGlassesImage: NSImage? = {
        AssetBundleLoader.loadImage(relativePath: "accessories/swirl_glasses.png")
    }()
}
