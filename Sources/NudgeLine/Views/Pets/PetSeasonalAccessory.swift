// 기본 내장 펫용 시즌·장식 소품(산타모자, 노란 오리, 작은 눈사람, 국기 등) 에셋 및 공통 16프레임 머리 트랙 배치 엔진
import AppKit
import SwiftUI

// MARK: - 1. 사용자 소품 선택 옵션 (자동 / 없음 / 개별·다중 소품)
public enum PetAccessoryOption: String, Codable, CaseIterable, Identifiable, Sendable {
    case auto         = "auto"         // 시즌 기간 및 국경일에 맞춰 자동 장착
    case none         = "none"         // 소품 미착용
    case santaHat     = "santaHat"     // 산타모자 단독 고정 (하위 호환)
    case nationalFlag = "nationalFlag" // 국기 단독 고정 (하위 호환)
    case custom       = "custom"       // 슬롯별 다중 수동 조합 (모자 + 앞발 등)

    public var id: String { rawValue }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .auto:         return L10n.tr(.petAccessoryAuto, lang: lang)
        case .none:         return L10n.tr(.petAccessoryNone, lang: lang)
        case .santaHat:     return L10n.tr(.petAccessorySantaHat, lang: lang)
        case .nationalFlag: return L10n.tr(.petAccessoryFlag, lang: lang)
        case .custom:       return L10n.tr(.petAccessoryAuto, lang: lang)
        }
    }

    /// [Backward-Compat] 단일 소품 기준 API (회귀 테스트 및 구버전 호출 계약 유지)
    public func resolvedAccessory(
        at date: Date = Date(),
        calendar: Calendar = Calendar.current,
        regionCode: String? = NationalHolidayCatalog.currentRegionCode
    ) -> PetSeasonalAccessory? {
        switch self {
        case .none:
            return nil
        case .auto:
            return PetSeasonalAccessory.activeAccessory(at: date, calendar: calendar, regionCode: regionCode)
        case .santaHat:
            return .santaHat
        case .nationalFlag:
            return .nationalFlag
        case .custom:
            return nil
        }
    }

    /// 다중 슬롯(모자 + 얼굴 + 앞발) 지원 소품 목록 해석
    public func resolvedAccessories(
        at date: Date = Date(),
        calendar: Calendar = Calendar.current,
        regionCode: String? = NationalHolidayCatalog.currentRegionCode,
        manualHat: PetSeasonalAccessory? = nil,
        manualEyes: PetSeasonalAccessory? = nil,
        manualPaw: PetSeasonalAccessory? = nil
    ) -> [PetSeasonalAccessory] {
        switch self {
        case .none:
            return []
        case .auto:
            if let active = PetSeasonalAccessory.activeAccessory(at: date, calendar: calendar, regionCode: regionCode) {
                return [active]
            }
            return []
        case .santaHat:
            return [.santaHat]
        case .nationalFlag:
            return [.nationalFlag]
        case .custom:
            // Z-Order: 얼굴(eyes) -> 모자(hat) -> 앞발(paw) 순으로 배치해 머리 소품이 얼굴 소품 위 레이어에 렌더링되도록 보장
            var result: [PetSeasonalAccessory] = []
            if let eyes = manualEyes, eyes.slot == .eyes {
                result.append(eyes)
            }
            if let hat = manualHat, hat.slot == .hat {
                result.append(hat)
            }
            if let paw = manualPaw, paw.slot == .paw {
                result.append(paw)
            }
            return result
        }
    }
}

public enum PetAccessorySlot: String, Codable, CaseIterable, Sendable {
    case hat  = "hat"  // 머리 위 (산타모자, 갓, 노란 오리, 작은 눈사람)
    case eyes = "eyes" // 얼굴/눈 (선글라스, 회오리 안경)
    case paw  = "paw"  // 왼앞발 (국기, 꽃·하트 소품)
}

public enum PawEmojiRenderStyle: Equatable, Sendable {
    case flagWithPole  // 일반 국가 국기 (벡터 깃대 + 이모지)
    case bouquet       // 꽃다발 (좌상단 꽃·우하단 줄기 -> 좌우 반전 + waveAngle - 45도)
    case stemVertical  // 수직 줄기 꽃 (장미 등 -> 하단 피벗 + waveAngle 그대로)
    case centered      // 중앙 대칭형 소품 (벚꽃, 데이지, 하트 -> 손바닥 안착, 몸통 기울기만 반영)
}

// MARK: - 1-2. 15개국 축하 국경일 카탈로그 (Locale.current.region 기반, 추모일 제외)
public struct NationalHolidayInfo: Equatable, Sendable {
    public let regionCode: String
    public let month: Int
    public let day: Int
    /// 108pt 말풍선 1줄 폭에 잘림 없이 들어가는 현지 짧은 기념일 명칭
    public let shortTitle: String

    public init(regionCode: String, month: Int, day: Int, shortTitle: String) {
        self.regionCode = regionCode
        self.month = month
        self.day = day
        self.shortTitle = shortTitle
    }

    public var flagEmoji: String {
        NationalHolidayCatalog.flagEmoji(for: regionCode)
    }
}

public enum NationalHolidayCatalog {
    /// macOS 시스템 지역 코드 (앱 UI 언어가 아닌 시스템 지역 기준)
    public static var currentRegionCode: String? {
        Locale.current.region?.identifier.uppercased()
    }

    /// 공식 지원 언어권 대표 15개국 (양력 고정 축하 국경일, 추모일 제외)
    public static let holidays: [NationalHolidayInfo] = [
        // 대한민국 (5대 국경일, 6/6 현충일 추모일 제외)
        NationalHolidayInfo(regionCode: "KR", month: 3,  day: 1,  shortTitle: "대한독립만세"),
        NationalHolidayInfo(regionCode: "KR", month: 7,  day: 17, shortTitle: "제헌절"),
        NationalHolidayInfo(regionCode: "KR", month: 8,  day: 15, shortTitle: "광복절"),
        NationalHolidayInfo(regionCode: "KR", month: 10, day: 3,  shortTitle: "개천절"),
        NationalHolidayInfo(regionCode: "KR", month: 10, day: 9,  shortTitle: "한글날"),
        // 미국 & 캐나다
        NationalHolidayInfo(regionCode: "US", month: 7,  day: 4,  shortTitle: "4th of July"),
        NationalHolidayInfo(regionCode: "CA", month: 7,  day: 1,  shortTitle: "Canada Day"),
        // 일본
        NationalHolidayInfo(regionCode: "JP", month: 2,  day: 11, shortTitle: "建国記念日"),
        NationalHolidayInfo(regionCode: "JP", month: 11, day: 3,  shortTitle: "文化の日"),
        // 중국 & 대만
        NationalHolidayInfo(regionCode: "CN", month: 10, day: 1,  shortTitle: "国庆节"),
        NationalHolidayInfo(regionCode: "TW", month: 10, day: 10, shortTitle: "國慶日"),
        // 유럽·아메리카·터키 확장 (추모일 제외)
        NationalHolidayInfo(regionCode: "FR", month: 7,  day: 14, shortTitle: "14 Juillet"),
        NationalHolidayInfo(regionCode: "DE", month: 10, day: 3,  shortTitle: "3. Oktober"),
        NationalHolidayInfo(regionCode: "NL", month: 4,  day: 27, shortTitle: "Koningsdag"),
        NationalHolidayInfo(regionCode: "ES", month: 10, day: 12, shortTitle: "12 Octubre"),
        NationalHolidayInfo(regionCode: "RU", month: 6,  day: 12, shortTitle: "День России"),
        NationalHolidayInfo(regionCode: "IT", month: 6,  day: 2,  shortTitle: "2 Giugno"),
        NationalHolidayInfo(regionCode: "BR", month: 9,  day: 7,  shortTitle: "7 Setembro"),
        NationalHolidayInfo(regionCode: "PT", month: 6,  day: 10, shortTitle: "10 de Junho"),
        NationalHolidayInfo(regionCode: "TR", month: 10, day: 29, shortTitle: "29 Ekim")
    ]

    /// 기준 날짜와 지역 코드에 해당하는 축하 국경일 반환
    public static func activeHoliday(
        at date: Date = Date(),
        calendar: Calendar = Calendar.current,
        regionCode: String? = currentRegionCode
    ) -> NationalHolidayInfo? {
        guard let code = regionCode?.uppercased(), !code.isEmpty else { return nil }
        let comps = calendar.dateComponents([.month, .day], from: date)
        guard let month = comps.month, let day = comps.day else { return nil }
        return holidays.first { $0.regionCode == code && $0.month == month && $0.day == day }
    }

    /// 특수 앞발 소품 코드 (꽃다발, 장미, 벚꽃, 데이지, 하트)
    public static let specialPawCodes: [String] = [
        "SPECIAL_BOUQUET",
        "SPECIAL_ROSE",
        "SPECIAL_CHERRY_BLOSSOM",
        "SPECIAL_BLOSSOM",
        "SPECIAL_HEART"
    ]

    public static func pawRenderStyle(for code: String?) -> PawEmojiRenderStyle {
        switch code {
        case "SPECIAL_BOUQUET":
            return .bouquet
        case "SPECIAL_ROSE":
            return .stemVertical
        case "SPECIAL_CHERRY_BLOSSOM", "SPECIAL_BLOSSOM", "SPECIAL_HEART":
            return .centered
        default:
            return .flagWithPole
        }
    }

    public static func isStandalonePawEmoji(for code: String?) -> Bool {
        pawRenderStyle(for: code) != .flagWithPole
    }

    /// ISO 3166-1 alpha-2 국가 코드 또는 특수 앞발 코드를 Apple Color Emoji 문자열로 변환
    public static func flagEmoji(for regionCode: String?) -> String {
        switch regionCode {
        case "SPECIAL_BOUQUET":        return "💐"
        case "SPECIAL_ROSE":           return "🌹"
        case "SPECIAL_CHERRY_BLOSSOM": return "🌸"
        case "SPECIAL_BLOSSOM":        return "🌼"
        case "SPECIAL_HEART":          return "❤️"
        default: break
        }
        let code = (regionCode ?? "KR").uppercased()
        guard code.count == 2, code.unicodeScalars.allSatisfy({ $0.value >= 65 && $0.value <= 90 }) else {
            return "🏳️"
        }
        let base: UInt32 = 127397
        var scalars = String.UnicodeScalarView()
        for scalar in code.unicodeScalars {
            if let regional = UnicodeScalar(base + scalar.value) {
                scalars.append(regional)
            }
        }
        return String(scalars)
    }

    public static func localizedSpecialPawName(for code: String, language: AppLanguage) -> String {
        switch code {
        case "SPECIAL_BOUQUET":        return L10n.tr(.petAccessoryBouquet, lang: language)
        case "SPECIAL_ROSE":           return L10n.tr(.petAccessoryRose, lang: language)
        case "SPECIAL_CHERRY_BLOSSOM": return L10n.tr(.petAccessoryCherryBlossom, lang: language)
        case "SPECIAL_BLOSSOM":        return L10n.tr(.petAccessoryDaisy, lang: language)
        case "SPECIAL_HEART":          return L10n.tr(.petAccessoryHeart, lang: language)
        default:                       return localizedRegionName(for: code, language: language)
        }
    }

    /// 축하 국경일 자동 말풍선 지원 국가 목록 (holidays 배열에서 순서 보존 자동 파생)
    public static let supportedRegionCodes: [String] = {
        var seen = Set<String>()
        var result: [String] = []
        for holiday in holidays where seen.insert(holiday.regionCode).inserted {
            result.append(holiday.regionCode)
        }
        return result
    }()

    /// Apple Foundation 내장 ISO 3166-1 alpha-2 전 세계 국가·지역 코드 목록 (2글자 영문 대문자, Apple 국기 이모지 1:1 매핑)
    private static let allISORegionCodes: [String] = {
        let codes = Locale.Region.isoRegions
            .filter { $0.subRegions.isEmpty }
            .map { $0.identifier.uppercased() }
            .filter { code in
                code.count == 2 && code.unicodeScalars.allSatisfy { $0.value >= 65 && $0.value <= 90 }
            }
        return Array(Set(codes))
    }()

    private static let flagSortCacheLock = NSLock()
    private nonisolated(unsafe) static var cachedFlagRegionCodesByLocale: [String: [String]] = [:]

    /// 현재 UI 언어 기준 가나다/알파벳순 정렬된 전 세계 국기 선택 목록 (로케일별 1회 계산 후 캐시)
    public static func allFlagRegionCodes(language: AppLanguage) -> [String] {
        let localeId = resolvedLocaleIdentifier(for: language)
        flagSortCacheLock.lock()
        if let cached = cachedFlagRegionCodesByLocale[localeId] {
            flagSortCacheLock.unlock()
            return cached
        }
        flagSortCacheLock.unlock()

        let locale = Locale(identifier: localeId)
        let named: [(code: String, name: String)] = allISORegionCodes.map { code in
            (code, locale.localizedString(forRegionCode: code) ?? code)
        }
        let sorted = named.sorted { lhs, rhs in
            let cmp = lhs.name.localizedStandardCompare(rhs.name)
            return cmp == .orderedSame ? (lhs.code < rhs.code) : (cmp == .orderedAscending)
        }.map(\.code)

        flagSortCacheLock.lock()
        cachedFlagRegionCodesByLocale[localeId] = sorted
        flagSortCacheLock.unlock()
        return sorted
    }

    public static func localizedRegionName(for regionCode: String, language: AppLanguage) -> String {
        let locale = Locale(identifier: resolvedLocaleIdentifier(for: language))
        return locale.localizedString(forRegionCode: regionCode) ?? regionCode
    }

    private static func resolvedLocaleIdentifier(for language: AppLanguage) -> String {
        switch language {
        case .system: return Locale.current.identifier
        case .sindarin: return "en"
        default: return language.resolvedCode
        }
    }
}

// MARK: - 2. 시즌 소품 정의 및 좌표 계산 (소켓 + 16프레임 공통 머리 트랙)
public enum PetSeasonalAccessory: String, CaseIterable, Identifiable, Codable, Sendable {
    case santaHat     = "santaHat"
    case gat          = "gat"
    case rubberDuck   = "rubberDuck"
    case miniSnowman  = "miniSnowman"
    case sunglasses   = "sunglasses"
    case swirlGlasses = "swirlGlasses"
    case nationalFlag = "nationalFlag"

    public var id: String { rawValue }

    public var slot: PetAccessorySlot {
        switch self {
        case .santaHat, .gat, .rubberDuck, .miniSnowman:
            return .hat
        case .sunglasses, .swirlGlasses:
            return .eyes
        case .nationalFlag:
            return .paw
        }
    }

    public static var hatAccessories: [PetSeasonalAccessory] {
        [.santaHat, .gat, .rubberDuck, .miniSnowman]
    }

    public static var eyesAccessories: [PetSeasonalAccessory] {
        [.sunglasses, .swirlGlasses]
    }

    public func title(lang: AppLanguage = .system) -> String {
        switch self {
        case .santaHat:     return L10n.tr(.petAccessorySantaHat, lang: lang)
        case .gat:          return L10n.tr(.petAccessoryGat, lang: lang)
        case .rubberDuck:   return L10n.tr(.petAccessoryRubberDuck, lang: lang)
        case .miniSnowman:  return L10n.tr(.petAccessoryMiniSnowman, lang: lang)
        case .sunglasses:   return L10n.tr(.petAccessorySunglasses, lang: lang)
        case .swirlGlasses: return L10n.tr(.petAccessorySwirlGlasses, lang: lang)
        case .nationalFlag: return L10n.tr(.petAccessoryFlag, lang: lang)
        }
    }

    /// 자동 모드에서 소품이 노출되는 고정 시즌 기간 (국기는 NationalHolidayCatalog 사용)
    public var schedule: SpecialEventScheduleWindow? {
        switch self {
        case .santaHat:
            return .dateRange(startMonth: 12, startDay: 20, endMonth: 12, endDay: 26)
        case .gat, .rubberDuck, .miniSnowman, .sunglasses, .swirlGlasses, .nationalFlag:
            return nil
        }
    }

    /// 기준 시각과 지역 코드에 활성화된 첫 번째 시즌 소품 반환 (산타모자 우선 -> 해당 국가 축하 국경일)
    public static func activeAccessory(
        at date: Date = Date(),
        calendar: Calendar = Calendar.current,
        regionCode: String? = NationalHolidayCatalog.currentRegionCode
    ) -> PetSeasonalAccessory? {
        if let santaSchedule = PetSeasonalAccessory.santaHat.schedule,
           santaSchedule.isActive(at: date, calendar: calendar) {
            return .santaHat
        }
        if NationalHolidayCatalog.activeHoliday(at: date, calendar: calendar, regionCode: regionCode) != nil {
            return .nationalFlag
        }
        return nil
    }

    /// 기준 펫(삼색고양이, 160x232 @4x) 프레임 대비 소품 좌상단 원점
    public var baseOrigin4x: CGPoint {
        switch self {
        case .santaHat:
            return CGPoint(x: 55.25, y: -10.25)
        case .gat:
            // 레퍼런스 실측 기준: 160x232 @4x 펫 프레임 위 시계방향 17도 기울기로 이마 위 깊숙이 안착
            return CGPoint(x: 8.5, y: -34.5)
        case .rubberDuck:
            // 펫 정수리(y≈30 @4x) 중앙 위 안착
            return CGPoint(x: 50.0, y: -32.0)
        case .miniSnowman:
            // 펫 정수리(y≈30 @4x) 중앙 위 안착 (2단 눈사람)
            return CGPoint(x: 52.0, y: -48.0)
        case .sunglasses:
            // 레퍼런스 실측 기준: 삼색고양이 양눈 중심(76.0, 59.8 @4x), 15도 기울기
            return CGPoint(x: 23.0, y: 41.0)
        case .swirlGlasses:
            // 레퍼런스 실측 기준: 삼색고양이 양눈 중심(75.0, 57.8 @4x), 15도 기울기
            return CGPoint(x: 16.0, y: 27.3)
        case .nationalFlag:
            // 펫 기준 왼앞발 손바닥 중심(99, 126 @4x)에 깃대 맨 아래 끝(x=0.14, y=1.0) 밀착
            return CGPoint(x: 87.0, y: 30.0)
        }
    }

    /// 160x232 @4x 펫 프레임 기준 소품 렌더링 크기
    public var baseSize4x: CGSize {
        switch self {
        case .santaHat:
            return CGSize(width: 103.75, height: 131.75)
        case .gat:
            return CGSize(width: 174.0, height: 106.5)
        case .rubberDuck:
            return CGSize(width: 76.0, height: 68.0)
        case .miniSnowman:
            return CGSize(width: 70.0, height: 84.0)
        case .sunglasses:
            return CGSize(width: 106.0, height: 37.5)
        case .swirlGlasses:
            return CGSize(width: 118.0, height: 61.0)
        case .nationalFlag:
            return CGSize(width: 84.0, height: 96.0)
        }
    }

    /// 디코딩 캐시된 소품 NSImage 반환
    public var image: NSImage? {
        switch self {
        case .santaHat:
            return Self.cachedSantaHatImage
        case .gat:
            return GatAccessoryAsset.cachedImage
        case .sunglasses:
            return EyewearAccessoryAsset.cachedSunglassesImage
        case .swirlGlasses:
            return EyewearAccessoryAsset.cachedSwirlGlassesImage
        case .rubberDuck, .miniSnowman, .nationalFlag:
            return nil
        }
    }

    /// 기본 16프레임 머리 트랙 (하위 호환 및 단위 테스트용 — 삼색고양이 기준)
    public static let headTrack4x: [(dx: CGFloat, dy: CGFloat, ccwDeg: Double)] = headTrack4x(for: .calicoCat)

    /// 펫별 모자 중심점 기준 서브픽셀 실측 + 2차 푸리에 스무딩 16프레임 머리 트랙 (160x232 @4x)
    public static func headTrack4x(for petType: PetType) -> [(dx: CGFloat, dy: CGFloat, ccwDeg: Double)] {
        switch petType {
        case .calicoCat:  return catTrack4x
        case .jindoDog:   return dogTrack4x
        case .whiteTiger: return tigerTrack4x
        case .moonBear:   return bearTrack4x
        case .sapsaree:   return sapsareeTrack4x
        }
    }

    private static let catTrack4x: [(dx: CGFloat, dy: CGFloat, ccwDeg: Double)] = [
        (  0.00,   0.00,   0.00),
        ( -0.82,   0.77,   0.53),
        ( -1.74,   1.41,   1.26),
        ( -2.61,   1.77,   2.06),
        ( -3.31,   1.77,   2.81),
        ( -3.72,   1.41,   3.46),
        ( -3.79,   0.77,   3.93),
        ( -3.50,   0.00,   4.17),
        ( -2.90,  -0.75,   4.13),
        ( -2.08,  -1.38,   3.77),
        ( -1.16,  -1.81,   3.12),
        ( -0.29,  -2.02,   2.25),
        (  0.41,  -2.02,   1.31),
        (  0.82,  -1.81,   0.49),
        (  0.89,  -1.38,  -0.05),
        (  0.60,  -0.75,  -0.22)
    ]

    private static let dogTrack4x: [(dx: CGFloat, dy: CGFloat, ccwDeg: Double)] = [
        (  0.00,   0.00,   0.00),
        ( -1.31,   0.86,   0.95),
        ( -2.59,   1.44,   2.10),
        ( -3.50,   1.62,   3.10),
        ( -3.86,   1.39,   3.72),
        ( -3.76,   0.90,   3.97),
        ( -3.41,   0.31,   3.97),
        ( -3.04,  -0.26,   3.93),
        ( -2.72,  -0.75,   3.91),
        ( -2.37,  -1.19,   3.83),
        ( -1.84,  -1.59,   3.52),
        ( -1.04,  -1.94,   2.84),
        ( -0.07,  -2.15,   1.82),
        (  0.78,  -2.08,   0.71),
        (  1.19,  -1.66,  -0.14),
        (  0.92,  -0.92,  -0.41)
    ]

    private static let tigerTrack4x: [(dx: CGFloat, dy: CGFloat, ccwDeg: Double)] = [
        (  0.00,   0.00,   0.00),
        ( -0.89,   0.90,   0.49),
        ( -1.87,   1.62,   1.19),
        ( -2.80,   1.99,   1.96),
        ( -3.54,   1.94,   2.70),
        ( -3.96,   1.52,   3.33),
        ( -4.02,   0.86,   3.81),
        ( -3.69,   0.12,   4.07),
        ( -3.03,  -0.58,   4.08),
        ( -2.15,  -1.15,   3.79),
        ( -1.16,  -1.59,   3.20),
        ( -0.23,  -1.89,   2.37),
        (  0.50,  -2.02,   1.46),
        (  0.93,  -1.92,   0.62),
        (  0.98,  -1.54,   0.05),
        (  0.66,  -0.87,  -0.17)
    ]

    private static let bearTrack4x: [(dx: CGFloat, dy: CGFloat, ccwDeg: Double)] = [
        (  0.00,   0.00,   0.00),
        ( -1.45,   0.90,   0.47),
        ( -3.17,   1.62,   1.23),
        ( -4.81,   1.99,   2.13),
        ( -6.07,   1.94,   2.99),
        ( -6.81,   1.52,   3.65),
        ( -7.00,   0.86,   4.03),
        ( -6.71,   0.12,   4.10),
        ( -6.01,  -0.58,   3.89),
        ( -4.99,  -1.15,   3.46),
        ( -3.70,  -1.59,   2.86),
        ( -2.24,  -1.89,   2.15),
        ( -0.80,  -2.02,   1.40),
        (  0.37,  -1.92,   0.70),
        (  0.98,  -1.54,   0.16),
        (  0.87,  -0.87,  -0.10)
    ]

    private static let sapsareeTrack4x: [(dx: CGFloat, dy: CGFloat, ccwDeg: Double)] = [
        (  0.00,   0.00,   0.00),
        (  0.00,   0.25,  -2.26),
        (  0.00,   0.89,  -4.34),
        (  0.00,   1.91,  -5.95),
        (  0.00,   2.94,  -6.95),
        (  0.00,   3.46,  -7.27),
        (  0.00,   3.06,  -6.90),
        (  0.00,   1.74,  -5.86),
        (  0.00,  -0.10,  -4.22),
        (  0.00,  -1.80,  -2.14),
        (  0.00,  -2.80,   0.12),
        (  0.00,  -2.86,   2.16),
        (  0.00,  -2.18,   3.58),
        (  0.00,  -1.24,   4.07),
        (  0.00,  -0.49,   3.53),
        (  0.00,  -0.13,   2.07)
    ]

    /// 펫별 얼굴 회전 피벗(양눈 중심 @4x) — PetLandmarks 단일 진실 원천 참조
    private static func facePivot4x(for petType: PetType) -> CGPoint {
        petType.landmarks.facePivot4x
    }

    /// 펫별 갓 가로 중심 미세 보정 (@4x)
    private func crownTopOffsetX4x(for petType: PetType) -> CGFloat {
        switch self {
        case .gat:
            switch petType {
            case .calicoCat:  return 0.0
            case .jindoDog:   return 2.0
            case .whiteTiger: return 0.0
            case .moonBear:   return 1.5
            case .sapsaree:   return 4.5
            }
        default:
            return 0.0
        }
    }

    /// 펫별 정수리 높이·머리 크기 차이 보정 (@4x, 산타모자 기존 위치 보존)
    private func crownTopOffsetY4x(for petType: PetType) -> CGFloat {
        switch self {
        case .gat:
            // 고양이·진도백구(상대적으로 작은 머리) 대비 호랑이·반달곰·삽살이 상단 보정
            switch petType {
            case .calicoCat, .jindoDog: return 0.0
            case .whiteTiger, .moonBear: return -5.5
            case .sapsaree: return -5.5
            }
        case .rubberDuck, .miniSnowman:
            switch petType {
            case .calicoCat: return 9.0
            case .jindoDog:  return 8.0
            case .whiteTiger, .moonBear, .sapsaree: return 0.0
            }
        case .santaHat, .sunglasses, .swirlGlasses, .nationalFlag:
            return 0.0
        }
    }

    /// 소품 자체 기본 착용 기울기 (시계방향 각도)
    private var baseTiltDegrees: Double {
        switch self {
        case .gat:
            return 17.0
        case .sunglasses, .swirlGlasses:
            return 15.0
        default:
            return 0.0
        }
    }

    /// 펫 종류·프레임·렌더링 크기에 맞춘 소품 배치(원점, 크기, SwiftUI 시계방향 회전각) 산출
    public func layout(for petType: PetType, frameIndex: Int, petFrameSize: CGSize) -> (origin: CGPoint, size: CGSize, angle: Angle) {
        let scale = petFrameSize.width / 160.0
        let tracks = Self.headTrack4x(for: petType)
        let safeIndex = ((frameIndex % tracks.count) + tracks.count) % tracks.count
        let track = tracks[safeIndex]
        let socket: CGPoint
        switch slot {
        case .eyes:
            socket = petType.eyesSocketOffset4x
        case .hat, .paw:
            socket = petType.headSocketOffset4x
        }
        let crownDx = crownTopOffsetX4x(for: petType)
        let crownDy = crownTopOffsetY4x(for: petType)

        // 얼굴 중심(facePivot4x) 기준 강체 2D 회전 보정:
        // 모자(산타모자·갓·오리·눈사람)와 얼굴(선글라스·회오리 안경) 모두 펫 얼굴과 단일 강체처럼 0px 오차로 동기화
        let staticX4x = baseOrigin4x.x + socket.x + crownDx
        let staticY4x = baseOrigin4x.y + socket.y + crownDy
        let itemCenterX4x = staticX4x + baseSize4x.width * 0.5
        let itemCenterY4x = staticY4x + baseSize4x.height * 0.5
        let pivot = Self.facePivot4x(for: petType)
        let relX = itemCenterX4x - pivot.x
        let relY = itemCenterY4x - pivot.y
        let cwRad = -track.ccwDeg * .pi / 180.0
        let cosA = cos(cwRad)
        let sinA = sin(cwRad)
        let rigidDx = relX * (cosA - 1.0) - relY * sinA
        let rigidDy = relX * sinA + relY * (cosA - 1.0)

        let origin = CGPoint(
            x: (staticX4x + track.dx + rigidDx) * scale,
            y: (staticY4x + track.dy + rigidDy) * scale
        )
        let size = CGSize(
            width: baseSize4x.width * scale,
            height: baseSize4x.height * scale
        )
        // SwiftUI rotationEffect는 시계방향이 양수이므로 반시계 실측각의 부호를 반전
        return (origin, size, Angle.degrees(baseTiltDegrees - track.ccwDeg))
    }

    /// 커스텀 펫(.nudgepet) 소켓 오프셋·각도 보정 및 16프레임 강체 2D 회전 기준 소품 배치 산출
    public func layout(
        headSocketOffset4x: CGPoint,
        angleOffsetDeg: Double = 0.0,
        headTrack4x: [CustomPetHeadTrackPoint],
        frameIndex: Int,
        petFrameSize: CGSize
    ) -> (origin: CGPoint, size: CGSize, angle: Angle) {
        let scale = petFrameSize.width / 160.0
        let track: CustomPetHeadTrackPoint
        if !headTrack4x.isEmpty {
            let safeIndex = ((frameIndex % headTrack4x.count) + headTrack4x.count) % headTrack4x.count
            track = headTrack4x[safeIndex]
        } else {
            track = CustomPetHeadTrackPoint(dx: 0.0, dy: 0.0, ccwDeg: 0.0)
        }

        // 내장 펫과 동일한 얼굴 중심 피벗 기준 강체 2D 회전 보정
        let staticX4x = baseOrigin4x.x + headSocketOffset4x.x
        let staticY4x = baseOrigin4x.y + headSocketOffset4x.y
        let itemCenterX4x = staticX4x + baseSize4x.width * 0.5
        let itemCenterY4x = staticY4x + baseSize4x.height * 0.5
        let pivot = CGPoint(x: 76.0 + headSocketOffset4x.x, y: 58.0 + headSocketOffset4x.y)
        let relX = itemCenterX4x - pivot.x
        let relY = itemCenterY4x - pivot.y
        let cwRad = -track.ccwDeg * .pi / 180.0
        let cosA = cos(cwRad)
        let sinA = sin(cwRad)
        let rigidDx = relX * (cosA - 1.0) - relY * sinA
        let rigidDy = relX * sinA + relY * (cosA - 1.0)

        let origin = CGPoint(
            x: (staticX4x + CGFloat(track.dx) + rigidDx) * scale,
            y: (staticY4x + CGFloat(track.dy) + rigidDy) * scale
        )
        let size = CGSize(
            width: baseSize4x.width * scale,
            height: baseSize4x.height * scale
        )
        return (origin, size, Angle.degrees(baseTiltDegrees + angleOffsetDeg - track.ccwDeg))
    }

    /// 내장 펫 왼앞발(paw) 소켓 기준 국기·소품 배치 산출 (몸통 16프레임 움직임과 1:1 동기화, 독립 시소 운동 없음)
    public static func flagLayout(
        for petType: PetType,
        frameIndex: Int,
        petFrameSize: CGSize
    ) -> (origin: CGPoint, size: CGSize, waveAngle: Angle) {
        let scale = petFrameSize.width / 160.0
        let base = PetSeasonalAccessory.nationalFlag.baseOrigin4x
        let baseSize = PetSeasonalAccessory.nationalFlag.baseSize4x
        let paw = petType.pawSocketOffset4x
        let tracks = Self.headTrack4x(for: petType)
        let safeIndex = ((frameIndex % tracks.count) + tracks.count) % tracks.count
        let track = tracks[safeIndex]

        let origin = CGPoint(
            x: (base.x + paw.x + track.dx * 0.75) * scale,
            y: (base.y + paw.y + track.dy * 0.45) * scale
        )
        let size = CGSize(
            width: baseSize.width * scale,
            height: baseSize.height * scale
        )
        // 인위적 시소 운동 대신 몸통 흔들림과 동일한 각도 변화만 반영
        let bodyAngleDeg = 100.0 - track.ccwDeg * 0.65
        return (origin, size, Angle.degrees(bodyAngleDeg))
    }

    /// 커스텀 펫 왼앞발(paw) 소켓 기준 국기·소품 배치 산출 (몸통 트랙 + 각도 보정 동기화)
    public static func flagLayout(
        pawSocketOffset4x: CGPoint,
        angleOffsetDeg: Double = 0.0,
        headTrack4x: [CustomPetHeadTrackPoint] = [],
        frameIndex: Int,
        petFrameSize: CGSize
    ) -> (origin: CGPoint, size: CGSize, waveAngle: Angle) {
        let scale = petFrameSize.width / 160.0
        let base = PetSeasonalAccessory.nationalFlag.baseOrigin4x
        let baseSize = PetSeasonalAccessory.nationalFlag.baseSize4x
        let track: CustomPetHeadTrackPoint
        if !headTrack4x.isEmpty {
            let safeIndex = ((frameIndex % headTrack4x.count) + headTrack4x.count) % headTrack4x.count
            track = headTrack4x[safeIndex]
        } else {
            track = CustomPetHeadTrackPoint(dx: 0.0, dy: 0.0, ccwDeg: 0.0)
        }

        let origin = CGPoint(
            x: (base.x + pawSocketOffset4x.x + CGFloat(track.dx) * 0.75) * scale,
            y: (base.y + pawSocketOffset4x.y + CGFloat(track.dy) * 0.45) * scale
        )
        let size = CGSize(
            width: baseSize.width * scale,
            height: baseSize.height * scale
        )
        let bodyAngleDeg = 100.0 + angleOffsetDeg - track.ccwDeg * 0.65
        return (origin, size, Angle.degrees(bodyAngleDeg))
    }

    // MARK: - 3. Base64 투명 PNG 에셋 캐시
    private static let cachedSantaHatImage: NSImage? = {
        guard let data = Data(base64Encoded: santaHatBase64) else { return nil }
        return NSImage(data: data)
    }()

    private static let santaHatBase64: String = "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"
}
