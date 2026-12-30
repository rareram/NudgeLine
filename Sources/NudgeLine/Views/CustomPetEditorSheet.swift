// .nudgepet 단일 번들 기반 사용자 정의 펫 가져오기·편집·드래그 미세조정·내보내기 모달 시트
import AppKit
import SwiftUI
import UniformTypeIdentifiers

// MARK: - 1. 커스텀 펫 편집기 모달 본체 (CustomPetEditorSheet)
public struct CustomPetEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var petService = CustomPetService.shared
    @ObservedObject var settings: AppSettings

    private let editingPet: CustomPet?
    private let initialFileURL: URL?

    @State private var petName: String = ""
    @State private var fps: Double = 8.0
    @State private var leftHideOffset: Double = -23.0
    @State private var rightHideOffset: Double = 6.0
    @State private var supportsAccessories: Bool = true
    @State private var headSocketX4x: Double = 0.0
    @State private var headSocketY4x: Double = 0.0
    @State private var headSocketAngleDeg: Double = 0.0
    @State private var eyesSocketX4x: Double = 0.0
    @State private var eyesSocketY4x: Double = 0.0
    @State private var eyesSocketAngleDeg: Double = 0.0
    @State private var pawSocketX4x: Double = 0.0
    @State private var pawSocketY4x: Double = 0.0
    @State private var pawSocketAngleDeg: Double = 0.0
    @State private var accessoryItemOffsets4x: [String: NudgePetSocketPoint] = [:]
    @State private var previewAccessory: PetSeasonalAccessory = .santaHat
    @State private var headTrack4x: [CustomPetHeadTrackPoint] = []
    @State private var snackEmoji: String = "🐾"
    @State private var sound: String = ""
    @State private var frames: [NSImage] = []
    @State private var didReplaceFrames: Bool = false

    @State private var dragStartSocket4x: CGPoint?
    @State private var isDropTargeted: Bool = false
    @State private var statusMessage: String?
    @State private var isStatusError: Bool = false
    @State private var isBusy: Bool = false
    @FocusState private var isSnackFocused: Bool

    public init(
        settings: AppSettings,
        editingPet: CustomPet? = nil,
        initialFileURL: URL? = nil
    ) {
        self.settings = settings
        self.editingPet = editingPet
        self.initialFileURL = initialFileURL
    }

    private var canSave: Bool {
        !isBusy && !petName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !frames.isEmpty
    }

    public var body: some View {
        let lang = settings.language

        VStack(spacing: 0) {
            // 1. 헤더
            HStack {
                Text(L10n.tr(.customPetEditorTitle, lang: lang))
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                Link(destination: NudgePetPackage.guideURL(for: lang)) {
                    HStack(spacing: 4) {
                        Image(systemName: "book")
                            .font(.system(size: 11))
                        Text(L10n.tr(.petPackageGuideButton, lang: lang))
                            .font(.system(size: 11, weight: .medium))
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Divider()

            VStack(spacing: 12) {
                // 2. .nudgepet 드롭존 & 실시간 프리뷰 (산타모자 드래그 + 미니 말풍선 + 먹이 배지)
                packagePreviewArea

                if let statusMessage {
                    HStack(spacing: 6) {
                        Image(systemName: isStatusError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                            .font(.system(size: 11))
                        Text(statusMessage)
                            .font(.system(size: 11))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                    }
                    .foregroundStyle(isStatusError ? Color.red : Color.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 7)
                            .fill((isStatusError ? Color.red : Color.green).opacity(0.10))
                    )
                }

                // 3. 기본 정보 · 소품/속도 · 숨기 오프셋 2종 프리뷰 (업로드 전에도 전체 단계 구조 노출)
                metadataAndTuningForm
                    .disabled(frames.isEmpty)
                    .opacity(frames.isEmpty ? 0.50 : 1.0)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)

            Divider()

            // 4. 하단 액션 바
            HStack {
                Button(L10n.tr(.petPackageExportButton, lang: lang)) {
                    exportNudgePetFile()
                }
                .buttonStyle(.bordered)
                .disabled(isBusy || frames.isEmpty)

                Spacer()

                Button(L10n.tr(.cancelButton, lang: lang)) {
                    dismiss()
                }
                .disabled(isBusy)
                .keyboardShortcut(.cancelAction)

                Button(L10n.tr(editingPet != nil ? .okButton : .addButton, lang: lang)) {
                    saveCustomPet()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canSave)
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .frame(width: 468)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear {
            loadInitialStateIfNeeded()
        }
    }

    // MARK: - 2. .nudgepet 드롭존 및 실시간 소품·말풍선·먹이 미리보기
    private var packagePreviewArea: some View {
        let lang = settings.language
        let previewSize = CGSize(width: 74, height: 107)
        let previewScale = previewSize.width / 160.0

        return HStack(spacing: 14) {
            // 좌측: 실시간 160x232 비율 애니메이션 + 드래그 가능한 소품 + 미니 말풍선 + 먹이 배지
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(nsColor: .underPageBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.primary.opacity(0.10), lineWidth: 1)
                    )

                if frames.isEmpty {
                    VStack(spacing: 5) {
                        Image(systemName: "square.and.arrow.down.on.square")
                            .font(.system(size: 24, weight: .light))
                            .foregroundStyle(isDropTargeted ? Color.accentColor : .secondary)
                        Text(".nudgepet")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                } else {
                    TimelineView(.animation(minimumInterval: 1.0 / max(1.0, fps))) { context in
                        let index = Int(context.date.timeIntervalSince1970 * fps) % max(1, frames.count)
                        if let img = frames[safe: index] {
                            Image(nsImage: img)
                                .resizable()
                                .interpolation(.high)
                                .scaledToFit()
                                .frame(width: previewSize.width, height: previewSize.height)
                                .overlay(alignment: .topLeading) {
                                    if supportsAccessories {
                                        previewAccessoryOverlay(
                                            for: previewAccessory,
                                            frameIndex: index,
                                            previewSize: previewSize,
                                            previewScale: previewScale
                                        )
                                    }
                                }
                        }
                    }

                    // 실시간 의성어 미니 말풍선
                    let trimmedSound = sound.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmedSound.isEmpty {
                        Text(trimmedSound)
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(Color(nsColor: .windowBackgroundColor).opacity(0.92))
                                    .overlay(Capsule().stroke(Color.primary.opacity(0.15), lineWidth: 0.8))
                            )
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(5)
                            .allowsHitTesting(false)
                    }

                    // 실시간 먹이 이모지 배지
                    let trimmedSnack = snackEmoji.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmedSnack.isEmpty {
                        Text(trimmedSnack)
                            .font(.system(size: 13))
                            .padding(3)
                            .background(
                                Circle()
                                    .fill(Color(nsColor: .windowBackgroundColor).opacity(0.88))
                                    .overlay(Circle().stroke(Color.primary.opacity(0.12), lineWidth: 0.8))
                            )
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                            .padding(5)
                            .allowsHitTesting(false)
                    }
                }
            }
            .frame(width: 118, height: 118)

            // 우측: 파일 불러오기 안내/버튼 및 시즌 소품 허용 단일 체크박스
            VStack(alignment: .leading, spacing: 8) {
                if frames.isEmpty {
                    Text(L10n.tr(.petPackageDropHint, lang: lang))
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    let decodedBytes = NudgePetPackage.estimateDecodedBytes(for: frames)
                    let mbText = String(format: "%.1f MB", Double(decodedBytes) / (1024.0 * 1024.0))
                    let isOverRecommended = decodedBytes > NudgePetPackage.recommendedDecodedBytes

                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(frames.count) frames · \(Int(fps)) FPS · \(L10n.tr(.petPackageMemoryEstimate(mbText), lang: lang))")
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(isOverRecommended ? Color.orange : Color.secondary)

                        if isOverRecommended {
                            Text(L10n.tr(.petPackageMemoryWarning, lang: lang))
                                .font(.system(size: 10.5))
                                .foregroundStyle(Color.orange)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                Button(L10n.tr(.petPackageImportButton, lang: lang)) {
                    openNudgePetFilePanel()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Toggle(L10n.tr(.petPackageSupportsAccessories, lang: lang), isOn: $supportsAccessories)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 11.5))
                    .disabled(frames.isEmpty)
            }

            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(minHeight: 138)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isDropTargeted ? Color.accentColor.opacity(0.08) : Color(nsColor: .controlBackgroundColor))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(
                            isDropTargeted ? Color.accentColor : Color.primary.opacity(0.12),
                            style: StrokeStyle(lineWidth: isDropTargeted ? 1.5 : 1, dash: frames.isEmpty ? [5, 3] : [])
                        )
                )
        )
        .onDrop(of: [UTType.fileURL], isTargeted: $isDropTargeted) { providers in
            handleDroppedProviders(providers)
        }
    }

    // MARK: - 3. 메타데이터 · 소품/속도 · 숨기 오프셋 2종 베젤 프리뷰
    private var metadataAndTuningForm: some View {
        let lang = settings.language

        return VStack(spacing: 10) {
            // 3-1. 기본 정보 (이름, 먹이 + 순정 이모지 피커, 의성어)
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 8) {
                GridRow {
                    Text(L10n.tr(.petNameLabel, lang: lang))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    TextField(L10n.tr(.petNamePlaceholder, lang: lang), text: $petName)
                        .textFieldStyle(.roundedBorder)
                }

                GridRow {
                    Text(L10n.tr(.petPackageSnackLabel, lang: lang))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 6) {
                        TextField("🐾", text: $snackEmoji)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 44)
                            .focused($isSnackFocused)
                            .onChange(of: snackEmoji) { _, newValue in
                                let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                                if trimmed.count > 1, let lastChar = trimmed.last {
                                    snackEmoji = String(lastChar)
                                }
                            }

                        Button(action: {
                            isSnackFocused = true
                            DispatchQueue.main.async {
                                NSApp.orderFrontCharacterPalette(nil)
                            }
                        }) {
                            Image(systemName: "face.smiling")
                                .font(.system(size: 13))
                                .frame(width: 24, height: 22)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .help(L10n.tr(.petPackageEmojiPickerHelp, lang: lang))
                        .accessibilityLabel(L10n.tr(.petPackageEmojiPickerHelp, lang: lang))

                        Text(L10n.tr(.petPackageSoundLabel, lang: lang))
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .padding(.leading, 4)
                        TextField("", text: $sound)
                            .textFieldStyle(.roundedBorder)
                    }
                }
            }

            Divider().opacity(0.5)

            // 3-2. 소품 선택·X/Y 미세조정 (소품 허용 OFF 시 비활성) + 속도(FPS)
            VStack(spacing: 6) {
                Group {
                    HStack(spacing: 6) {
                        Text(L10n.tr(.petPackageAccessoryPreviewToggle, lang: lang))
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Spacer()
                        Picker("", selection: $previewAccessory) {
                            ForEach(PetSeasonalAccessory.allCases) { item in
                                Text(item.title(lang: lang)).tag(item)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .controlSize(.small)
                        .fixedSize()

                        Button {
                            resetActiveAccessoryOffset()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 11))
                        }
                        .buttonStyle(.borderless)
                        .disabled(activeAccessoryX == 0.0 && activeAccessoryY == 0.0 && activeAccessoryAngle == 0.0)
                    }

                    sliderRow(
                        title: L10n.tr(.petPackageSocketXLabel, lang: lang),
                        value: activeAccessoryXBinding,
                        range: -40...40,
                        step: 0.5,
                        unit: "px"
                    )
                    sliderRow(
                        title: L10n.tr(.petPackageSocketYLabel, lang: lang),
                        value: activeAccessoryYBinding,
                        range: -40...40,
                        step: 0.5,
                        unit: "px"
                    )
                    sliderRow(
                        title: L10n.tr(.petPackageSocketAngleLabel, lang: lang),
                        value: activeAccessoryAngleBinding,
                        range: -45...45,
                        step: 1,
                        unit: "°"
                    )
                }
                .disabled(!supportsAccessories)
                .opacity(supportsAccessories ? 1.0 : 0.45)

                sliderRow(
                    title: L10n.tr(.speedLabel, lang: lang),
                    value: $fps,
                    range: 1...30,
                    step: 1,
                    unit: "fps"
                )
            }

            Divider().opacity(0.5)

            // 3-3. 숨기 오프셋 2종 실시간 베젤 프리뷰 (꼬리 살랑 / 머리 빼꼼)
            hideOffsetsSection
        }
    }

    private var hideOffsetsSection: some View {
        let lang = settings.language

        return HStack(spacing: 14) {
            // 좌측 숨김 (꼬리 살랑, -85도)
            HStack(spacing: 10) {
                LivePetHidePreviewBox(frames: frames, rotation: -85.0, offset: leftHideOffset, lang: lang)
                    .frame(width: 80, height: 72)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color(nsColor: .controlBackgroundColor))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.tr(.leftHideOffsetLabel, lang: lang))
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    offsetStepper(value: $leftHideOffset, min: -50.0, max: 20.0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // 우측 숨김 (머리 빼꼼, +85도)
            HStack(spacing: 10) {
                LivePetHidePreviewBox(frames: frames, rotation: 85.0, offset: rightHideOffset, lang: lang)
                    .frame(width: 80, height: 72)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color(nsColor: .controlBackgroundColor))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.tr(.rightHideOffsetLabel, lang: lang))
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    offsetStepper(value: $rightHideOffset, min: -30.0, max: 50.0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func offsetStepper(value: Binding<Double>, min minVal: Double, max maxVal: Double) -> some View {
        HStack(spacing: 0) {
            Button {
                value.wrappedValue = max(minVal, value.wrappedValue - 1.0)
            } label: {
                Image(systemName: "arrowtriangle.backward.fill")
                    .font(.system(size: 8))
                    .frame(width: 22, height: 20)
            }
            .buttonStyle(.plain)

            Divider().frame(height: 12)

            Text("\(Int(value.wrappedValue))px")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .frame(width: 44, height: 20)

            Divider().frame(height: 12)

            Button {
                value.wrappedValue = Swift.min(maxVal, value.wrappedValue + 1.0)
            } label: {
                Image(systemName: "arrowtriangle.forward.fill")
                    .font(.system(size: 8))
                    .frame(width: 22, height: 20)
            }
            .buttonStyle(.plain)
        }
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.8))
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.secondary.opacity(0.3), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    private func sliderRow(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double,
        unit: String
    ) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .frame(width: 108, alignment: .leading)
                .lineLimit(1)

            Slider(value: value, in: range, step: step)

            Text(step < 1 ? String(format: "%.1f %@", value.wrappedValue, unit) : "\(Int(value.wrappedValue)) \(unit)")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 54, alignment: .trailing)

            Stepper("", value: value, in: range, step: step)
                .labelsHidden()
                .controlSize(.small)
                .accessibilityLabel(title)
        }
    }

    // MARK: - 4. 초기 상태 로드, Import / Export 및 저장 핸들러
    private func loadInitialStateIfNeeded() {
        guard frames.isEmpty else { return }
        if let editingPet {
            petName = editingPet.name
            fps = editingPet.fps
            leftHideOffset = editingPet.leftHideOffset
            rightHideOffset = editingPet.rightHideOffset
            supportsAccessories = editingPet.supportsAccessories
            headSocketX4x = editingPet.headSocketOffsetX4x
            headSocketY4x = editingPet.headSocketOffsetY4x
            headSocketAngleDeg = editingPet.headSocketAngleDeg
            eyesSocketX4x = editingPet.eyesSocketOffsetX4x
            eyesSocketY4x = editingPet.eyesSocketOffsetY4x
            eyesSocketAngleDeg = editingPet.eyesSocketAngleDeg
            pawSocketX4x = editingPet.pawSocketOffsetX4x
            pawSocketY4x = editingPet.pawSocketOffsetY4x
            pawSocketAngleDeg = editingPet.pawSocketAngleDeg
            accessoryItemOffsets4x = editingPet.accessoryItemOffsets4x
            headTrack4x = editingPet.headTrack4x
            snackEmoji = editingPet.snackEmoji
            sound = editingPet.sound
            frames = petService.getFrames(for: editingPet.id)
        } else if let initialFileURL {
            importNudgePet(from: initialFileURL)
        }
    }

    private func openNudgePetFilePanel() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [NudgePetPackage.contentType, .json]

        if panel.runModal() == .OK, let url = panel.url {
            importNudgePet(from: url)
        }
    }

    private func handleDroppedProviders(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first(where: { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }) else {
            return false
        }

        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            let resolvedURL: URL?
            if let data = item as? Data {
                resolvedURL = URL(dataRepresentation: data, relativeTo: nil)
            } else if let url = item as? URL {
                resolvedURL = url
            } else if let nsurl = item as? NSURL {
                resolvedURL = nsurl as URL
            } else {
                resolvedURL = nil
            }

            guard let fileURL = resolvedURL else { return }
            do {
                let decoded = try NudgePetPackage.decodeAndValidate(fileURL: fileURL)
                DispatchQueue.main.async {
                    applyDecodedPackage(decoded)
                }
            } catch {
                DispatchQueue.main.async {
                    showError(validationErrorMessage(for: error))
                }
            }
        }
        return true
    }

    private func importNudgePet(from url: URL) {
        guard !isBusy else { return }
        isBusy = true
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let decoded = try NudgePetPackage.decodeAndValidate(fileURL: url)
                DispatchQueue.main.async {
                    applyDecodedPackage(decoded)
                    isBusy = false
                }
            } catch {
                DispatchQueue.main.async {
                    showError(validationErrorMessage(for: error))
                    isBusy = false
                }
            }
        }
    }

    private func validationErrorMessage(for error: Error) -> String {
        let lang = settings.language
        if let validationError = error as? NudgePetValidationError {
            switch validationError {
            case .decodedMemoryLimitExceeded:
                return L10n.tr(.petPackageMemoryExceededError, lang: lang)
            case .invalidFrameCount:
                return L10n.tr(.petPackageFrameCountExceededError, lang: lang)
            default:
                break
            }
        }
        return L10n.tr(.petPackageInvalidError, lang: lang)
    }

    private func applyDecodedPackage(_ decoded: DecodedNudgePet) {
        petName = decoded.name
        fps = decoded.fps
        leftHideOffset = decoded.leftHideOffset
        rightHideOffset = decoded.rightHideOffset
        supportsAccessories = decoded.supportsAccessories
        headSocketX4x = decoded.headSocketOffsetX4x
        headSocketY4x = decoded.headSocketOffsetY4x
        headSocketAngleDeg = decoded.headSocketAngleDeg
        eyesSocketX4x = decoded.eyesSocketOffsetX4x
        eyesSocketY4x = decoded.eyesSocketOffsetY4x
        eyesSocketAngleDeg = decoded.eyesSocketAngleDeg
        pawSocketX4x = decoded.pawSocketOffsetX4x
        pawSocketY4x = decoded.pawSocketOffsetY4x
        pawSocketAngleDeg = decoded.pawSocketAngleDeg
        accessoryItemOffsets4x = decoded.accessoryItemOffsets4x
        headTrack4x = decoded.headTrack4x
        snackEmoji = decoded.snackEmoji
        sound = decoded.sound
        frames = decoded.frames
        didReplaceFrames = true
        statusMessage = nil
        isStatusError = false
    }

    private func buildDraftPet(id: String = UUID().uuidString, createdAt: Date = Date()) -> CustomPet {
        CustomPet(
            id: id,
            name: petName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Custom Pet" : petName.trimmingCharacters(in: .whitespacesAndNewlines),
            fps: fps,
            frameCount: frames.count,
            createdAt: createdAt,
            leftHideOffset: leftHideOffset,
            rightHideOffset: rightHideOffset,
            supportsAccessories: supportsAccessories,
            headSocketOffsetX4x: headSocketX4x,
            headSocketOffsetY4x: headSocketY4x,
            headSocketAngleDeg: headSocketAngleDeg,
            eyesSocketOffsetX4x: eyesSocketX4x,
            eyesSocketOffsetY4x: eyesSocketY4x,
            eyesSocketAngleDeg: eyesSocketAngleDeg,
            pawSocketOffsetX4x: pawSocketX4x,
            pawSocketOffsetY4x: pawSocketY4x,
            pawSocketAngleDeg: pawSocketAngleDeg,
            accessoryItemOffsets4x: accessoryItemOffsets4x,
            headTrack4x: headTrack4x,
            snackEmoji: snackEmoji,
            sound: sound
        )
    }

    private func exportNudgePetFile() {
        guard !isBusy, !frames.isEmpty else { return }
        let draftPet = buildDraftPet()
        let currentFrames = frames

        let panel = NSSavePanel()
        panel.allowedContentTypes = [NudgePetPackage.contentType]
        let safeFileName = draftPet.name.replacingOccurrences(of: "/", with: "_")
        panel.nameFieldStringValue = "\(safeFileName).\(NudgePetPackage.fileExtension)"

        if panel.runModal() == .OK, let destURL = panel.url {
            isBusy = true
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let data = try NudgePetPackage.encode(pet: draftPet, frames: currentFrames)
                    try data.write(to: destURL, options: .atomic)
                    DispatchQueue.main.async {
                        statusMessage = L10n.tr(.petPackageExportSuccess, lang: settings.language)
                        isStatusError = false
                        isBusy = false
                    }
                } catch {
                    DispatchQueue.main.async {
                        showError(validationErrorMessage(for: error))
                        isBusy = false
                    }
                }
            }
        }
    }

    private func saveCustomPet() {
        guard canSave else { return }
        isBusy = true
        let editingSnapshot = editingPet
        let shouldReplaceFrames = didReplaceFrames
        let framesSnapshot = frames
        let nameSnapshot = petName
        let fpsSnapshot = fps
        let leftHideSnapshot = leftHideOffset
        let rightHideSnapshot = rightHideOffset
        let supportsAccSnapshot = supportsAccessories
        let headX = headSocketX4x
        let headY = headSocketY4x
        let headAngle = headSocketAngleDeg
        let eyesX = eyesSocketX4x
        let eyesY = eyesSocketY4x
        let eyesAngle = eyesSocketAngleDeg
        let pawX = pawSocketX4x
        let pawY = pawSocketY4x
        let pawAngle = pawSocketAngleDeg
        let itemOffsets = accessoryItemOffsets4x
        let track = headTrack4x
        let snack = snackEmoji
        let petSound = sound
        let updatedDraft = editingSnapshot.map { buildDraftPet(id: $0.id, createdAt: $0.createdAt) }

        DispatchQueue.global(qos: .userInitiated).async {
            let saved: CustomPet?
            if let updatedDraft {
                saved = petService.updatePet(updatedDraft, replacingFrames: shouldReplaceFrames ? framesSnapshot : nil)
            } else {
                saved = petService.savePet(
                    name: nameSnapshot,
                    fps: fpsSnapshot,
                    images: framesSnapshot,
                    leftHideOffset: leftHideSnapshot,
                    rightHideOffset: rightHideSnapshot,
                    supportsAccessories: supportsAccSnapshot,
                    headSocketOffsetX4x: headX,
                    headSocketOffsetY4x: headY,
                    headSocketAngleDeg: headAngle,
                    eyesSocketOffsetX4x: eyesX,
                    eyesSocketOffsetY4x: eyesY,
                    eyesSocketAngleDeg: eyesAngle,
                    pawSocketOffsetX4x: pawX,
                    pawSocketOffsetY4x: pawY,
                    pawSocketAngleDeg: pawAngle,
                    accessoryItemOffsets4x: itemOffsets,
                    headTrack4x: track,
                    snackEmoji: snack,
                    sound: petSound
                )
            }

            DispatchQueue.main.async {
                isBusy = false
                if let saved {
                    settings.isPetEnabled = true
                    settings.selectedPetType = .custom
                    settings.selectedCustomPetId = saved.id
                    dismiss()
                } else {
                    showError(L10n.tr(.petPackageInvalidError, lang: settings.language))
                }
            }
        }
    }

    private func showError(_ message: String) {
        statusMessage = message
        isStatusError = true
    }

    // MARK: - 4-2. 소품별 프리뷰 오버레이 및 2단 계층 오프셋 바인딩 (슬롯 기준 + 소품 개별 미세 오프셋)
    private var activeAccessoryX: Double {
        switch previewAccessory {
        case .santaHat:
            return headSocketX4x
        case .sunglasses:
            return eyesSocketX4x
        case .nationalFlag:
            return pawSocketX4x
        default:
            return accessoryItemOffsets4x[previewAccessory.rawValue]?.x ?? 0.0
        }
    }

    private var activeAccessoryY: Double {
        switch previewAccessory {
        case .santaHat:
            return headSocketY4x
        case .sunglasses:
            return eyesSocketY4x
        case .nationalFlag:
            return pawSocketY4x
        default:
            return accessoryItemOffsets4x[previewAccessory.rawValue]?.y ?? 0.0
        }
    }

    private var activeAccessoryAngle: Double {
        switch previewAccessory {
        case .santaHat:
            return headSocketAngleDeg
        case .sunglasses:
            return eyesSocketAngleDeg
        case .nationalFlag:
            return pawSocketAngleDeg
        default:
            return accessoryItemOffsets4x[previewAccessory.rawValue]?.angleDeg ?? 0.0
        }
    }

    private var activeAccessoryXBinding: Binding<Double> {
        Binding(
            get: { activeAccessoryX },
            set: { newValue in
                let clamped = min(40.0, max(-40.0, (newValue * 2.0).rounded() / 2.0))
                setActiveAccessoryOffset(x: clamped, y: activeAccessoryY, angleDeg: activeAccessoryAngle)
            }
        )
    }

    private var activeAccessoryYBinding: Binding<Double> {
        Binding(
            get: { activeAccessoryY },
            set: { newValue in
                let clamped = min(40.0, max(-40.0, (newValue * 2.0).rounded() / 2.0))
                setActiveAccessoryOffset(x: activeAccessoryX, y: clamped, angleDeg: activeAccessoryAngle)
            }
        )
    }

    private var activeAccessoryAngleBinding: Binding<Double> {
        Binding(
            get: { activeAccessoryAngle },
            set: { newValue in
                let clamped = min(45.0, max(-45.0, newValue.rounded()))
                setActiveAccessoryOffset(x: activeAccessoryX, y: activeAccessoryY, angleDeg: clamped)
            }
        )
    }

    private func setActiveAccessoryOffset(x: Double, y: Double, angleDeg: Double) {
        switch previewAccessory {
        case .santaHat:
            headSocketX4x = x
            headSocketY4x = y
            headSocketAngleDeg = angleDeg
        case .sunglasses:
            eyesSocketX4x = x
            eyesSocketY4x = y
            eyesSocketAngleDeg = angleDeg
        case .nationalFlag:
            pawSocketX4x = x
            pawSocketY4x = y
            pawSocketAngleDeg = angleDeg
        default:
            if x == 0.0 && y == 0.0 && angleDeg == 0.0 {
                accessoryItemOffsets4x.removeValue(forKey: previewAccessory.rawValue)
            } else {
                accessoryItemOffsets4x[previewAccessory.rawValue] = NudgePetSocketPoint(x: x, y: y, angleDeg: angleDeg)
            }
        }
    }

    private func resetActiveAccessoryOffset() {
        setActiveAccessoryOffset(x: 0.0, y: 0.0, angleDeg: 0.0)
    }

    private func effectivePreviewTransform4x(for accessory: PetSeasonalAccessory) -> (offset: CGPoint, angleDeg: Double) {
        let baseX: Double
        let baseY: Double
        let baseAngle: Double
        switch accessory.slot {
        case .hat:
            baseX = headSocketX4x
            baseY = headSocketY4x
            baseAngle = headSocketAngleDeg
        case .eyes:
            baseX = eyesSocketX4x
            baseY = eyesSocketY4x
            baseAngle = eyesSocketAngleDeg
        case .paw:
            baseX = pawSocketX4x
            baseY = pawSocketY4x
            baseAngle = pawSocketAngleDeg
        }
        let item = accessoryItemOffsets4x[accessory.rawValue]
        return (
            offset: CGPoint(x: baseX + (item?.x ?? 0.0), y: baseY + (item?.y ?? 0.0)),
            angleDeg: baseAngle + (item?.angleDeg ?? 0.0)
        )
    }

    @ViewBuilder
    private func previewAccessoryOverlay(
        for accessory: PetSeasonalAccessory,
        frameIndex: Int,
        previewSize: CGSize,
        previewScale: CGFloat
    ) -> some View {
        let effTransform = effectivePreviewTransform4x(for: accessory)
        let effSocket4x = effTransform.offset
        let effAngleDeg = effTransform.angleDeg
        let dragGesture = DragGesture(minimumDistance: 0)
            .onChanged { value in
                let origin = dragStartSocket4x ?? CGPoint(x: activeAccessoryX, y: activeAccessoryY)
                if dragStartSocket4x == nil {
                    dragStartSocket4x = origin
                }
                let dx4x = Double(value.translation.width / previewScale)
                let dy4x = Double(value.translation.height / previewScale)
                let nextX = min(40.0, max(-40.0, ((origin.x + dx4x) * 2.0).rounded() / 2.0))
                let nextY = min(40.0, max(-40.0, ((origin.y + dy4x) * 2.0).rounded() / 2.0))
                setActiveAccessoryOffset(x: nextX, y: nextY, angleDeg: activeAccessoryAngle)
            }
            .onEnded { _ in
                dragStartSocket4x = nil
            }

        switch accessory {
        case .santaHat, .gat, .sunglasses, .swirlGlasses:
            if let accImage = accessory.image {
                let accLayout = accessory.layout(
                    headSocketOffset4x: effSocket4x,
                    angleOffsetDeg: effAngleDeg,
                    headTrack4x: headTrack4x,
                    frameIndex: frameIndex,
                    petFrameSize: previewSize
                )
                Image(nsImage: accImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: accLayout.size.width, height: accLayout.size.height)
                    .rotationEffect(accLayout.angle)
                    .offset(x: accLayout.origin.x, y: accLayout.origin.y)
                    .gesture(dragGesture)
            }
        case .rubberDuck:
            let accLayout = accessory.layout(
                headSocketOffset4x: effSocket4x,
                angleOffsetDeg: effAngleDeg,
                headTrack4x: headTrack4x,
                frameIndex: frameIndex,
                petFrameSize: previewSize
            )
            RubberDuckAccessoryView(size: accLayout.size)
                .rotationEffect(accLayout.angle)
                .offset(x: accLayout.origin.x, y: accLayout.origin.y)
                .gesture(dragGesture)
        case .miniSnowman:
            let accLayout = accessory.layout(
                headSocketOffset4x: effSocket4x,
                angleOffsetDeg: effAngleDeg,
                headTrack4x: headTrack4x,
                frameIndex: frameIndex,
                petFrameSize: previewSize
            )
            MiniSnowmanAccessoryView(size: accLayout.size)
                .rotationEffect(accLayout.angle)
                .offset(x: accLayout.origin.x, y: accLayout.origin.y)
                .gesture(dragGesture)
        case .nationalFlag:
            let flagLayout = PetSeasonalAccessory.flagLayout(
                pawSocketOffset4x: effSocket4x,
                angleOffsetDeg: effAngleDeg,
                headTrack4x: headTrack4x,
                frameIndex: frameIndex,
                petFrameSize: previewSize
            )
            NationalFlagAccessoryView(
                flagEmoji: NationalHolidayCatalog.flagEmoji(for: settings.effectiveFlagRegionCode),
                size: flagLayout.size,
                waveAngle: flagLayout.waveAngle,
                isMirrored: false,
                renderStyle: NationalHolidayCatalog.pawRenderStyle(for: settings.effectiveFlagRegionCode)
            )
            .offset(x: flagLayout.origin.x, y: flagLayout.origin.y)
            .gesture(dragGesture)
        }
    }
}

// MARK: - 5. 커스텀 펫 실시간 숨김 모션 프리뷰 박스 (베젤 경계 시뮬레이션)
private struct LivePetHidePreviewBox: View {
    private static let offScreenBlurRadius: CGFloat = 1.2
    private static let offScreenOpacity: Double = 0.65
    private static let offScreenBgDimOpacity: Double = 0.15

    let frames: [NSImage]
    let rotation: Double
    let offset: Double
    let lang: AppLanguage

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if frames.isEmpty {
                    Text(L10n.tr(.noFramePlaceholder, lang: lang))
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary.opacity(0.6))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let image = frames.first {
                    let wallX = geo.size.width / 2.0
                    let centerY = geo.size.height / 2.0

                    ZStack(alignment: .topLeading) {
                        Rectangle()
                            .fill(Color.black.opacity(Self.offScreenBgDimOpacity))
                            .frame(width: wallX, height: geo.size.height)
                            .position(x: wallX / 2.0, y: centerY)

                        petImageView(image: image, wallX: wallX, centerY: centerY)
                            .blur(radius: Self.offScreenBlurRadius)
                            .opacity(Self.offScreenOpacity)
                            .mask(
                                Rectangle()
                                    .frame(width: wallX, height: geo.size.height)
                                    .position(x: wallX / 2.0, y: centerY)
                            )

                        petImageView(image: image, wallX: wallX, centerY: centerY)
                            .mask(
                                Rectangle()
                                    .frame(width: wallX, height: geo.size.height)
                                    .position(x: wallX + wallX / 2.0, y: centerY)
                            )

                        Rectangle()
                            .fill(Color.accentColor.opacity(0.9))
                            .frame(width: 2, height: geo.size.height)
                            .position(x: wallX, y: centerY)
                    }
                    .clipped()
                }
            }
        }
    }

    @ViewBuilder
    private func petImageView(image: NSImage, wallX: CGFloat, centerY: CGFloat) -> some View {
        Image(nsImage: image)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 40, height: 58)
            .rotationEffect(.degrees(rotation), anchor: UnitPoint(x: 0.0, y: 0.27))
            .position(x: wallX + 20.0 + CGFloat(offset), y: centerY + 13.34)
    }
}
