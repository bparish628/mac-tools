import Foundation
import IOKit

/// The system-wide `pmset disablesleep` setting. Changing it needs root, so a one-time setup installs
/// a sudoers rule that lets this user run the two exact commands without a password.
public enum SleepDisabledSetting {
    /// Returns whether the setting ends up as asked, even if something else already changed it.
    public static func set(_ disabled: Bool) -> Bool {
        write(disabled) || current == disabled
    }

    /// Rewrites the current value, which only succeeds when the sudoers rule is in place.
    public static func canSet() -> Bool {
        write(current)
    }

    public static var current: Bool {
        let rootDomain = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        defer { IOObjectRelease(rootDomain) }
        let value = IORegistryEntryCreateCFProperty(rootDomain, "SleepDisabled" as CFString, nil, 0)
        return value?.takeRetainedValue() as? Bool ?? false
    }

    /// Shows the system password prompt. Returns false if the user cancels or the rule doesn't work.
    public static func authorize() async -> Bool {
        await Task.detached {
            run("/usr/bin/osascript", [
                "-e", "on run argv",
                "-e", "do shell script (item 1 of argv) with prompt (item 2 of argv) with administrator privileges",
                "-e", "end run",
                setupScript(uid: getuid()),
                "MacAwake needs permission to keep your Mac awake with the lid closed. You only do this once.",
            ]) && canSet()
        }.value
    }

    public static func sudoersRule(uid: uid_t) -> String {
        let commands = [false, true].map { command($0).joined(separator: " ") }
        return "#\(uid) ALL=(root) NOPASSWD: \(commands.joined(separator: ", "))"
    }

    /// sudo skips files with a dot in the name, so the rule only takes effect once it is checked and renamed.
    public static func setupScript(uid: uid_t, directory: String = "/etc/sudoers.d") -> String {
        """
        set -e
        rule=$(/usr/bin/mktemp \(directory)/.macawake.XXXXXX)
        trap '/bin/rm -f "$rule"' EXIT
        echo '\(sudoersRule(uid: uid))' > "$rule"
        /bin/chmod 0440 "$rule"
        /usr/sbin/visudo -cf "$rule"
        /bin/mv -f "$rule" \(directory)/macawake-\(uid)
        """
    }

    private static func write(_ disabled: Bool) -> Bool {
        run("/usr/bin/sudo", ["-n"] + command(disabled))
    }

    private static func command(_ disabled: Bool) -> [String] {
        ["/usr/bin/pmset", "-a", "disablesleep", disabled ? "1" : "0"]
    }

    private static func run(_ path: String, _ arguments: [String]) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = arguments
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        // waitUntilExit() runs the main run loop, which would let a timer or toggle in mid-change.
        let exited = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in exited.signal() }
        do {
            try process.run()
        } catch {
            NSLog("MacAwake: could not run \(path): \(error)")
            return false
        }
        exited.wait()
        return process.terminationStatus == 0
    }
}
