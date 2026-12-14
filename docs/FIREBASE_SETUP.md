# PINWRON Firebase setup

The project is kept runnable in local-demo mode until Firebase is configured. Firebase packages are declared in `pubspec.yaml`, but no Firebase project credentials are included in this ZIP.

## 1. Create and configure your Firebase project

1. Open https://console.firebase.google.com/ and create a project named `PINWRON`.
2. In the project, add your Android app using the exact `applicationId` from `android/app/build.gradle` or `android/app/build.gradle.kts`.
3. Install FlutterFire CLI on your development machine:
   ```powershell
   dart pub global activate flutterfire_cli
   ```
4. From the Flutter project root, run:
   ```powershell
   flutterfire configure
   ```
   Select your Firebase project and Android app. This generates `lib/firebase_options.dart`.
5. Enable Email/Password in Firebase Authentication.
6. Create a Cloud Firestore database.
7. Enable Firebase Storage.
8. For push notifications, configure Firebase Cloud Messaging and Android notification permissions.

## 2. Initialize Firebase

After `flutterfire configure` has generated `lib/firebase_options.dart`, add this initialization to `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PinwronApp());
}
```

Do not add this initialization before the generated options file exists. Until then, the app is designed to start in local demo mode.

## 3. Firestore and Storage rules

Review `firestore.rules` and `storage.rules` in this folder before publishing. They are secure starter rules, not a complete production moderation policy.

## 4. Run locally

```powershell
flutter clean
flutter pub get
dart run flutter_launcher_icons
flutter run
```

If dependency resolution reports a package-version conflict, keep the Flutter/Dart SDK version from your installed stable channel and run `flutter pub upgrade` only after reviewing the resulting lockfile.

## Important

- Never commit service-account private keys or admin credentials.
- Keep API keys out of source code; use a backend/Cloud Functions proxy for protected third-party API calls.
- Firebase usage can incur charges after free quotas.
- This ZIP does not include a live Firebase project, generated Firebase options, deployed rules, API keys, or a production backend. Those require setup in your own Firebase account.
