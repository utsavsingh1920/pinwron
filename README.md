<p align="center">
  <img src="assets/images/logo/pinwron_app_icon.png" width="132" alt="PINWRON app icon">
</p>

<h1 align="center">PINWRON</h1>

<p align="center">
  <strong>Discover. Collect. Create.</strong><br>
  A Flutter-based visual discovery and inspiration app.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Dart-blue?logo=flutter" alt="Flutter and Dart">
  <img src="https://img.shields.io/badge/Material-3-purple" alt="Material 3">
  <img src="https://img.shields.io/badge/Platform-Android-green" alt="Android">
  <img src="https://img.shields.io/badge/Project-Portfolio%20MVP-orange" alt="Portfolio MVP">
</p>

---

## Overview

PINWRON is a Flutter-based visual discovery and inspiration app. Browse curated image ideas, explore categories, create Pins from your gallery, save favourites, and organize them into collections.

> **Portfolio status:** This repository is a local-first portfolio MVP. Core content and profile data are stored on the device. Firebase packages and setup guides are included as a foundation, but cloud authentication, multi-user sync, remote uploads, push delivery, and social interactions are not represented as live features.

## Screenshots

| Splash | Onboarding | Login |
|:---:|:---:|:---:|
| ![Splash](screenshots/01_splash.png) | ![Onboarding](screenshots/02_onboarding.png) | ![Login](screenshots/03_login.png) |

| Home | Explore | Create Pin |
|:---:|:---:|:---:|
| ![Home](screenshots/04_home.png) | ![Explore](screenshots/05_explore.png) | ![Create Pin](screenshots/06_create.png) |

| Saved | Profile | Collections |
|:---:|:---:|:---:|
| ![Saved](screenshots/07_saved.png) | ![Profile](screenshots/08_profile.png) | ![Collections](screenshots/09_collections.png) |

| Collection Details | Edit Profile | Pin Details |
|:---:|:---:|:---:|
| ![Collection Details](screenshots/10_collection_details.png) | ![Edit Profile](screenshots/11_edit_profile.png) | ![Pin Details](screenshots/12_pin_details.png) |

## Features

- **Splash & onboarding** — branded app introduction.
- **Authentication demo** — local demo session flow; not a production account system.
- **Home** — masonry-style discovery feed, category filters, and For You / Following / Trending presentation modes. Following is a UI/demo mode only; a real follow graph and personalized feed require backend data.
- **Explore** — visual categories and category results.
- **Search** — searches bundled catalogue content and locally created Pins.
- **Pin details** — image preview, save/unsave, download to device gallery, related Pins, and collection actions. Like, comment, and share controls are demo placeholders until a backend is connected.
- **Create** — choose an image from the device, add a title, description, and category, then publish locally.
- **Saved** — saved catalogue and created Pins, create/delete collections, and add/remove Pins from collections.
- **Profile** — editable name, bio, avatar, created Pins, and saved Pins.
- **Settings** — light, dark, or system appearance preference.
- **Notifications** — demo empty state; push notifications are not connected.

## Tech Stack

- Flutter / Dart
- Material 3
- `go_router`
- `image_picker`
- `shared_preferences`
- `path_provider`
- `gal`
- Firebase packages (optional integration foundation)

## Project Structure

```text
lib/
  app.dart
  app_state.dart
  core/
    constants/
    router/
    theme/
    widgets/
  features/
    auth/
    create_pin/
    explore/
    home/
    notifications/
    onboarding/
    pin_details/
    profile/
    saved/
    search/
    settings/
  models/

assets/
  images/
    home/
    logo/
    onboarding/

docs/
test/
screenshots/
```

## Run Locally

Requirements: Flutter SDK compatible with the Dart constraint in `pubspec.yaml`, Android Studio or Visual Studio Code, and an Android/iOS device or emulator.

```bash
flutter doctor
flutter clean
flutter pub get
dart run flutter_launcher_icons
flutter analyze
flutter test
flutter run
```

### Build a Release APK

```bash
flutter build apk --release
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Local Data and Persistence

The app persists the following using `SharedPreferences`:

- Demo session and onboarding completion
- Saved Pin IDs
- Created Pin metadata
- Collection names and each collection's Pin IDs
- Profile name, email, bio, and avatar path
- Appearance preference

Images selected for newly created Pins and profile avatars are copied into the app's documents directory so they are not dependent on the temporary picker cache.

> **Important:** `SharedPreferences` is suitable for a small local demo, not a production social app database. Uninstalling the app or clearing its data removes local content. For production, migrate user-generated content and relationships to a backend/database and cloud object storage.

## Demo Video

Add the shareable demo video URL after uploading the video.

**[Watch the PINWRON Demo](YOUR_DEMO_VIDEO_LINK)**

Set video sharing permission to **Anyone with the link – Viewer** before publishing.

## APK Download

After publishing a GitHub release, add its URL here.

**[Download PINWRON APK](YOUR_GITHUB_RELEASE_LINK)**

## Firebase Setup (Optional Next Phase)

See [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md).

Firebase configuration files and credentials are intentionally not committed. Configure your own Firebase project and security rules before enabling cloud features. Never commit service-account files, signing keys, API secrets, or private credentials.

## GitHub Upload

Create a GitHub repository named `pinwron`, then run these commands from the project root:

```bash
git init
git add .
git commit -m "Initial portfolio release: PINWRON Flutter app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/pinwron.git
git push -u origin main
```

Replace `YOUR_USERNAME` with your GitHub username.

Before pushing, check that `.gitignore` excludes local configuration, build output, signing files, and credentials. Do not push `local.properties`, build output, signing keys, Firebase service-account files, or API secrets.

## Verification Notes

Before publishing, run:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Install and test the release APK on a real Android device. Resolve any SDK-version-specific issues reported by these commands.

## License

This project is intended as a personal portfolio project. Add a license only if you are comfortable granting the permissions described by that license.
