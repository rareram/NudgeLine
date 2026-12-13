// 내장 5종 펫 PNG 프레임 시퀀스 애니메이션 및 다중 시즌 소품 0ms 동기화 렌더러
import AppKit
import SwiftUI

public struct HangingPetIndicatorView: View {
    public let petType: PetType
    public let isHorizontal: Bool
    public let isRightEdge: Bool
    public let isAnimating: Bool
    public let accentColor: Color
    public let accessoryOption: PetAccessoryOption
    public let manualHat: PetSeasonalAccessory?
    public let manualPaw: PetSeasonalAccessory?
    public let flagRegionCode: String?

    public init(
        petType: PetType,
        isHorizontal: Bool = false,
        isRightEdge: Bool = false,
        isAnimating: Bool = true,
        accentColor: Color = .orange,
        accessoryOption: PetAccessoryOption = .auto,
        manualHat: PetSeasonalAccessory? = nil,
        manualPaw: PetSeasonalAccessory? = nil,
        flagRegionCode: String? = nil
    ) {
        self.petType = petType
        self.isHorizontal = isHorizontal
        self.isRightEdge = isRightEdge
        self.isAnimating = isAnimating
        self.accentColor = accentColor
        self.accessoryOption = accessoryOption
        self.manualHat = manualHat
        self.manualPaw = manualPaw
        self.flagRegionCode = flagRegionCode
    }

    public var body: some View {
        let frames = cachedFrames
        let frameSize = CGSize(width: isHorizontal ? 35 : 40, height: isHorizontal ? 50 : 58)
        let activeRegion = flagRegionCode ?? NationalHolidayCatalog.currentRegionCode

        if !frames.isEmpty {
            // 단일 16fps TimelineView에서 펫과 모든 활성 소품을 같은 프레임 인덱스로 0ms 동기화
            TimelineView(.animation(minimumInterval: 1.0 / 16.0, paused: !isAnimating)) { context in
                let frameIndex = isAnimating ? (Int(context.date.timeIntervalSince1970 * 16.0) % frames.count) : 0
                let accessories = accessoryOption.resolvedAccessories(
                    at: context.date,
                    regionCode: activeRegion,
                    manualHat: manualHat,
                    manualPaw: manualPaw
                )
                if let img = frames[safe: frameIndex] {
                    Image(nsImage: img)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: frameSize.width, height: frameSize.height)
                        .overlay(alignment: .topLeading) {
                            ForEach(accessories) { accessory in
                                accessoryOverlay(
                                    for: accessory,
                                    frameIndex: frameIndex,
                                    frameSize: frameSize,
                                    regionCode: activeRegion
                                )
                            }
                        }
                        .scaleEffect(x: isRightEdge ? -1.0 : 1.0, y: 1.0)
                }
            }
        }
    }

    @ViewBuilder
    private func accessoryOverlay(
        for accessory: PetSeasonalAccessory,
        frameIndex: Int,
        frameSize: CGSize,
        regionCode: String?
    ) -> some View {
        switch accessory {
        case .santaHat:
            if let accessoryImage = accessory.image {
                let layout = accessory.layout(for: petType, frameIndex: frameIndex, petFrameSize: frameSize)
                Image(nsImage: accessoryImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: layout.size.width, height: layout.size.height)
                    .rotationEffect(layout.angle)
                    .offset(x: layout.origin.x, y: layout.origin.y)
            }
        case .rubberDuck:
            let layout = accessory.layout(for: petType, frameIndex: frameIndex, petFrameSize: frameSize)
            RubberDuckAccessoryView(size: layout.size)
                .rotationEffect(layout.angle)
                .offset(x: layout.origin.x, y: layout.origin.y)
        case .miniSnowman:
            let layout = accessory.layout(for: petType, frameIndex: frameIndex, petFrameSize: frameSize)
            MiniSnowmanAccessoryView(size: layout.size)
                .rotationEffect(layout.angle)
                .offset(x: layout.origin.x, y: layout.origin.y)
        case .nationalFlag:
            let flagLayout = PetSeasonalAccessory.flagLayout(
                pawSocketOffset4x: petType.pawSocketOffset4x,
                frameIndex: frameIndex,
                petFrameSize: frameSize
            )
            NationalFlagAccessoryView(
                flagEmoji: NationalHolidayCatalog.flagEmoji(for: regionCode),
                size: flagLayout.size,
                waveAngle: flagLayout.waveAngle,
                isMirrored: isRightEdge
            )
            .offset(x: flagLayout.origin.x, y: flagLayout.origin.y)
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

// MARK: - 1. 벡터 깃대 + Apple Color Emoji 국기 소품 뷰 (깃대 맨 아래 끝 피벗 + 오른쪽 바 정방향 보정)
struct NationalFlagAccessoryView: View {
    let flagEmoji: String
    let size: CGSize
    let waveAngle: Angle
    let isMirrored: Bool

    var body: some View {
        let poleWidth = max(1.4, size.width * 0.085)
        let poleHeight = size.height * 0.94
        let finialSize = max(2.4, size.width * 0.16)
        let flagFontSize = max(10.0, size.width * 0.74)

        ZStack(alignment: .topLeading) {
            // 1. 깃대 + 끝단 금색 구슬 (하단 y=1.0이 왼앞발 손바닥에 정확히 맞닿음)
            VStack(spacing: 0) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.88, blue: 0.42), Color(red: 0.78, green: 0.56, blue: 0.14)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: finialSize, height: finialSize)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(white: 0.90), Color(white: 0.52)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: poleWidth, height: poleHeight)
            }
            .offset(x: size.width * 0.10, y: 0)

            // 2. Apple Color Emoji 국기 (깃대 상단에 밀착, 오른쪽 바 반전 상쇄)
            Text(flagEmoji)
                .font(.system(size: flagFontSize))
                .scaleEffect(x: isMirrored ? -1.0 : 1.0, y: 1.0)
                .overlay(
                    LinearGradient(
                        colors: [Color.white.opacity(0.18), Color.clear, Color.black.opacity(0.14)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .blendMode(.overlay)
                    .allowsHitTesting(false)
                )
                .shadow(color: Color.black.opacity(0.28), radius: 1.0, x: 0.3, y: 0.6)
                .offset(x: size.width * 0.17, y: finialSize * 0.35)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        // 국기봉 맨 아래 끝(x=0.14, y=1.0)을 축으로 전체가 함께 회전
        .rotationEffect(waveAngle, anchor: UnitPoint(x: 0.14, y: 1.0))
    }
}

// MARK: - 2. 목욕물 노란 고무오리 소품 뷰 (머리 위 안착)
struct RubberDuckAccessoryView: View {
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height
        let duckYellowTop = Color(red: 1.00, green: 0.91, blue: 0.28)
        let duckYellowMid = Color(red: 0.99, green: 0.79, blue: 0.12)
        let duckYellowShade = Color(red: 0.88, green: 0.62, blue: 0.05)
        let beakOrange = Color(red: 0.98, green: 0.45, blue: 0.12)

        ZStack {
            // 하단 접지 그림자
            Ellipse()
                .fill(Color.black.opacity(0.22))
                .frame(width: w * 0.68, height: h * 0.16)
                .blur(radius: 1.0)
                .offset(x: 0, y: h * 0.38)

            // 꼬리 살짝 올라간 몸통
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [duckYellowTop, duckYellowMid, duckYellowShade],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: w * 0.74, height: h * 0.48)
                .offset(x: -w * 0.04, y: h * 0.18)

            // 날개 윤곽
            Ellipse()
                .fill(duckYellowShade.opacity(0.32))
                .frame(width: w * 0.36, height: h * 0.22)
                .rotationEffect(.degrees(-10))
                .offset(x: -w * 0.10, y: h * 0.20)

            // 동그란 머리
            Circle()
                .fill(
                    RadialGradient(
                        colors: [duckYellowTop, duckYellowMid, duckYellowShade],
                        center: UnitPoint(x: 0.35, y: 0.30),
                        startRadius: 0,
                        endRadius: w * 0.32
                    )
                )
                .frame(width: w * 0.50, height: w * 0.50)
                .offset(x: w * 0.14, y: -h * 0.14)

            // 주황색 부리
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.58, blue: 0.22), beakOrange],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: w * 0.24, height: h * 0.15)
                .rotationEffect(.degrees(6))
                .offset(x: w * 0.38, y: -h * 0.10)

            // 반짝이는 까만 눈
            ZStack {
                Circle()
                    .fill(Color(white: 0.10))
                    .frame(width: max(1.6, w * 0.10), height: max(1.6, w * 0.10))
                Circle()
                    .fill(Color.white)
                    .frame(width: max(0.7, w * 0.038), height: max(0.7, w * 0.038))
                    .offset(x: -w * 0.015, y: -w * 0.015)
            }
            .offset(x: w * 0.24, y: -h * 0.19)
        }
        .frame(width: w, height: h)
        .shadow(color: Color.black.opacity(0.18), radius: 1.0, x: 0, y: 0.6)
    }
}

// MARK: - 3. 작은 눈사람 소품 뷰 (머리 위 안착)
struct MiniSnowmanAccessoryView: View {
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height
        let snowLight = Color(red: 0.99, green: 1.00, blue: 1.00)
        let snowShade = Color(red: 0.80, green: 0.88, blue: 0.95)
        let scarfRed = Color(red: 0.88, green: 0.18, blue: 0.20)

        ZStack {
            // 하단 접지 그림자
            Ellipse()
                .fill(Color.black.opacity(0.22))
                .frame(width: w * 0.62, height: h * 0.12)
                .blur(radius: 1.0)
                .offset(x: 0, y: h * 0.42)

            // 아랫단 눈덩이
            Circle()
                .fill(
                    RadialGradient(
                        colors: [snowLight, snowLight, snowShade],
                        center: UnitPoint(x: 0.35, y: 0.30),
                        startRadius: 0,
                        endRadius: w * 0.38
                    )
                )
                .frame(width: w * 0.62, height: w * 0.62)
                .offset(x: 0, y: h * 0.20)

            // 빨간 미니 목도리
            Capsule()
                .fill(scarfRed)
                .frame(width: w * 0.46, height: h * 0.10)
                .offset(x: 0, y: h * 0.02)
            RoundedRectangle(cornerRadius: 1.5)
                .fill(scarfRed)
                .frame(width: w * 0.12, height: h * 0.20)
                .rotationEffect(.degrees(-12))
                .offset(x: w * 0.14, y: h * 0.11)

            // 윗단 머리 눈덩이
            Circle()
                .fill(
                    RadialGradient(
                        colors: [snowLight, snowLight, snowShade],
                        center: UnitPoint(x: 0.35, y: 0.30),
                        startRadius: 0,
                        endRadius: w * 0.28
                    )
                )
                .frame(width: w * 0.46, height: w * 0.46)
                .offset(x: 0, y: -h * 0.14)

            // 까만 단추 눈 2개
            HStack(spacing: w * 0.12) {
                Circle().fill(Color(white: 0.12)).frame(width: max(1.4, w * 0.08), height: max(1.4, w * 0.08))
                Circle().fill(Color(white: 0.12)).frame(width: max(1.4, w * 0.08), height: max(1.4, w * 0.08))
            }
            .offset(x: w * 0.04, y: -h * 0.17)

            // 주황색 당근 코
            Capsule()
                .fill(Color(red: 0.98, green: 0.46, blue: 0.10))
                .frame(width: w * 0.18, height: max(1.4, h * 0.06))
                .rotationEffect(.degrees(8))
                .offset(x: w * 0.13, y: -h * 0.11)

            // 까만 꼬마 실크햇
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color(white: 0.14))
                    .frame(width: w * 0.32, height: h * 0.16)
                Capsule()
                    .fill(Color(white: 0.18))
                    .frame(width: w * 0.48, height: max(1.6, h * 0.06))
            }
            .rotationEffect(.degrees(-8))
            .offset(x: -w * 0.02, y: -h * 0.36)
        }
        .frame(width: w, height: h)
        .shadow(color: Color.black.opacity(0.18), radius: 1.0, x: 0, y: 0.6)
    }
}
