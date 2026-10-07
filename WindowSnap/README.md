# WindowSnap

A lightweight macOS menu-bar app for snapping the focused window to halves,
quarters, maximized, or centered — all from the keyboard. Multi-monitor aware:
snaps happen on whichever display the window currently occupies.

Requires macOS 13 (Ventura) or later.

## Building

WindowSnap builds with the Swift toolchain (Command Line Tools are enough — no
full Xcode required):

From the repo root:

```bash
scripts/build.sh WindowSnap            # builds build/WindowSnap.app (universal, ad-hoc signed)
scripts/build.sh WindowSnap --install  # also copies it to /Applications and launches it
```

> **Note:** the ad-hoc signature changes on every build. If Accessibility
> access stops working after a rebuild, reset and re-grant it:
> ```bash
> tccutil reset Accessibility com.bparish.windowsnap
> ```
> then grant access again on the next launch.

## First launch

1. Launch `WindowSnap.app`. It runs as a menu-bar item (the
   `▭▯` split-rectangle icon) with no Dock icon or main window.
2. macOS will prompt for **Accessibility** access — this is required so the app
   can move and resize other apps' windows. Grant it in
   **System Settings → Privacy & Security → Accessibility**.
3. If the prompt doesn't appear, open **Settings…** from the menu-bar icon and
   click **Open System Settings** next to the access indicator.

The Settings window shows a live status dot: green once access is granted.

## Usage

Focus any window, then press a shortcut. The window snaps to that region of the
display it's on.

### Default shortcuts

All defaults use **Control + Option** (`⌃⌥`) plus:

| Action        | Shortcut |
|---------------|----------|
| Left Half     | `⌃⌥←`    |
| Right Half    | `⌃⌥→`    |
| Top Half      | `⌃⌥↑`    |
| Bottom Half   | `⌃⌥↓`    |
| Top Left      | `⌃⌥U`    |
| Top Right     | `⌃⌥I`    |
| Bottom Left   | `⌃⌥J`    |
| Bottom Right  | `⌃⌥K`    |
| Maximize      | `⌃⌥↩`    |
| Center        | `⌃⌥C`    |

The current shortcut for each action is also listed in the menu-bar dropdown.

### Customizing shortcuts

Open **Settings…** from the menu-bar icon, then under **Shortcuts**:

- **Click** a shortcut button and press the key combination you want to record.
- **Esc** cancels recording.
- **Delete** (with no modifiers) clears the shortcut.
- **Reset to Defaults** restores the table above.

Assigning a combination that's already in use moves it to the new action.
Shortcuts are saved automatically and persist across launches.

### Start at login

Enable **Start at login** in Settings to have WindowSnap launch automatically.

## Quitting

Choose **Quit WindowSnap** from the menu-bar icon (`⌘Q` while the menu is open).

## Project layout

| Target             | Purpose                                                      |
|--------------------|--------------------------------------------------------------|
| `WindowSnapCore`   | Platform-agnostic model: snap actions, key combos, bindings storage, geometry. |
| `WindowSnap`       | The macOS app: menu bar, settings UI, global hotkeys, window snapping via the Accessibility API. |
| `WindowSnapChecks` | Runnable checks for the core logic (no XCTest / Xcode dependency). |

Run the checks with:

```bash
swift run --package-path WindowSnap WindowSnapChecks
```
