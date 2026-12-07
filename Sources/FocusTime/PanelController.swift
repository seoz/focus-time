import AppKit
import Combine
import SwiftUI

/// A borderless, translucent panel that floats above other windows and
/// follows you across Spaces and full-screen apps.
final class FloatingPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isMovableByWindowBackground = true
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        animationBehavior = .utilityWindow
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

/// Lets buttons respond to the very first click, even when the panel isn't focused.
final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

@MainActor
final class PanelController {
    static let shared = PanelController()
    static let panelSize = NSSize(width: 280, height: 344)

    let panel: FloatingPanel
    private let autosaveName = "FocusTimePanel"
    private let model = TimerModel.shared
    private var cancellables = Set<AnyCancellable>()
    private var moveCheck: DispatchWorkItem?
    /// Set while the app itself moves the panel, so the drag handler ignores it.
    private var movingProgrammatically = false

    private init() {
        let size = Self.panelSize
        panel = FloatingPanel(contentRect: NSRect(origin: .zero, size: size))

        let root = TimerView(model: TimerModel.shared, onClose: { PanelController.shared.hide() }, hover: HoverState())
        let host = FirstMouseHostingView(rootView: root)
        host.frame = NSRect(origin: .zero, size: size)
        panel.contentView = host

        // Read the saved position before turning on autosave: AppKit applies its own
        // restore when the autosave name is set, and that one moves panels saved on a
        // secondary monitor onto the main screen.
        let savedOrigin = savedFrameOrigin()
        panel.setFrameAutosaveName(autosaveName)
        if let origin = savedOrigin {
            panel.setFrame(NSRect(origin: origin, size: size), display: false)
        } else {
            panel.setContentSize(size)
            placeTopRight()
        }

        applyDesktopBehavior(reassign: false)
        observeSettings()
    }

    // MARK: - Placement

    /// The last saved position, if it is still on a connected screen.
    private func savedFrameOrigin() -> NSPoint? {
        guard let saved = UserDefaults.standard.string(forKey: "NSWindow Frame \(autosaveName)") else {
            return nil
        }
        let numbers = saved.split(separator: " ").compactMap { Double($0) }
        guard numbers.count >= 4 else { return nil }
        let frame = NSRect(x: numbers[0], y: numbers[1], width: Self.panelSize.width, height: Self.panelSize.height)
        guard NSScreen.screens.contains(where: { $0.visibleFrame.intersects(frame) }) else { return nil }
        return frame.origin
    }

    private func placeTopRight(on target: NSScreen? = nil, animate: Bool = false) {
        guard let screen = target ?? NSScreen.screens.first else { return }
        let visible = screen.visibleFrame
        let size = panel.frame.size
        let origin = NSPoint(x: visible.maxX - size.width - 24,
                             y: visible.maxY - size.height - 24)
        movingProgrammatically = true
        defer { movingProgrammatically = false }
        if animate {
            panel.animator().setFrame(NSRect(origin: origin, size: size), display: true)
        } else {
            panel.setFrameOrigin(origin)
        }
    }

    /// The connected screen the timer is pinned to, if any.
    private var pinnedScreen: NSScreen? {
        let name = model.pinnedScreenName
        guard !name.isEmpty else { return nil }
        return NSScreen.screens.first { $0.localizedName == name }
    }

    /// Moves the panel back onto its pinned screen if it has wandered off.
    /// If the pinned screen isn't connected, leaves it alone (unless it's off-screen entirely).
    private func enforcePlacement(animate: Bool) {
        let center = NSPoint(x: panel.frame.midX, y: panel.frame.midY)
        if let screen = pinnedScreen {
            if !screen.frame.contains(center) { placeTopRight(on: screen, animate: animate) }
        } else if !NSScreen.screens.contains(where: { $0.visibleFrame.intersects(panel.frame) }) {
            // Bring it back if a display was disconnected and it ended up off-screen.
            placeTopRight(animate: animate)
        }
    }

    // MARK: - Desktop (Space) behaviour

    /// macOS has no public API to target a specific desktop, so "This Desktop Only"
    /// makes the panel a normal managed window: it sticks to the desktop that is
    /// active when the option is chosen (or where it's dragged in Mission Control).
    private func applyDesktopBehavior(reassign: Bool) {
        panel.collectionBehavior = model.showOnAllDesktops
            ? [.canJoinAllSpaces, .fullScreenAuxiliary]
            : [.managed, .fullScreenAuxiliary]
        if reassign && panel.isVisible {
            // Re-ordering in assigns the window to the currently active desktop.
            panel.orderOut(nil)
            panel.orderFrontRegardless()
        }
    }

    // MARK: - Observers

    private func observeSettings() {
        model.$showOnAllDesktops
            .dropFirst()
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.applyDesktopBehavior(reassign: true) }
            .store(in: &cancellables)

        // Solid and glass cards cast differently shaped shadows; recompute after the redraw.
        model.$theme
            .dropFirst()
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    MainActor.assumeIsolated { self?.panel.invalidateShadow() }
                }
            }
            .store(in: &cancellables)

        model.$pinnedScreenName
            .dropFirst()
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.enforcePlacement(animate: true) }
            .store(in: &cancellables)

        NotificationCenter.default
            .publisher(for: NSApplication.didChangeScreenParametersNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.model.refreshScreenNames()
                self?.enforcePlacement(animate: true)
            }
            .store(in: &cancellables)

        // After the user drags the timer, snap it back if it left the pinned screen.
        // Debounced so it doesn't fight the drag itself.
        NotificationCenter.default
            .publisher(for: NSWindow.didMoveNotification, object: panel)
            .sink { [weak self] _ in self?.scheduleMoveCheck() }
            .store(in: &cancellables)
    }

    private func scheduleMoveCheck() {
        guard !movingProgrammatically else { return }
        moveCheck?.cancel()
        guard !model.pinnedScreenName.isEmpty else { return }
        let work = DispatchWorkItem { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.panel.isVisible else { return }
                self.enforcePlacement(animate: true)
            }
        }
        moveCheck = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: work)
    }

    func show() {
        enforcePlacement(animate: false)
        panel.orderFrontRegardless()
    }

    func hide() {
        panel.orderOut(nil)
    }

    /// A little "hey, look at me" wiggle.
    func shake() {
        let frame = panel.frame
        let shakes = 4
        let amplitude = 10.0
        let path = CGMutablePath()
        path.move(to: CGPoint(x: frame.minX, y: frame.minY))
        for _ in 0..<shakes {
            path.addLine(to: CGPoint(x: frame.minX - amplitude, y: frame.minY))
            path.addLine(to: CGPoint(x: frame.minX + amplitude, y: frame.minY))
        }
        path.addLine(to: CGPoint(x: frame.minX, y: frame.minY))

        let animation = CAKeyframeAnimation()
        animation.path = path
        animation.duration = 0.5
        panel.animations = [NSAnimatablePropertyKey("frameOrigin"): animation]
        panel.animator().setFrameOrigin(frame.origin)
    }
}
