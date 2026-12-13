// 기본 내장 펫 캐릭터 종류 열거형 (삼색이, 진도백구, 백호, 반달곰, 삽살이)
import CoreGraphics
import Foundation

public enum PetType: String, Codable, CaseIterable, Identifiable, Sendable {
    case calicoCat  = "calicoCat"  // 삼색고양이
    case jindoDog   = "jindoDog"   // 진도백구
    case whiteTiger = "whiteTiger" // 백호
    case moonBear   = "moonBear"   // 반달곰
    case sapsaree   = "sapsaree"   // 삽살이

    public var id: String { rawValue }

    /// 기준 펫(삼색고양이, 160x232 @4x) 대비 펫별 머리 중심 소켓 오프셋
    public var headSocketOffset4x: CGPoint {
        switch self {
        case .calicoCat:  return CGPoint(x: 0.0, y: 0.0)
        case .jindoDog:   return CGPoint(x: -3.5, y: 0.0)
        case .whiteTiger: return CGPoint(x: 2.0, y: 0.0)
        case .moonBear:   return CGPoint(x: -2.75, y: 0.0)
        case .sapsaree:   return CGPoint(x: -1.5, y: 2.0)
        }
    }

    /// 기준 펫(160x232 @4x) 대비 펫별 왼앞발(깃대 하단 그립) 실측 소켓 오프셋
    public var pawSocketOffset4x: CGPoint {
        switch self {
        case .calicoCat:  return CGPoint(x: 0.0, y: 0.0)
        case .jindoDog:   return CGPoint(x: -1.0, y: 0.0)
        case .whiteTiger: return CGPoint(x: 4.0, y: -1.0)
        case .moonBear:   return CGPoint(x: 6.0, y: 2.0)
        case .sapsaree:   return CGPoint(x: 5.0, y: -1.0)
        }
    }
}
