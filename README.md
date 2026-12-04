# MusicBlock

Menu bar app for macOS that stops Apple Music (and legacy iTunes) from launching, e.g. when Bluetooth headphones connect or a play key is pressed. Same idea as [noTunes](https://github.com/tombonez/noTunes), written from scratch in the MicLock style.

Universal binary (arm64 + x86_64), macOS 13+.

## Build

```sh
./build.sh
cp -R build/MusicBlock.app /Applications/
```

Requires Xcode command line tools. Ad-hoc signed; if Gatekeeper complains, right-click → Open.

## Usage

Menu bar note icon → Pause, Open at login, Hide icon, Quit. Icon looks dimmed while paused.

Hidden icon: open MusicBlock again (Finder/Spotlight) and it comes back. To quit while hidden: `osascript -e 'quit app "MusicBlock"'`.
