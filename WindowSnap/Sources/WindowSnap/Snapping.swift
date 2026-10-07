import AppKit
import ApplicationServices
import WindowSnapCore

func copyAttribute(_ element: AXUIElement, _ attribute: String) -> CFTypeRef? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success else { return nil }
    return value
}

func focusedWindow() -> AXUIElement? {
    guard let frontmost = NSWorkspace.shared.frontmostApplication else { return nil }
    let appElement = AXUIElementCreateApplication(frontmost.processIdentifier)
    guard let value = copyAttribute(appElement, kAXFocusedWindowAttribute),
          CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
    return (value as! AXUIElement)
}

func windowFrame(of window: AXUIElement) -> CGRect? {
    guard let positionValue = copyAttribute(window, kAXPositionAttribute),
          let sizeValue = copyAttribute(window, kAXSizeAttribute),
          CFGetTypeID(positionValue) == AXValueGetTypeID(),
          CFGetTypeID(sizeValue) == AXValueGetTypeID() else { return nil }
    var position = CGPoint.zero
    var size = CGSize.zero
    guard AXValueGetValue(positionValue as! AXValue, .cgPoint, &position),
          AXValueGetValue(sizeValue as! AXValue, .cgSize, &size) else { return nil }
    return CGRect(origin: position, size: size)
}

func setWindowFrame(_ window: AXUIElement, to frame: CGRect) {
    var position = frame.origin
    var size = frame.size
    guard let positionValue = AXValueCreate(.cgPoint, &position),
          let sizeValue = AXValueCreate(.cgSize, &size) else { return }
    // Position is set twice: some apps clamp the first move to the old size.
    AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionValue)
    AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sizeValue)
    AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionValue)
}

func snapFocusedWindow(to action: SnapAction) {
    guard AXIsProcessTrusted(),
          let window = focusedWindow(),
          let axFrame = windowFrame(of: window) else { return }
    let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
    let cocoaFrame = flipped(axFrame, primaryScreenHeight: primaryHeight)
    let screen = NSScreen.screens.max(by: {
        intersectionArea($0.frame, cocoaFrame) < intersectionArea($1.frame, cocoaFrame)
    }) ?? NSScreen.main
    guard let screen else { return }
    let target = targetRect(for: action, in: screen.visibleFrame, currentFrame: cocoaFrame)
    setWindowFrame(window, to: flipped(target, primaryScreenHeight: primaryHeight))
}
