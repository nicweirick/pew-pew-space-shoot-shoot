# Deploying **Pew Pew Space Shoot Shoot** (iPhone, Apple Watch & Android)

A beginner-friendly walkthrough for picking up this project on your MacBook, putting it on your own iPhone & Apple Watch, submitting your very first app to the **Apple App Store**, and letting **Android friends** play right away—even without owning an Android phone.

---

## Part 1 — Picking Up on Your MacBook

1. **Install Xcode** from the Mac App Store (free) if you haven't already.
2. Open **Terminal** on your MacBook and clone this repository:
   ```bash
   git clone https://github.com/nicweirick/pew-pew-space-shoot-shoot.git
   cd pew-pew-space-shoot-shoot
   open PewPewSpaceShootShoot.xcodeproj
   ```
3. **Run in Simulator (Free — takes 2 minutes)**:
   - Pick any iPhone simulator (e.g., **iPhone 16 Pro** or **iPhone Duo**) from the top toolbar and press **`⌘R`**.
   - To test Apple Watch, switch the scheme at the top left to **`PewPewWatch`**, pick an Apple Watch simulator, and press **`⌘R`** (scroll your trackpad to spin the Digital Crown!).

---

## Part 2 — Testing on Your Real iPhone & Apple Watch

You can install the app on your own iPhone right away with a free Apple ID (re-signs every 7 days), or skip straight to the paid Apple Developer Program (\$99/year) which you need for TestFlight and the App Store anyway.

1. In Xcode, click the top-level **`PewPewSpaceShootShoot`** blue project icon in the left sidebar.
2. Select the **`PewPewSpaceShootShoot`** target → **Signing & Capabilities**:
   - Check **Automatically manage signing**.
   - Click **Team → Add an Account…** and sign in with your Apple ID.
   - Change **Bundle Identifier** from `com.pewpew.spaceshootshoot` to something globally unique to you, like `com.nicweirick.pewpewspaceshootshoot`.
3. Select the **`PewPewWatch`** target → **Signing & Capabilities**:
   - Choose the same **Team**.
   - Set its **Bundle Identifier** to match the parent + `.watchkitapp`, e.g. `com.nicweirick.pewpewspaceshootshoot.watchkitapp` (and in `WatchOS/Info.plist` ensure `WKCompanionAppBundleIdentifier` matches `com.nicweirick.pewpewspaceshootshoot`).
4. Plug your iPhone into your MacBook via USB, unlock it, tap **Trust This Computer**, enable **Settings → Privacy & Security → Developer Mode** on iPhone, select your iPhone in Xcode's device menu, and press **`⌘R`**.

---

## Part 3 — Publishing Your First App to the Apple App Store

### Step 1: Join the Apple Developer Program
- Enroll at [developer.apple.com/programs](https://developer.apple.com/programs/) (**\$99/year**). Approval usually takes 24–48 hours.

### Step 2: Add App Icons (1024×1024 PNG)
- Before submitting, add a **1024×1024 PNG** icon (no transparency) to an `Assets.xcassets` → `AppIcon` set in both the iOS and watchOS targets.
- You can export [`docs/icon.svg`](docs/icon.svg) directly at 1024×1024 (in Preview, Figma, or Inkscape) for an instant crisp OLED dot-matrix icon.

### Step 3: Create the App Record in App Store Connect
1. Go to [appstoreconnect.apple.com](https://appstoreconnect.apple.com) → **My Apps → `+` → New App**.
2. Choose **iOS** (watchOS ships bundled inside the same iOS app!).
3. Enter:
   - **Name**: `Pew Pew Space Shoot Shoot`
   - **Primary Language**: English (U.S.)
   - **Bundle ID**: select your `com.nicweirick.pewpewspaceshootshoot` ID
   - **SKU**: `pewpew-001`

### Step 4: Archive & Upload from Xcode
1. In Xcode's device menu, select **Any iOS Device (arm64)**.
2. Menu bar → **Product → Archive**.
3. When the **Organizer** window opens, click **Distribute App → App Store Connect → Upload**.
4. Wait ~10–15 minutes for Apple to finish processing your build.

### Step 5: Test with Friends First via TestFlight (Recommended!)
1. In **App Store Connect → TestFlight**, your uploaded build appears under **iOS Builds**.
2. Complete the 1-question **Export Compliance** prompt (*Does your app use encryption?* → **No** — standard HTTPS/local storage only).
3. Add yourself to **Internal Testing** (instant!) or create an **External Testing** public link so iPhone & Apple Watch friends can test it before launch.

### Step 6: Fill Out Store Listing & Submit for Review
In **App Store Connect → App Store → iOS App 1.0**:
- **Screenshots**: Capture 3–5 screenshots from the iPhone Simulator (`⌘S`) and Apple Watch Simulator (`⌘S`).
- **App Privacy**: Select **"Data Not Collected"** (the game stores scores/settings 100% locally on device—no accounts, no tracking, no servers!).
- **Privacy Policy URL**: Required even for offline games—you can host a simple 1-paragraph `privacy.html` in this repo's `docs/` folder stating that no personal data is collected.
- **Age Rating**: Because the game includes optional **Space Cocktails** (Margarita, Grog, Champagne, etc.), answer **"Infrequent/Mild"** for *Alcohol, Tobacco, or Drug Use or References* → Apple will assign **12+** (very normal for retro arcade games!).
- Click **Add for Review → Submit to App Review**. First-time reviews typically take **24–48 hours**.

---

## Part 4 — Letting Android Friends Play (Without Owning an Android Phone!)

This repository includes a **full-featured Progressive Web App (PWA)** inside [`docs/`](docs/) with the exact same 10 LED channels, TRON Web Audio techno soundtrack, Space Drinks ↔ Space Units toggle, dry-humor quotes, Ship Hangar, Daily Seed, Mission Receipt, offline play, and Android vibration haptics!

### Option A (Fastest — Zero Cost, Live Today): Installable Android Web App (PWA)
Once **GitHub Pages** is enabled on this repo (Source: **`main` branch → `/docs` folder**), your game goes live at:

> **`https://nicweirick.github.io/pew-pew-space-shoot-shoot/`**

How your Android friends install it:
1. Open that link in **Chrome on Android**.
2. Tap Chrome's **"Install app"** banner (or `⋮` menu → **Add to Home screen**).
3. It installs onto their Android home screen with the dot-matrix icon, launches **full-screen without browser bars**, vibrates with Android haptics, and even works **offline**!

### How to Test Android Yourself on Your MacBook (No Android Device Needed!)
1. **Quickest (30 seconds — Chrome DevTools)**:
   - Open your live URL in Chrome on your MacBook → press `⌥⌘I` (DevTools) → click the **Toggle Device Toolbar** icon (`⇧⌘M`) → pick **Pixel 7** or **Galaxy S24** and test touch dragging, sound, and layout.
2. **Full Real Android Phone Simulator (Free on MacBook)**:
   - Install **Android Studio** (free on macOS) → **Device Manager → Create Device → Pixel 8** → launch the virtual Android phone, open Chrome inside it, and test your live PWA link (or even an Android `.apk`!).
3. **Real Android Phones in the Cloud**:
   - Have 1–2 Android friends open your GitHub Pages link and send you a screenshot—instant zero-friction beta testing!

### Option B (Later, Optional): Put It on the Google Play Store
If you later want an official **Google Play Store** listing too (one-time \$25 Google Play Console fee):
- Google officially supports **Trusted Web Activities (TWA)** via [`@bubblewrap/cli`](https://github.com/GoogleChromeLabs/bubblewrap), which wraps your exact GitHub Pages PWA URL into a signed Android App Bundle (`.aab`) in ~5 minutes—no Kotlin/Java rewrite required!
