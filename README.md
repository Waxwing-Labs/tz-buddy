# TZ Buddy

A tiny Mac app that lives in your menu bar and keeps track of your team's time zones.

Hover over the globe and your zones drop down: the name you gave each one, its city, and the time there right now.

## Install

You need macOS 14 (Sonoma) or later.

**1. Install Apple's developer tools** (one time only; skip this if you already have Xcode or the Command Line Tools):

```bash
xcode-select --install
```

**2. Download and install TZ Buddy:**

```bash
git clone https://github.com/Waxwing-Labs/tz-buddy.git
cd tz-buddy
./install.sh
```

That builds the app on your Mac, puts it in your Applications folder and opens it. Look for the 🌐 globe in your menu bar.

## Update

```bash
cd tz-buddy
git pull
./install.sh
```

Your time zones and settings are kept.

## Use it

- **Hover** over the globe to see your time zones. Move away and they disappear.
- **Click** the globe to keep the panel open. Click again, click anywhere else, or press Esc to close it.
- **Settings** is the ⚙︎ gear in the panel. There you can:
  - add a time zone (search for a city)
  - rename one: click its name and type, e.g. "Mom" or "Berlin team"
  - reorder them by dragging, or right-click for Move Up / Move Down
  - remove one with the red ⊖ button
  - turn on 24-hour time, opening on hover, and Launch at Login
- **Quit** is at the bottom of Settings.

## Uninstall

1. If you turned on **Launch at Login**, turn it off in Settings first.
2. Quit TZ Buddy (Settings → Quit TZ Buddy).
3. Drag **TZ Buddy** from your Applications folder to the Trash.

## Troubleshooting

- **`xcrun: error` or `swift: command not found`**: run `xcode-select --install`, then `./install.sh` again.
- **The globe isn't in the menu bar**: if your menu bar is crowded, macOS may hide it behind the notch. Quit an app that has a menu bar icon, or hold ⌘ and drag other icons to make room.
- **Build errors after updating macOS**: run `xcode-select --install` again (or update Xcode) so the developer tools match your macOS version.

---

### For developers

- `scripts/build.sh` builds `build/TZ Buddy.app` without installing it.
- A debug build can save pictures of every screen of its own panel and check that the panel closes itself when the pointer leaves:

  ```bash
  swift build && TZBUDDY_SNAPSHOT_DIR=/tmp/tzbuddy-snaps .build/debug/TZBuddy
  ```
