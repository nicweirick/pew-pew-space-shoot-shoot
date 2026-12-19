import SwiftUI

/// Secondary companion pane shown beside the OLED arcade canvas on the iPhone Duo's
/// 7.6-inch unfolded display & Book Pose, and transformed into a tactile Arcade Trackpad
/// Controller Deck when the iPhone Duo is partially folded in Tabletop Pose.
public struct CompanionDeckView: View {
    public let engine: GameEngine
    @Bindable public var settings: GameSettings
    public let isTabletopController: Bool
    public let onOpenBar: () -> Void
    public let onOpenSettings: () -> Void
    public let onStartDaily: () -> Void
    public let onOpenReceipt: () -> Void

    @State private var lastTrackpadPoint: CGPoint?

    public init(
        engine: GameEngine,
        settings: GameSettings,
        isTabletopController: Bool,
        onOpenBar: @escaping () -> Void,
        onOpenSettings: @escaping () -> Void,
        onStartDaily: @escaping () -> Void = {},
        onOpenReceipt: @escaping () -> Void = {}
    ) {
        self.engine = engine
        self.settings = settings
        self.isTabletopController = isTabletopController
        self.onOpenBar = onOpenBar
        self.onOpenSettings = onOpenSettings
        self.onStartDaily = onStartDaily
        self.onOpenReceipt = onOpenReceipt
    }

    public var body: some View {
        if isTabletopController {
            tabletopArcadeDeck
        } else {
            unfoldedTelemetryDeck
        }
    }

    // MARK: - Tabletop Pose: Mini Arcade Cabinet Controller Deck (Bottom Half Below Fold)

    private var tabletopArcadeDeck: some View {
        VStack(spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill((engine.overdriveChannel ?? engine.accentChannel).color)
                        .frame(width: 8, height: 8)
                    Text("DUO ARCADE DECK · WAVE \(String(format: "%02d", engine.wave))")
                        .font(.system(.caption, design: .monospaced).weight(.semibold))
                        .foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
                controlPills
            }

            HStack(spacing: 14) {
                // Wide tactile dot-matrix thumb trackpad steering the ship on the top display
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .strokeBorder((engine.overdriveChannel ?? engine.accentChannel).color.opacity(0.35), lineWidth: 1.5)
                        )

                    VStack(spacing: 6) {
                        Image(systemName: "arrow.left.and.right")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.45))
                        Text("SLIDE TO STEER")
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.45))
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            if engine.mode != .playing {
                                if lastTrackpadPoint == nil {
                                    lastTrackpadPoint = value.location
                                    engine.handlePrimaryTap()
                                }
                                return
                            }
                            if let prev = lastTrackpadPoint {
                                let dx = Double(value.location.x - prev.x) * 1.35
                                let dy = Double(value.location.y - prev.y) * 0.9
                                engine.movePlayerBy(dx: dx, dy: dy)
                            }
                            lastTrackpadPoint = value.location
                        }
                        .onEnded { _ in
                            lastTrackpadPoint = nil
                        }
                )

                // Dedicated tactile Fire / Start button
                Button {
                    if engine.mode == .playing {
                        engine.tryFirePlayer()
                    } else {
                        engine.handlePrimaryTap()
                    }
                } label: {
                    VStack(spacing: 6) {
                        Circle()
                            .fill((engine.overdriveChannel ?? LEDChannel.red).color)
                            .frame(width: 44, height: 44)
                            .shadow(color: (engine.overdriveChannel ?? LEDChannel.red).color.opacity(0.6), radius: 10)
                        Text(engine.mode == .playing ? "PEW" : "PLAY")
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 96)
                    .frame(maxHeight: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color(red: 0.11, green: 0.11, blue: 0.11))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(Color(red: 0.04, green: 0.04, blue: 0.04))
    }

    // MARK: - Unfolded Inner Display & Book Pose: Live Command Bridge & Space Bar Companion Pane

    private var unfoldedTelemetryDeck: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // Live Wave, Active Perk, Star Dust & Audio Control Header
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Circle()
                            .fill((engine.overdriveChannel ?? engine.accentChannel).color)
                            .frame(width: 9, height: 9)
                        Text("WAVE \(String(format: "%02d", engine.wave)) · \(engine.wave % 5 == 0 ? "BOSS" : (engine.activeSectorEvent != .none ? engine.activeSectorEvent.shortBadge : engine.accentChannel.displayName))")
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Text("\(engine.store.starDust) ★")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(LEDChannel.amber.color)
                    }

                    if let fusion = engine.store.activeFusion {
                        HStack(spacing: 6) {
                            Text("FUSION:")
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.5))
                            Text(fusion.displayName(for: settings.trophySystem))
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundStyle(LEDChannel.magenta.color)
                                .lineLimit(1)
                        }
                    } else if let perk = engine.store.equippedCocktail {
                        HStack(spacing: 6) {
                            Text("\(settings.trophySystem.singularNoun) PERK:")
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.5))
                            Text("\(perk.displayShortName(for: settings.trophySystem)) (\(perk.perkTitle))")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundStyle(perk.liquidColor)
                                .lineLimit(1)
                        }
                    }

                    controlPills

                    // Difficulty Mode Selector (SOBER / TIPSY / BLACKOUT)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("DIFFICULTY · \(engine.store.difficultyMode.tagline)")
                            .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                            .foregroundStyle(engine.store.difficultyMode.accentColor)
                            .lineLimit(1)
                        HStack(spacing: 4) {
                            ForEach(DifficultyMode.allCases) { diff in
                                let selected = engine.store.difficultyMode == diff
                                Button {
                                    engine.store.selectDifficulty(diff)
                                } label: {
                                    Text(diff.displayName)
                                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                        .foregroundStyle(selected ? .black : .white.opacity(0.65))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 5)
                                        .background(Capsule().fill(selected ? diff.accentColor : Color.white.opacity(0.06)))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Clearly labeled Soundtrack Layer Override (never confused with gameplay modes!)
                    if settings.musicEnabled {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("MUSIC INTENSITY")
                                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.5))
                            HStack(spacing: 4) {
                                ForEach(MusicIntensity.allCases) { layer in
                                    let selected = settings.musicIntensity == layer
                                    Button {
                                        settings.musicIntensity = layer
                                    } label: {
                                        Text(layer.displayName)
                                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                                            .foregroundStyle(selected ? .black : .white.opacity(0.6))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 4)
                                            .background(Capsule().fill(selected ? LEDChannel.cyan.color : Color.white.opacity(0.06)))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    HStack(spacing: 8) {
                        Button("DAILY \(DailySeedHelper.shortDateLabel())", action: onStartDaily)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(LEDChannel.cyan.color)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(LEDChannel.cyan.color.opacity(0.12)))
                            .overlay(Capsule().strokeBorder(LEDChannel.cyan.color.opacity(0.4), lineWidth: 1))
                            .buttonStyle(.plain)

                        Button("60S BLITZ") {
                            engine.startGame(mode: .blitz)
                        }
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(LEDChannel.solar.color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(LEDChannel.solar.color.opacity(0.14)))
                        .overlay(Capsule().strokeBorder(LEDChannel.solar.color.opacity(0.45), lineWidth: 1))
                        .buttonStyle(.plain)

                        if engine.lastReceipt != nil {
                            Button("RECEIPT", action: onOpenReceipt)
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.white.opacity(0.12)))
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(14)
                .background(panelBackground)

                // Live Mission Control & Space Bartender Radio Feed (iPhone Duo Command Bridge)
                VStack(alignment: .leading, spacing: 8) {
                    Text("MISSION RADIO FEED")
                        .font(.system(.caption2, design: .monospaced).weight(.semibold))
                        .foregroundStyle(.white.opacity(0.65))

                    if engine.radioLog.isEmpty {
                        Text("CONTROL: STANDING BY FOR LAUNCH.")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.45))
                    } else {
                        ForEach(engine.radioLog.prefix(3)) { msg in
                            HStack(alignment: .top, spacing: 6) {
                                Circle()
                                    .fill(msg.accent.color)
                                    .frame(width: 6, height: 6)
                                    .padding(.top, 4)
                                Text("\(msg.sender): \(msg.text)")
                                    .font(.system(size: 9.5, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.86))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
                .padding(14)
                .background(panelBackground)

                // Color-Chain Overdrive Matrix
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("\(engine.requiredChainKills)× COLOR-CHAIN OVERDRIVE")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(.white.opacity(0.65))
                        Spacer()
                        if let od = engine.overdriveChannel {
                            Text(od.weaponName)
                                .font(.system(.caption2, design: .monospaced).weight(.bold))
                                .foregroundStyle(od.color)
                        }
                    }

                    let unlocked = LEDChannel.unlocked(forWave: engine.wave)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(LEDChannel.allCases) { ch in
                            let isUnlocked = unlocked.contains(ch)
                            let isActive = engine.overdriveChannel == ch || engine.chainChannel == ch
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(ch.color)
                                    .frame(width: 8, height: 8)
                                    .opacity(isUnlocked ? 1 : 0.25)
                                    .shadow(color: isActive ? ch.color : .clear, radius: 5)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(ch.weaponShortName)
                                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(isActive ? ch.color : .white.opacity(isUnlocked ? 0.9 : 0.35))
                                        .lineLimit(1)
                                    Text("W\(ch.unlockWave) · \(ch.enemyRole)")
                                        .font(.system(size: 8.5, design: .monospaced))
                                        .foregroundStyle(.white.opacity(isUnlocked ? 0.5 : 0.24))
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.white.opacity(isActive ? 0.08 : 0.03))
                            )
                        }
                    }
                }
                .padding(14)
                .background(panelBackground)

                // Live Space Bar / Element Vault Trophy Cabinet (Tap up to 2 unlocked trophies to MIX!)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("\(settings.trophySystem.cabinetTitle) (\(engine.store.uniqueCocktailsCount)/\(SpaceCocktail.menu.count))")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(.white.opacity(0.65))
                        Spacer()
                        Text("NEXT @ LV \(engine.nextCocktailMilestone)")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(engine.nextCocktail.liquidColor)
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(SpaceCocktail.menu) { drink in
                            let count = engine.store.count(for: drink)
                            let unlocked = count > 0
                            let isSlot1 = engine.store.equippedCocktailID == drink.id
                            let isSlot2 = engine.store.secondaryCocktailID == drink.id
                            let equipped = isSlot1 || isSlot2
                            let highestWave = drink.highestUnlockedWave(forCount: count)
                            Button {
                                if unlocked { engine.store.equipCocktail(drink) }
                            } label: {
                                VStack(spacing: 4) {
                                    DotMatrixCocktailIcon(cocktail: drink, unlocked: unlocked, trophySystem: settings.trophySystem, size: 38)
                                    Text(unlocked ? drink.tieredShortName(forWave: highestWave, system: settings.trophySystem) : "LV \(drink.milestone)")
                                        .font(.system(size: 9, design: .monospaced).weight(.semibold))
                                        .foregroundStyle(unlocked ? drink.liquidColor : .white.opacity(0.35))
                                        .lineLimit(1)
                                    if unlocked {
                                        Text(isSlot1 ? "MIX 1 · ×\(count)" : (isSlot2 ? "MIX 2 · ×\(count)" : "×\(count)"))
                                            .font(.system(size: 8.5, weight: equipped ? .bold : .regular, design: .monospaced))
                                            .foregroundStyle(equipped ? drink.liquidColor : .white.opacity(0.55))
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(Color.white.opacity(equipped ? 0.1 : (unlocked ? 0.05 : 0.02)))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(
                                            equipped ? drink.liquidColor : (unlocked ? drink.liquidColor.opacity(0.35) : Color.white.opacity(0.06)),
                                            lineWidth: equipped ? 1.5 : 1
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                            .disabled(!unlocked)
                        }
                    }
                }
                .padding(14)
                .background(panelBackground)
            }
            .padding(12)
        }
        .background(Color(red: 0.05, green: 0.05, blue: 0.05))
    }

    private var controlPills: some View {
        HStack(spacing: 6) {
            pillButton(title: settings.musicEnabled ? "BGM" : "MUTE", active: settings.musicEnabled) {
                settings.musicEnabled.toggle()
            }
            pillButton(title: settings.sfxEnabled ? "SFX" : "OFF", active: settings.sfxEnabled) {
                settings.sfxEnabled.toggle()
            }
            pillButton(title: settings.autoFire ? "AUTO" : "TAP", active: settings.autoFire) {
                settings.autoFire.toggle()
            }
            pillButton(title: engine.mode == .paused ? "▶" : "❚❚", active: engine.mode != .paused) {
                engine.togglePause()
            }
            pillButton(title: "⚙", active: true, action: onOpenSettings)
            if isTabletopController {
                pillButton(title: settings.trophySystem.compactBadge, active: true, action: onOpenBar)
            }
        }
    }

    private func pillButton(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(active ? .white : .white.opacity(0.45))
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(active ? 0.12 : 0.05)))
                .overlay(Capsule().strokeBorder(Color.white.opacity(active ? 0.22 : 0.08), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var panelBackground: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.09), lineWidth: 1)
            )
    }
}
