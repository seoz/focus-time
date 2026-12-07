import AppKit
import Combine

/// The menu bar item and its menu, built with AppKit rather than SwiftUI's
/// MenuBarExtra. SwiftUI rebuilds an open menu whenever the state it shows
/// changes, and with a live countdown that happened every tick, so the
/// highlighted item kept resetting and clicks were dropped. Here the menu is
/// built once when it opens, and while it is open only the titles that show
/// the time are updated in place.
@MainActor
final class MenuBarController: NSObject, NSMenuDelegate {
    static let shared = MenuBarController()

    private let model = TimerModel.shared
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let menu = NSMenu()
    private var cancellables = Set<AnyCancellable>()

    // Items updated in place while the menu is open.
    private weak var statusLine: NSMenuItem?
    private weak var primaryItem: NSMenuItem?
    private weak var addItem: NSMenuItem?
    private weak var resetItem: NSMenuItem?

    private override init() {
        super.init()
        menu.delegate = self
        menu.autoenablesItems = false
        statusItem.menu = menu

        // The countdown publishes on every tick, the model on phase and settings
        // changes. objectWillChange fires before the change lands, so refresh on
        // the next pass of the main queue, which also runs while a menu is open.
        model.clock.$remaining
            .sink { [weak self] _ in DispatchQueue.main.async { self?.refreshLiveParts() } }
            .store(in: &cancellables)
        model.objectWillChange
            .sink { [weak self] _ in DispatchQueue.main.async { self?.refreshLiveParts() } }
            .store(in: &cancellables)

        refreshLiveParts()
    }

    // MARK: - Live parts

    private func refreshLiveParts() {
        refreshButton()
        statusLine?.title = statusText
        primaryItem?.title = primaryTitle
        addItem?.isEnabled = model.phase != .idle
        resetItem?.isEnabled = model.phase != .idle
    }

    private func refreshButton() {
        guard let button = statusItem.button else { return }
        let symbol: String?
        let text: String
        switch model.phase {
        case .idle: symbol = "timer"; text = ""
        case .running: symbol = nil; text = model.timeString
        case .paused: symbol = nil; text = "⏸ \(model.timeString)"
        case .finished: symbol = "bell.fill"; text = ""
        }
        let image = symbol.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: "Focus Time") }
        image?.isTemplate = true
        if button.image != image { button.image = image }
        if button.title != text {
            button.attributedTitle = NSAttributedString(
                string: text,
                attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)]
            )
        }
    }

    private var statusText: String {
        switch model.phase {
        case .idle: return "Ready: \(model.minutes) min"
        case .running: return "Focusing, \(model.timeString) left"
        case .paused: return "Paused, \(model.timeString) left"
        case .finished: return "Time's up!"
        }
    }

    private var primaryTitle: String {
        switch model.phase {
        case .idle: return "Start Focus"
        case .running: return "Pause"
        case .paused: return "Resume"
        case .finished: return "Restart"
        }
    }

    // MARK: - Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let model = self.model

        let status = NSMenuItem(title: statusText, action: nil, keyEquivalent: "")
        status.isEnabled = false
        menu.addItem(status)
        statusLine = status

        let primary = ActionItem(primaryTitle) { model.toggle() }
        menu.addItem(primary)
        primaryItem = primary

        let add = ActionItem("Add 5 Minutes") { model.addMinutes(5) }
        add.isEnabled = model.phase != .idle
        menu.addItem(add)
        addItem = add

        let reset = ActionItem("Reset") { model.reset() }
        reset.isEnabled = model.phase != .idle
        menu.addItem(reset)
        resetItem = reset

        menu.addItem(.separator())

        menu.addItem(picker("Duration",
                            TimerModel.presets.map { ("\($0) minutes", $0) },
                            selected: model.minutes) { model.minutes = $0 })
        for item in settingsItems() { menu.addItem(item) }

        menu.addItem(.separator())

        menu.addItem(ActionItem("Show Timer") { PanelController.shared.show() })
        menu.addItem(ActionItem("Hide Timer") { PanelController.shared.hide() })

        menu.addItem(.separator())

        let quit = ActionItem("Quit Focus Time", key: "q") { NSApp.terminate(nil) }
        menu.addItem(quit)
    }

    func menuDidClose(_ menu: NSMenu) {
        statusLine = nil
        primaryItem = nil
        addItem = nil
        resetItem = nil
    }

    /// The same settings as SettingsMenuItems in the timer's own menus.
    private func settingsItems() -> [NSMenuItem] {
        let model = self.model
        var screens = [("Any Screen", "")] + model.screenNames.map { ($0, $0) }
        if !model.pinnedScreenName.isEmpty && !model.screenNames.contains(model.pinnedScreenName) {
            screens.append(("\(model.pinnedScreenName) (disconnected)", model.pinnedScreenName))
        }

        let flash = ActionItem("Flash Screen When Done") { model.flashScreen.toggle() }
        flash.state = model.flashScreen ? .on : .off

        return [
            picker("Theme", AppTheme.allCases.map { ($0.title, $0) },
                   selected: model.theme) { model.theme = $0 },
            picker("Alarm Sound", [("None", "")] + TimerModel.sounds.map { ($0, $0) },
                   selected: model.soundName) { model.soundName = $0 },
            flash,
            picker("Alarm Length", TimerModel.alarmLengths.map { ("\($0) seconds", $0) },
                   selected: model.alarmSeconds) { model.alarmSeconds = $0 },
            picker("Desktop", [("All Desktops", true), ("This Desktop Only", false)],
                   selected: model.showOnAllDesktops) { model.showOnAllDesktops = $0 },
            picker("Screen", screens, selected: model.pinnedScreenName) { model.pinnedScreenName = $0 },
        ]
    }

    /// A submenu of options with a checkmark on the current one.
    private func picker<Value: Equatable>(
        _ title: String,
        _ options: [(String, Value)],
        selected: Value,
        set: @escaping (Value) -> Void
    ) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        let submenu = NSMenu(title: title)
        submenu.autoenablesItems = false
        for (label, value) in options {
            let option = ActionItem(label) { set(value) }
            option.state = value == selected ? .on : .off
            submenu.addItem(option)
        }
        item.submenu = submenu
        return item
    }
}

/// A menu item that runs a closure when chosen.
private final class ActionItem: NSMenuItem {
    private let handler: () -> Void

    init(_ title: String, key: String = "", handler: @escaping () -> Void) {
        self.handler = handler
        super.init(title: title, action: #selector(run), keyEquivalent: key)
        target = self
    }

    required init(coder: NSCoder) { fatalError("init(coder:) is not used") }

    @objc private func run() { handler() }
}
