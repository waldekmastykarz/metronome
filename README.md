# Metronome

A metronome for the macOS menu bar. Close the menu and the beat keeps playing, with the current tempo visible next to the metronome icon.

![Metronome playing at 50 BPM with the timer off](docs/metronome.png)

## Download

1. Download `Metronome.zip` from the [latest release](https://github.com/waldekmastykarz/metronome/releases/latest) and unzip it.
2. Drag `Metronome.app` to **Applications** and open it. It runs on Apple silicon and Intel Macs with macOS 15 or later.

The app is signed locally and isn't notarized by Apple, so macOS blocks it the first time. Open **System Settings > Privacy & Security**, scroll down, and click **Open Anyway** next to Metronome. Or run this once after copying the app to Applications:

```sh
xattr -dr com.apple.quarantine /Applications/Metronome.app
```

## Build and run

You need macOS 15 or later and a Swift 6 toolchain. Install Xcode 16 or newer, or just the matching Command Line Tools.

```sh
git clone https://github.com/waldekmastykarz/metronome.git
cd metronome
./build.sh
open Metronome.app
```

The build creates a universal `Metronome.app` in the project folder. To install it, drag the app to **Applications**. Look for the metronome icon in the menu bar, not the Dock.

## Set up a practice session

1. Click the metronome icon. Drag the slider to set the tempo between **20 and 300 BPM**, or use **+** and **-** to adjust it one BPM at a time.
2. To end the session automatically, turn on **Stop after** and choose **1 to 120 minutes**. Leave it off to play until you stop.
3. Click **Start**. You can change the tempo while the beat plays. Click **Stop** at any time.

With the menu open, press **Space** to start or stop. Metronome remembers your tempo and timer settings between sessions.
