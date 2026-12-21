# Biblical Mirage — app (Android & iPhone)

The native app for [Biblical Mirage](https://biblicalmirage.github.io/BMirage/), built with Flutter.
Same content as the website (Telugu, Kannada, Hindi, Tamil + English), its own design:
Desert Cult colours and fonts, a Day and a Night theme, and everything works offline.

Free and open source (MIT). The signing key is public on purpose — see `../android/README.md`.

## Build

The content is not stored twice: CI converts the website's `docs/**/data/*.js` into JSON first.

```bash
node tool/export_data.mjs ../docs assets/data
flutter pub get
flutter test --exclude-tags golden     # contrast, layout and content checks
flutter build apk --release            # Android
flutter build ios --release --no-codesign   # iPhone (needs a Mac with Xcode; signing needs an Apple account)
```

GitHub Actions (`.github/workflows/android.yml`) does all of this on every push and publishes
`BiblicalMirage.apk` as the latest release — the website's dashboard links to it.

## Checks

| test | what it guards |
| --- | --- |
| `test/contrast_test.dart` | every text colour on every surface meets WCAG AA (4.5:1) in Day and Night, including colours that come from the content |
| `test/screens_test.dart` | every screen in all 4 languages × Day/Night on a 340pt phone at 130% text: no overflow, no errors, content loaded; tab words fit on one line |
| `test/data_test.dart` | regional verse text present, relation words complete, the Telugu word "Boothulu" never used in other languages |
| `test/golden_test.dart` | phone screenshots with the real fonts for visual review (`flutter test test/golden_test.dart --update-goldens`, then look at `test/goldens/`) |

## Layout

- `lib/theme/` — design tokens (`tokens.dart`) and the one place text styles are chosen (`app_theme.dart`): Cormorant / Inter / JetBrains Mono for English, Noto Serif / Sans for each Indian script.
- `lib/widgets/` — night sky, glass cards, verse chips and sheets, the shared page layout.
- `lib/screens/` — home, contradictions, hidden gospels, family trees + storybooks, pamphlets, explicit passages, search, settings.
