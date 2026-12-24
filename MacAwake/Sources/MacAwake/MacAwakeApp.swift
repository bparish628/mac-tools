import SwiftUI

@main
struct MacAwakeApp: App {
    @State private var controller = AwakeController()

    var body: some Scene {
        MenuBarExtra {
            MenuPanel(controller: controller)
        } label: {
            Image(systemName: icon)
        }
        .menuBarExtraStyle(.window)
    }

    private var icon: String {
        if controller.lidHold.failure != nil { return "exclamationmark.triangle" }
        return controller.isOn ? "cup.and.saucer.fill" : "cup.and.saucer"
    }
}
