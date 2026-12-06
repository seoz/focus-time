import AppKit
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
    static let panelSize = NSSize(width: 280, height: 340)

    let panel: FloatingPanel
    private let autosaveName = "FocusTimePanel"

    private init() {
        let size = Self.panelSize
        panel = FloatingPanel(contentRect: NSRect(origin: .zero, size: size))

        let root = TimerView(model: TimerModel.shared, onClose: { PanelController.shared.hide() })
        let host = FirstMouseHostingView(rootView: root)
        host.frame = NSRect(origin: .zero, size: size)
        panel.contentView = host

        if !panel.setFrameUsingName(autosaveName) {
            placeTopRight()
        }
        panel.setContentSize(size)
        panel.setFrameAutosaveName(autosaveName)
    }

    private func placeTopRight() {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let visible = screen.visibleFrame
        let size = panel.frame.size
        panel.setFrameOrigin(NSPoint(x: visible.maxX - size.width - 24,
                                     y: visible.maxY - size.height - 24))
    }

    func show() {
        // Bring it back if a display was disconnected and it ended up off-screen.
        if !NSScreen.screens.contains(where: { $0.visibleFrame.intersects(panel.frame) }) {
            placeTopRight()
        }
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
