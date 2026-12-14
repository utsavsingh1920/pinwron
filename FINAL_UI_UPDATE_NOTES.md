# PINWRON Final UI Update

## Profile experience
- Compact 190px cover banner that scrolls away while the Profile toolbar remains pinned.
- Profile avatar and identity sit over the cover.
- Created, Saved, and Collections are separate tabs.
- Created shows the user's created Pins; Saved shows saved Pins; Collections shows the user's collections and opens their Pins.
- Home header avatar continues to navigate to the Profile tab.

## Edit Profile and Splash
- Reduced the cover preview height in Edit Profile for a more balanced phone layout.
- Updated splash tagline to match PINWRON's Discover / Create / Save / Organize positioning.

## Important
- Existing local-first SharedPreferences persistence and current feature flows are preserved.
- Flutter/Dart SDK is not available in this packaging environment, so this ZIP has not been run through `dart format`, `flutter analyze`, `flutter test`, or `flutter build apk`. Run those checks locally before release.
