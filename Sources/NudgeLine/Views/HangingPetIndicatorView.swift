// 기본 내장 펫 4종(고양이, 강아지, 백호, 반달곰) 및 시즌 소품 0ms 동기화 렌더러 뷰
import AppKit
import SwiftUI

public struct HangingPetIndicatorView: View {
    public let petType: PetType
    public let isHorizontal: Bool
    public let isRightEdge: Bool
    // 펫 숨김/비활성 상태 시 16 FPS 렌더링 타이머 일시정지 (CPU/전력 소모 방지)
    public let isAnimating: Bool
    public let accentColor: Color
    public let accessoryOption: PetAccessoryOption

    public init(
        petType: PetType,
        isHorizontal: Bool,
        isRightEdge: Bool = false,
        isAnimating: Bool = true,
        accentColor: Color = .red,
        accessoryOption: PetAccessoryOption = .auto
    ) {
        self.petType = petType
        self.isHorizontal = isHorizontal
        self.isRightEdge = isRightEdge
        self.isAnimating = isAnimating
        self.accentColor = accentColor
        self.accessoryOption = accessoryOption
    }

    public var body: some View {
        let frameSize = CGSize(width: isHorizontal ? 38 : 44, height: isHorizontal ? 55 : 64)

        // 단일 TimelineView 클럭으로 펫 본체와 시즌 소품의 16프레임 머리 트랙을 0ms 동기화
        TimelineView(.animation(minimumInterval: 0.0625, paused: !isAnimating)) { context in
            let frames = cachedFrames
            let count = frames.count
            if count > 0 {
                let frameIndex = Int(context.date.timeIntervalSince1970 * 16) % count
                if let petImage = frames[safe: frameIndex] {
                    Image(nsImage: petImage)
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: frameSize.width, height: frameSize.height)
                        .overlay(alignment: .topLeading) {
                            if let accessory = accessoryOption.resolvedAccessory(at: context.date),
                               let accessoryImage = accessory.image {
                                let layout = accessory.layout(for: petType, frameIndex: frameIndex, petFrameSize: frameSize)
                                Image(nsImage: accessoryImage)
                                    .resizable()
                                    .interpolation(.high)
                                    .frame(width: layout.size.width, height: layout.size.height)
                                    .rotationEffect(layout.angle)
                                    .offset(x: layout.origin.x, y: layout.origin.y)
                            }
                        }
                        .scaleEffect(x: isRightEdge ? -1.0 : 1.0, y: 1.0)
                }
            }
        }
    }

    private var cachedFrames: [NSImage] {
        switch petType {
        case .calicoCat:  return CatPetFrames.cachedImages
        case .jindoDog:   return JindoDogPetFrames.cachedImages
        case .whiteTiger: return WhiteTigerPetFrames.cachedImages
        case .moonBear:   return MoonBearPetFrames.cachedImages
        case .sapsaree:   return SapsareePetFrames.cachedImages
        }
    }
}
