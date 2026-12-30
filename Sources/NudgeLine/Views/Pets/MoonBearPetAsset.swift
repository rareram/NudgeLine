// 반달곰 16프레임 애니메이션 에셋 (160x232 @4x, Resources/Assets/pets/moon_bear)
import AppKit

public enum MoonBearPetFrames {
    public static let specVersion: String = "0.5"
    public static let assetVersion: String = "0.5.5"

    public static let cachedImages: [NSImage] = {
        AssetBundleLoader.loadFrames(directory: "pets/moon_bear", count: 16)
    }()
}
