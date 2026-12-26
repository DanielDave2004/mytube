# MyTube

A Flutter Android video library and player for a portfolio demo. Version 1.0.0+1, application ID `com.mytube.app`. Uses Android MediaStore and plays local content URIs. No account, network service or streaming API is needed.

## Build with GitHub Actions

1. Extract the ZIP and open the inner `mytube` directory. Place its contents at the repository root so GitHub sees `.github/workflows/android-apk.yml` beside `pubspec.yaml` and `android/`. Include the hidden files and the Gradle wrapper JAR.
2. Commit and push to the default branch. The workflow runs manually, so a push alone will not start it.
3. In GitHub, open **Actions → Build MyTube APK → Run workflow** and choose the branch. The job installs Java 17 and Flutter 3.50.4, resolves packages, analyzes, runs tests and builds a release APK.
4. When the job succeeds, download the **MyTube** artifact within seven days. Extract **MyTube.apk** from the downloaded ZIP.

For a new empty GitHub repository, run the following from the extracted project. Replace the example URL with your repository URL before running the remote command.

```sh
git init
git add .
git commit -m "Initial MyTube Android app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/mytube.git
git push -u origin main
```

If the repository already exists locally, copy the files into its root, then use git add, commit and push. Keep any existing .git directory.

## Signing

Without secrets the runner signs the demo with a temporary debug key. For updates over a previous install, use the same signing key every time and increment the build number in pubspec.yaml. A different signature may require uninstalling the app, which clears history, favorites and preferences. Never commit keys or passwords.

For consistent signing add four repository Actions secrets before the first build.

| Secret | Value |
| --- | --- |
| KEYSTORE_BASE64 | Base64 of your Android signing keystore |
| STORE_PASSWORD | Keystore password |
| KEY_ALIAS | Signing key alias |
| KEY_PASSWORD | Key password |

For local signing, use MYTUBE_KEYSTORE pointing to the absolute keystore path, plus the same three password and alias environment variables.

## Local development

Install Flutter 3.50.4, JDK 17 and the Android SDK with platform 36. Run from the folder containing pubspec.yaml.

```sh
flutter doctor
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release
```

Local output is `build/app/outputs/flutter-apk/app-release.apk`. GitHub Actions renames its copy. Machine-specific paths in android/local.properties are generated locally.

## Device checks

- Allow access to videos on first launch. Android 14 and later can limit access to selected videos. Use Settings → Video Access to manage access. Pull down to refresh.
- Try a local MP4, seek, skip ten seconds, change speed, rotate, and go back for mini controls. Playback support depends on the device codecs. Tap the mini player to reopen or X to close.
- Search by filename, sort, switch layouts and open a folder. Long-press a video or use its menu to toggle a favorite. History keeps the latest 100 distinct videos, newest first.
- Check that theme, layout, sort, history and favorites survive a restart. Clearing history leaves media untouched.
- Automated widget tests simulate the Android media channel. Real permission prompts, decoding, rotation and signing require Android testing.

## Sources

| Dart file in `lib/` | Responsibility |
|---|---|
| main.dart | Startup, navigation, media access and playback lifecycle |
| theme.dart | Light and dark themes, accent color and typography |
| widgets.dart | Video tiles, thumbnails, playback button, dialogs and snackbars |
| library.dart | Search, sorting, grid and list layouts, history and favorites views |
| video.dart | Video metadata, file size and duration formatting |
| player.dart | Full-screen playback, seeking and speed |
| mini_player.dart | Mini player and progress controls |
| storage.dart | Android channel, preferences, favorites and history |
| folders.dart | Grouping by Android folder ID and folder list |
| settings.dart | Settings and clear-history confirmation |

## Filmstrip launcher icon

This ZIP is a complete project. For a fresh checkout use the inner mytube directory as the repository root. To update the modular 1.0.0 project, copy assets/images/app_icon/, pubspec.yaml, pubspec.lock, .github/workflows/android-apk.yml and the included Android resources. Remove the previous res/mipmap/ic_launcher.xml and res/drawable/ic_play.xml if you merge into the old project. The resource root is android/app/src/main/res/. The Dart code and application ID are unchanged.

The editable source is assets/images/app_icon/filmstrip.svg. The two 1024 × 1024 PNGs are the actual generator inputs. The standard icon has a red background. The adaptive foreground is transparent and the background color is set in pubspec.yaml. GitHub Actions regenerates the Android icons before analysis and testing.

To regenerate locally after changing the PNGs, run:

```sh
flutter pub get
dart run flutter_launcher_icons
```

To export both PNGs from the SVG using Inkscape, run these commands in assets/images/app_icon/ before regenerating:

```sh
inkscape filmstrip.svg -b "#EF3038" -y 1 -o icon.png
inkscape filmstrip.svg --export-area=-156:-156:1180:1180 -w 1024 -h 1024 -o icon_foreground.png
```
