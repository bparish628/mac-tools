import Combine
import Foundation

public final class BindingsStore: ObservableObject {
    @Published public private(set) var bindings: [SnapAction: KeyCombo]

    public var onChange: (() -> Void)?

    private let defaults: UserDefaults
    private static let defaultsKey = "bindings"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.defaultsKey),
           let decoded = try? JSONDecoder().decode([SnapAction: KeyCombo].self, from: data) {
            bindings = decoded
        } else {
            bindings = SnapAction.defaultBindings
        }
    }

    public func combo(for action: SnapAction) -> KeyCombo? {
        bindings[action]
    }

    public func set(_ combo: KeyCombo?, for action: SnapAction) {
        if let combo {
            for (other, existing) in bindings where existing == combo && other != action {
                bindings[other] = nil
            }
        }
        bindings[action] = combo
        persist()
    }

    public func resetToDefaults() {
        bindings = SnapAction.defaultBindings
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(bindings) {
            defaults.set(data, forKey: Self.defaultsKey)
        }
        onChange?()
    }
}
