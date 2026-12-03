# PETER

Offline music player. Flutter. Android + Windows. Glass UI, 3 palettes.

## Build via GitHub
1. Push repo to GitHub (branch `main`).
2. Actions tab -> "Build PETER" -> artifacts: `peter-android-apk`, `peter-windows`.
3. Release: `git tag v1.0.0 && git push --tags` -> APK + ZIP attached to Release.

## Local
```
flutter create . --platforms=android,windows --project-name peter_music_player --org com.peter
flutter pub get
flutter run -d windows   # or android device
```
