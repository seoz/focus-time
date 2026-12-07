import AppKit
import Combine
import UserNotifications

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    private let screenFlash = ScreenFlash()
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Lives in the menu bar and as a floating panel, no Dock icon.
        NSApp.setActivationPolicy(.accessory)

        PanelController.shared.show()
        _ = MenuBarController.shared

        if Notifier.isAvailable {
            UNUserNotificationCenter.current().delegate = self
            Notifier.requestAuthorization()
        }

        let model = TimerModel.shared
        model.didFinish
            .sink { [weak self] _ in self?.handleFinished() }
            .store(in: &cancellables)

        model.$phase
            .removeDuplicates()
            .sink { [weak self] phase in
                if phase != .finished { self?.screenFlash.dismiss() }
            }
            .store(in: &cancellables)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        PanelController.shared.show()
        return true
    }

    private func handleFinished() {
        let model = TimerModel.shared
        PanelController.shared.show()
        PanelController.shared.shake()
        if model.flashScreen { screenFlash.flash(duration: TimeInterval(model.alarmSeconds)) }
        Notifier.postFinished(minutes: model.sessionMinutes)
    }

    // Show the banner even while the app is "active".
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        Task { @MainActor in PanelController.shared.show() }
        completionHandler()
    }
}

enum Notifier {
    /// UserNotifications only works from inside a real .app bundle.
    static var isAvailable: Bool {
        Bundle.main.bundleURL.pathExtension == "app" && Bundle.main.bundleIdentifier != nil
    }

    static func requestAuthorization() {
        guard isAvailable else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func postFinished(minutes: Int) {
        guard isAvailable else { return }
        let content = UNMutableNotificationContent()
        content.title = "Focus time is up"
        content.body = minutes == 1
            ? "Your 1-minute focus session is complete. Take a breather."
            : "Your \(minutes)-minute focus session is complete. Take a breather."
        let request = UNNotificationRequest(identifier: "focus-finished", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
