// 환경설정 탭 2: 외형 설정 (팝오버 테마, 인디케이터 스타일, 펫 마스코트)
import SwiftUI

private struct CustomPetEditorRequest: Identifiable {
    let id = UUID()
    let editingPet: CustomPet?
    let initialFileURL: URL?
}

struct AppearanceTab: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject private var petService = CustomPetService.shared
    @State private var editorRequest: CustomPetEditorRequest? = nil

    private var petSelectionBinding: Binding<String> {
        Binding<String>(
            get: {
                if settings.selectedPetType == .custom {
                    return "custom_\(settings.selectedCustomPetId ?? "")"
                }
                return settings.selectedPetType.rawValue
            },
            set: { newValue in
                if newValue.hasPrefix("custom_") {
                    settings.selectedPetType = .custom
                    settings.selectedCustomPetId = String(newValue.dropFirst(7))
                } else {
                    settings.selectedPetType = HangingPetType(rawValue: newValue) ?? .whiteTiger
                    settings.selectedCustomPetId = ""
                }
            }
        )
    }

    private var isLiquidGlass: Bool {
        settings.eventHoverStyle == .liquidGlassCard
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Form {
                // 1. Event Card Style (일정 카드)
                Section(header: Text(L10n.tr(.hoverCardStyleSection, lang: settings.language)).fontWeight(.semibold)) {
                    LabeledContent(L10n.tr(.cardStyleLabel, lang: settings.language)) {
                        HStack {
                            Picker("", selection: $settings.eventHoverStyle) {
                                ForEach(EventHoverStyle.allCases, id: \.self) { style in
                                    Text(style.title(lang: settings.language)).tag(style)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .fixedSize()
                            Spacer()
                        }
                    }

                    LabeledContent(L10n.tr(.cardThemeLabel, lang: settings.language)) {
                        HStack {
                            Picker("", selection: $settings.eventCardTheme) {
                                ForEach(EventCardTheme.allCases, id: \.self) { theme in
                                    Text(theme.title(lang: settings.language)).tag(theme)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .fixedSize()
                            Spacer()
                        }
                    }

                    LabeledContent(L10n.tr(.cardOpacityLabel, lang: settings.language)) {
                        HStack(spacing: 8) {
                            Slider(value: $settings.cardOpacity, in: 0.2...1.0)
                                .disabled(isLiquidGlass)
                            Text(isLiquidGlass ? "—" : "\(Int(settings.cardOpacity * 100))%")
                                .frame(width: 38, alignment: .trailing)
                                .foregroundStyle(isLiquidGlass ? Color.secondary : Color.primary)
                        }
                    }

                    if isLiquidGlass {
                        Text(L10n.tr(.cardOpacityManagedBySystem, lang: settings.language))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Divider().opacity(0.4).padding(.vertical, 4)

                // 2. Time Indicator Style (시간 표시자)
                Section(header: Text(L10n.tr(.timeIndicatorSection, lang: settings.language)).fontWeight(.semibold)) {
                    LabeledContent(L10n.tr(.indicatorStyleLabel, lang: settings.language)) {
                        HStack {
                            Picker("", selection: $settings.currentTimeIndicatorStyle) {
                                ForEach(CurrentTimeIndicatorStyle.allCases, id: \.self) { style in
                                    Text(style.title(lang: settings.language)).tag(style)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .fixedSize()
                            Spacer()
                        }
                    }

                    LabeledContent(L10n.tr(.indicatorColorLabel, lang: settings.language)) {
                        HStack {
                            ColorPicker("", selection: Binding(
                                get: { Color(hex: settings.currentTimeColorHex) ?? Color.red },
                                set: { if let hex = $0.toHex() { settings.currentTimeColorHex = hex } }
                            ), supportsOpacity: false)
                            .labelsHidden()
                            Spacer()
                        }
                    }

                    HStack(spacing: 24) {
                        Toggle(L10n.tr(.indicatorRimLabel, lang: settings.language), isOn: $settings.enableIndicatorRim)
                        Toggle(L10n.tr(.indicatorGlowLabel, lang: settings.language), isOn: $settings.enableIndicatorGlow)
                    }

                    // 펫 일시 숨김 (스누즈)
                    LabeledContent(L10n.tr(.petSnoozeLabel, lang: settings.language)) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Toggle("", isOn: $settings.enablePetSnooze)
                                    .labelsHidden()
                                    .toggleStyle(.switch)

                                Picker("", selection: $settings.petSnoozeDurationMinutes) {
                                    Text(L10n.tr(.minutesDuration(5), lang: settings.language)).tag(5)
                                    Text(L10n.tr(.minutesDuration(10), lang: settings.language)).tag(10)
                                    Text(L10n.tr(.minutesDuration(15), lang: settings.language)).tag(15)
                                    Text(L10n.tr(.minutesDuration(30), lang: settings.language)).tag(30)
                                    Text(L10n.tr(.hoursDuration(1), lang: settings.language)).tag(60)
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .fixedSize()
                                .disabled(!settings.enablePetSnooze)

                                Spacer()
                            }

                            if settings.enablePetSnooze {
                                Text(L10n.tr(.petSnoozeDescription, lang: settings.language))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .disabled(!settings.isPetEnabled)
                }

                Divider().opacity(0.4).padding(.vertical, 4)

                // 3. Event Alert Effects (일정 알림 효과)
                Section(header: Text(L10n.tr(.eventTriggerEffectSection, lang: settings.language)).fontWeight(.semibold)) {
                    // 3-1. 일정 시작 전 알림
                    LabeledContent(L10n.tr(.preEventAlertLabel, lang: settings.language)) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Toggle("", isOn: $settings.enablePreEventAlert)
                                    .labelsHidden()
                                    .toggleStyle(.switch)

                                Picker("", selection: $settings.preEventAlertStyle) {
                                    ForEach(PreEventAlertStyle.allCases) { style in
                                        Text(style.title(lang: settings.language)).tag(style)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .fixedSize()
                                .disabled(!settings.enablePreEventAlert)

                                Picker("", selection: $settings.preEventAlertMinutes) {
                                    Text(L10n.tr(.minutesPrior(5), lang: settings.language)).tag(5)
                                    Text(L10n.tr(.minutesPrior(10), lang: settings.language)).tag(10)
                                    Text(L10n.tr(.minutesPrior(15), lang: settings.language)).tag(15)
                                    Text(L10n.tr(.minutesPrior(20), lang: settings.language)).tag(20)
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .fixedSize()
                                .disabled(!settings.enablePreEventAlert)

                                Button {
                                    if settings.preEventAlertStyle == .speechBubble {
                                        NotificationCenter.default.post(name: .previewPetSpeechBubble, object: nil)
                                    } else {
                                        NotificationCenter.default.post(name: .previewPreEventAlert, object: nil)
                                    }
                                } label: {
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 10, weight: .semibold))
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                .help(L10n.tr(.previewLabel, lang: settings.language))
                                .accessibilityLabel(L10n.tr(.previewLabel, lang: settings.language))
                                .disabled(!settings.enablePreEventAlert || (settings.preEventAlertStyle == .speechBubble && !settings.isPetEnabled))

                                Spacer()
                            }

                            // 상세 알림 옵션 (기본/상세 전환)
                            HStack(spacing: 12) {
                                Toggle(
                                    L10n.tr(.preEventAlertDetailedLabel, lang: settings.language),
                                    isOn: Binding(
                                        get: { settings.preEventAlertLevel == .detailed },
                                        set: { settings.preEventAlertLevel = $0 ? .detailed : .basic }
                                    )
                                )
                                .toggleStyle(.checkbox)
                                .help(L10n.tr(.preEventAlertDetailedHelp, lang: settings.language))

                                Spacer()
                            }
                            .disabled(!settings.enablePreEventAlert)

                            if settings.enablePreEventAlert && settings.preEventAlertStyle == .speechBubble && !settings.isPetEnabled {
                                Text(L10n.tr(.speechBubbleRequiresPetNotice, lang: settings.language))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    // 3-2. 일정 시작 효과 (16프레임 사계절 방전 및 정각 알림)
                    LabeledContent(L10n.tr(.eventContactEffectLabel, lang: settings.language)) {
                        HStack(spacing: 8) {
                            Toggle("", isOn: $settings.enableEventTriggerEffect)
                                .labelsHidden()
                                .toggleStyle(.switch)

                            Picker("", selection: $settings.eventTriggerEffectType) {
                                ForEach(EventTriggerEffectType.allCases, id: \.self) { effect in
                                    Text(effect.title(lang: settings.language)).tag(effect)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .fixedSize()
                            .disabled(!settings.enableEventTriggerEffect)

                            Button {
                                NotificationCenter.default.post(name: .previewEventContactEffect, object: nil)
                            } label: {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 10, weight: .semibold))
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .help(L10n.tr(.previewLabel, lang: settings.language))
                            .accessibilityLabel(L10n.tr(.previewLabel, lang: settings.language))
                            .disabled(!settings.enableEventTriggerEffect)

                            Spacer()
                        }
                    }

                    LabeledContent("") {
                        HStack {
                            Toggle(L10n.tr(.hourlyAlertLabel, lang: settings.language), isOn: $settings.enableHourlyAlertEffect)
                                .toggleStyle(.checkbox)
                            Spacer()
                        }
                    }
                    .disabled(!settings.enableEventTriggerEffect)
                }

                Divider().opacity(0.4).padding(.vertical, 4)

                // 4. Hanging Pet Companion (대롱대롱 펫)
                Section(header: Text(L10n.tr(.petCompanionSection, lang: settings.language)).fontWeight(.semibold)) {
                    Toggle(L10n.tr(.showPetCompanionLabel, lang: settings.language), isOn: $settings.isPetEnabled)
                        .toggleStyle(.switch)

                    LabeledContent {
                        HStack(spacing: 6) {
                            let uiLocale = Locale(identifier: settings.language.resolvedCode == "sindarin" ? "en" : settings.language.resolvedCode)
                            let sortedBuiltInPets = HangingPetType.allCases
                                .filter { $0 != .custom }
                                .sorted { lhs, rhs in
                                    let cmp = lhs.title(lang: settings.language).compare(rhs.title(lang: settings.language), options: [.caseInsensitive, .numeric], locale: uiLocale)
                                    return cmp == .orderedSame ? (lhs.rawValue < rhs.rawValue) : (cmp == .orderedAscending)
                                }
                            let sortedCustomPets = petService.customPets.sorted { lhs, rhs in
                                let cmp = lhs.name.compare(rhs.name, options: [.caseInsensitive, .numeric], locale: uiLocale)
                                return cmp == .orderedSame ? (lhs.id < rhs.id) : (cmp == .orderedAscending)
                            }
                            Picker("", selection: petSelectionBinding) {
                                ForEach(sortedBuiltInPets, id: \.self) { pet in
                                    Text(pet.title(lang: settings.language)).tag(pet.rawValue)
                                }
                                if !sortedCustomPets.isEmpty {
                                    Divider()
                                    ForEach(sortedCustomPets) { pet in
                                        Text(pet.name).tag("custom_\(pet.id)")
                                    }
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .fixedSize()

                            petAccessoryMenu
                                .fixedSize()
                                .help(L10n.tr(.petAccessoryHelp, lang: settings.language))
                                .disabled(isAccessoryControlDisabled)

                            Spacer()
                        }
                    } label: {
                        Text(L10n.tr(.petCharacterLabel, lang: settings.language))
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .disabled(!settings.isPetEnabled)

                    LabeledContent(L10n.tr(.petHideMotionLabel, lang: settings.language)) {
                        HStack {
                            Picker("", selection: $settings.petHideStyle) {
                                ForEach(PetHideStyle.allCases, id: \.self) { style in
                                    Text(style.title(lang: settings.language)).tag(style)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .fixedSize()
                            Spacer()
                        }
                    }
                    .disabled(!settings.isPetEnabled)

                    // Custom Pet Management & List
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Text(L10n.tr(.customPetSection, lang: settings.language))
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            if settings.selectedPetType == .custom,
                               let selectedId = settings.selectedCustomPetId,
                               let activeCustomPet = petService.customPets.first(where: { $0.id == selectedId }) {
                                Button(L10n.tr(.petPackageEditButton, lang: settings.language)) {
                                    editorRequest = CustomPetEditorRequest(editingPet: activeCustomPet, initialFileURL: nil)
                                }
                                .font(.caption)
                            }
                            Button(L10n.tr(.addCustomPet, lang: settings.language)) {
                                editorRequest = CustomPetEditorRequest(editingPet: nil, initialFileURL: nil)
                            }
                            .font(.caption)
                        }

                        if petService.customPets.isEmpty {
                            Text(L10n.tr(.noCustomPets, lang: settings.language))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            ScrollView(.horizontal, showsIndicators: true) {
                                HStack(spacing: 10) {
                                    ForEach(petService.customPets) { pet in
                                        CustomPetThumbItem(
                                            pet: pet,
                                            isSelected: settings.selectedPetType == .custom && (settings.selectedCustomPetId ?? "") == pet.id,
                                            onSelect: {
                                                settings.isPetEnabled = true
                                                settings.selectedPetType = .custom
                                                settings.selectedCustomPetId = pet.id
                                            },
                                            onEdit: {
                                                editorRequest = CustomPetEditorRequest(editingPet: pet, initialFileURL: nil)
                                            },
                                            onDelete: {
                                                petService.deletePet(id: pet.id)
                                            }
                                        )
                                    }
                                }
                                .padding(.horizontal, 2)
                                .padding(.top, 4)
                                .padding(.bottom, 6)
                            }
                            .frame(width: 275)
                            .scrollIndicators(.visible)
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .formStyle(.columns)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .sheet(item: $editorRequest) { request in
                CustomPetEditorSheet(
                    settings: settings,
                    editingPet: request.editingPet,
                    initialFileURL: request.initialFileURL
                )
            }
            .onAppear {
                consumePendingImportIfNeeded()
            }
            .onReceive(NotificationCenter.default.publisher(for: .openNudgePetFile)) { _ in
                consumePendingImportIfNeeded()
            }
            .onChange(of: settings.enablePreEventAlert) { _, _ in
                SettingsWindowController.shared.resizeWindow()
            }
            .onChange(of: settings.preEventAlertStyle) { _, _ in
                SettingsWindowController.shared.resizeWindow()
            }
            .onChange(of: settings.isPetEnabled) { _, _ in
                SettingsWindowController.shared.resizeWindow()
            }
            .onChange(of: settings.enablePetSnooze) { _, _ in
                SettingsWindowController.shared.resizeWindow()
            }
        }
    }

    private func consumePendingImportIfNeeded() {
        guard let url = petService.pendingImportFileURL else { return }
        petService.pendingImportFileURL = nil
        editorRequest = CustomPetEditorRequest(editingPet: nil, initialFileURL: url)
    }

    private var isAccessoryControlDisabled: Bool {
        guard settings.selectedPetType == .custom,
              let id = settings.selectedCustomPetId,
              let customPet = petService.customPets.first(where: { $0.id == id }) else {
            return false
        }
        return !customPet.supportsAccessories
    }

    @ViewBuilder
    private var petAccessoryMenu: some View {
        let lang = settings.language
        let isFlagActive = (settings.petAccessoryOption == .custom && settings.manualPawAccessory == .nationalFlag)
            || settings.petAccessoryOption == .nationalFlag

        Menu {
            Toggle(isOn: Binding(
                get: { settings.petAccessoryOption == .auto },
                set: { _ in
                    settings.petAccessoryOption = .auto
                    settings.manualHatAccessory = nil
                    settings.manualEyesAccessory = nil
                    settings.manualPawAccessory = nil
                }
            )) {
                Text(L10n.tr(.petAccessoryAuto, lang: lang))
            }

            Toggle(isOn: Binding(
                get: { settings.petAccessoryOption == .none },
                set: { _ in
                    settings.petAccessoryOption = .none
                    settings.manualHatAccessory = nil
                    settings.manualEyesAccessory = nil
                    settings.manualPawAccessory = nil
                }
            )) {
                Text(L10n.tr(.petAccessoryNone, lang: lang))
            }

            Divider()

            let uiLocale = Locale(identifier: lang.resolvedCode == "sindarin" ? "en" : lang.resolvedCode)
            let sortedHats = PetSeasonalAccessory.hatAccessories.sorted { lhs, rhs in
                let cmp = lhs.title(lang: lang).compare(rhs.title(lang: lang), options: [.caseInsensitive, .numeric], locale: uiLocale)
                return cmp == .orderedSame ? (lhs.rawValue < rhs.rawValue) : (cmp == .orderedAscending)
            }
            let sortedEyes = PetSeasonalAccessory.eyesAccessories.sorted { lhs, rhs in
                let cmp = lhs.title(lang: lang).compare(rhs.title(lang: lang), options: [.caseInsensitive, .numeric], locale: uiLocale)
                return cmp == .orderedSame ? (lhs.rawValue < rhs.rawValue) : (cmp == .orderedAscending)
            }
            let sortedSpecialPaws = NationalHolidayCatalog.specialPawCodes.sorted { lhs, rhs in
                let lName = NationalHolidayCatalog.localizedSpecialPawName(for: lhs, language: lang)
                let rName = NationalHolidayCatalog.localizedSpecialPawName(for: rhs, language: lang)
                let cmp = lName.compare(rName, options: [.caseInsensitive, .numeric], locale: uiLocale)
                return cmp == .orderedSame ? (lhs < rhs) : (cmp == .orderedAscending)
            }

            Menu(L10n.tr(.petAccessoryGroupHat, lang: lang)) {
                ForEach(sortedHats) { accessory in
                    let isSelected = (settings.petAccessoryOption == .custom && settings.manualHatAccessory == accessory)
                        || (settings.petAccessoryOption == .santaHat && accessory == .santaHat)
                    Toggle(isOn: Binding(
                        get: { isSelected },
                        set: { _ in settings.toggleManualHatAccessory(accessory) }
                    )) {
                        Text(accessory.title(lang: lang))
                    }
                }
            }

            Menu(L10n.tr(.petAccessoryGroupEyes, lang: lang)) {
                ForEach(sortedEyes) { accessory in
                    let isSelected = (settings.petAccessoryOption == .custom && settings.manualEyesAccessory == accessory)
                    Toggle(isOn: Binding(
                        get: { isSelected },
                        set: { _ in settings.toggleManualEyesAccessory(accessory) }
                    )) {
                        Text(accessory.title(lang: lang))
                    }
                }
            }

            Menu(L10n.tr(.petAccessoryGroupPaw, lang: lang)) {
                Toggle(isOn: Binding(
                    get: { isFlagActive && settings.selectedFlagRegionCode == nil },
                    set: { _ in settings.toggleManualFlagAccessory(regionCode: nil) }
                )) {
                    let sysFlag = NationalHolidayCatalog.flagEmoji(for: NationalHolidayCatalog.currentRegionCode)
                    Text("\(sysFlag) \(L10n.tr(.petAccessoryFlagAuto, lang: lang))")
                }

                Divider()

                ForEach(sortedSpecialPaws, id: \.self) { code in
                    let isCodeSelected = isFlagActive && settings.selectedFlagRegionCode == code
                    Toggle(isOn: Binding(
                        get: { isCodeSelected },
                        set: { _ in settings.toggleManualFlagAccessory(regionCode: code) }
                    )) {
                        Text(NationalHolidayCatalog.localizedSpecialPawName(for: code, language: lang))
                    }
                }

                Divider()

                Menu(L10n.tr(.petAccessoryFlagSelectMenu, lang: lang)) {
                    ForEach(NationalHolidayCatalog.allFlagRegionCodes(language: lang), id: \.self) { code in
                        let isCodeSelected = isFlagActive && settings.selectedFlagRegionCode == code
                        Toggle(isOn: Binding(
                            get: { isCodeSelected },
                            set: { _ in settings.toggleManualFlagAccessory(regionCode: code) }
                        )) {
                            let flag = NationalHolidayCatalog.flagEmoji(for: code)
                            let name = NationalHolidayCatalog.localizedRegionName(for: code, language: lang)
                            Text("\(flag) \(name)")
                        }
                    }
                }
            }
        } label: {
            Text(settings.accessoryMenuSummary(lang: lang))
        }
    }
}

// MARK: - 커스텀 펫 미니 썸네일 뷰
private struct MiniPetThumbView: View {
    let petId: String
    let fps: Double
    @ObservedObject private var petService = CustomPetService.shared

    var body: some View {
        let frames = petService.getFrames(for: petId)
        if frames.isEmpty {
            Image(systemName: "photo")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        } else {
            // 시스템 ProMotion/60Hz 렌더링 주기 동기화 및 뷰 비가시화 시 자동 절전 지원
            TimelineView(.animation(minimumInterval: 1.0 / max(1.0, fps))) { context in
                let count = max(1, frames.count)
                let index = Int(context.date.timeIntervalSince1970 * fps) % count
                if let image = frames[safe: index] {
                    Image(nsImage: image)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .padding(2)
                }
            }
        }
    }
}

// MARK: - 커스텀 펫 썸네일 카드 항목
private struct CustomPetThumbItem: View {
    let pet: CustomPet
    let isSelected: Bool
    let onSelect: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(spacing: 3) {
            ZStack(alignment: .topTrailing) {
                MiniPetThumbView(petId: pet.id, fps: pet.fps)
                    .frame(width: 32, height: 32)
                    .background(Color.secondary.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
                    )

                Button(action: onDelete) {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(.red)
                        .background(Circle().fill(Color.white).frame(width: 10, height: 10))
                }
                .buttonStyle(.plain)
                .offset(x: 4, y: -4)
            }

            Text(pet.name)
                .font(.system(size: 10))
                .lineLimit(1)
                .frame(width: 44)
        }
        .onTapGesture(count: 2, perform: onEdit)
        .onTapGesture(perform: onSelect)
    }
}
