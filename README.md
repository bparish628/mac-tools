# mac-tools

Small macOS menu bar apps.

| Tool | What it does | Requires |
|------|--------------|----------|
| [MacAwake](MacAwake) | Keeps your Mac awake, indefinitely or for a set time. | macOS 14 |
| [WindowSnap](WindowSnap) | Snaps the focused window to halves, quarters, maximized, or centered from the keyboard. | macOS 13 |

## Install from a release

Download the zip for a tool from [Releases](https://github.com/bparish628/mac-tools/releases), unzip it, and move the app to `/Applications`.

The apps are ad-hoc signed, not notarized, so macOS quarantines them on download and refuses to open them. Clear the quarantine flag once:

```sh
xattr -dr com.apple.quarantine /Applications/MacAwake.app
```

## Build from source

Requires the Swift toolchain. Xcode Command Line Tools is enough.

```sh
scripts/build.sh                       # builds every tool into build/
scripts/build.sh WindowSnap            # builds one tool
scripts/build.sh MacAwake --install    # also copies it to /Applications and launches it
```

Each build produces `build/<Tool>.app` (universal, ad-hoc signed) and `build/<Tool>.zip`.

## Release

```sh
scripts/release.sh 1.1.0
```

This builds every tool with version 1.1.0 stamped into its Info.plist, pushes the tag `v1.1.0`, and publishes a GitHub release with each tool's zip attached. It needs a clean working tree and an authenticated `gh`.

## Adding a tool

Add a directory named after the app containing a Swift package whose executable product has the same name, plus an `Info.plist`. `scripts/build.sh` picks up any top-level directory with an `Info.plist`, reading the minimum macOS version from `LSMinimumSystemVersion`.

## License

MIT. See [LICENSE](LICENSE).
