import AppKit
import SwiftUI

struct MenuBarLabel: View {
    @ObservedObject var model: TimerModel

    var body: some View {
        ClockReader(clock: model.clock) {
            switch model.phase {
            case .idle:
                Image(systemName: "timer")
            case .running:
                Text(model.timeString).monospacedDigit()
            case .paused:
                Text("⏸ \(model.timeString)").monospacedDigit()
            case .finished:
                Image(systemName: "bell.fill")
            }
        }
    }
}

struct MenuBarContent: View {
    @ObservedObject var model: TimerModel

    private var status: String {
        switch model.phase {
        case .idle: return "Ready: \(model.minutes) min"
        // The countdown itself is in the menu bar; this line stays still so the
        // open menu isn't rebuilt every second.
        case .running: return "Focusing until \(model.endTimeString ?? "")"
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

    var body: some View {
        Text(status)
        Button(primaryTitle) { model.toggle() }
        Button("Add 5 Minutes") { model.addMinutes(5) }
            .disabled(model.phase == .idle)
        Button("Reset") { model.reset() }
            .disabled(model.phase == .idle)

        Divider()

        Menu("Duration") {
            ForEach(TimerModel.presets, id: \.self) { m in
                Button("\(m) minutes\(model.minutes == m ? "  ✓" : "")") { model.minutes = m }
            }
        }
        SettingsMenuItems(model: model)

        Divider()

        Button("Show Timer") { PanelController.shared.show() }
        Button("Hide Timer") { PanelController.shared.hide() }

        Divider()

        Button("Quit Focus Time") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
