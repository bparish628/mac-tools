import Carbon

public enum SnapAction: String, CaseIterable, Codable {
    case leftHalf, rightHalf, topHalf, bottomHalf
    case topLeft, topRight, bottomLeft, bottomRight
    case maximize, center

    public var title: String {
        switch self {
        case .leftHalf: return "Left Half"
        case .rightHalf: return "Right Half"
        case .topHalf: return "Top Half"
        case .bottomHalf: return "Bottom Half"
        case .topLeft: return "Top Left"
        case .topRight: return "Top Right"
        case .bottomLeft: return "Bottom Left"
        case .bottomRight: return "Bottom Right"
        case .maximize: return "Maximize"
        case .center: return "Center"
        }
    }

    public var defaultCombo: KeyCombo {
        let controlOption = UInt32(controlKey | optionKey)
        switch self {
        case .leftHalf: return KeyCombo(keyCode: UInt32(kVK_LeftArrow), carbonModifiers: controlOption)
        case .rightHalf: return KeyCombo(keyCode: UInt32(kVK_RightArrow), carbonModifiers: controlOption)
        case .topHalf: return KeyCombo(keyCode: UInt32(kVK_UpArrow), carbonModifiers: controlOption)
        case .bottomHalf: return KeyCombo(keyCode: UInt32(kVK_DownArrow), carbonModifiers: controlOption)
        case .topLeft: return KeyCombo(keyCode: UInt32(kVK_ANSI_U), carbonModifiers: controlOption)
        case .topRight: return KeyCombo(keyCode: UInt32(kVK_ANSI_I), carbonModifiers: controlOption)
        case .bottomLeft: return KeyCombo(keyCode: UInt32(kVK_ANSI_J), carbonModifiers: controlOption)
        case .bottomRight: return KeyCombo(keyCode: UInt32(kVK_ANSI_K), carbonModifiers: controlOption)
        case .maximize: return KeyCombo(keyCode: UInt32(kVK_Return), carbonModifiers: controlOption)
        case .center: return KeyCombo(keyCode: UInt32(kVK_ANSI_C), carbonModifiers: controlOption)
        }
    }

    public static var defaultBindings: [SnapAction: KeyCombo] {
        Dictionary(uniqueKeysWithValues: allCases.map { ($0, $0.defaultCombo) })
    }
}
