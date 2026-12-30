// 한국 전통 말총 갓 소품 에셋 (280x171, Resources/Assets/accessories/gat.png)
import AppKit

public enum GatAccessoryAsset {
    public static let cachedImage: NSImage? = {
        AssetBundleLoader.loadImage(relativePath: "accessories/gat.png")
    }()
}
