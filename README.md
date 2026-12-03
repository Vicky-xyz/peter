# PETER Music Player

A simple, open-source, cross-platform music player built with Flutter. Play your local audio files on **Android** and **Windows**.

## Features

- 📂 Add music files or scan a folder
- ▶️ Play / pause / previous / next
- ⏩ Seek with progress bar
- 🔀 Shuffle and repeat (all / one)
- 📋 Playback queue with remove
- 🔍 Search your library
- 🌓 Dark / light theme support
- 🖥️ Android + Windows desktop from one codebase

## Screens

| Library | Player | Queue |
|---------|--------|-------|
| Browse & add tracks | Full-screen playback | Current queue management |

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.0+)
- Android Studio (for Android builds) or Visual Studio with C++ workload (for Windows)

### 1. Clone

```bash
git clone https://github.com/YOUR_USERNAME/peter_music_player.git
cd peter_music_player
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run

Windows desktop:

```bash
flutter run -d windows
```

Android (device with USB debugging enabled):

```bash
flutter run -d android
```

### 4. Build release

```bash
# Windows
flutter build windows

# Android APK
flutter build apk --release
```

## Project Structure

```
lib/
├── main.dart              # App entry + theme
├── models/
│   └── song.dart          # Song data model
├── services/
│   ├── audio_service.dart # Playback engine (audioplayers)
│   └── music_scanner.dart # File/folder picker
└── screens/
    ├── home_screen.dart   # Bottom nav + library tab
    ├── player_screen.dart # Full-screen player
    ├── playlist_screen.dart # Queue view
    └── settings_screen.dart # Theme + about
```

## Tech Stack

| Layer | Choice |
|-------|--------|
| Framework | Flutter |
| Language | Dart |
| Audio | audioplayers |
| File picking | file_picker |
| UI | Material 3 |
| Build | Gradle (Android) / MSBuild (Windows) |

## License

MIT — feel free to fork, modify, and distribute.

## Contributing

Pull requests welcome. Open an issue first for major changes.
