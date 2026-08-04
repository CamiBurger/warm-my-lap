import SwiftUI
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillTerminate(_ notification: Notification) {
        ThreadWarmer.shared.stop()
    }
}

@main
struct WarmMyLapApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Window("Warm My Lap", id: "main") {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}
