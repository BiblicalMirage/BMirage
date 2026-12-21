# Biblical Mirage — Android app (open source)

Offline Android app of https://biblicalmirage.github.io/BMirage/ in Telugu, Kannada, Hindi, Tamil and English,
with the Desert Cult light and dark theme.

- `tools/prepare_assets.py` copies `docs/` into the app (PDFs stay online and download when tapped) and adds `desert/`.
- `.github/workflows/android.yml` builds the APK on every push to `main` and publishes it as the latest release:
  https://github.com/BiblicalMirage/BMirage/releases/latest/download/BiblicalMirage.apk
- The signing key in `signing/` is public on purpose, so anyone can rebuild the same app. No secrets are needed.
