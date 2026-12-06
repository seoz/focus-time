import AppKit
import SwiftUI

/// Pulses a soft, glowing border around every screen when time is up.
/// The overlay ignores the mouse, so it never gets in your way.
@MainActor
final class ScreenFlash {
    private var windows: [NSWindow] = []
    private var lifecycle: Task<Void, Never>?

    func flash(duration: TimeInterval = 5) {
        dismiss()
        for screen in NSScreen.screens {
            let window = NSWindow(
                contentRect: screen.frame,
                styleMask: .borderless,
                backing: .buffered,
                defer: false
            )
            window.isReleasedWhenClosed = false
            window.level = .screenSaver
            window.isOpaque = false
            window.backgroundColor = .clear
            window.hasShadow = false
            window.ignoresMouseEvents = true
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            window.contentView = NSHostingView(rootView: FlashView())
            window.setFrame(screen.frame, display: true)
            window.alphaValue = 0
            window.orderFrontRegardless()
            windows.append(window)
        }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.25
            for window in windows { window.animator().alphaValue = 1 }
        }

        lifecycle = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard !Task.isCancelled, let self else { return }
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = 0.8
                for window in self.windows { window.animator().alphaValue = 0 }
            }, completionHandler: nil)
            try? await Task.sleep(nanoseconds: 900_000_000)
            guard !Task.isCancelled else { return }
            self.closeWindows()
        }
    }

    func dismiss() {
        lifecycle?.cancel()
        lifecycle = nil
        closeWindows()
    }

    private func closeWindows() {
        for window in windows { window.orderOut(nil) }
        windows.removeAll()
    }
}

private struct FlashView: View {
    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                let pulse = (sin(t * 4.5) + 1) / 2
                ZStack {
                    Rectangle()
                        .fill(
                            RadialGradient(
                                colors: [.clear, Theme.orange.opacity(0.28), Theme.pink.opacity(0.45)],
                                center: .center,
                                startRadius: min(geo.size.width, geo.size.height) * 0.35,
                                endRadius: max(geo.size.width, geo.size.height) * 0.75
                            )
                        )
                    Rectangle()
                        .strokeBorder(Theme.warmLinear, lineWidth: 12)
                        .blur(radius: 8)
                }
                .opacity(0.35 + 0.65 * pulse)
            }
        }
        .ignoresSafeArea()
    }
}
