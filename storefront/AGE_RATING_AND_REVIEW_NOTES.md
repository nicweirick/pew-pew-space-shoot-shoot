# Age Rating Questionnaires & App Review Notes

**Product:** Pew Pew Space Shoot Shoot  
**Studio:** Atomic Philosophy LLC  
**Platforms:** Apple App Store (iOS, iPhone Duo, watchOS) & Google Play (Android)

---

## 1. Key Rating Flag: Space Drinks Trophy Mode (and Periodic Space Units Toggle)

By default, clearing Levels 10, 20, 30, 40, 50, 60, 70, 80, 90, and 100 unlocks minimalist pixel-art **Space Drinks** trophies (*Space Margarita, Space Grog, Space Champagne, Space Manhattan, Space Cosmo, Space Old Fashioned, Space Negroni, Space Mai Tai, Space Espresso Martini, Supernova Royal*) accompanied by lighthearted dry-humor lines (e.g., *"Well done. Drink up, lick the rim, and get back out there to pew pew shoot shoot."*).

- **Why this matters for store ratings:** Both Apple and IARC treat humorous cocktail names and celebratory drinking quips—even in abstract dot-matrix pixel art with zero realistic depiction of drinking or intoxication—as **Infrequent/Mild Alcohol References**. Answering "None" risks rejection during App Review for inaccurate metadata.
- **Built-in Family / All-Ages Toggle (`Space Units`):** Players (or parents) can flip the **Trophy System** toggle at any time in **Settings (`⚙`)** or the **Bar / Vault** header to switch 100% of trophy names, icons, mixer titles, and quotes to **Space Units (Periodic Table Elements)**: *Silver (Ag), Gold (Au), Titanium (Ti), Cobalt (Co), Platinum (Pt), Iridium (Ir), Uranium (U), Plutonium (Pu), Neutronium (Nt), and Unobtainium (Ub)*.
- **Strategic Note:** Because **Space Drinks** is enabled by default and accessible in-app without age-gating, **disclose Infrequent/Mild Alcohol References honestly** on both stores. *(Note: Even if Space Units were the default, because Space Drinks remain selectable in-app, both Apple and IARC still require disclosing the highest content level present in the binary.)*

---

## 2. Apple App Store Connect — Age Rating Questionnaire

Complete **App Information → Age Rating → Edit** with these exact selections:

| Apple Questionnaire Category | Selection | Rationale |
| :--- | :--- | :--- |
| **Cartoon or Fantasy Violence** | **Infrequent/Mild** | Abstract dot-matrix OLED pixel starfighter shooting pixel aliens & asteroids. Zero blood, gore, or realistic violence. |
| **Realistic Violence** | **None** | Pure geometric LED pixel art. |
| **Prolonged Graphic or Sadistic Realistic Violence** | **None** | — |
| **Profanity or Crude Humor** | **None** | Dry-humor radio chatter and Earth News headlines contain zero profanity or crude humor. |
| **Mature/Suggestive Themes** | **None** | — |
| **Horror/Fear Themes** | **None** | — |
| **Medical/Treatment Information** | **None** | — |
| **Alcohol, Tobacco, or Drug Use or References** | **Infrequent/Mild** | Default Space Drinks trophy cabinet names 10 pixel-art cocktails (Levels 10–100) and 12 Fusion Mixer recipes with dry-humor quips. Includes an in-app **Space Units (Periodic Table)** toggle. |
| **Simulated Gambling** | **None** | Zero gambling, slots, loot boxes, or randomized real-money mechanics. |
| **Sexual Content or Nudity** | **None** | — |
| **Graphic Sexual Content and Nudity** | **None** | — |
| **Unrestricted Web Access** | **No** | Game runs completely offline; no embedded web browser. |
| **Gambling and Contests** | **No** | No real-money contests or gambling. |
| **Made for Kids** | **No** | Do **not** check "Made for Kids" (general audience arcade game with 12+ alcohol-reference disclosure). |

**Expected Apple Age Rating:** **12+** (triggered specifically by *Infrequent/Mild Alcohol, Tobacco, or Drug Use or References*; all other regions align automatically, e.g., Brazil 12+, Korea 12+).

---

## 3. Google Play Console — IARC Content Rating Questionnaire

In **App content → Content rating → Start questionnaire**, select **Game** and enter `hello@atomicphilosophy.com`:

| IARC Section / Question | Answer | Notes |
| :--- | :--- | :--- |
| **Violence** | **Yes → Fantasy/Cartoon/Abstract Violence (Mild / Infrequent)** | Pixel alien invaders explode into LED dots; no human characters, no blood/gore, no realistic weapons. |
| **Sexuality / Nudity** | **No** | — |
| **Language** | **No** | Clean dry-humor text throughout. |
| **Controlled Substances (Alcohol, Tobacco, Drugs)** | **Yes → Reference to Alcohol Only (Infrequent/Mild)** | Humorous pixel-art cocktail trophies (*Space Margarita*, *Space Negroni*, etc.) in default Space Drinks mode; no visual consumption, no intoxication, no encouragement of real-world alcohol use; alternate Periodic Table Space Units mode built in. |
| **Fear / Horror** | **No** | — |
| **Gambling / Simulated Gambling** | **No** | — |
| **User Interaction (Chat / UGC / Online Play)** | **No** | Strictly single-player offline arcade. Deterministic `PEW-XXXX` Dare Seed codes are 8-character text codes shared externally via Android's standard Share Sheet—no in-app chat, profiles, or user-generated content. |
| **Shares User Location** | **No** | — |
| **Digital Purchases (IAP)** | **No** | 100% free; Star Dust is earned purely through gameplay. |

**Expected Google Play / IARC Ratings:**
- **ESRB (North America):** **Everyone 10+ (E10+)** *(Fantasy Violence, Alcohol Reference)* — or **Teen (T)** if IARC weighs humorous cocktail references higher in that review cycle.
- **PEGI (Europe):** **PEGI 7** or **PEGI 12**
- **USK (Germany):** **USK 6** or **USK 12**
- **IARC Generic:** **7+** or **12+**

---

## 4. Ready-to-Paste Apple App Review Notes

Paste directly into **App Store Connect → App Review Information → Notes** (leave **Sign-in required** UNCHECKED):

```text
Thank you for reviewing Pew Pew Space Shoot Shoot by Atomic Philosophy LLC!

NO ACCOUNT, NO PAYWALL, NO ADS:
• Zero login, zero registration, zero in-app purchases, zero ads, and zero data collection. All game modes, ships, palettes, and trophies are playable immediately or unlockable strictly with gameplay Star Dust.

HOW TO TEST EACH PLATFORM & FEATURE:
1. iPhone (Core Gameplay & Settings):
   • Tap PLAY on the title screen. Drag anywhere with one thumb to steer (Auto-Pew fires continuously by default).
   • Shoot 3 invaders of the same LED color in a row to trigger that channel's Overdrive weapon (top-center 3-pip meter).
   • Tap the gear icon (⚙) to test independent BGM/SFX volume sliders, the live 3-genre AVAudioEngine synth switcher (TRON GRID / OUTRUN 1984 / ACID 303), Auto-Pew toggle, and the Trophy System toggle (Space Drinks ↔ Periodic Table Space Units).
   • Open the Bar/Vault & Hangar to inspect the 10 LV 10–100 trophies, the 2-Slot Fusion Mixer (Space Shaker / Cosmic Forge), 4 unlockable Pocket Hardware Display palettes, and 4 ship chassis.

2. iPhone Duo (Dual-Screen & Tabletop Pose):
   • Outer 5.4" Closed: Full-bleed one-thumb OLED gameplay.
   • Inner 7.6" Unfolded / Book Pose: Automatically splits into the 120Hz OLED arena plus the live Telemetry, Radio Chatter & Trophy Companion Pane without resetting the active wave.
   • Halfway Tabletop Pose: Automatically converts the lower half into a tactile Dot-Matrix Arcade Controller Deck (slide trackpad + PEW / PAUSE / BGM / SFX / BAR-VAULT switches) while preserving wave state.

3. Apple Watch (PewPewWatch):
   • Launch on a paired Apple Watch (or Apple Watch Simulator). Rotate the Digital Crown (or touch-drag) to steer with Taptic Engine feedback.
   • Tap "60S BLITZ · 2× ★" right on the Watch title screen to test the 60-Second Coffee Blitz mode.
   • Pause mid-run on Apple Watch and tap "CONTINUE ON IPHONE" to verify live WatchConnectivity run handoff to the paired iPhone app.

4. Cross-Platform Dare Seeds & Thermal Mission Receipt:
   • On the Title or Dare Seed prompt, enter seed code "PEW-7K2M" (or any PEW-XXXX code) to launch a deterministic run with identical wave formations and drops across devices.
   • After Game Over, view the generated Thermal Mission Receipt showing Earth Approval Rating, Earth News headline, and the shareable PEW-XXXX Dare Seed link (https://pewpewspaceshootshoot.com/?seed=PEW-7K2M).

AGE RATING NOTE:
• We declared Infrequent/Mild Alcohol References for the default "Space Drinks" pixel-art cocktail trophy names (Levels 10–100) and Cartoon/Fantasy Violence for abstract pixel arcade combat. Players can also switch all trophy labels/icons to Periodic Table "Space Units" anytime in Settings (⚙) or the Bar/Vault header.

Contact: hello@atomicphilosophy.com
```

---

## 5. Ready-to-Paste Google Play App Access / Review Notes

In **App content → App access**, select **All functionality is available without special access** (no test credentials needed). If submitting reviewer instructions in release notes or support correspondence, use:

```text
Pew Pew Space Shoot Shoot requires no sign-in, no internet connection, and has no ads or in-app purchases.
• Tap PLAY to start Endless Arcade mode, or tap 60S BLITZ for the 60-Second Coffee Blitz sprint.
• Enter Dare Seed "PEW-7K2M" to verify deterministic wave parity across Android, iOS, and Web.
• Open Settings (⚙) to test the 3-genre real-time synthesizer (TRON GRID, OUTRUN 1984, ACID 303), vibration haptics, and the Space Drinks ↔ Periodic Table Space Units trophy toggle.
```
