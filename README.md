# Focus Time

A small, pretty focus timer for macOS. It floats above your other windows as a
frosted-glass card, counts down your focus session, and lets you know loudly
and clearly when time is up.

## Features

- **Floating glass window**: borderless, translucent, always on top, visible on
  every Space and over full-screen apps. Drag it anywhere; it remembers where you left it.
- **Quick durations**: 15 / 25 / 30 / 45 / 60 minute presets, plus − / + to fine-tune (1 to 240 min).
- **Live countdown** with a gradient progress ring and the time the session ends.
- **Pause, resume, reset, +5 minutes** (Space toggles start/pause when the timer is focused).
- **When time is up**
  - the ring and card glow and pulse orange, and the window gives a little shake
  - the edges of every screen flash for a few seconds (click-through, never in the way)
  - an alarm chime plays (choose Glass, Hero, Ping, Submarine, Funk, Purr, Blow, or None)
  - a macOS notification banner appears
- **Menu bar item** shows the remaining time, with all controls, settings, Show/Hide
  Timer and Quit. No Dock icon.
- **Themes**: Glass (the default frosted, translucent card that blurs what's behind it),
  Dark (solid dark card) and Light (solid light card). Switch any time from the Theme menu.
- **Desktop & screen pinning**: show the timer on all desktops (default) or keep it on
  one desktop ("This Desktop Only" sticks it to the desktop that is active when you pick
  it), and pin it to a specific monitor. If you drag it off the pinned monitor it slides
  back; if that monitor is unplugged it stays put and returns when the monitor reconnects.
- Right-click the card (or use the ••• button on hover) for theme, sound, flash, desktop and screen settings.

## Requirements

- macOS 13 Ventura or later
- Swift toolchain: Xcode, or just the Command Line Tools (`xcode-select --install`)

## Build & run

```bash
./build.sh            # builds build/Focus Time.app
./build.sh --open     # builds and launches it
./build.sh --install  # builds, copies to /Applications and launches
```

For quick development you can also run `swift run`; notifications are disabled
in that mode since they need a real .app bundle, but everything else works.

The first time the timer finishes, macOS asks whether Focus Time may send
notifications. Allow it to get banners.

To start it at login: System Settings → General → Login Items → add *Focus Time*.

## Project layout

```
Package.swift
Sources/FocusTime/
  FocusTimeApp.swift     app entry, menu bar extra
  AppDelegate.swift      launch, notifications, end-of-session effects
  TimerModel.swift       countdown state, persistence, alarm sound
  PanelController.swift  floating borderless panel
  TimerView.swift        the floating card UI
  ScreenFlash.swift      full-screen glowing border on finish
  MenuBar.swift          menu bar label and menu
  Theme.swift            colors and gradients
Resources/Info.plist
scripts/make-icon.swift  draws the app icon at build time
build.sh
```
