// 기본 내장 펫 캐릭터 종류 열거형 (삼색이, 진도백구, 백호, 반달곰, 삽살이)
import CoreGraphics
import Foundation

/// 펫 신체 랜드마크 규격 (160x232 @4x 기준 — 소켓-앵커 소품 자동 배치용)
public struct PetLandmarks: Equatable, Sendable {
    /// 얼굴 회전 피벗 (양눈 중심 @4x)
    public let facePivot4x: CGPoint
    /// 모자(정수리) 소켓 오프셋 (@4x, 삼색고양이 기준)
    public let headSocketOffset4x: CGPoint
    /// 얼굴(양눈) 소켓 오프셋 (@4x, 삼색고양이 기준)
    public let eyesSocketOffset4x: CGPoint
    /// 왼앞발 그립 소켓 오프셋 (@4x, 삼색고양이 기준)
    public let pawSocketOffset4x: CGPoint

    public init(
        facePivot4x: CGPoint,
        headSocketOffset4x: CGPoint,
        eyesSocketOffset4x: CGPoint,
        pawSocketOffset4x: CGPoint
    ) {
        self.facePivot4x = facePivot4x
        self.headSocketOffset4x = headSocketOffset4x
        self.eyesSocketOffset4x = eyesSocketOffset4x
        self.pawSocketOffset4x = pawSocketOffset4x
    }
}

public enum PetType: String, Codable, CaseIterable, Identifiable, Sendable {
    case calicoCat  = "calicoCat"  // 삼색고양이
    case jindoDog   = "jindoDog"   // 진도백구
    case whiteTiger = "whiteTiger" // 백호
    case moonBear   = "moonBear"   // 반달곰
    case sapsaree   = "sapsaree"   // 삽살이

    public var id: String { rawValue }

    /// 펫별 신체 랜드마크 단일 진실 원천 (소켓-앵커 바인딩용)
    public var landmarks: PetLandmarks {
        switch self {
        case .calicoCat:
            return PetLandmarks(
                facePivot4x: CGPoint(x: 76.0, y: 60.0),
                headSocketOffset4x: CGPoint(x: 0.0, y: 0.0),
                eyesSocketOffset4x: CGPoint(x: 0.0, y: 0.0),
                pawSocketOffset4x: CGPoint(x: 0.0, y: 0.0)
            )
        case .jindoDog:
            return PetLandmarks(
                facePivot4x: CGPoint(x: 73.0, y: 60.0),
                headSocketOffset4x: CGPoint(x: -3.5, y: 0.0),
                eyesSocketOffset4x: CGPoint(x: -3.5, y: 0.0),
                pawSocketOffset4x: CGPoint(x: -1.0, y: 1.0)
            )
        case .whiteTiger:
            return PetLandmarks(
                facePivot4x: CGPoint(x: 79.0, y: 56.0),
                headSocketOffset4x: CGPoint(x: 2.0, y: 0.0),
                eyesSocketOffset4x: CGPoint(x: 2.0, y: -3.5),
                pawSocketOffset4x: CGPoint(x: 5.0, y: 1.0)
            )
        case .moonBear:
            return PetLandmarks(
                facePivot4x: CGPoint(x: 74.0, y: 56.0),
                headSocketOffset4x: CGPoint(x: -2.75, y: 0.0),
                eyesSocketOffset4x: CGPoint(x: -2.0, y: -3.5),
                pawSocketOffset4x: CGPoint(x: 9.0, y: 16.0)
            )
        case .sapsaree:
            return PetLandmarks(
                facePivot4x: CGPoint(x: 76.0, y: 56.0),
                headSocketOffset4x: CGPoint(x: -1.5, y: 2.0),
                eyesSocketOffset4x: CGPoint(x: -1.0, y: -3.5),
                pawSocketOffset4x: CGPoint(x: 4.0, y: 0.0)
            )
        }
    }

    public var headSocketOffset4x: CGPoint { landmarks.headSocketOffset4x }
    public var eyesSocketOffset4x: CGPoint { landmarks.eyesSocketOffset4x }
    public var pawSocketOffset4x: CGPoint { landmarks.pawSocketOffset4x }
}
