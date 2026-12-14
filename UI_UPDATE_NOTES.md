# PINWRON update notes

This update applies the requested navigation, appearance, and splash behavior.

## Changes
- Added horizontal swipe navigation across Home, Explore, Create, Saved, and Profile using PageView.
- Bottom navigation taps animate to the selected page.
- Back behavior: pushed routes such as Settings are intended to pop first; from a non-home tab, Back returns to Home; Back on Home exits normally without an exit confirmation dialog.
- Added persistent Light, Dark, and System default theme selection using SharedPreferences.
- Splash screen uses the existing `pinwron_splash_logo.png`, keeps the 1.5-second transition, and no longer shows a loading bar.

## Run
```powershell
flutter clean
flutter pub get
dart format lib
flutter analyze
flutter run
```

## Notes
- Local app state (saved IDs, collections, created pins metadata, profile and theme preference) continues to be persisted with SharedPreferences in this project.
- This is not a claim that Firebase cloud sync or production authentication is complete.
- Please test system Back from a pushed screen (for example Settings) on a real Android device. Flutter SDK was not available in the file-editing environment, so no APK compilation was performed here.


## Final UI polish update
- Home masonry feed mixes short and tall cards in both columns.
- Explore repeats the original eight categories twice (16 category tiles total).
- Home, Explore, reusable PinCards and bottom navigation use theme-aware colors for improved dark-mode contrast.
- Horizontal PageView swipe navigation remains enabled across Home, Explore, Create, Saved and Profile, alongside bottom navigation taps.


## Reference-aligned polish (2026-12-13)
- Explore header is simplified to the Explore title only; notification and profile actions are removed from that screen.
- Explore category presentation retains its existing 16-card grid behaviour.
- Saved header keeps the useful Create Collection action and does not show an unused settings shortcut.
- Profile now uses a wide cover image with an overlapping circular avatar, profile details, edit action, and profile statistics.
- Edit Profile supports choosing and persisting both a profile photo and a cover photo.
- Home profile avatar continues to open the Profile tab directly.
- Fixed the Home Pin title TextStyle const-expression issue by removing the invalid const.
