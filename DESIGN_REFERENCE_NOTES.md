# PINWRON implementation notes

The supplied `Pinwron.pdf` is the visual source of truth.

| PDF page | Screen |
|---|---|
| 1 | Splash |
| 2 | Onboarding: Discover Endless Inspiration |
| 3 | Onboarding: Create & Share |
| 4 | Onboarding: Save What You Love |
| 5 | Sign up |
| 6 | Sign in |
| 7 | Home feed |
| 8 | Explore |
| 9 | Create Pin |
| 10 | Saved collections |
| 11 | Profile |
| 12 | Pin detail and More Like This |

The three onboarding artwork files are stored separately in `assets/images/onboarding/`
and displayed with `BoxFit.contain` on the same pale lavender screen background. This
preserves the artwork composition and avoids rebuilding it from mismatched cards/icons.

The app is a front-end portfolio prototype. Authentication, Google/Apple sign-in,
remote publishing, follower data, cloud sync, and server-backed notifications require
backend/API integration. The Create Pin screen uses `image_picker` for local gallery
selection.

## Android setup

The Android manifest declares Internet permission. Launcher icon generation is configured
with `flutter_launcher_icons`; run `dart run flutter_launcher_icons` after `flutter pub get`.

## Run

```bash
flutter pub get
flutter run
```

## Final refinement

- Splash, onboarding, sign-up/sign-in, Home, Create, Saved, Profile and Pin Detail flows
  remain in the supplied PINWRON visual direction.
- Home's existing two-column pin card proportions are retained (`childAspectRatio: .68`).
- Explore uses the original PDF-style heading, search field, purple filter chips and
  two-column photographic category cards. It shows eight unique categories; Technology
  & Design remains one combined category so it is not duplicated. The extra More
  Categories and Explore Creators sections are not shown.
- Tapping an Explore category opens its image grid; the four filter chips narrow the
  visible category set.
- 81 image assets were found to contain AVIF data while carrying `.jpg` filenames.
  They have been converted to real JPEG files at the same asset paths so Flutter's
  bundled image decoder can display them.
- Home, Explore, Saved and Profile continue to use the shared catalogue and image-card
  component, preserving consistent image sizing and crop behaviour.
