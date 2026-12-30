// MAS 100% 호환 글로벌 단축키(Carbon RegisterEventHotKey) 및 nudgeline:// URL Scheme 라우터
import AppKit
import Carbon.HIToolbox
import Foundation

// MARK: - 1. 글로벌 단축키 액션 및 조합 모델
public enum GlobalHotkeyAction: String, CaseIterable, Identifiable, Codable, Sendable {
    case toggleMiniCalendar = "toggleMiniCalendar"
    case togglePetSnooze    = "togglePetSnooze"
    case refreshSchedule    = "refreshSchedule"

    public var id: String { rawValue }

    /// Carbon EventHotKeyID 식별자 (1부터 시작)
    public var hotKeyId: UInt32 {
        switch self {
        case .toggleMiniCalendar: return 1
        case .togglePetSnooze:    return 2
        case .refreshSchedule:    return 3
        }
    }

    public static func from(hotKeyId: UInt32) -> GlobalHotkeyAction? {
        switch hotKeyId {
        case 1: return .toggleMiniCalendar
        case 2: return .togglePetSnooze
        case 3: return .refreshSchedule
        default: return nil
        }
    }
}

public struct GlobalHotkeyCombo: Codable, Equatable, Hashable, Sendable {
    public let keyCode: UInt32
    public let carbonModifiers: UInt32

    public init(keyCode: UInt32, carbonModifiers: UInt32) {
        self.keyCode = keyCode
        self.carbonModifiers = carbonModifiers
    }

    /// 단일 문자키 오작동 방지를 위해 Command/Option/Control/Shift 중 최소 1개 이상 포함 여부 검증
    public var hasValidModifier: Bool {
        let allowedMask = UInt32(cmdKey | optionKey | controlKey | shiftKey)
        return (carbonModifiers & allowedMask) != 0
    }

    /// 단독 Command 기반 macOS 시스템 핵심 단축키(⌘Q, ⌘W, ⌘H, ⌘M, ⌘Tab, ⌘Space) 전역 탈취 방지
    public var isSystemReserved: Bool {
        let onlyCommand = carbonModifiers == UInt32(cmdKey)
        guard onlyCommand else { return false }
        let reservedKeyCodes: Set<UInt32> = [
            UInt32(kVK_ANSI_Q),
            UInt32(kVK_ANSI_W),
            UInt32(kVK_ANSI_H),
            UInt32(kVK_ANSI_M),
            UInt32(kVK_Tab),
            UInt32(kVK_Space)
        ]
        return reservedKeyCodes.contains(keyCode)
    }

    /// 전역 단축키로 안전하게 등록 가능한 조합인지 판정
    public var isValidForGlobalRegistration: Bool {
        hasValidModifier && !isSystemReserved
    }

    /// NSEvent.ModifierFlags -> Carbon modifier mask 변환
    public static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var mask: UInt32 = 0
        if flags.contains(.command) { mask |= UInt32(cmdKey) }
        if flags.contains(.option)  { mask |= UInt32(optionKey) }
        if flags.contains(.control) { mask |= UInt32(controlKey) }
        if flags.contains(.shift)   { mask |= UInt32(shiftKey) }
        return mask
    }

    /// 사용자 표시용 단축키 심볼 문자열 (예: ⌃⌥C, ⌘⇧R)
    public var displayString: String {
        var result = ""
        if (carbonModifiers & UInt32(controlKey)) != 0 { result += "⌃" }
        if (carbonModifiers & UInt32(optionKey))  != 0 { result += "⌥" }
        if (carbonModifiers & UInt32(shiftKey))   != 0 { result += "⇧" }
        if (carbonModifiers & UInt32(cmdKey))     != 0 { result += "⌘" }
        result += Self.keyLabel(for: keyCode)
        return result
    }

    public static func keyLabel(for keyCode: UInt32) -> String {
        switch Int(keyCode) {
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_ANSI_0: return "0"
        case kVK_ANSI_1: return "1"
        case kVK_ANSI_2: return "2"
        case kVK_ANSI_3: return "3"
        case kVK_ANSI_4: return "4"
        case kVK_ANSI_5: return "5"
        case kVK_ANSI_6: return "6"
        case kVK_ANSI_7: return "7"
        case kVK_ANSI_8: return "8"
        case kVK_ANSI_9: return "9"
        case kVK_Space: return "Space"
        case kVK_Return: return "↩"
        case kVK_Tab: return "⇥"
        case kVK_Delete: return "⌫"
        case kVK_ForwardDelete: return "⌦"
        case kVK_LeftArrow: return "←"
        case kVK_RightArrow: return "→"
        case kVK_UpArrow: return "↑"
        case kVK_DownArrow: return "↓"
        case kVK_F1: return "F1"
        case kVK_F2: return "F2"
        case kVK_F3: return "F3"
        case kVK_F4: return "F4"
        case kVK_F5: return "F5"
        case kVK_F6: return "F6"
        case kVK_F7: return "F7"
        case kVK_F8: return "F8"
        case kVK_F9: return "F9"
        case kVK_F10: return "F10"
        case kVK_F11: return "F11"
        case kVK_F12: return "F12"
        case kVK_ANSI_Minus: return "-"
        case kVK_ANSI_Equal: return "="
        case kVK_ANSI_LeftBracket: return "["
        case kVK_ANSI_RightBracket: return "]"
        case kVK_ANSI_Semicolon: return ";"
        case kVK_ANSI_Quote: return "'"
        case kVK_ANSI_Comma: return ","
        case kVK_ANSI_Period: return "."
        case kVK_ANSI_Slash: return "/"
        case kVK_ANSI_Backslash: return "\\"
        case kVK_ANSI_Grave: return "`"
        default: return "Key(\(keyCode))"
        }
    }
}

// MARK: - 2. nudgeline:// URL Scheme 순수 라우터
public enum NudgeLineURLRoute: Equatable, Sendable {
    case refresh
    case togglePet
    case snooze
    case calendar
    case settings
    case onboarding
    case selectPet(query: String)

    public static func parse(_ url: URL) -> NudgeLineURLRoute? {
        guard url.scheme?.lowercased() == "nudgeline" else { return nil }
        let host = (url.host ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let pathPart = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")).lowercased()
        let command = host.isEmpty ? pathPart : host

        switch command {
        case "refresh":
            return .refresh
        case "toggle-pet", "togglepet":
            return .togglePet
        case "snooze", "toggle-snooze":
            return .snooze
        case "calendar", "mini-calendar":
            return .calendar
        case "settings", "preferences":
            return .settings
        case "onboarding", "guide":
            return .onboarding
        case "pet", "set-pet":
            if let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let value = comps.queryItems?.first(where: { $0.name == "name" || $0.name == "id" })?.value?
                .trimmingCharacters(in: .whitespacesAndNewlines),
               !value.isEmpty {
                return .selectPet(query: value)
            }
            return nil
        default:
            return nil
        }
    }
}

// MARK: - 3. Carbon RegisterEventHotKey 기반 글로벌 단축키 서비스
public final class GlobalHotkeyService {
    public static let shared = GlobalHotkeyService()

    private static let signature: OSType = 0x4E44474C // 'NDGL'
    private var hotKeyRefs: [GlobalHotkeyAction: EventHotKeyRef] = [:]
    private var eventHandlerRef: EventHandlerRef?
    public var onAction: ((GlobalHotkeyAction) -> Void)?

    private init() {}

    /// 앱 설정의 모든 단축키를 Carbon 이벤트 핸들러에 동기화 등록합니다.
    public func registerAll(from settings: AppSettings) {
        installEventHandlerIfNeeded()
        unregisterAll()

        for action in GlobalHotkeyAction.allCases {
            if let combo = settings.hotkey(for: action), combo.isValidForGlobalRegistration {
                register(action: action, combo: combo)
            }
        }
    }

    public func unregisterAll() {
        for (_, ref) in hotKeyRefs {
            UnregisterEventHotKey(ref)
        }
        hotKeyRefs.removeAll()
    }

    private func register(action: GlobalHotkeyAction, combo: GlobalHotkeyCombo) {
        let hotKeyID = EventHotKeyID(signature: Self.signature, id: action.hotKeyId)
        var hotKeyRef: EventHotKeyRef?
        let status = RegisterEventHotKey(
            combo.keyCode,
            combo.carbonModifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        if status == noErr, let hotKeyRef {
            hotKeyRefs[action] = hotKeyRef
        }
    }

    private func installEventHandlerIfNeeded() {
        guard eventHandlerRef == nil else { return }

        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let callback: EventHandlerUPP = { _, eventRef, _ in
            guard let eventRef else { return OSStatus(eventNotHandledErr) }
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                eventRef,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            guard status == noErr,
                  hotKeyID.signature == GlobalHotkeyService.signature,
                  let action = GlobalHotkeyAction.from(hotKeyId: hotKeyID.id) else {
                return OSStatus(eventNotHandledErr)
            }
            DispatchQueue.main.async {
                GlobalHotkeyService.shared.onAction?(action)
            }
            return noErr
        }

        InstallEventHandler(
            GetApplicationEventTarget(),
            callback,
            1,
            &eventSpec,
            nil,
            &eventHandlerRef
        )
    }
}
