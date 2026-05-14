# Momentum

Momentum is an Android-only Flutter productivity app for daily habits, focus sessions, stats, achievements, reminders, AdMob banners, local persistence, and Firebase-ready cloud sync.

## Run

```bash
flutter pub get
flutter run
```

Debug APK output after build:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## Firebase Setup Later

1. Create a Firebase project at `https://console.firebase.google.com`.
2. Add an Android app with package name `com.example.momentum` or change `applicationId` first in `android/app/build.gradle.kts`.
3. Download `google-services.json` into `android/app/google-services.json`.
4. Install FlutterFire CLI with `dart pub global activate flutterfire_cli`.
5. Run `flutterfire configure --platforms=android`.
6. Enable Authentication -> Anonymous sign-in.
7. Enable Cloud Firestore in production or test mode.
8. Import the generated `firebase_options.dart` in `lib/main.dart` and call `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` before `runApp`.

The sync service is already implemented in `lib/data/firebase_sync_service.dart` and will push snapshots to `users/{uid}` once Firebase is initialized.

## AdMob

The app uses Google's Android test IDs:

```text
App ID: ca-app-pub-3940256099942544~3347511713
Banner ID: ca-app-pub-3940256099942544/6300978111
```

Replace them before publishing.

## Notes

Ambient sound selection is implemented in the Focus and Settings UI. Add final audio assets and wire them through an audio player package before release if you want continuous rain, forest, and cafe playback.
