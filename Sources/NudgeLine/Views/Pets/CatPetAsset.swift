// 삼색고양이 16프레임 애니메이션 에셋 (160x232 @4x, Resources/Assets/pets/cat)
import AppKit

public enum CatPetFrames {
    public static let specVersion: String = "0.5"
    public static let assetVersion: String = "0.5.5"

    public static let cachedImages: [NSImage] = {
        AssetBundleLoader.loadFrames(directory: "pets/cat", count: 16)
    }()
}
