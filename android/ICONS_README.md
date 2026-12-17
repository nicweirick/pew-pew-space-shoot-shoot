# Android Launcher & Store Icon Assets

## Current Setup (Ready to Build Out of the Box)
- **Android 8+ Adaptive Icon (API 26+):**
  - `app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`
  - `app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml`
  - `app/src/main/res/drawable/ic_launcher_background.xml` (OLED `#0B0B0D` + dot-matrix grid)
  - `app/src/main/res/drawable/ic_launcher_foreground.xml` (Classic Delta dot-matrix ship scaled cleanly inside the 66dp adaptive safe zone)
- **Android 6–7 Legacy Raster Fallback (`minSdk 23`):**
  - `app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (192x192 placeholder rendered from `docs/play/icon.svg`)
  - `app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png` (192x192 circular fallback)
- **TWA Splash Drawable:**
  - `app/src/main/res/drawable/splash.xml`

## Dropping in the Lead Coordinator's 1024px Master Raster Icon
When replacing the generated placeholders with the final 1024x1024 raster artwork:

1. **Legacy launcher fallback (`mipmap-xxxhdpi`):**
   - Resize the 1024px PNG to `192x192` (or drop directly as a valid PNG; Android recommends `192x192` for `xxxhdpi`) and overwrite:
     - `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png`
     - `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png`
2. **Google Play Console Store Listing Icon:**
   - Google Play Console requires a `512x512` 32-bit PNG (max 1 MB) uploaded directly in the Play Console Store Listing UI (it does **not** need to be inside `res/`).
3. **Important AAPT2 rule:**
   - **Never** place `.md`, `.txt`, or `.svg` files inside `android/app/src/main/res/mipmap-xxxhdpi/` — Android's resource compiler (`aapt2`) fails the build on any non-resource file inside `res/`. Keep notes here in `android/ICONS_README.md`.
