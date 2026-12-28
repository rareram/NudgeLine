// 진도백구 16프레임 애니메이션 에셋 (160x232 @4x, Resources/Assets/pets/jindo_dog)
import AppKit

public enum JindoDogPetFrames {
    public static let specVersion: String = "0.5"
    public static let assetVersion: String = "0.5.5"

    public static let cachedImages: [NSImage] = {
        AssetBundleLoader.loadFrames(directory: "pets/jindo_dog", count: 16)
    }()
}
