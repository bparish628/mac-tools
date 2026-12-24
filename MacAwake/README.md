# MacAwake

A menu bar app that keeps your Mac awake.

Click the cup in the menu bar to toggle it on. Choose how long it stays on: indefinitely, 15, 30, or 45 minutes, or 1, 4, 8, or 12 hours. When the time runs out it turns itself off.

MacAwake adds itself as a login item the first time it runs, so it starts with your Mac. It always starts in the off state. You can turn off launch at login under Settings.

## Keep it running with the lid closed

Turn on "Stay awake with lid closed" under Settings to use a closed laptop as an always-on machine. While MacAwake is on, closing the lid no longer puts the Mac to sleep. Normal sleep comes back when you toggle MacAwake off, the time runs out, or you quit. If MacAwake crashes, it restores normal sleep the next time it launches.

The first time you turn it on, macOS asks for an admin password. Keep the Mac plugged in and somewhere with airflow, not in a bag: it can't put itself to sleep, even on battery.

## Build and install

Requires macOS 14 or later and the Swift toolchain (Xcode Command Line Tools is enough).

From the repo root:

```sh
scripts/build.sh MacAwake            # builds build/MacAwake.app (universal, ad-hoc signed)
scripts/build.sh MacAwake --install  # also copies it to /Applications and launches it
```

## How it works

While on, MacAwake holds an IOKit power assertion, the same mechanism `caffeinate` uses. With "Keep display on" enabled (the default) it prevents display sleep. Disabled, it only prevents idle system sleep. Run `pmset -g assertions` to see it.

Power assertions don't stop the sleep that closing the lid causes. For that, MacAwake runs `pmset -a disablesleep 1` when it turns on and `pmset -a disablesleep 0` when it turns off. That needs root, so the one-time setup adds `/etc/sudoers.d/macawake-<uid>`, which lets your user run those two exact commands without a password. To remove it:

```sh
sudo pmset -a disablesleep 0
sudo rm /etc/sudoers.d/macawake-$(id -u)
```

## Checks

```sh
swift run --package-path MacAwake MacAwakeChecks
```

## License

MIT. See [LICENSE](../LICENSE).
