import AppKit
import Combine
import Foundation

/// The single source of truth for the focus timer.
/// Time is tracked against a wall-clock end date, so it stays accurate even if
/// the app is busy or the Mac sleeps briefly.
@MainActor
final class TimerModel: ObservableObject {
    static let shared = TimerModel()

    enum Phase: Equatable { case idle, running, paused, finished }

    static let presets = [5, 10, 15, 30, 60]
    static let alarmLengths = [5, 10, 15, 30, 60]
    static let sounds = ["Glass", "Hero", "Ping", "Submarine", "Funk", "Purr", "Blow"]

    @Published private(set) var phase: Phase = .idle

    /// The countdown lives in its own object. It changes several times a second
    /// while running, and anything observing TimerModel (including the open
    /// right-click, ••• and menu bar menus) would otherwise be rebuilt on every
    /// tick, which resets the highlighted item and swallows clicks.
    let clock = TimerClock()

    private(set) var remaining: TimeInterval {
        get { clock.remaining }
        set { clock.remaining = newValue }
    }
    @Published private(set) var sessionLength: TimeInterval
    /// When the current session was started (nil while idle).
    @Published private(set) var startDate: Date?
    /// Duration chosen when the session started, excluding later +5 extensions.
    @Published private(set) var plannedMinutes: Int?

    /// Chosen focus length, in minutes. Persisted between launches.
    @Published var minutes: Int {
        didSet {
            let clamped = min(max(minutes, 1), 240)
            if clamped != minutes { minutes = clamped }  // doesn't re-trigger didSet
            UserDefaults.standard.set(minutes, forKey: Keys.minutes)
            if phase == .idle || phase == .finished { reset() }
        }
    }

    /// Alarm sound name (a macOS system sound). Empty string means silent.
    @Published var soundName: String {
        didSet {
            UserDefaults.standard.set(soundName, forKey: Keys.sound)
            if !soundName.isEmpty { NSSound(named: NSSound.Name(soundName))?.play() }
        }
    }

    /// Whether to flash the edges of every screen when time is up.
    @Published var flashScreen: Bool {
        didSet { UserDefaults.standard.set(flashScreen, forKey: Keys.flash) }
    }

    /// How long the alarm sound and screen flash last, in seconds.
    @Published var alarmSeconds: Int {
        didSet { UserDefaults.standard.set(alarmSeconds, forKey: Keys.alarmSeconds) }
    }

    /// Look of the floating card: Glass (default), Dark or Light.
    @Published var theme: AppTheme {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: Keys.theme) }
    }

    /// true: the timer follows you onto every desktop (Space).
    /// false: it stays on the desktop it was on when this was chosen.
    @Published var showOnAllDesktops: Bool {
        didSet { UserDefaults.standard.set(showOnAllDesktops, forKey: Keys.allDesktops) }
    }

    /// Name (NSScreen.localizedName) of the screen the timer is pinned to.
    /// Empty string means any screen.
    @Published var pinnedScreenName: String {
        didSet { UserDefaults.standard.set(pinnedScreenName, forKey: Keys.pinnedScreen) }
    }

    /// Names of the currently connected screens, for the Screen menu.
    @Published private(set) var screenNames: [String] = []

    func refreshScreenNames() {
        let names = NSScreen.screens.map(\.localizedName)
        if names != screenNames { screenNames = names }
    }

    /// Fires once each time a session completes.
    let didFinish = PassthroughSubject<Void, Never>()

    private var endDate: Date?
    private var ticker: Timer?
    private var alarmTimer: Timer?
    private var alarmEnd: Date?
    private var currentSound: NSSound?

    private enum Keys {
        static let minutes = "minutes"
        static let sound = "soundName"
        static let flash = "flashScreen"
        static let alarmSeconds = "alarmSeconds"
        static let allDesktops = "showOnAllDesktops"
        static let theme = "appearance"
        static let pinnedScreen = "pinnedScreenName"
    }

    private init() {
        let defaults = UserDefaults.standard
        let savedMinutes = defaults.object(forKey: Keys.minutes) as? Int ?? 30
        minutes = savedMinutes
        soundName = defaults.string(forKey: Keys.sound) ?? "Glass"
        flashScreen = defaults.object(forKey: Keys.flash) as? Bool ?? true
        alarmSeconds = defaults.object(forKey: Keys.alarmSeconds) as? Int ?? 15
        showOnAllDesktops = defaults.object(forKey: Keys.allDesktops) as? Bool ?? true
        theme = defaults.string(forKey: Keys.theme).flatMap(AppTheme.init(rawValue:)) ?? .glass
        pinnedScreenName = defaults.string(forKey: Keys.pinnedScreen) ?? ""
        sessionLength = TimeInterval(savedMinutes * 60)
        clock.remaining = TimeInterval(savedMinutes * 60)
        refreshScreenNames()
    }

    // MARK: - Derived values

    var progress: Double {
        guard sessionLength > 0 else { return 0 }
        return min(max(remaining / sessionLength, 0), 1)
    }

    var timeString: String { Self.format(remaining) }

    var endTimeString: String? {
        guard phase == .running, let endDate else { return nil }
        return endDate.formatted(date: .omitted, time: .shortened)
    }

    var startTimeString: String? {
        startDate?.formatted(date: .omitted, time: .shortened)
    }

    var sessionMinutes: Int { Int((sessionLength / 60).rounded()) }

    var durationText: String? {
        guard let planned = plannedMinutes else { return nil }
        let extra = sessionMinutes - planned
        return extra > 0 ? "\(planned) min +\(extra)" : "\(planned) min"
    }

    static func format(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval.rounded(.up)))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }

    // MARK: - Controls

    func toggle() {
        switch phase {
        case .idle, .finished: start()
        case .running: pause()
        case .paused: resume()
        }
    }

    func start() {
        stopAlarm()
        sessionLength = TimeInterval(minutes * 60)
        remaining = sessionLength
        startDate = Date()
        plannedMinutes = minutes
        resume()
    }

    func resume() {
        endDate = Date().addingTimeInterval(remaining)
        phase = .running
        startTicker()
    }

    func pause() {
        guard phase == .running else { return }
        tick()
        guard phase == .running else { return }
        stopTicker()
        phase = .paused
    }

    func reset() {
        stopTicker()
        stopAlarm()
        endDate = nil
        startDate = nil
        plannedMinutes = nil
        phase = .idle
        sessionLength = TimeInterval(minutes * 60)
        remaining = sessionLength
    }

    func addMinutes(_ n: Int) {
        let extra = TimeInterval(n * 60)
        switch phase {
        case .running:
            endDate = endDate?.addingTimeInterval(extra)
            sessionLength += extra
            tick()
        case .paused:
            remaining += extra
            sessionLength += extra
        case .finished:
            stopAlarm()
            sessionLength = extra
            remaining = extra
            startDate = Date()
            plannedMinutes = n
            resume()
        case .idle:
            minutes += n
        }
    }

    func stepDown() {
        minutes = minutes > 10 ? ((minutes - 1) / 5) * 5 : minutes - 1
    }

    func stepUp() {
        minutes = minutes >= 10 ? (minutes / 5 + 1) * 5 : minutes + 1
    }

    // MARK: - Ticking

    private func startTicker() {
        stopTicker()
        let timer = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
        tick()
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    private func tick() {
        guard phase == .running, let endDate else { return }
        let left = endDate.timeIntervalSinceNow
        if left <= 0 { complete() } else { remaining = left }
    }

    private func complete() {
        stopTicker()
        remaining = 0
        endDate = nil
        phase = .finished
        playAlarm()
        didFinish.send()
    }

    // MARK: - Alarm

    private func playAlarm() {
        stopAlarm()
        guard !soundName.isEmpty else { return }
        alarmEnd = Date().addingTimeInterval(TimeInterval(alarmSeconds))
        ringOnce()
        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.alarmTick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        alarmTimer = timer
    }

    /// Rings again whenever the previous chime has finished, and stops
    /// everything once the alarm length is up, so it ends with the flash.
    private func alarmTick() {
        guard let alarmEnd, Date() < alarmEnd else {
            stopAlarm()
            return
        }
        if currentSound?.isPlaying != true { ringOnce() }
    }

    private func ringOnce() {
        guard let sound = NSSound(named: NSSound.Name(soundName)) else { return }
        sound.stop()
        sound.play()
        currentSound = sound
    }

    func stopAlarm() {
        alarmTimer?.invalidate()
        alarmTimer = nil
        alarmEnd = nil
        currentSound?.stop()
        currentSound = nil
    }
}

/// The live countdown, published separately from TimerModel so that only the
/// views that show the time redraw on every tick.
@MainActor
final class TimerClock: ObservableObject {
    @Published var remaining: TimeInterval = 0
}
