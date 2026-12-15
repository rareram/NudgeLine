// .nudgepet v1 단일 JSON 번들 포맷 및 5단계 보안 검증 파서 (외부 의존성 0개, MAS 100% 호환)
import AppKit
import Foundation
import UniformTypeIdentifiers

public struct CustomPetHeadTrackPoint: Codable, Hashable, Sendable {
    public var dx: Double
    public var dy: Double
    public var ccwDeg: Double

    public init(dx: Double, dy: Double, ccwDeg: Double) {
        self.dx = dx
        self.dy = dy
        self.ccwDeg = ccwDeg
    }
}

public struct NudgePetSocketPoint: Codable, Hashable, Sendable {
    public var x: Double
    public var y: Double
    public var angleDeg: Double?

    public init(x: Double, y: Double, angleDeg: Double? = nil) {
        self.x = x
        self.y = y
        if let angleDeg, angleDeg.isFinite, angleDeg != 0.0 {
            self.angleDeg = angleDeg
        } else {
            self.angleDeg = nil
        }
    }
}

/// 3슬롯 소품 배치 정보 (모자 / 안경 / 왼앞발 들기) 및 소품별 미세 오프셋
public struct NudgePetAccessoryConfig: Codable, Hashable, Sendable {
    public var enabled: Bool
    public var hat: NudgePetSocketPoint?
    public var eyes: NudgePetSocketPoint?
    public var paw: NudgePetSocketPoint?
    public var itemOffsets: [String: NudgePetSocketPoint]?

    public init(
        enabled: Bool = true,
        hat: NudgePetSocketPoint? = NudgePetSocketPoint(x: 0, y: 0),
        eyes: NudgePetSocketPoint? = NudgePetSocketPoint(x: 0, y: 0),
        paw: NudgePetSocketPoint? = NudgePetSocketPoint(x: 0, y: 0),
        itemOffsets: [String: NudgePetSocketPoint]? = nil
    ) {
        self.enabled = enabled
        self.hat = hat
        self.eyes = eyes
        self.paw = paw
        self.itemOffsets = itemOffsets
    }
}

public enum NudgePetValidationError: Error, Equatable, Sendable {
    case fileTooLarge
    case invalidJSON
    case unsupportedSchemaVersion(Int)
    case invalidFrameCount(Int)
    case invalidFrameImage(Int)
    case frameResolutionTooLarge(Int)
    case encodingFailed
}

public struct DecodedNudgePet {
    public let name: String
    public let fps: Double
    public let leftHideOffset: Double
    public let rightHideOffset: Double
    public let supportsAccessories: Bool
    public let headSocketOffsetX4x: Double
    public let headSocketOffsetY4x: Double
    public let headSocketAngleDeg: Double
    public let eyesSocketOffsetX4x: Double
    public let eyesSocketOffsetY4x: Double
    public let eyesSocketAngleDeg: Double
    public let pawSocketOffsetX4x: Double
    public let pawSocketOffsetY4x: Double
    public let pawSocketAngleDeg: Double
    public let accessoryItemOffsets4x: [String: NudgePetSocketPoint]
    public let headTrack4x: [CustomPetHeadTrackPoint]
    public let snackEmoji: String
    public let sound: String
    public let frames: [NSImage]
}

public struct NudgePetPackage: Codable, Sendable {
    public static let currentSchemaVersion: Int = 1
    public static let fileExtension: String = "nudgepet"
    public static let maxPackageBytes: Int = 10 * 1024 * 1024 // 10MB
    public static let maxFrameCount: Int = 30
    public static let maxFrameDimension: Int = 1024
    public static let guideURL = URL(string: "https://github.com/rareram/NudgePet-Maker")!
    public static let guideURLKorean = URL(string: "https://github.com/rareram/NudgePet-Maker/blob/main/README_KR.md")!

    public static func guideURL(for language: AppLanguage) -> URL {
        language.isKorean ? guideURLKorean : guideURL
    }

    public static var contentType: UTType {
        UTType(filenameExtension: fileExtension) ?? .json
    }

    public let schemaVersion: Int
    public let name: String
    public let fps: Double
    public let leftHideOffset: Double?
    public let rightHideOffset: Double?
    public let accessories: NudgePetAccessoryConfig?
    public let headSocket4x: NudgePetSocketPoint?
    public let headTrack4x: [CustomPetHeadTrackPoint]?
    public let snackEmoji: String?
    public let sound: String?
    public let framesBase64: [String]

    public init(
        schemaVersion: Int = NudgePetPackage.currentSchemaVersion,
        name: String,
        fps: Double = 8.0,
        leftHideOffset: Double? = -23.0,
        rightHideOffset: Double? = 6.0,
        accessories: NudgePetAccessoryConfig? = NudgePetAccessoryConfig(),
        headSocket4x: NudgePetSocketPoint? = nil,
        headTrack4x: [CustomPetHeadTrackPoint]? = nil,
        snackEmoji: String? = "🐾",
        sound: String? = "",
        framesBase64: [String]
    ) {
        self.schemaVersion = schemaVersion
        self.name = name
        self.fps = fps
        self.leftHideOffset = leftHideOffset
        self.rightHideOffset = rightHideOffset
        self.accessories = accessories
        self.headSocket4x = headSocket4x
        self.headTrack4x = headTrack4x
        self.snackEmoji = snackEmoji
        self.sound = sound
        self.framesBase64 = framesBase64
    }

    // MARK: - 5단계 보안 검증 디코더
    public static func decodeAndValidate(fileURL: URL) throws -> DecodedNudgePet {
        let accessed = fileURL.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }

        // 1단계(사전): 메모리 적재 전 파일 크기 10MB 상한 검증
        if let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
           let fileSize = values.fileSize,
           fileSize > maxPackageBytes {
            throw NudgePetValidationError.fileTooLarge
        }

        let data = try Data(contentsOf: fileURL)
        return try decodeAndValidate(data: data)
    }

    public static func decodeAndValidate(data: Data) throws -> DecodedNudgePet {
        // 1단계: 전체 페이로드 크기 상한 (10MB)
        guard data.count <= maxPackageBytes else {
            throw NudgePetValidationError.fileTooLarge
        }

        // 2단계: 순수 JSONDecoder 스키마 검증 (코드 실행 불가)
        let pkg: NudgePetPackage
        do {
            pkg = try JSONDecoder().decode(NudgePetPackage.self, from: data)
        } catch {
            throw NudgePetValidationError.invalidJSON
        }

        guard pkg.schemaVersion == currentSchemaVersion else {
            throw NudgePetValidationError.unsupportedSchemaVersion(pkg.schemaVersion)
        }

        // 3단계: 프레임 수 범위 검증 (1~30장)
        guard !pkg.framesBase64.isEmpty && pkg.framesBase64.count <= maxFrameCount else {
            throw NudgePetValidationError.invalidFrameCount(pkg.framesBase64.count)
        }

        // 4단계: 각 프레임 PNG 매직바이트 + 픽셀 디코드 + 해상도 상한(1024px) + 재인코딩 정제
        let pngSignature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]
        var validatedImages: [NSImage] = []
        validatedImages.reserveCapacity(pkg.framesBase64.count)

        for (index, rawB64) in pkg.framesBase64.enumerated() {
            let cleanedB64 = stripDataURLPrefix(rawB64)
            guard let frameData = Data(base64Encoded: cleanedB64, options: .ignoreUnknownCharacters),
                  frameData.count >= pngSignature.count,
                  Array(frameData.prefix(pngSignature.count)) == pngSignature,
                  let bitmap = NSBitmapImageRep(data: frameData) else {
                throw NudgePetValidationError.invalidFrameImage(index)
            }

            guard bitmap.pixelsWide > 0, bitmap.pixelsHigh > 0,
                  bitmap.pixelsWide <= maxFrameDimension,
                  bitmap.pixelsHigh <= maxFrameDimension else {
                throw NudgePetValidationError.frameResolutionTooLarge(index)
            }

            // 깨끗한 PNG로 재인코딩해 숨겨진 메타데이터/트레일러 제거
            guard let sanitizedPNG = bitmap.representation(using: .png, properties: [:]),
                  let cleanImage = NSImage(data: sanitizedPNG) else {
                throw NudgePetValidationError.invalidFrameImage(index)
            }
            validatedImages.append(cleanImage)
        }

        // 5단계: 문자열 제어문자 제거·길이 제한 및 수치 안전 클램핑
        let safeName = sanitizeText(pkg.name, maxLength: 40, fallback: "Custom Pet")
        let safeFps = clamp(pkg.fps, min: 1.0, max: 60.0, fallback: 8.0)
        let safeLeftOffset = clamp(pkg.leftHideOffset ?? -23.0, min: -60.0, max: 60.0, fallback: -23.0)
        let safeRightOffset = clamp(pkg.rightHideOffset ?? 6.0, min: -60.0, max: 60.0, fallback: 6.0)

        let acc = pkg.accessories
        let safeSupportsAccessories = acc?.enabled ?? true
        let hatSocket = acc?.hat ?? pkg.headSocket4x
        let safeHatX = clamp(hatSocket?.x ?? 0.0, min: -40.0, max: 40.0, fallback: 0.0)
        let safeHatY = clamp(hatSocket?.y ?? 0.0, min: -40.0, max: 40.0, fallback: 0.0)
        let safeHatAngle = clamp(hatSocket?.angleDeg ?? 0.0, min: -45.0, max: 45.0, fallback: 0.0)
        let safeEyesX = clamp(acc?.eyes?.x ?? 0.0, min: -40.0, max: 40.0, fallback: 0.0)
        let safeEyesY = clamp(acc?.eyes?.y ?? 0.0, min: -40.0, max: 40.0, fallback: 0.0)
        let safeEyesAngle = clamp(acc?.eyes?.angleDeg ?? 0.0, min: -45.0, max: 45.0, fallback: 0.0)
        let safePawX = clamp(acc?.paw?.x ?? 0.0, min: -40.0, max: 40.0, fallback: 0.0)
        let safePawY = clamp(acc?.paw?.y ?? 0.0, min: -40.0, max: 40.0, fallback: 0.0)
        let safePawAngle = clamp(acc?.paw?.angleDeg ?? 0.0, min: -45.0, max: 45.0, fallback: 0.0)

        var safeItemOffsets: [String: NudgePetSocketPoint] = [:]
        if let rawOffsets = acc?.itemOffsets {
            for (rawKey, pt) in rawOffsets.prefix(32) {
                let key = sanitizeText(rawKey, maxLength: 32, fallback: "")
                guard !key.isEmpty else { continue }
                let cx = clamp(pt.x, min: -40.0, max: 40.0, fallback: 0.0)
                let cy = clamp(pt.y, min: -40.0, max: 40.0, fallback: 0.0)
                let ca = clamp(pt.angleDeg ?? 0.0, min: -45.0, max: 45.0, fallback: 0.0)
                if cx != 0.0 || cy != 0.0 || ca != 0.0 {
                    safeItemOffsets[key] = NudgePetSocketPoint(x: cx, y: cy, angleDeg: ca)
                }
            }
        }

        let safeTrack: [CustomPetHeadTrackPoint] = (pkg.headTrack4x ?? []).prefix(maxFrameCount).map { pt in
            CustomPetHeadTrackPoint(
                dx: clamp(pt.dx, min: -40.0, max: 40.0, fallback: 0.0),
                dy: clamp(pt.dy, min: -40.0, max: 40.0, fallback: 0.0),
                ccwDeg: clamp(pt.ccwDeg, min: -45.0, max: 45.0, fallback: 0.0)
            )
        }
        let safeSnack = sanitizeText(pkg.snackEmoji ?? "", maxLength: 4, fallback: "🐾")
        let safeSound = sanitizeText(pkg.sound ?? "", maxLength: 20, fallback: "")

        return DecodedNudgePet(
            name: safeName,
            fps: safeFps,
            leftHideOffset: safeLeftOffset,
            rightHideOffset: safeRightOffset,
            supportsAccessories: safeSupportsAccessories,
            headSocketOffsetX4x: safeHatX,
            headSocketOffsetY4x: safeHatY,
            headSocketAngleDeg: safeHatAngle,
            eyesSocketOffsetX4x: safeEyesX,
            eyesSocketOffsetY4x: safeEyesY,
            eyesSocketAngleDeg: safeEyesAngle,
            pawSocketOffsetX4x: safePawX,
            pawSocketOffsetY4x: safePawY,
            pawSocketAngleDeg: safePawAngle,
            accessoryItemOffsets4x: safeItemOffsets,
            headTrack4x: safeTrack,
            snackEmoji: safeSnack,
            sound: safeSound,
            frames: validatedImages
        )
    }

    // MARK: - .nudgepet Export 인코더
    public static func encode(pet: CustomPet, frames: [NSImage]) throws -> Data {
        guard !frames.isEmpty && frames.count <= maxFrameCount else {
            throw NudgePetValidationError.invalidFrameCount(frames.count)
        }

        var encodedFrames: [String] = []
        encodedFrames.reserveCapacity(frames.count)

        for img in frames {
            guard let tiff = img.tiffRepresentation,
                  let bitmap = NSBitmapImageRep(data: tiff),
                  let pngData = bitmap.representation(using: .png, properties: [:]) else {
                throw NudgePetValidationError.encodingFailed
            }
            encodedFrames.append(pngData.base64EncodedString())
        }

        let hatSocket = NudgePetSocketPoint(
            x: clamp(pet.headSocketOffsetX4x, min: -40.0, max: 40.0, fallback: 0.0),
            y: clamp(pet.headSocketOffsetY4x, min: -40.0, max: 40.0, fallback: 0.0),
            angleDeg: clamp(pet.headSocketAngleDeg, min: -45.0, max: 45.0, fallback: 0.0)
        )
        var cleanItemOffsets: [String: NudgePetSocketPoint] = [:]
        for (rawKey, pt) in pet.accessoryItemOffsets4x.prefix(32) {
            let key = sanitizeText(rawKey, maxLength: 32, fallback: "")
            guard !key.isEmpty else { continue }
            let cx = clamp(pt.x, min: -40.0, max: 40.0, fallback: 0.0)
            let cy = clamp(pt.y, min: -40.0, max: 40.0, fallback: 0.0)
            let ca = clamp(pt.angleDeg ?? 0.0, min: -45.0, max: 45.0, fallback: 0.0)
            if cx != 0.0 || cy != 0.0 || ca != 0.0 {
                cleanItemOffsets[key] = NudgePetSocketPoint(x: cx, y: cy, angleDeg: ca)
            }
        }

        let accessories = NudgePetAccessoryConfig(
            enabled: pet.supportsAccessories,
            hat: hatSocket,
            eyes: NudgePetSocketPoint(
                x: clamp(pet.eyesSocketOffsetX4x, min: -40.0, max: 40.0, fallback: 0.0),
                y: clamp(pet.eyesSocketOffsetY4x, min: -40.0, max: 40.0, fallback: 0.0),
                angleDeg: clamp(pet.eyesSocketAngleDeg, min: -45.0, max: 45.0, fallback: 0.0)
            ),
            paw: NudgePetSocketPoint(
                x: clamp(pet.pawSocketOffsetX4x, min: -40.0, max: 40.0, fallback: 0.0),
                y: clamp(pet.pawSocketOffsetY4x, min: -40.0, max: 40.0, fallback: 0.0),
                angleDeg: clamp(pet.pawSocketAngleDeg, min: -45.0, max: 45.0, fallback: 0.0)
            ),
            itemOffsets: cleanItemOffsets.isEmpty ? nil : cleanItemOffsets
        )

        let package = NudgePetPackage(
            schemaVersion: currentSchemaVersion,
            name: sanitizeText(pet.name, maxLength: 40, fallback: "Custom Pet"),
            fps: clamp(pet.fps, min: 1.0, max: 60.0, fallback: 8.0),
            leftHideOffset: clamp(pet.leftHideOffset, min: -60.0, max: 60.0, fallback: -23.0),
            rightHideOffset: clamp(pet.rightHideOffset, min: -60.0, max: 60.0, fallback: 6.0),
            accessories: accessories,
            headSocket4x: hatSocket,
            headTrack4x: pet.headTrack4x.isEmpty ? nil : pet.headTrack4x,
            snackEmoji: sanitizeText(pet.snackEmoji, maxLength: 4, fallback: "🐾"),
            sound: sanitizeText(pet.sound, maxLength: 20, fallback: ""),
            framesBase64: encodedFrames
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(package)
        guard data.count <= maxPackageBytes else {
            throw NudgePetValidationError.fileTooLarge
        }
        return data
    }

    // MARK: - 내부 정제 유틸리티
    private static func stripDataURLPrefix(_ raw: String) -> String {
        if let range = raw.range(of: "base64,") {
            return String(raw[range.upperBound...])
        }
        return raw
    }

    private static func sanitizeText(_ raw: String, maxLength: Int, fallback: String) -> String {
        let filteredScalars = raw.unicodeScalars.filter { !CharacterSet.controlCharacters.contains($0) }
        let trimmed = String(String.UnicodeScalarView(filteredScalars)).trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return fallback
        }
        return String(trimmed.prefix(maxLength))
    }

    private static func clamp(_ value: Double, min minVal: Double, max maxVal: Double, fallback: Double) -> Double {
        guard value.isFinite else { return fallback }
        return Swift.min(maxVal, Swift.max(minVal, value))
    }
}
