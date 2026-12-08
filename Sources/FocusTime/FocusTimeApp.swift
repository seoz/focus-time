import AppKit

/// Plain AppKit entry point.
///
/// The app lives entirely in an NSPanel and an NSStatusItem, so it needs no
/// SwiftUI scenes. It used to declare an empty SwiftUI `Settings` scene just to
/// satisfy `App`, but macOS could still open that scene as an empty
/// "Focus Time Settings" window (on launch, reopen or Cmd-,). Starting
/// NSApplication directly means there is no scene left to open.
@main
enum FocusTimeMain {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        // run() never returns, so `delegate` stays alive (NSApp.delegate is weak).
        withExtendedLifetime(delegate) { app.run() }
    }
}
