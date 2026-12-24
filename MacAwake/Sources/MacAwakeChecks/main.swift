import Foundation
import MacAwakeCore

var failures = 0

func check(_ condition: Bool, _ label: String) {
    if condition {
        print("PASS  \(label)")
    } else {
        failures += 1
        print("FAIL  \(label)")
    }
}

let suite = "MacAwakeChecks"
let defaults = UserDefaults(suiteName: suite)!
var calls: [Bool] = []
var succeeds = true

func makeHold() -> LidSleepHold {
    LidSleepHold(defaults: defaults) { disabled in
        calls.append(disabled)
        return succeeds
    }
}

func reset() {
    defaults.removePersistentDomain(forName: suite)
    calls = []
    succeeds = true
}

// Lid sleep hold

reset()
var hold = makeHold()
hold.update(held: false)
check(calls.isEmpty, "releasing without a hold leaves the system setting alone")

hold.update(held: true)
hold.update(held: false)
hold.update(held: false)
check(calls == [true, false], "a hold is released exactly once")

reset()
makeHold().update(held: true)
hold = makeHold()
hold.update(held: false)
check(calls == [true, false], "a new launch releases a hold left by a crash")

reset()
hold = makeHold()
succeeds = false
hold.update(held: true)
check(hold.failure == .hold, "a refused hold is reported")
hold.update(held: false)
check(calls == [true] && hold.failure == nil, "a refused hold has nothing to release")

reset()
hold = makeHold()
hold.update(held: true)
succeeds = false
hold.update(held: false)
check(hold.failure == .release, "a refused release is reported")
succeeds = true
makeHold().update(held: false)
check(calls == [true, false, false], "a refused release is retried on the next launch")

reset()

// Setup script

let directory = FileManager.default.temporaryDirectory.appending(path: "macawake-checks-\(getpid())").path
try FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
let shell = Process()
shell.executableURL = URL(fileURLWithPath: "/bin/sh")
shell.arguments = ["-c", SleepDisabledSetting.setupScript(uid: 501, directory: directory)]
shell.standardOutput = FileHandle.nullDevice
try shell.run()
shell.waitUntilExit()
check(shell.terminationStatus == 0, "setup script succeeds and visudo accepts the rule")
check(
    try FileManager.default.contentsOfDirectory(atPath: directory) == ["macawake-501"],
    "setup leaves only the rule behind"
)
check(
    try String(contentsOfFile: "\(directory)/macawake-501", encoding: .utf8)
        == "#501 ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1\n",
    "the rule allows only the two disablesleep commands"
)
try FileManager.default.removeItem(atPath: directory)

print(failures == 0 ? "\nAll checks passed" : "\n\(failures) failed")
exit(failures == 0 ? 0 : 1)
