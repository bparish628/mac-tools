import ApplicationServices
import Carbon
import ServiceManagement
import SwiftUI
import WindowSnapCore

struct SettingsView: View {
    @ObservedObject var store: BindingsStore
    @State private var accessibilityGranted = AXIsProcessTrusted()
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginItemError: String?

    private let statusTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            GroupBox {
                HStack {
                    Circle()
                        .fill(accessibilityGranted ? Color.green : Color.red)
                        .frame(width: 9, height: 9)
                    Text(accessibilityGranted
                        ? "Accessibility access granted"
                        : "Accessibility access required to move windows")
                        .font(.callout)
                    Spacer()
                    if !accessibilityGranted {
                        Button("Open System Settings") { openAccessibilitySettings() }
                    }
                }
                .padding(6)
            }

            GroupBox {
                VStack(alignment: .leading, spacing: 4) {
                    Toggle("Start at login", isOn: $launchAtLogin)
                        .onChange(of: launchAtLogin) { updateLoginItem(enabled: $0) }
                    if let loginItemError {
                        Text(loginItemError)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(6)
            }

            GroupBox("Shortcuts") {
                VStack(spacing: 6) {
                    ForEach(SnapAction.allCases, id: \.self) { action in
                        HStack {
                            Text(action.title)
                            Spacer()
                            KeyRecorderButton(store: store, action: action)
                        }
                    }
                }
                .padding(6)
            }

            HStack {
                Text("Click a shortcut to record. Esc cancels, Delete clears.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Reset to Defaults") { store.resetToDefaults() }
            }
        }
        .padding(16)
        .frame(width: 420)
        .onReceive(statusTimer) { _ in
            accessibilityGranted = AXIsProcessTrusted()
        }
    }

    private func openAccessibilitySettings() {
        let pane = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        guard let url = URL(string: pane) else { return }
        NSWorkspace.shared.open(url)
    }

    private func updateLoginItem(enabled: Bool) {
        let isRegistered = SMAppService.mainApp.status == .enabled
        guard enabled != isRegistered else { return }
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            loginItemError = nil
        } catch {
            loginItemError = error.localizedDescription
            launchAtLogin = isRegistered
        }
    }
}

private enum ActiveRecorder {
    static var stop: (() -> Void)?
}

struct KeyRecorderButton: View {
    @ObservedObject var store: BindingsStore
    let action: SnapAction
    @State private var isRecording = false
    @State private var monitor: Any?

    var body: some View {
        Button {
            isRecording ? stopRecording() : startRecording()
        } label: {
            Text(isRecording ? "Press shortcut…" : (store.combo(for: action)?.display ?? "None"))
                .frame(minWidth: 100)
        }
        .onDisappear { stopRecording() }
    }

    private func startRecording() {
        ActiveRecorder.stop?()
        isRecording = true
        HotkeyManager.shared.setPaused(true)
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            handle(event)
            return nil
        }
        ActiveRecorder.stop = { stopRecording() }
    }

    private func handle(_ event: NSEvent) {
        if event.keyCode == UInt16(kVK_Escape) {
            stopRecording()
            return
        }
        let isClearKey = event.keyCode == UInt16(kVK_Delete) || event.keyCode == UInt16(kVK_ForwardDelete)
        if isClearKey, event.modifierFlags.intersection([.command, .option, .control, .shift]).isEmpty {
            store.set(nil, for: action)
            stopRecording()
            return
        }
        if let combo = KeyCombo(event: event) {
            store.set(combo, for: action)
            stopRecording()
        } else {
            NSSound.beep()
        }
    }

    private func stopRecording() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        isRecording = false
        ActiveRecorder.stop = nil
        HotkeyManager.shared.setPaused(false)
    }
}
