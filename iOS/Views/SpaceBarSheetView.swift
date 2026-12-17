import SwiftUI

/// Playable Space Bar / Element Vault & Ship Hangar modal for iPhone & iPhone Duo.
/// Tap any unlocked Space Cocktail or Space Unit to equip its Pre-Flight Perk,
/// toggle between Space Drinks and Space Units on the fly, and unlock minimalist dot-matrix Ship Chassis.
public struct SpaceBarSheetView: View {
    public let store: PersistenceStore
    @Bindable public var settings: GameSettings
    @Environment(\.dismiss) private var dismiss

    public init(store: PersistenceStore, settings: GameSettings = GameSettings()) {
        self.store = store
        self.settings = settings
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

                    // Pilot Inventory Strip
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(system.preFlightLabel)
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.5))
                            if let equipped = store.equippedCocktail {
                                Text("\(equipped.displayShortName(for: system)) · \(equipped.perkTitle)")
                                    .font(.system(.caption, design: .monospaced).weight(.bold))
                                    .foregroundStyle(equipped.liquidColor)
                            } else {
                                Text("NONE EQUIPPED (TAP UNLOCKED \(system.singularNoun))")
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
                        }
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
                    )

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

                    // Space Bar / Element Vault Cabinet (Tap unlocked trophy to equip Pre-Flight Perk!)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(system.cabinetTitle) · TAP UNLOCKED \(system.singularNoun) TO EQUIP")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(.white.opacity(0.6))

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(SpaceCocktail.menu) { drink in
                                let count = store.count(for: drink)
                                let unlocked = count > 0
                                let equipped = store.equippedCocktailID == drink.id
                                Button {
                                    if unlocked { store.equipCocktail(drink) }
                                } label: {
                                    VStack(spacing: 6) {
                                        HStack {
                                            if equipped {
                                                Text("ACTIVE")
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

                                        Text(unlocked ? drink.displayShortName(for: system) : "LEVEL \(drink.milestone)")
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
    }
}
