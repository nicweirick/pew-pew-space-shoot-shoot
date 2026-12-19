import SwiftUI

/// Playable Space Bar / Element Vault & Ship Hangar modal for iPhone & iPhone Duo.
/// Tap any unlocked Space Cocktail or Space Unit to equip its Pre-Flight Perk,
/// toggle between Space Drinks and Space Units on the fly, and unlock minimalist dot-matrix Ship Chassis.
public struct SpaceBarSheetView: View {
    public let store: PersistenceStore
    @Bindable public var settings: GameSettings
    public var onStartDare: ((String) -> Void)?
    public var onReplayLevel: ((Int) -> Void)?
    @Environment(\.dismiss) private var dismiss
    @State private var dareInput: String = ""
    @State private var showPeriodicTable: Bool = false

    public init(
        store: PersistenceStore,
        settings: GameSettings = GameSettings(),
        onStartDare: ((String) -> Void)? = nil,
        onReplayLevel: ((Int) -> Void)? = nil
    ) {
        self.store = store
        self.settings = settings
        self.onStartDare = onStartDare
        self.onReplayLevel = onReplayLevel
    }

    private var system: TrophySystem { settings.trophySystem }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Quick Trophy Theme Switcher (Space Drinks <-> Space Units)
                    Picker("Trophy System", selection: $settings.trophySystem) {
                        ForEach(TrophySystem.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    // 100-Cell Periodic Reward Table Launcher (Inspect + Direct Level Replay!)
                    Button {
                        showPeriodicTable = true
                    } label: {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("⊞ PERIODIC REWARD TABLE")
                                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(LEDChannel.green.color)
                                Text("Inspect all 100 rewards (Lv 10–1000) & replay levels")
                                    .font(.system(size: 9.5, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.65))
                                    .lineLimit(1)
                            }
                            Spacer()
                            Text("\(store.totalUniqueMilestonesEarned)/100")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(LEDChannel.green.color)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(LEDChannel.green.color.opacity(0.18)))
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(LEDChannel.green.color.opacity(0.10))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(LEDChannel.green.color.opacity(0.45), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)

                    // Pilot Inventory & 2-Slot Fusion Mixer Strip
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(store.activeFusion != nil ? (system == .elements ? "COSMIC FORGE ALLOY" : "SPACE SHAKER FUSION") : system.preFlightLabel)
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.5))
                                if let fusion = store.activeFusion {
                                    Text(fusion.displayName(for: system))
                                        .font(.system(.caption, design: .monospaced).weight(.bold))
                                        .foregroundStyle(LEDChannel.magenta.color)
                                    Text(fusion.quip)
                                        .font(.system(size: 9.5, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.75))
                                } else if let equipped = store.equippedCocktail {
                                    Text("\(equipped.displayShortName(for: system)) · \(equipped.perkTitle)")
                                        .font(.system(.caption, design: .monospaced).weight(.bold))
                                        .foregroundStyle(equipped.liquidColor)
                                    Text("TAP A 2ND \(system.singularNoun) TO MIX!")
                                        .font(.system(size: 9, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.5))
                                } else {
                                    Text("TAP UP TO 2 UNLOCKED \(system.pluralNoun) TO MIX")
                                        .font(.system(.caption2, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text("STAR DUST")
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.5))
                                Text("\(store.starDust) ★")
                                    .font(.system(.caption, design: .monospaced).weight(.bold))
                                    .foregroundStyle(LEDChannel.amber.color)
                                Text("MIXES \(store.discoveredFusions.count)/\(TrophyFusion.secretRecipes.count)")
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.5))
                            }
                        }
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(store.activeFusion != nil ? LEDChannel.magenta.color.opacity(0.6) : Color.white.opacity(0.1), lineWidth: 1)
                    )

                    // Cross-Platform Dare Seed Launcher (iPhone <-> Android)
                    if let onStartDare {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("DARE A FRIEND · CROSS-PLATFORM SEED")
                                .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                .foregroundStyle(.white.opacity(0.6))
                            HStack(spacing: 8) {
                                TextField("PEW-7K2M", text: $dareInput)
                                    .font(.system(.caption, design: .monospaced).weight(.bold))
                                    .textInputAutocapitalization(.characters)
                                    .autocorrectionDisabled()
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 9)
                                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.08)))
                                Button("PLAY SEED") {
                                    let code = DareSeedHelper.normalize(dareInput.isEmpty ? DareSeedHelper.randomCode() : dareInput)
                                    dismiss()
                                    onStartDare(code)
                                }
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(LEDChannel.amber.color))
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Unlockable Pocket Hardware Display Modes (4 Palettes via Star Dust!)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("POCKET HARDWARE DISPLAY MODES")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(.white.opacity(0.6))

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(DisplayPalette.allCases) { pal in
                                let unlocked = store.isUnlocked(pal)
                                let selected = store.selectedPalette == pal
                                Button {
                                    if unlocked { store.selectPalette(pal) }
                                } label: {
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(pal.previewColor)
                                            .frame(width: 10, height: 10)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(pal.name)
                                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                                .foregroundStyle(unlocked ? .white : .white.opacity(0.35))
                                                .lineLimit(1)
                                            Text(selected ? "ACTIVE" : (unlocked ? pal.subtitle : "\(pal.dustCost) ★ DUST"))
                                                .font(.system(size: 8.5, design: .monospaced))
                                                .foregroundStyle(selected ? pal.previewColor : .white.opacity(0.45))
                                                .lineLimit(1)
                                        }
                                        Spacer()
                                    }
                                    .padding(10)
                                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(pal.backgroundColor))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .strokeBorder(selected ? pal.previewColor : Color.white.opacity(0.1), lineWidth: selected ? 1.6 : 1)
                                    )
                                }
                                .buttonStyle(.plain)
                                .disabled(!unlocked)
                            }
                        }
                    }

                    // Ship Hangar (4 Unlockable Dot-Matrix Silhouettes)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("SHIP HANGAR · DOT-MATRIX CHASSIS")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(.white.opacity(0.6))

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(ShipSkin.allCases) { skin in
                                let unlocked = store.isUnlocked(skin)
                                let selected = store.selectedShipSkin == skin
                                Button {
                                    if unlocked { store.selectShipSkin(skin) }
                                } label: {
                                    VStack(spacing: 8) {
                                        DotMatrixShipIcon(
                                            skin: skin,
                                            unlocked: unlocked,
                                            accent: selected ? LEDChannel.cyan.color : LEDChannel.red.color,
                                            size: 42
                                        )
                                        Text(skin.name)
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .foregroundStyle(unlocked ? .white : .white.opacity(0.35))
                                            .lineLimit(1)
                                        Text(selected ? "ACTIVE" : (unlocked ? "TAP TO FLY" : skin.unlockRequirement))
                                            .font(.system(size: 9, design: .monospaced))
                                            .foregroundStyle(selected ? LEDChannel.cyan.color : .white.opacity(unlocked ? 0.55 : 0.3))
                                            .multilineTextAlignment(.center)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .strokeBorder(selected ? LEDChannel.cyan.color.opacity(0.85) : Color.white.opacity(0.09), lineWidth: selected ? 1.5 : 1)
                                    )
                                }
                                .buttonStyle(.plain)
                                .disabled(!unlocked)
                            }
                        }
                    }

                    // Space Bar / Element Vault Cabinet (Tap up to 2 unlocked trophies to MIX!)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(system.cabinetTitle) · TAP UP TO 2 TO MIX")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(.white.opacity(0.6))

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(SpaceCocktail.menu) { drink in
                                let count = store.count(for: drink)
                                let unlocked = count > 0
                                let isSlot1 = store.equippedCocktailID == drink.id
                                let isSlot2 = store.secondaryCocktailID == drink.id
                                let equipped = isSlot1 || isSlot2
                                let highestWave = drink.highestUnlockedWave(forCount: count)
                                Button {
                                    if unlocked { store.equipCocktail(drink) }
                                } label: {
                                    VStack(spacing: 6) {
                                        HStack {
                                            if equipped {
                                                Text(isSlot1 ? "MIX 1" : "MIX 2")
                                                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                                    .foregroundStyle(.black)
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(Capsule().fill(drink.liquidColor))
                                            } else if system == .elements {
                                                Text(drink.spaceUnit.badge)
                                                    .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                                                    .foregroundStyle(.white.opacity(unlocked ? 0.65 : 0.25))
                                            }
                                            Spacer()
                                            if unlocked {
                                                Text("×\(count)")
                                                    .font(.system(size: 9.5, design: .monospaced))
                                                    .foregroundStyle(.white.opacity(0.55))
                                            }
                                        }

                                        DotMatrixCocktailIcon(cocktail: drink, unlocked: unlocked, trophySystem: system, size: 52)

                                        Text(unlocked ? drink.tieredShortName(forWave: highestWave, system: system) : "LEVEL \(drink.milestone)")
                                            .font(.system(.caption2, design: .monospaced).weight(.bold))
                                            .foregroundStyle(unlocked ? drink.liquidColor : .white.opacity(0.4))
                                            .multilineTextAlignment(.center)

                                        Text(unlocked ? drink.perkTitle : "LOCKED")
                                            .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                            .foregroundStyle(.white.opacity(unlocked ? 0.85 : 0.25))
                                            .multilineTextAlignment(.center)

                                        if unlocked {
                                            Text(drink.perkDetail)
                                                .font(.system(size: 8.5, design: .monospaced))
                                                .foregroundStyle(.white.opacity(0.48))
                                                .multilineTextAlignment(.center)
                                                .lineLimit(2)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .strokeBorder(
                                                equipped ? drink.liquidColor : (unlocked ? drink.liquidColor.opacity(0.35) : Color.white.opacity(0.08)),
                                                lineWidth: equipped ? 1.8 : 1
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                                .disabled(!unlocked)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(red: 0.04, green: 0.04, blue: 0.04).ignoresSafeArea())
            .navigationTitle(system.hangarSheetTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("DONE") { dismiss() }
                        .font(.system(.caption, design: .monospaced).weight(.bold))
                }
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showPeriodicTable) {
            PeriodicRewardTableView(store: store, settings: settings) { wave in
                dismiss()
                onReplayLevel?(wave)
            }
        }
    }
}
