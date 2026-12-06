<!-- TODO before launch: replace every placehold.co image with a real screenshot/GIF (e.g. docs/hero.gif), fill in the Discord link, add a LICENSE file and update the license badge. -->

<p align="center">
  <img src="https://placehold.co/900x500/1e1b4b/fde68a?text=Hero+GIF%3A+Focus+Time+floating+over+your+work" alt="Focus Time: a floating glass focus timer for macOS" width="900">
</p>

<h1 align="center">⏳ Focus Time</h1>

<p align="center">
  <b>The focus timer you can't ignore: it floats above everything you do, and when time is up your whole screen tells you.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-13%2B-000000?style=for-the-badge&logo=apple&logoColor=white" alt="macOS 13+">
  <img src="https://img.shields.io/badge/Swift-5.9-F05138?style=for-the-badge&logo=swift&logoColor=white" alt="Swift 5.9">
  <img src="https://img.shields.io/badge/SwiftUI-native-0A84FF?style=for-the-badge&logo=swift&logoColor=white" alt="SwiftUI">
  <img src="https://img.shields.io/badge/version-1.0-8B5CF6?style=for-the-badge" alt="Version 1.0">
  <img src="https://img.shields.io/badge/build-.%2Fbuild.sh-22C55E?style=for-the-badge" alt="Build with ./build.sh">
  <br>
  <a href="https://github.com/seoz/focus-time/stargazers"><img src="https://img.shields.io/github/stars/seoz/focus-time?style=for-the-badge&logo=github&color=FACC15" alt="GitHub stars"></a>
  <img src="https://img.shields.io/badge/license-TBD-lightgrey?style=for-the-badge" alt="License (to be added)">
  <a href="https://twitter.com/intent/tweet?text=Focus%20Time%3A%20a%20floating%20glass%20focus%20timer%20for%20macOS%20that%20you%20can%27t%20ignore%20%E2%8F%B3&url=https%3A%2F%2Fgithub.com%2Fseoz%2Ffocus-time"><img src="https://img.shields.io/badge/Share%20on%20X-000000?style=for-the-badge&logo=x&logoColor=white" alt="Share on X"></a>
</p>

<p align="center">
  <a href="#-quick-start">🚀 Quick Start</a> ·
  <a href="#-features">✨ Features</a> ·
  <a href="#-why-you-need-this">🔥 Why</a> ·
  <a href="#-show-some-love">⭐ Star it</a>
</p>

> [!TIP]
> **Three commands. No Xcode project. No account. No tracking.** Just a native macOS app that keeps you honest about your time.

---

## 🔥 Why You Need This

You start a timer in another app, switch back to work, and **forget it exists**. It goes off in a hidden window, behind your full-screen editor, on a different desktop. **Your 25-minute sprint quietly becomes a 2-hour rabbit hole.**

Most timers fail in the same two ways:

- 🙈 **Out of sight, out of mind.** If you can't see the countdown, it isn't keeping you focused.
- 🔕 **A polite "ding" you never hear.** One small notification is easy to miss when you're deep in the zone.

**Focus Time fixes both.** It lives in a small glass card that floats **above every window, on every Space, even over full-screen apps**. When the session ends, it doesn't whisper:

> 🟠 The ring glows and pulses · 📳 the card shakes · 🌈 the edges of **every screen** flash · 🔔 a chime plays · 💬 a macOS notification appears.

You will notice. That's the point.

<p align="center">
  <img src="https://placehold.co/800x420/0f172a/f97316?text=GIF%3A+time%27s+up+(glow+%2B+screen+flash)" alt="Time's up: the card glows and every screen edge flashes" width="800">
</p>

---

## 🚀 Quick Start

```bash
git clone https://github.com/seoz/focus-time.git
cd focus-time
./build.sh --install
```

That's it. Focus Time is built, copied to `/Applications` and launched. 🎉

> [!NOTE]
> Needs **macOS 13 Ventura or later** and a Swift toolchain (Xcode, or just the Command Line Tools: `xcode-select --install`).

---

## ✨ Features

| | Feature | What it does |
|---|---|---|
| 🪟 | **Always-on-top glass card** | Borderless and translucent, floats above other windows, on every Space and over full-screen apps. Drag it anywhere; it remembers where you left it. |
| ⏱️ | **One-tap presets** | 15 · 25 · 30 · 45 · 60 minutes, plus **− / +** to fine-tune anywhere from 1 to 240 minutes. |
| 🌀 | **Ring countdown** | A gradient progress ring that drains as your session runs. |
| 🕒 | **Know exactly where you stand** | Shows when the session **ends**, when it **started**, and the duration you set (with any **+5** extensions noted). |
| ⏯️ | **Pause, resume, reset, +5** | Press **Space** to start or pause when the timer is focused. |
| 🚨 | **An alarm you can't miss** | Glow and pulse, a little shake, a flash around the edge of every screen (click-through, never in the way), a chime, and a notification banner. |
| 🔔 | **Pick your chime** | Glass, Hero, Ping, Submarine, Funk, Purr, Blow, or None. |
| 📊 | **Menu bar item** | Remaining time right in the menu bar, with every control and setting. No Dock icon clutter. |
| 🖥️ | **Screen & desktop pinning** | Show it on all desktops or just one, and pin it to a specific monitor. Drag it off and it slides back; unplug the monitor and it returns when you reconnect. |
| 🎨 | **Glass, Dark & Light themes** | Frosted glass that blurs what's behind it, or a solid dark or light card. |

<p align="center">
  <img src="https://placehold.co/280x280/111827/e5e7eb?text=Glass" alt="Glass theme" width="260">
  <img src="https://placehold.co/280x280/18181b/a1a1aa?text=Dark" alt="Dark theme" width="260">
  <img src="https://placehold.co/280x280/f8fafc/334155?text=Light" alt="Light theme" width="260">
</p>
<p align="center"><i>Glass · Dark · Light</i></p>

<p align="center">
  <img src="https://placehold.co/700x300/1e293b/cbd5e1?text=Screenshot%3A+menu+bar+item+and+settings+menu" alt="Menu bar item and settings" width="700">
</p>

---

## 💬 Loved By

<!-- Placeholder: replace with real quotes, tweets or logos once people start using Focus Time. -->

> *"Your quote here. Tell us how Focus Time saved your afternoon."*
> **— Your name, your role**

> *"Want to be featured? Open an issue or tag the project when you share it."*

<p align="center">
  <img src="https://placehold.co/700x120/f1f5f9/64748b?text=Used+by%3A+your+logo+here" alt="Used by (placeholder)" width="700">
</p>

---

## ⭐ Show Some Love

If Focus Time kept you on track even once, help other people find it:

<p align="center">
  <a href="https://github.com/seoz/focus-time/stargazers"><img src="https://img.shields.io/badge/⭐%20Star%20this%20repo-FACC15?style=for-the-badge&logo=github&logoColor=black" alt="Star this repository"></a>
  <a href="https://twitter.com/intent/tweet?text=Focus%20Time%3A%20a%20floating%20glass%20focus%20timer%20for%20macOS%20that%20you%20can%27t%20ignore%20%E2%8F%B3&url=https%3A%2F%2Fgithub.com%2Fseoz%2Ffocus-time"><img src="https://img.shields.io/badge/Share%20on%20X-000000?style=for-the-badge&logo=x&logoColor=white" alt="Share on X"></a>
  <a href="https://www.linkedin.com/sharing/share-offsite/?url=https%3A%2F%2Fgithub.com%2Fseoz%2Ffocus-time"><img src="https://img.shields.io/badge/Share%20on%20LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white" alt="Share on LinkedIn"></a>
  <a href="#"><img src="https://img.shields.io/badge/Join%20our%20Discord-5865F2?style=for-the-badge&logo=discord&logoColor=white" alt="Join our Discord (link coming soon)"></a>
</p>

> **⭐ Every star helps more people take back their focus.**

---

## 📚 Documentation

<details>
<summary><b>🛠️ All build options</b></summary>

```bash
./build.sh            # builds build/Focus Time.app
./build.sh --open     # builds and launches it
./build.sh --install  # builds, copies to /Applications and launches
```

The app is ad-hoc signed by the build script. For quick development you can also run `swift run`; notifications are disabled in that mode since they need a real `.app` bundle, but everything else works.

</details>

<details>
<summary><b>⚙️ Settings and controls</b></summary>

- **Right-click the card** (or use the **•••** button on hover) for theme, sound, screen flash, desktop and screen settings.
- The **menu bar item** has every control plus Show/Hide Timer and Quit.
- **Space** starts or pauses the timer when the card is focused.
- Settings are saved automatically and restored at launch.

</details>

<details>
<summary><b>🖥️ Desktop &amp; screen pinning in detail</b></summary>

- **All Desktops** (default): the card follows you to every Space.
- **This Desktop Only**: sticks the card to the desktop that is active when you pick it.
- **Pin to a monitor**: if you drag the card off the pinned monitor it slides back. If that monitor is unplugged the card stays put and returns when the monitor reconnects.

</details>

<details>
<summary><b>🔔 Notifications &amp; start at login</b></summary>

The first time the timer finishes, macOS asks whether Focus Time may send notifications. Allow it to get banners.

To start Focus Time at login: **System Settings → General → Login Items → add *Focus Time***.

</details>

<details>
<summary><b>🗂️ Project layout</b></summary>

```
Package.swift
Sources/FocusTime/
  FocusTimeApp.swift     app entry, menu bar extra
  AppDelegate.swift      launch, notifications, end-of-session effects
  TimerModel.swift       countdown state, persistence, alarm sound
  PanelController.swift  floating borderless panel, desktop & screen pinning
  TimerView.swift        the floating card UI
  ScreenFlash.swift      full-screen glowing border on finish
  MenuBar.swift          menu bar label and menu
  Theme.swift            colors, gradients and themes
Resources/Info.plist
scripts/make-icon.swift  draws the app icon at build time
build.sh
```

Built with **Swift**, **SwiftUI** and **AppKit** as a plain Swift package: no Xcode project needed.

</details>

---

<p align="center">
  Made with ☕ and a lot of focus for macOS.<br>
  <a href="https://github.com/seoz/focus-time/stargazers">⭐ Star Focus Time on GitHub</a>
</p>
