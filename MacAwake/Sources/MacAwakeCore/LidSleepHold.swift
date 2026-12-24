import Foundation
import Observation

/// Holds off the sleep that closing the lid causes. Power assertions only cover idle sleep, so this
/// switches a system-wide setting that outlives the process. The hold is recorded in `defaults` so
/// that a launch after a crash can release it.
@Observable
public final class LidSleepHold {
    public enum Failure {
        case hold, release
    }

    public private(set) var failure: Failure?

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let setSleepDisabled: (Bool) -> Bool
    private static let heldKey = "lidSleepHeld"

    public init(
        defaults: UserDefaults = .standard,
        setSleepDisabled: @escaping (Bool) -> Bool = SleepDisabledSetting.set
    ) {
        self.defaults = defaults
        self.setSleepDisabled = setSleepDisabled
    }

    /// Releasing does nothing unless this app holds, so a `disablesleep` the user set stays put.
    public func update(held: Bool) {
        let wasHeld = defaults.bool(forKey: Self.heldKey)
        guard held || wasHeld else {
            failure = nil
            return
        }
        // Recorded before the change, so a crash between the two still gets cleaned up.
        if held { defaults.set(true, forKey: Self.heldKey) }
        let succeeded = setSleepDisabled(held)
        defaults.set(succeeded ? held : wasHeld, forKey: Self.heldKey)
        failure = succeeded ? nil : (held ? .hold : .release)
    }
}
