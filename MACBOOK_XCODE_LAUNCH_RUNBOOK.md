# MacBook Xcode Launch Runbook — **Pew Pew Space Shoot Shoot**

**Studio:** Atomic Philosophy LLC  
**iOS Bundle ID:** `com.atomicphilosophy.pewpew`  
**watchOS Bundle ID:** `com.atomicphilosophy.pewpew.watchkitapp`  
**Version / Build:** `1.0.0` (`1`)  
**Export Compliance:** Pre-configured (`ITSAppUsesNonExemptEncryption = false` on both targets)

This runbook walks you step by step from a fresh MacBook all the way to playing on your real iPhone & Apple Watch, inviting friends via **TestFlight**, and submitting **v1.0.0** to **App Store Review**.

---

## Step 1 — Install Xcode, Homebrew, and `xcodegen`

1. **Install Xcode** from the **Mac App Store** (free; ~10–15 GB).
   - Open Xcode once after installation so it finishes installing platform components.
   - When prompted for SDK platforms, make sure **iOS** and **watchOS** are checked (or open **Xcode → Settings → Components** to add **watchOS**).
2. Open **Terminal** (`⌘ Space` → type `Terminal` → Enter) and install Apple's command-line tools if prompted:
   ```bash
   xcode-select --install
   ```
3. **Install Homebrew** (skip if `brew --version` already works):
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
   - On Apple Silicon Macs (M1/M2/M3/M4), follow the 2-line `echo ... >> ~/.zprofile` command printed at the end of the Homebrew installer so `brew` is on your `PATH`.
4. **Install `xcodegen`**:
   ```bash
   brew install xcodegen
   ```

---

## Step 2 — Clone the Repo & Generate the Xcode Project

Run these commands in Terminal:

```bash
git clone https://github.com/nicweirick/pew-pew-space-shoot-shoot.git
cd pew-pew-space-shoot-shoot
xcodegen generate
open PewPewSpaceShootShoot.xcodeproj
```

> **Quick Icon Check (Before Archiving):**  
> Both asset catalogs are pre-wired for Xcode's universal single-size `1024×1024` icon slot (`app-icon-1024.png`):
> - `iOS/Assets.xcassets/AppIcon.appiconset/app-icon-1024.png`
> - `WatchOS/Assets.xcassets/AppIcon.appiconset/app-icon-1024.png`
>
> Confirm the icon renders cleanly in Xcode's **Assets** view (no yellow warning triangle and **no alpha/transparency** — opaque 1024×1024 PNG only).

---

## Step 3 — Configure Signing for **Atomic Philosophy LLC** (Both Targets!)

You must select your team on **BOTH** the iOS target and the watchOS target so Xcode can sign the embedded Watch app automatically:

1. In Xcode, open **Xcode → Settings → Accounts** (`⌘,`):
   - Click **`+` → Apple ID** and sign in with your **Atomic Philosophy LLC** Apple Developer account.
2. In the left Project Navigator, click the top blue **`PewPewSpaceShootShoot`** project icon.
3. Select the **`PewPewSpaceShootShoot`** target (under **TARGETS**) → open the **Signing & Capabilities** tab:
   - Check **Automatically manage signing**.
   - Set **Team** to **Atomic Philosophy LLC**.
   - Verify **Bundle Identifier** is `com.atomicphilosophy.pewpew`.
4. Now select the **`PewPewWatch`** target (under **TARGETS**) → open the **Signing & Capabilities** tab:
   - Check **Automatically manage signing**.
   - Set **Team** to **Atomic Philosophy LLC**.
   - Verify **Bundle Identifier** is `com.atomicphilosophy.pewpew.watchkitapp`.

> **Tip:** Both targets read their version (`1.0.0`) and build (`1`) from shared project settings (`MARKETING_VERSION` and `CURRENT_PROJECT_VERSION`), so iOS and watchOS never drift out of sync.

---

## Step 4 — Run on Your Physical iPhone & Paired Apple Watch

### 4A. Enable Developer Mode (One-Time Setup)
- **On iPhone:** Connect your iPhone to your MacBook via USB → unlock iPhone → tap **Trust This Computer** → open **Settings → Privacy & Security → Developer Mode** → toggle **ON** → restart iPhone when prompted and confirm **Turn On**.
- **On Apple Watch** (must be paired to that iPhone and unlocked on your wrist): On your Watch, open **Settings → Privacy & Security → Developer Mode** → toggle **ON** → restart Watch when prompted.
- In Xcode, open **Window → Devices and Simulators** (`⇧⌘2`) and wait until both your iPhone and paired Apple Watch show a green/ready status (no "Preparing debugger support" spinner).

### 4B. Launch the App
1. **iPhone:** In Xcode's top toolbar, select the **`PewPewSpaceShootShoot`** scheme and choose **your iPhone** as the destination → press **`⌘R`**.
   - Installing the iOS app also installs the companion Apple Watch app automatically (check the **Watch** app on your iPhone if it doesn't appear on your wrist within ~30 seconds).
2. **Apple Watch (Direct Debug):** Switch the top-left scheme to **`PewPewWatch`**, choose **your Apple Watch** as the destination, and press **`⌘R`**.
   - Spin the Digital Crown to steer, pause mid-wave, and tap **CONTINUE ON IPHONE** to test live Watch → iPhone Run Handoff!

---

## Step 5 — Create the App Record in App Store Connect

Before uploading your first Archive, register the app in **App Store Connect**:

1. Sign in to [appstoreconnect.apple.com](https://appstoreconnect.apple.com) under **Atomic Philosophy LLC**.
2. Go to **My Apps → `+` → New App**.
3. Fill in:
   - **Platforms:** check **iOS** *(the watchOS app ships bundled inside the iOS archive — do not create a separate app!)*
   - **Name:** `Pew Pew Space Shoot Shoot`
   - **Primary Language:** `English (U.S.)`
   - **Bundle ID:** select `com.atomicphilosophy.pewpew`  
     *(If it doesn't appear in the dropdown yet, open [developer.apple.com/account/resources/identifiers](https://developer.apple.com/account/resources/identifiers/list) → `+` → App IDs → App → register `com.atomicphilosophy.pewpew` and `com.atomicphilosophy.pewpew.watchkitapp`, or run one successful Xcode build with Automatic Signing first so Xcode registers them for you.)*
   - **SKU:** `pewpew-ios-001`
   - **User Access:** `Full Access`
4. Click **Create**.

### Recommended Metadata Defaults (App Store Tab → `1.0.0`)
- **Primary Category:** Games → **Arcade** *(matches `LSApplicationCategoryType = public.app-category.arcade-games`)*
- **App Privacy:** Choose **No, we do not collect data from this app** *(all scores, settings, and trophies stay 100% local on device + local WatchConnectivity)*.
- **Privacy Policy URL:** Paste your hosted Atomic Philosophy privacy policy URL (required by Apple even for zero-data offline games).
- **Age Rating:** Select **Infrequent/Mild** for *Alcohol, Tobacco, or Drug Use or References* (due to the optional **Space Cocktails** trophy theme alongside **Space Units**) → Apple assigns **12+**.

---

## Step 6 — Archive & Distribute to TestFlight & App Store Review

### 6A. Build & Upload the Archive
1. In Xcode's top toolbar:
   - Scheme: **`PewPewSpaceShootShoot`** (NOT `PewPewWatch` — archiving the iOS app automatically embeds `PewPewWatch`!).
   - Destination: **`Any iOS Device (arm64)`** (must not be a simulator).
2. Menu bar → **Product → Archive**.
3. Wait for the build to succeed. The **Organizer** window opens automatically with your new archive (`1.0.0 (1)`).
4. Click **Distribute App** → choose **App Store Connect** → click **Distribute** (Xcode handles signing, symbols, and validation automatically).
5. Wait **5–15 minutes** for Apple to finish processing the build. You will receive an email when Build `1` is ready in TestFlight.
   - Because `ITSAppUsesNonExemptEncryption` is already set to `false` in both `iOS/Info.plist` and `WatchOS/Info.plist`, TestFlight skips the recurring export-compliance prompt automatically!

### 6B. Add Friends to TestFlight
1. Open [appstoreconnect.apple.com](https://appstoreconnect.apple.com) → **My Apps → Pew Pew Space Shoot Shoot → TestFlight**.
2. **Test Yourself Instantly (Internal Testing):**
   - Click **`+`** next to **Internal Testing** → create a group (e.g., `Founders`) → add your Apple ID. Builds are available in the **TestFlight** iOS app immediately with zero Apple review!
3. **Invite Friends (External Testing — up to 10,000 testers):**
   - Click **`+`** next to **External Testing** → create a group (e.g., `Friends & Beta Pilots`).
   - Add your `1.0.0 (1)` build and fill in a short **What to Test** note (e.g., *"Play a few waves on iPhone & Apple Watch, try 60s Blitz and Daily Seed, and check TRON synth audio!"*).
   - Under **Test Information**, add your contact email (for Beta App Review).
   - Submit for **Beta App Review** (typically approved in 12–24 hours for the first build of a version).
   - Once approved, either click **`+` next to Testers** to invite friends by email **OR** toggle **Enable Public Link** and text them the TestFlight invite link! Friends install Apple's free **TestFlight** app and get both the iPhone and Apple Watch builds in one tap.

### 6C. Submit for Public App Store Review
1. Once TestFlight feels rock-solid, open the **Distribution / App Store** tab → **iOS App 1.0.0**.
2. Upload your iPhone (6.9" / 6.7") and Apple Watch screenshots (you can capture crisp screenshots in Simulator via `⌘S`).
3. Under **Build**, click **`+`** and attach your verified TestFlight build (`1.0.0 (1)`).
4. Complete the promotional text, description, keywords, support URL, and copyright (`© 2026 Atomic Philosophy LLC`).
5. Click **Add for Review → Submit to App Review**. First-time reviews usually complete in **24–48 hours**.

> **Uploading Build 2, 3, etc. Later:**  
> Update `CURRENT_PROJECT_VERSION: "2"` in `project.yml` → run `xcodegen generate` → **Product → Archive → Distribute App**. Both iOS and watchOS automatically increment together.

---

## Step 7 — Quick Troubleshooting (Top 5 First-Time Xcode Issues)

| # | Symptom / Error Message | Root Cause | 30-Second Fix |
|---|-------------------------|------------|---------------|
| 1 | **`Failed to register bundle identifier`** or **`No profiles for 'com.atomicphilosophy.pewpew'`** | Signing Team isn't selected on both targets, or Xcode isn't logged into the paid Developer account. | Open **Xcode → Settings → Accounts** to confirm your Atomic Philosophy LLC account is signed in, then select **Atomic Philosophy LLC** under **Signing & Capabilities** on **BOTH** `PewPewSpaceShootShoot` and `PewPewWatch`. |
| 2 | **Archive creates a "Generic Xcode Archive" (no "Distribute App" button)** | Wrong scheme selected (`PewPewWatch` instead of `PewPewSpaceShootShoot`) or Watch target has `SKIP_INSTALL = NO`. | Switch the top-left scheme to **`PewPewSpaceShootShoot`** and destination to **`Any iOS Device (arm64)`**, then re-run `xcodegen generate` (which enforces `SKIP_INSTALL: YES` on `PewPewWatch`) and archive again. |
| 3 | **`ITMS-90381` / `ITMS-90473`: Watch companion bundle ID or version mismatch** | `WKCompanionAppBundleIdentifier` doesn't match the iOS bundle ID, or iOS & Watch build numbers diverged. | Verify `project.yml` sets `PRODUCT_BUNDLE_IDENTIFIER: com.atomicphilosophy.pewpew` (iOS), `com.atomicphilosophy.pewpew.watchkitapp` (watchOS), and `WKCompanionAppBundleIdentifier: com.atomicphilosophy.pewpew`, then run `xcodegen generate`. |
| 4 | **Apple Watch doesn't show up in Xcode's device picker (or says "Unavailable")** | Developer Mode is off on Watch, Watch is locked, or Mac & iPhone aren't on the same Wi-Fi/USB tether. | Unlock both iPhone and Apple Watch, enable **Developer Mode** on **both** devices, connect iPhone via USB, and open **Window → Devices and Simulators** (`⇧⌘2`) for 60 seconds while Xcode pairs symbols. |
| 5 | **`Missing App Icon` / `Invalid Icon (Alpha Channel)` during Validate/Upload** | `app-icon-1024.png` is missing from one of the two `AppIcon.appiconset` folders or was exported with transparency. | Place an **opaque** (no alpha channel) `1024×1024` PNG named `app-icon-1024.png` in **both** `iOS/Assets.xcassets/AppIcon.appiconset/` and `WatchOS/Assets.xcassets/AppIcon.appiconset/`. In macOS **Preview**, you can strip alpha via **File → Export → PNG → uncheck Alpha**. |
