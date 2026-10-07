import Carbon
import CoreGraphics
import Foundation
import WindowSnapCore

var failures = 0

func check(_ condition: Bool, _ label: String) {
    if condition {
        print("PASS  \(label)")
    } else {
        failures += 1
        print("FAIL  \(label)")
    }
}

// Geometry

let frame = CGRect(x: 0, y: 0, width: 1000, height: 600)
let current = CGRect(x: 100, y: 100, width: 400, height: 300)

let someRect = CGRect(x: 50, y: 120, width: 300, height: 200)
check(
    flipped(flipped(someRect, primaryScreenHeight: 900), primaryScreenHeight: 900) == someRect,
    "flip is its own inverse"
)
check(
    flipped(CGRect(x: 0, y: 0, width: 300, height: 200), primaryScreenHeight: 900)
        == CGRect(x: 0, y: 700, width: 300, height: 200),
    "flip converts top-left to bottom-left origin"
)

check(
    targetRect(for: .leftHalf, in: frame, currentFrame: current) == CGRect(x: 0, y: 0, width: 500, height: 600),
    "left half"
)
check(
    targetRect(for: .rightHalf, in: frame, currentFrame: current) == CGRect(x: 500, y: 0, width: 500, height: 600),
    "right half"
)
check(
    targetRect(for: .topHalf, in: frame, currentFrame: current) == CGRect(x: 0, y: 300, width: 1000, height: 300),
    "top half"
)
check(
    targetRect(for: .bottomHalf, in: frame, currentFrame: current) == CGRect(x: 0, y: 0, width: 1000, height: 300),
    "bottom half"
)
check(
    targetRect(for: .topLeft, in: frame, currentFrame: current) == CGRect(x: 0, y: 300, width: 500, height: 300),
    "top left quarter"
)
check(
    targetRect(for: .bottomRight, in: frame, currentFrame: current) == CGRect(x: 500, y: 0, width: 500, height: 300),
    "bottom right quarter"
)
check(
    targetRect(for: .maximize, in: frame, currentFrame: current) == frame,
    "maximize fills visible frame"
)

let centered = targetRect(for: .center, in: frame, currentFrame: current)
check(
    centered.size == current.size && centered.midX == frame.midX && centered.midY == frame.midY,
    "center keeps size and centers"
)
check(
    targetRect(for: .center, in: frame, currentFrame: CGRect(x: 0, y: 0, width: 2000, height: 1200)) == frame,
    "center clamps oversized window to visible frame"
)

check(
    intersectionArea(frame, CGRect(x: 2000, y: 0, width: 100, height: 100)) == 0,
    "intersection area of disjoint rects is zero"
)
check(
    intersectionArea(frame, CGRect(x: 900, y: 500, width: 200, height: 200)) == 100 * 100,
    "intersection area of overlap"
)

// KeyCombo

check(
    KeyCombo(keyCode: UInt32(kVK_LeftArrow), carbonModifiers: UInt32(controlKey | optionKey)).display == "⌃⌥←",
    "display for control-option arrow"
)
check(
    KeyCombo(keyCode: UInt32(kVK_Return), carbonModifiers: UInt32(cmdKey | shiftKey | optionKey | controlKey))
        .display == "⌃⌥⇧⌘↩",
    "display modifier order"
)
check(
    KeyCombo(keyCode: UInt32(kVK_ANSI_C), carbonModifiers: UInt32(controlKey | optionKey)).display == "⌃⌥C",
    "display for letter key"
)

let combo = KeyCombo(keyCode: UInt32(kVK_ANSI_U), carbonModifiers: UInt32(cmdKey | shiftKey))
if let data = try? JSONEncoder().encode(combo),
   let decoded = try? JSONDecoder().decode(KeyCombo.self, from: data) {
    check(decoded == combo, "KeyCombo codable round trip")
} else {
    check(false, "KeyCombo codable round trip")
}

check(
    SnapAction.defaultBindings.count == SnapAction.allCases.count,
    "default bindings cover all actions"
)

// BindingsStore

let suiteName = "WindowSnapChecks"
func freshDefaults() -> UserDefaults? {
    guard let defaults = UserDefaults(suiteName: suiteName) else { return nil }
    defaults.removePersistentDomain(forName: suiteName)
    return defaults
}

if let defaults = freshDefaults() {
    let store = BindingsStore(defaults: defaults)
    check(store.bindings == SnapAction.defaultBindings, "store starts with default bindings")

    let custom = KeyCombo(keyCode: UInt32(kVK_ANSI_L), carbonModifiers: UInt32(cmdKey | optionKey))
    store.set(custom, for: .leftHalf)
    let reloaded = BindingsStore(defaults: defaults)
    check(reloaded.combo(for: .leftHalf) == custom, "set persists across instances")

    store.set(nil, for: .center)
    let reloadedAfterClear = BindingsStore(defaults: defaults)
    check(reloadedAfterClear.combo(for: .center) == nil, "clearing a binding persists")

    store.set(SnapAction.rightHalf.defaultCombo, for: .topHalf)
    check(
        store.combo(for: .topHalf) == SnapAction.rightHalf.defaultCombo && store.combo(for: .rightHalf) == nil,
        "assigning a duplicate combo unbinds the other action"
    )

    var changeCount = 0
    store.onChange = { changeCount += 1 }
    store.set(SnapAction.center.defaultCombo, for: .center)
    store.resetToDefaults()
    check(changeCount == 2, "set and reset call onChange")

    defaults.removePersistentDomain(forName: suiteName)
} else {
    check(false, "could not create test UserDefaults suite")
}

if failures > 0 {
    print("\n\(failures) check(s) failed")
    exit(1)
}
print("\nAll checks passed")
