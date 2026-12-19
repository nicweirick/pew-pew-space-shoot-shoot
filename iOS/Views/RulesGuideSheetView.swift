import SwiftUI

/// Native OLED AP-01 Operator's Manual explaining every rule, mode, LED channel,
/// boss archetype, signature mechanic, trophy system, and synth intensity setting.
public struct RulesGuideSheetView: View {
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    manualSection(
                        num: "01",
                        title: "FLIGHT CONTROLS",
                        accent: LEDChannel.red.color
                    ) {
                        manualRow("IPHONE / DUO", "Drag anywhere on the OLED screen to steer. Auto-Pew fires automatically so your thumb stays focused on weaving and chaining colors.")
                        manualRow("APPLE WATCH", "Spin the Digital Crown or drag to steer. On watchOS 11+, pinch Double Tap to trigger Chrono Slow-Mo hands-free.")
                        manualRow("THUMB BUTTONS", "⏱ CHRONO triggers 2.2s bullet-time (0.35× threat speed). ❚❚ PAUSE freezes your run anytime.")
                    }

                    manualSection(
                        num: "02",
                        title: "MODES & DIFFICULTY",
                        accent: LEDChannel.amber.color
                    ) {
                        manualRow("SOBER (1.0×)", "Balanced classic tuning with 3 Hearts. Smooth climb from Wave 1 into endless prestige.")
                        manualRow("TIPSY (1.5×)", "Faster alien marches, tighter boss volleys, and 1.5× score on every kill.")
                        manualRow("BLACKOUT (3.0×)", "Capped at 2 Max Hearts, dual-shooter volleys, aimed sniper bolts, early 65% Boss Enrage, scarcer drops, and 3.0× score payouts.")
                        manualRow("RUN MODES", "Endless (infinite waves), Daily Seed (shared daily sky), 60S Blitz (2× Star Dust sprint), and Dare Codes (shareable seeds).")
                    }

                    manualSection(
                        num: "03",
                        title: "PERSISTENT WEAPONS & PEW PEW! DROPS",
                        accent: LEDChannel.cyan.color
                    ) {
                        manualRow("WEAPON TIERS", "Collect twin capsules to lock SINGLE → TWIN PEW → TRIPLE + 6s OVERCLOCK. Persists across waves and only steps down 1 tier on unshielded hull hits.")
                        manualRow("SHIELD & HEART", "OLED Shield blocks 1 hit and protects your Weapon Tier. Hearts restore 1 life (+50 if full).")
                        manualRow("PEW PEW! DROPS", "Ultra-rare Super Overcharge and Cosmic Nova Blast clear all enemy bullets, grant a Shield, and unleash massive burst firepower.")
                    }

                    manualSection(
                        num: "04",
                        title: "10 DISPLAY-P3 OLED LED OVERDRIVES",
                        accent: LEDChannel.green.color
                    ) {
                        Text("Destroy 3 aliens of the same LED color in a row (2 with Cosmo/Platinum) to supercharge your blaster. Stray asteroids never break your chain, and Overdrive pauses during wave banners.")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.75))

                        ForEach(LEDChannel.allCases, id: \.self) { ch in
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(ch.color)
                                    .frame(width: 9, height: 9)
                                Text(ch.weaponName)
                                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text(ch.weaponDescription)
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.65))
                            }
                            .padding(.vertical, 2)
                        }
                    }

                    manualSection(
                        num: "05",
                        title: "5 SECTOR BOSS ARCHETYPES",
                        accent: LEDChannel.magenta.color
                    ) {
                        manualRow("DREADNOUGHT", "Broadside battleship with armored escorts and tight Phase 2 bursts.")
                        manualRow("PRISM SERPENT", "Fast weaving hull that blinks across the screen below 50% HP.")
                        manualRow("HIVE CARRIER", "Armored mothership that summons fresh drone escorts during combat.")
                        manualRow("SOLAR REACTOR", "Charges a telegraphed vertical Core Beam — slide clear of the lane!")
                        manualRow("APEX MONOLITH", "Cycles all 10 LED channels with spiral fans and a Phase 2 Core Beam.")
                    }

                    manualSection(
                        num: "06",
                        title: "6 SIGNATURE MECHANICS",
                        accent: LEDChannel.solar.color
                    ) {
                        manualRow("MOD DRAFT", "After non-trophy bosses (Lv 5, 15, 25…), choose 1 of 2 run upgrades: Ricochet Rails, Graze Magnet, Chain Lightning, Revenge Pulse, Tungsten Core, or Chrono Reserve.")
                        manualRow("BULLET GRAZE", "Skim close past enemy shots for +25 GRAZE sparks and bonus Overdrive charge/extension.")
                        manualRow("HACK WINGMAN", "Hover inside a Rogue Drone's dashed ring to hack it into an autonomous channel turret that absorbs 1 lethal hit.")
                        manualRow("EARTH APPROVAL", "Reach ≥95% for a Congress Supply Drop; drop ≤45% for a 10s Plan B Emergency Nova.")
                        manualRow("ON BEAT 2X!", "Kills on every 4th synth bass drop earn double points and a harmonic chord swell.")
                        manualRow("CHRONO SLOW-MO", "Slow all threats to 0.35× for 2.2s while you keep full speed (14s cooldown / 8.4s with Chrono Reserve).")
                    }

                    manualSection(
                        num: "07",
                        title: "TROPHIES, MIXES & SOUNDTRACK",
                        accent: LEDChannel.mint.color
                    ) {
                        manualRow("DRINKS / UNITS", "Every 10 levels through Lv 1000 unlocks 100 genuinely unique Space Drinks (Space Margarita to Omega Ambrosia) or Space Units (Space Silver through Oganesson to Zero-Point Core), then endless OMEGA II+ prestige forever.")
                        manualRow("PERIODIC TABLE", "Tap ⊞ TABLE (or open Bar & Hangar) to browse all 100 rewards in a Periodic Table, read each description & level, and tap ▶ REPLAY LEVEL to jump straight back in.")
                        manualRow("12 SECRET MIXES", "Equip 2 unlocked trophies in the Bar/Vault to combine perks and discover 12 hidden fusions.")
                        manualRow("MUSIC INTENSITY", "AUTO follows combat (Grid → Drive → Boss); GRID, DRIVE, BOSS, and BAR lock any synth layer across TRON GRID, OUTRUN 84, and ACID 303.")
                    }
                }
                .padding(16)
            }
            .background(Color(red: 0.05, green: 0.05, blue: 0.06).ignoresSafeArea())
            .navigationTitle("RULES & MECHANICS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("DONE") { dismiss() }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func manualSection<Content: View>(
        num: String,
        title: String,
        accent: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text(num)
                    .font(.system(size: 10.5, weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
                Text(title)
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 9) {
                content()
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(accent.opacity(0.28), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func manualRow(_ label: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
            Text(detail)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(.white.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
