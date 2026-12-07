import SwiftUI

@main
struct FocusTimeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    // The menu bar item is an AppKit NSStatusItem (see MenuBarController), so
    // the app needs no window scenes of its own. An empty Settings scene keeps
    // SwiftUI happy without opening anything.
    var body: some Scene {
        Settings { EmptyView() }
    }
}
