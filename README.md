# Pew Pew Space Shoot Shoot (iPhone Duo + Apple Watch)

A minimalist OLED dot-matrix endless arcade space shooter inspired by *Space Invaders*, *Asteroids*, and a *TRON: Legacy*–style analog techno soundtrack—built natively in **Swift 6 + SwiftUI** for **iPhone**, **iPhone Duo (iOS 27.1+)**, and **Apple Watch (watchOS)**.

## Features

- **10 Display-P3 OLED LED Channels (Waves 1–10)**:
  - **Wave 1 — Red (`CLASSIC`)**: Classic marchers & splitting asteroids → 3× chain unlocks **Red Rapid**.
  - **Wave 2 — Amber (`ARMORED`)**: Multi-hit armored blocks & heavy bars → 3× chain unlocks **Amber Pierce**.
  - **Wave 3 — Cyan (`WEAVERS`)**: Weaving diamond invaders & angled twin fire → 3× chain unlocks **Cyan Spread**.
  - **Wave 4 — Green (`RICOCHET`)**: Agile flankers & wall-bouncing orbs → 3× chain unlocks **Green Seek** (homing bolts).
  - **Wave 5 — Magenta (`PHASE`) + Sector Boss**: Blinking phase-shifters & Mega-Bosses every 5 waves → 3× chain unlocks **Hyper Beam**.
  - **Wave 6 — Solar (`BURSTER`)**: Tri-burst star invaders → 3× chain unlocks **Solar Nova** (explosive splash blasts).
  - **Wave 7 — Mint (`CRYO`)**: Gliding frost drifters → 3× chain unlocks **Mint Freeze** (slows enemies & enemy fire).
  - **Wave 8 — Indigo (`WARP`)**: Warping dual-bounce flankers → 3× chain unlocks **Indigo Wave** (wide piercing sweepers).
  - **Wave 9 — Volt (`SPARK`)**: High-velocity spark raiders → 3× chain unlocks **Volt Chain** (lightning arc to nearby targets).
  - **Wave 10 — Rose (`APEX`) + LV 10 Boss**: Elite apex command invaders → 3× chain unlocks **Rose Prism** (5-way cosmic barrage).
- **Endless Mode + Switchable Trophy System (`Space Drinks` ↔ `Space Units`)**:
  - Clear every 10th level (LV 10–100) to unlock 10 unique dot-matrix trophies with `+500` bonus points, full heart refill, custom **dry-humor celebration encouragements** (e.g., *"Well done. Drink up, lick the rim, and get back out there to pew pew shoot shoot."*), and persistent collection tracking.
  - **Space Drinks (Space Bar)**: **Space Margarita**, **Space Grog**, **Space Champagne**, **Space Manhattan**, **Space Cosmo**, **Space Old Fashioned**, **Space Negroni**, **Space Mai Tai**, **Space Espresso Martini**, and **Supernova Royal** (LV 100).
  - **Space Units (Element Vault — Periodic Table & Beyond)**: Flip the Trophy System toggle in **Settings (`⚙`)** or the **Bar/Vault** header anytime—sharing all LV 10–100 progress & perks seamlessly—to collect **Silver (`Ag·47`)**, **Gold (`Au·79`)**, **Titanium (`Ti·22`)**, **Cobalt (`Co·27`)**, **Platinum (`Pt·78`)**, **Iridium (`Ir·77`)**, **Uranium (`U·92`)**, **Plutonium (`Pu·94`)**, **Neutronium (`Nt·126`)**, and **Unobtainium (`Ub·∞`)**.
  - Past Level 100 (LV 110+), endless **Prestige Pours** / **Pure Isotopes** cycle the tiers and increment each trophy's `×N` count.
- **Native Real-Time TRON Techno Synthesizer (`AVAudioEngine`)**:
  - Zero external audio files. Synthesizes a C-minor rolling 16th-note Moog bassline, four-on-the-floor kick, electro snare/hats, detuned dark pads, and *Derezzed*-style lead synth with stereo dotted-8th delay—adapting dynamically to Title, Playing, Overdrive, Boss, Pause, and Trophy Celebration states.
- **Optimized for iPhone Duo (`iOS 27.1`)**:
  - **Outer 5.4" Display (Folded)**: Edge-to-edge rounded OLED arcade playfield with one-thumb steering and compact pill controls.
  - **Inner 7.6" Display (Unfolded) & Book Pose**: Uses `ArrangementView(.split)` to place the 120Hz OLED arcade arena beside a live **Telemetry, Color-Chain & Space Bar / Element Vault Companion Pane**, snapping cleanly around the fold crease.
  - **Tabletop Pose (Partially Folded Horizontally)**: Reads `GeometryProxy.reservedRegions(kind: .division)` to turn the lower half into a **Tactile Dot-Matrix Arcade Controller Deck** (slide trackpad + `PEW` / `PAUSE` / `BGM` / `SFX` / `BAR` or `VAULT` switches) while the top half displays pure unobstructed gameplay.
  - **Seamless State Continuity**: Folding or unfolding mid-wave preserves ship position, bullets, boss HP, active Overdrive, and techno beat without resetting.
- **Immersion & Progression (Phone Command Cockpit + Watch Micro-Arcade)**:
  - **Playable Space Bar / Element Vault Perks**: Tap any unlocked trophy (LV 10–100) to equip it as your Pre-Flight Drink / Unit (`OVERDRIVE +2.5S`, `POWERUP MAGNET`, `SCORE +25%`, `BOSS BREAKER`, `2× COLOR CHAIN`, `OLED SHIELD`, `CRYO SLOW`, `TWIN LASER START`, `TURBO THRUST`, `ROYAL OVERDRIVE`), scaling with Prestige tiers (`×2+`) and synced automatically to Apple Watch.
  - **Beat-Synced TRON OLED & Haptic Textures**: The dot-matrix grid and center radar ring pulse live to the 124–132 BPM synth clock, paired with distinct iOS haptics for Overdrive lasers, boss charges, shield breaks, and fizzy trophy celebrations.
  - **Cosmic Sector Events (Phone/Web)**: Every 3rd non-boss wave triggers **Blackout Sector** (pulsing ship radar spotlight), **Asteroid Belt** (`2×` Star Dust meteor storm), or **Prism Surge** (all 10 LED channels mixed together).
  - **Deadpan Dot-Matrix Radio Chatter**: Live 1-line `CONTROL` / `BARTENDER` / `LAB` transmissions during waves, bosses, hits, and milestones—streamed into the unfolded iPhone Duo Companion Pane.
  - **Unlockable Ship Chassis, Daily Seed & Shareable Mission Receipt**: Earn Star Dust (with `+25%` bonus dust on Apple Watch Scout Runs) to unlock 4 dot-matrix ships (**Classic Delta**, **Twin Interceptor**, **Light-Wing**, **Retro Saucer**), play today's shared **Daily Seed**, hand off a live Watch run to iPhone with 1 tap (`CONTINUE ON IPHONE`), and share a minimalist dot-matrix **Mission Receipt** after Game Over.
- **Persistent Settings Menu (iPhone Duo & Apple Watch)**:
  - Dedicated settings sheet (`⚙`) with independent **Music (BGM)** and **SFX** toggles + live volume sliders, **Auto-Pew** fire toggle, **Steering / Digital Crown Sensitivity** (`0.7×–1.8×`), **Haptics** toggle, **Trophy System (`Space Drinks` ↔ `Space Units`)** switcher, **OLED Dot-Matrix Grid** & **Screen Shake** visual toggles, **Mission Briefing Intro** toggle, and a confirmed **Reset Progress** action.
- **5 Signature Differentiators (iOS, Apple Watch & Android PWA)**:
  - **Space Shaker / Cosmic Forge (2-Slot Trophy Fusion Mixer)**: Equip up to **2 unlocked trophies** (`MIX 1` + `MIX 2`) to stack both flight perks simultaneously and discover **12 named secret recipes** (with unique Space Drink & Space Unit alloy names + dry-humor tasting notes).
  - **Live "Earth Approval Rating" & Deadpan News Ticker**: Starts at `78%` and shifts live as you clear waves flawlessly (`+7%`), defeat bosses (`+8%`), earn trophies (`+10%`), grab ultra-rare **`PEW PEW!`** special drops (`+5%`), or dent the hull (`-7%`)—complete with `EARTH NEWS` bulletins and a headline printed on your **Thermal Mission Receipt**.
  - **Cross-Platform "Dare a Friend" Seed Codes (`PEW-XXXX`)**: Every run generates a deterministic seed code printed on your Mission Receipt alongside a direct playable link (`https://nicweirick.github.io/pew-pew-space-shoot-shoot/?seed=PEW-XXXX`) so iPhone and Android friends face the exact same waves, asteroids, and drops.
  - **4 Unlockable "Pocket Hardware" Display Modes**: Spend Star Dust to transform the entire display between **Midnight OLED** (Free), **1982 Amber CRT** (`180 ★`, warm phosphor + CRT scanlines), **Dot-Matrix LCD** (`260 ★`, olive handheld matrix), and **Stark Glyph** (`360 ★`, monochrome white + crimson).
  - **3 Live Playable Synth Genres + 60-Second "Coffee Blitz"**: Switch the real-time synthesizer on the fly between **`TRON GRID`** (124 BPM), **`OUTRUN 1984`** (116 BPM), and **`ACID 303`** (134 BPM); plus a high-octane **60-Second Coffee Blitz** mode (`2× Star Dust`, 1-tap launch on Apple Watch, iPhone & Web).
- **Android & Web Playable PWA (`docs/`)**:
  - Live zero-install Progressive Web App at `https://nicweirick.github.io/pew-pew-space-shoot-shoot/` with offline Service Worker caching, Android vibration haptics, full 5-pillar parity, and `?seed=PEW-XXXX` deep-link support.
- **Apple Watch Companion App (`watchOS`)**:
  - **Digital Crown Steering** (`digitalCrownRotation` continuous) + touch-drag fallback.
  - **1-Tap `60S BLITZ · 2× ★` Mode** right on the Title and Game Over screens for coffee-line arcade sprints.
  - **Taptic Engine Haptics** for chain pips, Overdrive activation, shield breaks, damage, and trophy unlocks.
  - **WatchConnectivity Sync + Live Handoff**: Syncs Best Score, trophies, Star Dust, equipped fusion mix, display palette, and ship skin—plus 1-tap `CONTINUE ON IPHONE` when paused.

## Running in Xcode 27.1

1. Open `PewPewSpaceShootShoot.xcodeproj` in **Xcode 27.1** (or regenerate anytime with `xcodegen generate` using `project.yml`).
2. Select your Apple Developer Team under **Signing & Capabilities** for both `PewPewSpaceShootShoot` and `PewPewWatch`.
3. **Test on iPhone Duo**:
   - Choose the **iPhone Duo (iOS 27.1)** simulator destination and press `⌘R`.
   - Use Xcode Device Hub controls to test **Closed (5.4" outer)**, **Open (7.6" inner)**, **Book Pose**, **Tabletop Pose** (watch the bottom Arcade Deck appear!), and **Split View** mid-game.
4. **Test on Apple Watch**:
   - Switch scheme to **PewPewWatch**, select a paired **Apple Watch Simulator**, and press `⌘R`.
   - Scroll the simulator's **Digital Crown** (mouse wheel / trackpad scroll) to steer your ship!

## Project Layout

- `Shared/` — Shared Swift 6 models (`LEDChannel`, `SpaceCocktail`, `ImmersionModels`, `DotMatrixGlyphs`, `GameEntities`), `GameEngine`, `GameSettings`, `PersistenceStore`, `WatchSyncManager`, and 120Hz `DotMatrixGameCanvas` compiled into both iOS and watchOS targets.
- `iOS/` — `DuoRootView` (`ArrangementView` + `reservedRegions`), `CompanionDeckView`, `SpaceBarSheetView` (Bar & Ship Hangar), `MissionReceiptSheetView`, `SettingsSheetView`, `TronSynthAudioEngine`, and `HapticsManager`.
- `WatchOS/` — `WatchGameView` (Digital Crown + Taptic Engine haptics + iPhone Handoff), `WatchSpaceBarView`, and `WatchSettingsView`.
