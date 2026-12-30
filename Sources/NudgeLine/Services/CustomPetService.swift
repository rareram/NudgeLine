// 사용자 정의 펫 모델, 디스크 파일 영속화 및 프레임 메모리 캐싱 서비스
import Foundation
import AppKit
import Combine

// MARK: - 1. 사용자 정의 펫 메타데이터 모델 (CustomPet)
public struct CustomPet: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public var name: String
    public var fps: Double
    public var frameCount: Int
    public var createdAt: Date
    public var leftHideOffset: Double
    public var rightHideOffset: Double
    public var supportsAccessories: Bool
    public var headSocketOffsetX4x: Double
    public var headSocketOffsetY4x: Double
    public var headSocketAngleDeg: Double
    public var eyesSocketOffsetX4x: Double
    public var eyesSocketOffsetY4x: Double
    public var eyesSocketAngleDeg: Double
    public var pawSocketOffsetX4x: Double
    public var pawSocketOffsetY4x: Double
    public var pawSocketAngleDeg: Double
    public var accessoryItemOffsets4x: [String: NudgePetSocketPoint]
    public var headTrack4x: [CustomPetHeadTrackPoint]
    public var snackEmoji: String
    public var sound: String

    public init(
        id: String = UUID().uuidString,
        name: String,
        fps: Double = 8.0,
        frameCount: Int,
        createdAt: Date = Date(),
        leftHideOffset: Double = -23.0,
        rightHideOffset: Double = 6.0,
        supportsAccessories: Bool = true,
        headSocketOffsetX4x: Double = 0.0,
        headSocketOffsetY4x: Double = 0.0,
        headSocketAngleDeg: Double = 0.0,
        eyesSocketOffsetX4x: Double = 0.0,
        eyesSocketOffsetY4x: Double = 0.0,
        eyesSocketAngleDeg: Double = 0.0,
        pawSocketOffsetX4x: Double = 0.0,
        pawSocketOffsetY4x: Double = 0.0,
        pawSocketAngleDeg: Double = 0.0,
        accessoryItemOffsets4x: [String: NudgePetSocketPoint] = [:],
        headTrack4x: [CustomPetHeadTrackPoint] = [],
        snackEmoji: String = "🐾",
        sound: String = ""
    ) {
        self.id = id
        self.name = name
        // 비정상 입력 및 과도한 메모리 할당 방지를 위한 fps(1.0~60.0) 및 프레임 수(최대 120장) 범위 제한
        self.fps = (fps.isFinite && fps > 0) ? min(60.0, max(1.0, fps)) : 8.0
        self.frameCount = max(0, min(NudgePetPackage.maxFrameCount, frameCount))
        self.createdAt = createdAt
        self.leftHideOffset = leftHideOffset
        self.rightHideOffset = rightHideOffset
        self.supportsAccessories = supportsAccessories
        self.headSocketOffsetX4x = headSocketOffsetX4x.isFinite ? min(40.0, max(-40.0, headSocketOffsetX4x)) : 0.0
        self.headSocketOffsetY4x = headSocketOffsetY4x.isFinite ? min(40.0, max(-40.0, headSocketOffsetY4x)) : 0.0
        self.headSocketAngleDeg = headSocketAngleDeg.isFinite ? min(45.0, max(-45.0, headSocketAngleDeg)) : 0.0
        self.eyesSocketOffsetX4x = eyesSocketOffsetX4x.isFinite ? min(40.0, max(-40.0, eyesSocketOffsetX4x)) : 0.0
        self.eyesSocketOffsetY4x = eyesSocketOffsetY4x.isFinite ? min(40.0, max(-40.0, eyesSocketOffsetY4x)) : 0.0
        self.eyesSocketAngleDeg = eyesSocketAngleDeg.isFinite ? min(45.0, max(-45.0, eyesSocketAngleDeg)) : 0.0
        self.pawSocketOffsetX4x = pawSocketOffsetX4x.isFinite ? min(40.0, max(-40.0, pawSocketOffsetX4x)) : 0.0
        self.pawSocketOffsetY4x = pawSocketOffsetY4x.isFinite ? min(40.0, max(-40.0, pawSocketOffsetY4x)) : 0.0
        self.pawSocketAngleDeg = pawSocketAngleDeg.isFinite ? min(45.0, max(-45.0, pawSocketAngleDeg)) : 0.0
        self.accessoryItemOffsets4x = accessoryItemOffsets4x
        self.headTrack4x = Array(headTrack4x.prefix(NudgePetPackage.maxFrameCount))
        self.snackEmoji = snackEmoji.isEmpty ? "🐾" : snackEmoji
        self.sound = sound
    }

    enum CodingKeys: String, CodingKey {
        case id, name, fps, frameCount, createdAt, leftHideOffset, rightHideOffset
        case supportsAccessories
        case headSocketOffsetX4x, headSocketOffsetY4x, headSocketAngleDeg
        case eyesSocketOffsetX4x, eyesSocketOffsetY4x, eyesSocketAngleDeg
        case pawSocketOffsetX4x, pawSocketOffsetY4x, pawSocketAngleDeg
        case accessoryItemOffsets4x
        case headTrack4x, snackEmoji, sound
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        // 외부 metadata.json 변조 대비 fps(1.0~60.0) 및 프레임 수(최대 120장) 안전 클램핑
        let rawFps = try container.decode(Double.self, forKey: .fps)
        self.fps = (rawFps.isFinite && rawFps > 0) ? min(60.0, max(1.0, rawFps)) : 8.0
        let rawFrameCount = try container.decode(Int.self, forKey: .frameCount)
        self.frameCount = max(0, min(NudgePetPackage.maxFrameCount, rawFrameCount))
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.leftHideOffset = try container.decodeIfPresent(Double.self, forKey: .leftHideOffset) ?? -23.0
        self.rightHideOffset = try container.decodeIfPresent(Double.self, forKey: .rightHideOffset) ?? 6.0
        self.supportsAccessories = try container.decodeIfPresent(Bool.self, forKey: .supportsAccessories) ?? true
        self.headSocketOffsetX4x = try container.decodeIfPresent(Double.self, forKey: .headSocketOffsetX4x) ?? 0.0
        self.headSocketOffsetY4x = try container.decodeIfPresent(Double.self, forKey: .headSocketOffsetY4x) ?? 0.0
        self.headSocketAngleDeg = try container.decodeIfPresent(Double.self, forKey: .headSocketAngleDeg) ?? 0.0
        self.eyesSocketOffsetX4x = try container.decodeIfPresent(Double.self, forKey: .eyesSocketOffsetX4x) ?? 0.0
        self.eyesSocketOffsetY4x = try container.decodeIfPresent(Double.self, forKey: .eyesSocketOffsetY4x) ?? 0.0
        self.eyesSocketAngleDeg = try container.decodeIfPresent(Double.self, forKey: .eyesSocketAngleDeg) ?? 0.0
        self.pawSocketOffsetX4x = try container.decodeIfPresent(Double.self, forKey: .pawSocketOffsetX4x) ?? 0.0
        self.pawSocketOffsetY4x = try container.decodeIfPresent(Double.self, forKey: .pawSocketOffsetY4x) ?? 0.0
        self.pawSocketAngleDeg = try container.decodeIfPresent(Double.self, forKey: .pawSocketAngleDeg) ?? 0.0
        self.accessoryItemOffsets4x = try container.decodeIfPresent([String: NudgePetSocketPoint].self, forKey: .accessoryItemOffsets4x) ?? [:]
        self.headTrack4x = try container.decodeIfPresent([CustomPetHeadTrackPoint].self, forKey: .headTrack4x) ?? []
        self.snackEmoji = try container.decodeIfPresent(String.self, forKey: .snackEmoji) ?? "🐾"
        self.sound = try container.decodeIfPresent(String.self, forKey: .sound) ?? ""
    }

    /// 슬롯 기준 좌표·각도 + 소품별 개별 미세 오프셋을 합산한 최종 4x 소켓 변환 반환
    public func effectiveSocketTransform4x(for accessory: PetSeasonalAccessory) -> (offset: CGPoint, angleDeg: Double) {
        let baseX: Double
        let baseY: Double
        let baseAngle: Double
        switch accessory.slot {
        case .hat:
            baseX = headSocketOffsetX4x
            baseY = headSocketOffsetY4x
            baseAngle = headSocketAngleDeg
        case .eyes:
            baseX = eyesSocketOffsetX4x
            baseY = eyesSocketOffsetY4x
            baseAngle = eyesSocketAngleDeg
        case .paw:
            baseX = pawSocketOffsetX4x
            baseY = pawSocketOffsetY4x
            baseAngle = pawSocketAngleDeg
        }
        let item = accessoryItemOffsets4x[accessory.rawValue]
        return (
            offset: CGPoint(
                x: baseX + (item?.x ?? 0.0),
                y: baseY + (item?.y ?? 0.0)
            ),
            angleDeg: baseAngle + (item?.angleDeg ?? 0.0)
        )
    }

    /// [Backward-Compat] 슬롯 기준 좌표 + 소품별 개별 미세 오프셋을 합산한 최종 4x 소켓 오프셋 반환
    public func effectiveSocketOffset4x(for accessory: PetSeasonalAccessory) -> CGPoint {
        effectiveSocketTransform4x(for: accessory).offset
    }
}

// MARK: - 2. 커스텀 펫 관리자 본체 (CustomPetService)
public final class CustomPetService: ObservableObject {
    public static let shared = CustomPetService()

    public static let maxCachedPets: Int = 4
    public static let maxTotalCachedDecodedBytes: Int = 40 * 1024 * 1024 // 40MB 캐시 총량 상한

    @Published public private(set) var customPets: [CustomPet] = []
    /// Finder .nudgepet 더블클릭 수신 후 AppearanceTab 마운트 시 안전하게 소비하는 대기 URL
    public var pendingImportFileURL: URL? = nil
    private var imageCache: [String: [NSImage]] = [:]
    private var cacheDecodedBytes: [String: Int] = [:]
    private var cacheOrder: [String] = []
    private let cacheLock = NSLock()
    private let fileManager = FileManager.default

    private init() {
        loadAllPets()
    }
}

// MARK: - 3. 디스크 저장소 경로 및 구버전 마이그레이션
extension CustomPetService {
    private var petsDirectoryURL: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let dir = appSupport.appendingPathComponent("NudgeLine").appendingPathComponent("CustomPets")
        let legacyDir = appSupport.appendingPathComponent("ScheduleBar2").appendingPathComponent("CustomPets")

        if !fileManager.fileExists(atPath: dir.path) {
            // 구버전 폴더 마이그레이션 및 신규 생성
            if fileManager.fileExists(atPath: legacyDir.path) {
                try? fileManager.moveItem(at: legacyDir, to: dir)
            } else {
                try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
            }
        }
        return dir
    }
}

// MARK: - 4. 펫 목록 및 프레임 인메모리 캐싱
extension CustomPetService {
    // 저장된 커스텀 펫 정보를 불러오고 프레임 이미지를 메모리에 미리 올려둡니다.
    public func loadAllPets() {
        let dir = petsDirectoryURL
        guard let petDirs = try? fileManager.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else {
            return
        }

        var loaded: [CustomPet] = []
        var seenIds = Set<String>()
        for petDir in petDirs {
            guard UUID(uuidString: petDir.lastPathComponent) != nil else { continue }
            let metaFile = petDir.appendingPathComponent("metadata.json")
            if let data = try? Data(contentsOf: metaFile),
               let pet = try? JSONDecoder().decode(CustomPet.self, from: data),
               seenIds.insert(pet.id).inserted {
                loaded.append(pet)
            }
        }

        let sorted = loaded.sorted { $0.createdAt < $1.createdAt }
        if Thread.isMainThread {
            self.customPets = sorted
        } else {
            DispatchQueue.main.async {
                self.customPets = sorted
            }
        }

        // 현재 선택된 커스텀 펫 프레임만 백그라운드에서 우선 워밍
        if let selectedId = AppSettings.shared.selectedCustomPetId {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self = self else { return }
                let isCached: Bool = self.cacheLock.withLock { self.imageCache[selectedId] != nil }
                if !isCached {
                    _ = self.getFrames(for: selectedId)
                }
            }
        }
    }

    // 특정 펫 ID의 PNG 프레임 이미지 목록 반환 (LRU 메모리 캐시 우선, 최대 4종·40MB 유지)
    public func getFrames(for petId: String) -> [NSImage] {
        guard UUID(uuidString: petId) != nil else { return [] }

        let cachedImages: [NSImage]? = cacheLock.withLock {
            guard let existing = imageCache[petId], !existing.isEmpty else { return nil }
            touchCacheOrderLocked(for: petId)
            return existing
        }
        if let cached = cachedImages {
            return cached
        }

        let petDir = petsDirectoryURL.appendingPathComponent(petId)
        guard let files = try? fileManager.contentsOfDirectory(at: petDir, includingPropertiesForKeys: nil) else {
            return []
        }

        let pngFiles = files.filter { $0.pathExtension.lowercased() == "png" }
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }

        // 비정상적인 대량 파일 주입 및 디스크 변조 방지를 위해 최대 120프레임·30MB 예산 내로 제한 로드
        var images: [NSImage] = []
        var loadedDecodedBytes = 0
        for fileURL in pngFiles.prefix(NudgePetPackage.maxFrameCount) {
            guard let img = NSImage(contentsOf: fileURL) else { continue }
            let frameBytes = NudgePetPackage.estimateDecodedBytes(for: [img])
            if loadedDecodedBytes + frameBytes > NudgePetPackage.maxDecodedBytes && !images.isEmpty {
                break
            }
            loadedDecodedBytes += frameBytes
            images.append(img)
        }
        cacheLock.withLock {
            storeInCacheLocked(images, for: petId)
        }
        return images
    }

    private func touchCacheOrderLocked(for petId: String) {
        if let idx = cacheOrder.firstIndex(of: petId) {
            cacheOrder.remove(at: idx)
        }
        cacheOrder.append(petId)
    }

    private func storeInCacheLocked(_ images: [NSImage], for petId: String) {
        imageCache[petId] = images
        cacheDecodedBytes[petId] = NudgePetPackage.estimateDecodedBytes(for: images)
        touchCacheOrderLocked(for: petId)
        while cacheOrder.count > Self.maxCachedPets ||
              (cacheOrder.count > 1 && cacheDecodedBytes.values.reduce(0, +) > Self.maxTotalCachedDecodedBytes) {
            let evictedId = cacheOrder.removeFirst()
            imageCache.removeValue(forKey: evictedId)
            cacheDecodedBytes.removeValue(forKey: evictedId)
        }
    }

    private func removeFromCacheLocked(for petId: String) {
        imageCache.removeValue(forKey: petId)
        cacheDecodedBytes.removeValue(forKey: petId)
        cacheOrder.removeAll { $0 == petId }
    }
}

// MARK: - 5. 신규 펫 생성 및 영속화 (CRUD)
extension CustomPetService {
    // 신규 커스텀 펫 저장 (PNG 프레임 파일 및 metadata.json 생성)
    @discardableResult
    public func savePet(
        name: String,
        fps: Double,
        images: [NSImage],
        leftHideOffset: Double = -23.0,
        rightHideOffset: Double = 6.0,
        supportsAccessories: Bool = true,
        headSocketOffsetX4x: Double = 0.0,
        headSocketOffsetY4x: Double = 0.0,
        headSocketAngleDeg: Double = 0.0,
        eyesSocketOffsetX4x: Double = 0.0,
        eyesSocketOffsetY4x: Double = 0.0,
        eyesSocketAngleDeg: Double = 0.0,
        pawSocketOffsetX4x: Double = 0.0,
        pawSocketOffsetY4x: Double = 0.0,
        pawSocketAngleDeg: Double = 0.0,
        accessoryItemOffsets4x: [String: NudgePetSocketPoint] = [:],
        headTrack4x: [CustomPetHeadTrackPoint] = [],
        snackEmoji: String = "🐾",
        sound: String = ""
    ) -> CustomPet? {
        guard !images.isEmpty else { return nil }
        // 프레임 수를 최대 120개로 제한해 메모리·디스크 과다 점유 방지
        let clampedImages = Array(images.prefix(NudgePetPackage.maxFrameCount))

        let petId = UUID().uuidString
        let petDir = petsDirectoryURL.appendingPathComponent(petId)

        do {
            try fileManager.createDirectory(at: petDir, withIntermediateDirectories: true)

            // 프레임 이미지 저장 (실패 시 롤백)
            for (index, img) in clampedImages.enumerated() {
                let frameURL = petDir.appendingPathComponent(String(format: "frame_%03d.png", index))
                guard let tiff = img.tiffRepresentation,
                      let bitmap = NSBitmapImageRep(data: tiff),
                      let pngData = bitmap.representation(using: .png, properties: [:]) else {
                    throw NSError(domain: "CustomPetError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to generate PNG data for frame \(index)"])
                }
                try pngData.write(to: frameURL, options: .atomic)
            }

            let pet = CustomPet(
                id: petId,
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                fps: fps,
                frameCount: clampedImages.count,
                leftHideOffset: leftHideOffset,
                rightHideOffset: rightHideOffset,
                supportsAccessories: supportsAccessories,
                headSocketOffsetX4x: headSocketOffsetX4x,
                headSocketOffsetY4x: headSocketOffsetY4x,
                headSocketAngleDeg: headSocketAngleDeg,
                eyesSocketOffsetX4x: eyesSocketOffsetX4x,
                eyesSocketOffsetY4x: eyesSocketOffsetY4x,
                eyesSocketAngleDeg: eyesSocketAngleDeg,
                pawSocketOffsetX4x: pawSocketOffsetX4x,
                pawSocketOffsetY4x: pawSocketOffsetY4x,
                pawSocketAngleDeg: pawSocketAngleDeg,
                accessoryItemOffsets4x: accessoryItemOffsets4x,
                headTrack4x: headTrack4x,
                snackEmoji: snackEmoji,
                sound: sound
            )
            let metaURL = petDir.appendingPathComponent("metadata.json")
            let metaData = try JSONEncoder().encode(pet)
            try metaData.write(to: metaURL, options: .atomic)

            cacheLock.withLock {
                storeInCacheLocked(clampedImages, for: petId)
            }
            reloadPetsOnMainThread()
            return pet
        } catch {
            try? fileManager.removeItem(at: petDir)
            return nil
        }
    }

    // 기존 커스텀 펫 메타데이터 및 선택적 프레임 업데이트 (프레임 교체 시 임시 스테이징 디렉터리로 원자적 교체)
    @discardableResult
    public func updatePet(
        _ pet: CustomPet,
        replacingFrames newFrames: [NSImage]? = nil
    ) -> CustomPet? {
        guard UUID(uuidString: pet.id) != nil else { return nil }
        let petDir = petsDirectoryURL.appendingPathComponent(pet.id)
        guard fileManager.fileExists(atPath: petDir.path) else { return nil }

        var stagingDir: URL?
        do {
            var updated = pet
            if let newFrames, !newFrames.isEmpty {
                let clamped = Array(newFrames.prefix(NudgePetPackage.maxFrameCount))
                let tempDir = petsDirectoryURL.appendingPathComponent(".staging-\(pet.id)-\(UUID().uuidString)")
                stagingDir = tempDir
                try fileManager.createDirectory(at: tempDir, withIntermediateDirectories: true)

                for (index, img) in clamped.enumerated() {
                    let frameURL = tempDir.appendingPathComponent(String(format: "frame_%03d.png", index))
                    guard let tiff = img.tiffRepresentation,
                          let bitmap = NSBitmapImageRep(data: tiff),
                          let pngData = bitmap.representation(using: .png, properties: [:]) else {
                        throw NSError(domain: "CustomPetError", code: 2)
                    }
                    try pngData.write(to: frameURL, options: .atomic)
                }

                updated.frameCount = clamped.count
                let stagedMetaURL = tempDir.appendingPathComponent("metadata.json")
                let metaData = try JSONEncoder().encode(updated)
                try metaData.write(to: stagedMetaURL, options: .atomic)

                _ = try fileManager.replaceItemAt(petDir, withItemAt: tempDir)
                stagingDir = nil

                cacheLock.withLock {
                    storeInCacheLocked(clamped, for: pet.id)
                }
            } else {
                let metaURL = petDir.appendingPathComponent("metadata.json")
                let metaData = try JSONEncoder().encode(updated)
                try metaData.write(to: metaURL, options: .atomic)
            }

            reloadPetsOnMainThread()
            return updated
        } catch {
            if let stagingDir {
                try? fileManager.removeItem(at: stagingDir)
            }
            return nil
        }
    }

    private func reloadPetsOnMainThread() {
        if Thread.isMainThread {
            loadAllPets()
        } else {
            DispatchQueue.main.sync {
                self.loadAllPets()
            }
        }
    }

    /// .nudgepet 단일 JSON 번들 내보내기
    public func exportPackageData(for pet: CustomPet) throws -> Data {
        let frames = getFrames(for: pet.id)
        return try NudgePetPackage.encode(pet: pet, frames: frames)
    }

    // 커스텀 펫 삭제 및 디렉토리 정리
    public func deletePet(id: String) {
        guard UUID(uuidString: id) != nil else { return }

        let petDir = petsDirectoryURL.appendingPathComponent(id)
        try? fileManager.removeItem(at: petDir)
        cacheLock.withLock {
            removeFromCacheLocked(for: id)
        }
        loadAllPets()

        // 활성 선택 펫 삭제 시 기본 펫(백호)으로 롤백
        if AppSettings.shared.selectedCustomPetId == id {
            AppSettings.shared.selectedCustomPetId = nil
            AppSettings.shared.selectedPetType = .whiteTiger
        }
    }
}
