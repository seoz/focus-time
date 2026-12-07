import AppKit
import SwiftUI

final class HoverState: ObservableObject {
    @Published var isHovering = false
}

struct TimerView: View {
    @ObservedObject var model: TimerModel
    var onClose: () -> Void

    /// Deliberately not observed here: only the controls that fade in on hover
    /// watch it (see HoverReveal), so moving the pointer in and out, as opening a
    /// menu does, doesn't rebuild the whole card and its menus.
    let hover: HoverState
    private let corner: CGFloat = 28
    private var palette: Palette { model.theme.palette }

    var body: some View {
        VStack(spacing: 14) {
            header
            ring
            middleRow.frame(height: 34)
            controls
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 18)
        .frame(width: PanelController.panelSize.width, height: PanelController.panelSize.height)
        .background(cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(palette.border, lineWidth: 1)
        )
        .overlay(finishedGlow)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .environment(\.colorScheme, model.theme.colorScheme)
        .environment(\.palette, palette)
        .onHover { hover.isHovering = $0 }
        .contextMenu {
            SettingsMenuItems(model: model)
            Divider()
            Button("Hide Timer", action: onClose)
            Button("Quit Focus Time") { NSApp.terminate(nil) }
        }
    }

    @ViewBuilder
    private var cardBackground: some View {
        if let fill = model.theme.solidFill {
            SolidBackground(cornerRadius: corner, top: fill.top, bottom: fill.bottom)
        } else {
            VisualEffectBackground(cornerRadius: corner)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(palette.icon)
                    .frame(width: 18, height: 18)
                    .background(Circle().fill(palette.controlStroke))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Hide timer (Focus Time stays in the menu bar)")
            .modifier(HoverReveal(hover: hover))

            Spacer()
            Text("FOCUS TIME")
                .font(.system(size: 10, weight: .semibold))
                .tracking(2)
                .foregroundStyle(.secondary)
            Spacer()

            Menu {
                SettingsMenuItems(model: model)
                Divider()
                Button("Quit Focus Time") { NSApp.terminate(nil) }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 11, weight: .bold))
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .frame(width: 18, height: 18)
            .modifier(HoverReveal(hover: hover))
        }
        .frame(height: 18)
    }

    // MARK: - Ring

    private var statusLabel: String {
        switch model.phase {
        case .idle: return "READY"
        case .running: return "FOCUSING"
        case .paused: return "PAUSED"
        case .finished: return "TIME'S UP"
        }
    }

    private var ring: some View {
        let finished = model.phase == .finished
        return ClockReader(clock: model.clock) { ZStack {
            Circle()
                .stroke(palette.ringTrack, lineWidth: 12)

            Circle()
                .trim(from: 0, to: finished ? 1 : model.progress)
                .stroke(
                    finished ? Theme.warmAngular : Theme.coolAngular,
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: (finished ? Theme.orange : Theme.cyan).opacity(0.45), radius: 8)
                .animation(.linear(duration: 0.25), value: model.progress)

            VStack(spacing: 4) {
                Text(statusLabel)
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1.5)
                    .foregroundStyle(finished ? AnyShapeStyle(Theme.orange) : AnyShapeStyle(.secondary))
                Text(model.timeString)
                    .font(.system(size: 42, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(palette.primary)
            }
            .padding(.horizontal, 22)
        } }
        .frame(width: 172, height: 172)
    }

    // MARK: - Duration / info row

    @ViewBuilder
    private var middleRow: some View {
        switch model.phase {
        case .idle, .finished:
            HStack(spacing: 4) {
                StepButton(systemName: "minus", help: "Shorter") { model.stepDown() }
                ForEach(TimerModel.presets, id: \.self) { m in
                    Button { model.minutes = m } label: {
                        Text("\(m)")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(model.minutes == m ? palette.chipTextSelected : palette.chipText)
                            .frame(width: 32, height: 26)
                            .background(
                                Capsule().fill(model.minutes == m ? palette.chipFillSelected : palette.chipFill)
                            )
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .help("\(m) minutes")
                }
                StepButton(systemName: "plus", help: "Longer") { model.stepUp() }
            }
        case .running:
            VStack(spacing: 3) {
                Label("Ends at \(model.endTimeString ?? "")", systemImage: "clock")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                startedText
            }
        case .paused:
            VStack(spacing: 3) {
                Label("Paused", systemImage: "pause.circle")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                startedText
            }
        }
    }

    /// Small, low-key "Started 3:15 PM (30 min)" line; "+5" notes any extensions.
    @ViewBuilder
    private var startedText: some View {
        if let start = model.startTimeString {
            Text("Started \(start)" + (model.durationText.map { " (\($0))" } ?? ""))
                .font(.system(size: 10, weight: .regular, design: .rounded))
                .foregroundStyle(.tertiary)
        }
    }

    // MARK: - Controls

    private var primaryTitle: String {
        switch model.phase {
        case .idle: return "Start"
        case .running: return "Pause"
        case .paused: return "Resume"
        case .finished: return "Restart"
        }
    }

    private var primaryIcon: String {
        switch model.phase {
        case .running: return "pause.fill"
        case .finished: return "arrow.clockwise"
        default: return "play.fill"
        }
    }

    private var controls: some View {
        HStack(spacing: 12) {
            CircleButton(systemName: "arrow.counterclockwise", help: "Reset") { model.reset() }
                .disabled(model.phase == .idle)

            Button(action: model.toggle) {
                Label(primaryTitle, systemImage: primaryIcon)
            }
            .buttonStyle(PrimaryButtonStyle(warm: model.phase == .finished))
            .keyboardShortcut(.space, modifiers: [])
            .help("Start / pause (Space)")

            CircleButton(text: "+5", help: "Add 5 minutes") { model.addMinutes(5) }
                .disabled(model.phase == .idle)
        }
    }

    // MARK: - Finished glow

    @ViewBuilder
    private var finishedGlow: some View {
        if model.phase == .finished {
            TimelineView(.animation) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                let pulse = (sin(t * 4) + 1) / 2
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .strokeBorder(Theme.warmLinear, lineWidth: 3)
                    .shadow(color: Theme.orange.opacity(0.9 * pulse), radius: 10)
                    .opacity(0.35 + 0.65 * pulse)
            }
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Building blocks

/// Redraws its content on every tick of the countdown. Wrap only the parts that
/// show the time in this, so the rest of the view (and its menus) stay put.
/// Shows its content only while the pointer is over the card.
struct HoverReveal: ViewModifier {
    @ObservedObject var hover: HoverState

    func body(content: Content) -> some View {
        content.opacity(hover.isHovering ? 1 : 0)
    }
}

struct ClockReader<Content: View>: View {
    @ObservedObject var clock: TimerClock
    @ViewBuilder var content: () -> Content

    var body: some View { content() }
}

struct SettingsMenuItems: View {
    @ObservedObject var model: TimerModel

    var body: some View {
        Picker("Theme", selection: $model.theme) {
            ForEach(AppTheme.allCases) { Text($0.title).tag($0) }
        }
        Picker("Alarm Sound", selection: $model.soundName) {
            Text("None").tag("")
            ForEach(TimerModel.sounds, id: \.self) { Text($0).tag($0) }
        }
        Toggle("Flash Screen When Done", isOn: $model.flashScreen)
        Picker("Alarm Length", selection: $model.alarmSeconds) {
            ForEach(TimerModel.alarmLengths, id: \.self) { Text("\($0) seconds").tag($0) }
        }
        Picker("Desktop", selection: $model.showOnAllDesktops) {
            Text("All Desktops").tag(true)
            Text("This Desktop Only").tag(false)
        }
        Picker("Screen", selection: $model.pinnedScreenName) {
            Text("Any Screen").tag("")
            ForEach(model.screenNames, id: \.self) { Text($0).tag($0) }
            if !model.pinnedScreenName.isEmpty && !model.screenNames.contains(model.pinnedScreenName) {
                Text("\(model.pinnedScreenName) (disconnected)").tag(model.pinnedScreenName)
            }
        }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var warm: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: 128, height: 40)
            .background(Capsule().fill(warm ? Theme.warmLinear : Theme.coolLinear))
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
            .shadow(color: (warm ? Theme.orange : Theme.blue).opacity(0.45), radius: 8, y: 3)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Capsule())
    }
}

struct CircleButton: View {
    var systemName: String? = nil
    var text: String? = nil
    var help: String
    var action: () -> Void

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.palette) private var palette

    var body: some View {
        Button(action: action) {
            Group {
                if let systemName {
                    Image(systemName: systemName).font(.system(size: 14, weight: .semibold))
                } else {
                    Text(text ?? "").font(.system(size: 13, weight: .semibold, design: .rounded))
                }
            }
            .foregroundStyle(palette.primary)
            .frame(width: 40, height: 40)
            .background(Circle().fill(palette.controlFill))
            .overlay(Circle().strokeBorder(palette.controlStroke, lineWidth: 1))
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1 : 0.35)
        .help(help)
    }
}

struct StepButton: View {
    var systemName: String
    var help: String
    var action: () -> Void

    @Environment(\.palette) private var palette

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(palette.icon)
                .frame(width: 24, height: 26)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
    }
}

/// Native frosted-glass background with rounded corners.
/// Dragging on it moves the floating window.
struct VisualEffectBackground: NSViewRepresentable {
    var cornerRadius: CGFloat

    func makeNSView(context: Context) -> DraggableEffectView {
        let view = DraggableEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        view.maskImage = Self.mask(radius: cornerRadius)
        return view
    }

    func updateNSView(_ nsView: DraggableEffectView, context: Context) {}

    private static func mask(radius: CGFloat) -> NSImage {
        let edge = radius * 2 + 1
        let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}

final class DraggableEffectView: NSVisualEffectView {
    override var mouseDownCanMoveWindow: Bool { true }
    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }
}

/// Opaque rounded card for the Dark and Light themes, drawn by a layer-backed
/// NSView so dragging on the background still moves the window.
struct SolidBackground: NSViewRepresentable {
    var cornerRadius: CGFloat
    var top: NSColor
    var bottom: NSColor

    func makeNSView(context: Context) -> DraggableGradientView {
        let view = DraggableGradientView()
        updateNSView(view, context: context)
        return view
    }

    func updateNSView(_ view: DraggableGradientView, context: Context) {
        view.gradient.colors = [top.cgColor, bottom.cgColor]
        view.gradient.cornerRadius = cornerRadius
    }
}

final class DraggableGradientView: NSView {
    let gradient = CAGradientLayer()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        // Unflipped layer coordinates: y = 1 is the top edge.
        gradient.startPoint = CGPoint(x: 0.5, y: 1)
        gradient.endPoint = CGPoint(x: 0.5, y: 0)
        gradient.cornerCurve = .continuous
        gradient.masksToBounds = true
        layer = gradient
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override var mouseDownCanMoveWindow: Bool { true }
    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }
}
