# Android Play Store Upload Guide (No Android Phone Needed!)

**App:** Pew Pew Space Shoot Shoot
**Publisher:** Atomic Philosophy LLC
**Package ID:** `com.atomicphilosophy.pewpew`
**Live PWA URL:** `https://pewpewspaceshootshoot.com/play/`

This guide walks you from zero to live on Google Play using **only your MacBook, GitHub Actions, and Google Play Console** — you do **not** need Android Studio or an Android phone.

---

## Step 1: Generate Your Upload Keystore on MacBook (5 min, one-time)

Open **Terminal** on your MacBook inside the `pew-pew-space-shoot-shoot` repo folder.

1. Make sure Java 17+ (`keytool`) is installed:
   ```bash
   keytool -help >/dev/null && echo "Ready!" || brew install --cask temurin@17
   ```
2. Run the keystore generator script:
   ```bash
   ./android/scripts/generate-keystore.sh
   ```
3. Enter a strong password when prompted and **save it in 1Password / Apple Passwords immediately**.
   - The script saves the keystore **outside git** at:
     `~/atomic-philosophy-secrets/pewpew-upload-keystore.jks`
   - **Never commit `.jks` files or passwords to GitHub.**
   - Back up `pewpew-upload-keystore.jks` to an encrypted drive or password manager.
4. Copy the single-line Base64 keystore to your clipboard:
   ```bash
   base64 -i ~/atomic-philosophy-secrets/pewpew-upload-keystore.jks | tr -d '\n' | pbcopy
   ```

---

## Step 2: Add the 4 GitHub Secrets (2 min, one-time)

In GitHub, open your repo → **Settings → Secrets and variables → Actions → New repository secret** and add these 4 secrets:

| Secret Name | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Paste from clipboard (Step 1.4) |
| `ANDROID_KEYSTORE_PASSWORD` | The password you created in Step 1 |
| `ANDROID_KEY_ALIAS` | `pewpew-upload` |
| `ANDROID_KEY_PASSWORD` | Same password as `ANDROID_KEYSTORE_PASSWORD` |

---

## Step 3: Build `app-release.aab` in the Cloud (3 min)

1. In GitHub, click the **Actions** tab.
2. Select **Build Android Play Bundle (AAB)** on the left.
3. Click **Run workflow** (top right) and verify the inputs:
   - **Production (Google Play):**
     - `twa_host`: `pewpewspaceshootshoot.com`
     - `twa_path`: `/play/`
     - `version_code`: `1` *(increment to `2`, `3`, ... on future `.aab` uploads)*
     - `version_name`: `1.0.0`
     - `build_variant`: `release`
   - **Staging (GitHub Pages test build):**
     - `twa_host`: `nicweirick.github.io`
     - `twa_path`: `/pew-pew-space-shoot-shoot/play/`
4. Click **Run workflow** and wait ~2–3 minutes for the green checkmark.
   > *Tip:* Even before you add the 4 signing secrets, you can run this workflow to verify compilation — it will produce an unsigned test `.aab`. Once the 4 secrets are set, it automatically outputs a **signed** Google Play bundle.

---

## Step 4: Download `app-release.aab`

1. Open the finished workflow run in GitHub **Actions**.
2. Scroll down to **Artifacts** and click `pew-pew-android-release-signed-v1.0.0-b1`.
3. Unzip the downloaded archive on your MacBook — inside is **`app-release.aab`**.

---

## Step 5: Create App & Upload to Google Play Console

Sign in to [Google Play Console](https://play.google.com/console) with your **Atomic Philosophy LLC Organization** developer account.

> **Why Organization account matters:** Verified **Organization** accounts **skip the 12-tester / 14-day closed testing wall** that Google enforces on personal accounts! You can test via Internal Testing + Pre-Launch Report and submit directly to Production whenever you're ready.

1. Click **Create app**:
   - **App name:** `Pew Pew Space Shoot Shoot`
   - **Default language:** English (United States)
   - **App or game:** `Game`
   - **Free or paid:** `Free`
2. Complete the Play Console store listing & declarations (Privacy Policy: `https://pewpewspaceshootshoot.com/privacy.html`, 512×512 store icon, screenshots, IARC age rating, Data safety: no personal data collected).
3. Go to **Test and release → Testing → Internal testing** (recommended first so Pre-Launch Report runs automatically) → **Create new release**.
4. Confirm **Google Play App Signing** is enabled (default for all new apps).
5. Drag and drop **`app-release.aab`**, save, and roll out the internal test release.

---

## Step 6: Remove Chrome's URL Bar Forever (`assetlinks.json`)

Trusted Web Activities open in **true fullscreen** (zero browser address bar!) **only** after Chrome verifies Digital Asset Links between your website and Google Play's signing key.

1. After uploading your first `.aab` in Step 5, open Play Console:
   **Test and release → Setup → App signing**
2. Under **App signing key certificate**, copy the **SHA-256 certificate fingerprint** (looks like `AB:CD:EF:01:...`, 32 colon-separated hex pairs).
   - **Important:** Copy the **App signing key certificate** (Google's key), **NOT** the Upload key certificate!
3. Open `docs/.well-known/assetlinks.json` in this repo and replace:
   ```json
   "REPLACE_WITH_GOOGLE_PLAY_APP_SIGNING_SHA256_FINGERPRINT"
   ```
   with your real SHA-256 string (keep the quotes, uppercase hex with colons).
4. Commit and push to GitHub Pages.
5. Verify it is live on the web (must return **HTTP 200** and valid JSON):
   ```bash
   curl -i https://pewpewspaceshootshoot.com/.well-known/assetlinks.json
   ```
   > **GitHub Pages gotcha:** By default, GitHub Pages Jekyll ignores folders starting with a dot (`.well-known/`). Make sure `docs/.nojekyll` exists (or `_config.yml` includes `include: [".well-known"]`) so `/.well-known/assetlinks.json` returns `200 OK` instead of `404`!
6. Double-check with Google's official verifier API in your browser:
   ```
   https://digitalassetlinks.googleapis.com/v1/statements:list?source.web.site=https://pewpewspaceshootshoot.com&relation=delegate_permission/common.handle_all_urls
   ```
   You should see `"packageName": "com.atomicphilosophy.pewpew"` and `"errorCode"` absent.

---

## Step 7: Test on Real Android Phones (Zero Hardware Required!)

You do **not** need to buy or borrow an Android phone to test the game!

1. Once `app-release.aab` is uploaded to **Internal testing** (Step 5), Google Play automatically launches your app on **8–10 real physical Android devices** (Pixels, Samsung Galaxy, tablets) inside **Firebase Test Lab**.
2. Wait ~15–30 minutes, then open Play Console:
   **Test and release → Testing → Pre-launch report**
3. Review the **Overview**, **Stability**, **Performance**, and **Screenshots** tabs:
   - Confirm **0 crashes / 0 ANRs**.
   - Inspect real device screenshots & recorded crawl video to verify:
     - Zero white flash on launch (`#050506` OLED theme)
     - **No Chrome URL bar** (confirms `assetlinks.json` verified!)
     - Portrait OLED gameplay canvas renders cleanly edge-to-edge
4. Once Pre-Launch Report looks clean, click **Promote release → Production** and submit for Google Play review!

---

## Future Updates (The Best Part of TWA)

- **Gameplay, ships, audio, UI, bug fixes:** Just update `docs/play/` and push to GitHub Pages. Every Android player receives the update automatically on next launch — **no new `.aab` or Play Store review needed!**
- **Android wrapper updates (icon, package config, annual Android `targetSdk` bump):** Re-run the GitHub Action with `version_code` incremented (`2`, `3`, ...) and upload the new `app-release.aab` to Play Console.

---

## Optional: Local Zero-Gradle Build via Bubblewrap CLI

If you ever prefer building locally with Node.js instead of Gradle/GitHub Actions, `android/twa-manifest.json` is pre-configured for Google's Bubblewrap CLI:

```bash
cd android
npx @bubblewrap/cli update
npx @bubblewrap/cli build
```

Or build locally with Gradle + staging override:

```bash
cd android
gradle bundleRelease \
  -PtwaHost=nicweirick.github.io \
  -PtwaPath=/pew-pew-space-shoot-shoot/play/
```
