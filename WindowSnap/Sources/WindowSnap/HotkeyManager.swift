import Carbon
import WindowSnapCore

final class HotkeyManager {
    static let shared = HotkeyManager()

    private var store: BindingsStore?
    private var hotKeyRefs: [EventHotKeyRef] = []
    private var actionsByID: [UInt32: SnapAction] = [:]
    private var paused = false

    func start(store: BindingsStore) {
        self.store = store
        store.onChange = { [weak self] in self?.reload() }
        installHandler()
        reload()
    }

    func setPaused(_ value: Bool) {
        paused = value
        reload()
    }

    private func reload() {
        for ref in hotKeyRefs { UnregisterEventHotKey(ref) }
        hotKeyRefs = []
        actionsByID = [:]
        guard !paused, let store else { return }
        var id: UInt32 = 0
        for action in SnapAction.allCases {
            guard let combo = store.combo(for: action) else { continue }
            var ref: EventHotKeyRef?
            let hotKeyID = EventHotKeyID(signature: OSType(0x57534E50), id: id)
            let status = RegisterEventHotKey(
                combo.keyCode,
                combo.carbonModifiers,
                hotKeyID,
                GetApplicationEventTarget(),
                0,
                &ref
            )
            if status == noErr, let ref {
                hotKeyRefs.append(ref)
                actionsByID[id] = action
            }
            id += 1
        }
    }

    private func handle(id: UInt32) {
        guard let action = actionsByID[id] else { return }
        snapFocusedWindow(to: action)
    }

    private func installHandler() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ -> OSStatus in
            var hotKeyID = EventHotKeyID()
            GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            HotkeyManager.shared.handle(id: hotKeyID.id)
            return OSStatus(noErr)
        }, 1, &eventType, nil, nil)
    }
}
