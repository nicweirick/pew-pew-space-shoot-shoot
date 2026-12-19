import SwiftUI

/// Adaptive root view optimized for iPhone Duo (iOS 27.1+) as well as standard iPhones.
///
/// Key iPhone Duo optimizations:
/// - Owns a single persistent `GameEngine` above the adaptive container so folding/unfolding
///   mid-wave preserves 100% of game state and audio playback without resetting.
/// - Uses iOS 27.1 `ArrangementView(.split)` to place the OLED game canvas beside the live
///   Telemetry & Space Bar Companion Deck on the 7.6" unfolded inner display & Book Pose.
/// - Reads `GeometryProxy.reservedRegions(kind: .division)` to detect Tabletop Pose (horizontal
///   fold) and turn the lower half into a tactile Arcade Controller Deck below the crease.
/// - Never references `UIScreen.main` and respects asymmetric Duo safe areas & vertical bars.
public struct DuoRootView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.scenePhase) private var scenePhase

    @State private var store: PersistenceStore
    @State private var settings: GameSettings
    @State private var engine: GameEngine
    @State private var audio = TronSynthAudioEngine()
    @State private var haptics = HapticsManager()
    @State private var watchSync: WatchSyncManager

    @State private var showSpaceBarSheet: Bool = false
    @State private var showPeriodicTableSheet: Bool = false
    @State private var showSettingsSheet: Bool = false
    @State private var showReceiptSheet: Bool = false
    @State private var showRulesSheet: Bool = false

    public init() {
        let persistence = PersistenceStore()
        let gameSettings = GameSettings()
        let gameEngine = GameEngine(store: persistence, settings: gameSettings, isWatch: false)
        _store = State(initialValue: persistence)
        _settings = State(initialValue: gameSettings)
        _engine = State(initialValue: gameEngine)
        _watchSync = State(initialValue: WatchSyncManager(store: persistence))
    }

    public var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.04)
                .ignoresSafeArea()

            adaptiveDuoContainer
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSpaceBarSheet) {
            SpaceBarSheetView(
                store: store,
                settings: settings,
                onStartDare: { dareCode in
                    engine.startGame(mode: .dare, dareCode: dareCode)
                },
                onReplayLevel: { wave in
                    engine.startGame(mode: .endless, startingWave: wave)
                }
            )
        }
        .sheet(isPresented: $showPeriodicTableSheet) {
            PeriodicRewardTableView(store: store, settings: settings) { wave in
                engine.startGame(mode: .endless, startingWave: wave)
            }
        }
        .sheet(isPresented: $showSettingsSheet) {
            SettingsSheetView(settings: settings, store: store)
        }
        .sheet(isPresented: $showRulesSheet) {
            RulesGuideSheetView()
        }
        .sheet(isPresented: $showReceiptSheet) {
            if let receipt = engine.lastReceipt {
                MissionReceiptSheetView(receipt: receipt)
            }
        }
        .onAppear {
            wireEngineHooks()
            engine.startLoop()
            syncAudioState()
        }
        .onDisappear {
            engine.stopLoop()
            audio.stop()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                if engine.mode == .playing { engine.mode = .paused }
                audio.stop()
            } else {
                engine.startLoop()
                if settings.musicEnabled || settings.sfxEnabled { audio.startIfNeeded() }
                syncAudioState()
            }
        }
        .onChange(of: engine.mode) { oldMode, newMode in
            if newMode == .briefing || (oldMode != .playing && newMode == .playing) {
                audio.startIfNeeded()
                if oldMode == .title || oldMode == .briefing || oldMode == .gameover {
                    audio.resetBeatDownbeat()
                }
            }
            syncAudioState()
        }
        .onChange(of: engine.wave) { _, _ in syncAudioState() }
        .onChange(of: engine.overdriveChannel) { _, _ in syncAudioState() }
        .onChange(of: engine.boss?.id) { _, _ in syncAudioState() }
        .onChange(of: settings.musicEnabled) { _, _ in syncAudioState() }
        .onChange(of: settings.musicVolume) { _, _ in syncAudioState() }
        .onChange(of: settings.sfxEnabled) { _, _ in syncAudioState() }
        .onChange(of: settings.sfxVolume) { _, _ in syncAudioState() }
        .onChange(of: settings.synthGenre) { _, _ in syncAudioState() }
        .onChange(of: settings.musicIntensity) { _, _ in syncAudioState() }
    }

    @ViewBuilder
    private var adaptiveDuoContainer: some View {
        #if os(iOS)
        if #available(iOS 27.1, *) {
            // Native iPhone Duo iOS 27.1 layout: ArrangementView + Reserved Regions
            GeometryReader { proxy in
                let divisions = proxy.reservedRegions(kind: .division)
                let activeFold = divisions.first(where: { $0.isActive })
                let isTabletopPose = activeFold.map { $0.frame.width > $0.frame.height } ?? false
                let showDualPane = horizontalSizeClass == .regular || activeFold != nil

                if showDualPane {
                    ArrangementView {
                        primaryArenaPane(compactHeader: false)
                            .splitArrangementLayoutRatio(isTabletopPose ? 0.52 : 0.66)
                    } secondary: {
                        CompanionDeckView(
                            engine: engine,
                            settings: settings,
                            isTabletopController: isTabletopPose,
                            onOpenBar: {
                                if engine.mode == .playing { engine.mode = .paused }
                                showSpaceBarSheet = true
                            },
                            onOpenSettings: {
                                if engine.mode == .playing { engine.mode = .paused }
                                showSettingsSheet = true
                            },
                            onStartDaily: {
                                engine.startGame(mode: .daily)
                            },
                            onOpenReceipt: {
                                if engine.lastReceipt != nil { showReceiptSheet = true }
                            }
                        )
                    }
                    .arrangementViewStyle(.split)
                    .contentMargins(for: .container)
                } else {
                    // Folded 5.4" outer display or compact Split View pane
                    primaryArenaPane(compactHeader: true)
                }
            }
        } else {
            legacyAdaptiveContainer
        }
        #else
        legacyAdaptiveContainer
        #endif
    }

    @ViewBuilder
    private var legacyAdaptiveContainer: some View {
        if horizontalSizeClass == .regular {
            HStack(spacing: 12) {
                primaryArenaPane(compactHeader: false)
                    .frame(maxWidth: .infinity)
                CompanionDeckView(
                    engine: engine,
                    settings: settings,
                    isTabletopController: false,
                    onOpenBar: {
                        if engine.mode == .playing { engine.mode = .paused }
                        showSpaceBarSheet = true
                    },
                    onOpenSettings: {
                        if engine.mode == .playing { engine.mode = .paused }
                        showSettingsSheet = true
                    },
                    onStartDaily: {
                        engine.startGame(mode: .daily)
                    },
                    onOpenReceipt: {
                        if engine.lastReceipt != nil { showReceiptSheet = true }
                    }
                )
                .frame(width: 280)
            }
            .padding(12)
        } else {
            primaryArenaPane(compactHeader: true)
        }
    }

    /// Primary OLED dot-matrix display pane (edge-to-edge on outer 5.4" display, spacious on inner 7.6").
    private func primaryArenaPane(compactHeader: Bool) -> some View {
        VStack(spacing: 10) {
            if compactHeader {
                compactOuterHeader
            }

            if let handoff = watchSync.pendingHandoff, engine.mode != .playing {
                watchHandoffBanner(handoff)
            }

            ZStack {
                DotMatrixGameCanvas(engine: engine, cornerRadius: 32)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Unmistakable in-game floating Pause button + compact Chrono Slow-Mo pill during live play
                if engine.mode == .playing {
                    VStack {
                        HStack {
                            Spacer()
                            Button {
                                engine.togglePause()
                            } label: {
                                Text("❚❚")
                                    .font(.system(size: 13, weight: .black, design: .monospaced))
                                    .foregroundStyle(.white)
                                    .frame(width: 40, height: 34)
                                    .background(
                                        Capsule()
                                            .fill(Color.black.opacity(0.74))
                                    )
                                    .overlay(
                                        Capsule()
                                            .strokeBorder(Color.white.opacity(0.32), lineWidth: 1.2)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Pause Game")
                        }
                        Spacer()
                        HStack {
                            Spacer()
                            chronoPillButton
                        }
                        .padding(.bottom, 18)
                    }
                    .padding(.top, 10)
                    .padding(.trailing, 10)
                }

                // Crisp OLED Pause Overlay with big thumb buttons
                if engine.mode == .paused {
                    pauseOverlayView
                }

                // Interactive 2-Card OLED Mid-Run Mod Draft Overlay
                if engine.mode == .draft {
                    modDraftOverlayView
                }

                // Bottom overlays on Title & Game Over screens
                if engine.mode == .title {
                    VStack(spacing: 8) {
                        Spacer()
                        titleDifficultyPicker
                        HStack(spacing: 6) {
                            compactPill("DAILY \(DailySeedHelper.shortDateLabel())", active: true) {
                                engine.startGame(mode: .daily)
                            }
                            compactPill("60S BLITZ", active: true) {
                                engine.startGame(mode: .blitz)
                            }
                            if let fusion = store.activeFusion {
                                compactPill("MIX: \(fusion.displayName(for: settings.trophySystem))", active: true) {
                                    showSpaceBarSheet = true
                                }
                            } else if let drink = store.equippedCocktail {
                                compactPill("PERK: \(drink.displayShortName(for: settings.trophySystem))", active: true) {
                                    showSpaceBarSheet = true
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                } else if engine.mode == .gameover, engine.lastReceipt != nil {
                    VStack {
                        Spacer()
                        HStack(spacing: 8) {
                            compactPill("MISSION RECEIPT", active: true) {
                                showReceiptSheet = true
                            }
                            compactPill("60S BLITZ", active: true) {
                                engine.startGame(mode: .blitz)
                            }
                        }
                    }
                    .padding(.bottom, 14)
                }
            }

            if compactHeader {
                compactOuterFooter
            }
        }
        .padding(.horizontal, compactHeader ? 12 : 8)
        .padding(.vertical, 8)
    }

    private var titleDifficultyPicker: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                ForEach(DifficultyMode.allCases) { diff in
                    let selected = store.difficultyMode == diff
                    Button {
                        store.selectDifficulty(diff)
                    } label: {
                        Text(diff.displayName)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(selected ? .black : .white.opacity(0.68))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(selected ? diff.accentColor : Color.white.opacity(0.08))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(3)
            .background(Capsule().fill(Color.black.opacity(0.75)))
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.16), lineWidth: 1))

            Text(store.difficultyMode.tagline)
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .foregroundStyle(store.difficultyMode.accentColor.opacity(0.95))
        }
        .frame(maxWidth: 270)
    }

    private var pauseOverlayView: some View {
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                Text("PAUSED")
                    .font(.system(size: 24, weight: .black, design: .monospaced))
                    .tracking(3)
                    .foregroundStyle(.white)
                Text("WAVE \(String(format: "%02d", engine.wave)) · \(store.difficultyMode.displayName)")
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(store.difficultyMode.accentColor)
            }

            VStack(spacing: 10) {
                Button {
                    engine.mode = .playing
                } label: {
                    Text("RESUME")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Capsule().fill(Color.white))
                }
                .buttonStyle(.plain)

                Button {
                    showSettingsSheet = true
                } label: {
                    Text("SETTINGS")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.white.opacity(0.12)))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.22), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    showRulesSheet = true
                } label: {
                    Text("? RULES & MECHANICS")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(LEDChannel.cyan.color)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(LEDChannel.cyan.color.opacity(0.12)))
                        .overlay(Capsule().strokeBorder(LEDChannel.cyan.color.opacity(0.4), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    engine.startGame(mode: engine.runMode, dareCode: engine.runMode == .dare ? engine.activeDareCode : nil)
                } label: {
                    Text("RESTART RUN")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(LEDChannel.amber.color)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(LEDChannel.amber.color.opacity(0.14)))
                        .overlay(Capsule().strokeBorder(LEDChannel.amber.color.opacity(0.4), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    engine.returnToTitle()
                } label: {
                    Text("TITLE")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.72))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Capsule().fill(Color.white.opacity(0.06)))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(22)
        .frame(maxWidth: 264)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(red: 0.05, green: 0.05, blue: 0.06).opacity(0.95))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder((engine.overdriveChannel ?? engine.accentChannel).color.opacity(0.5), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.7), radius: 24)
    }

    private var chronoPillButton: some View {
        let active = engine.chronoTimer > 0
        let ready = engine.isChronoReady
        let labelText: String
        if active {
            labelText = "SLOW \(String(format: "%.1f", engine.chronoTimer))S"
        } else if ready {
            labelText = "CHRONO"
        } else {
            labelText = "CHRONO \(max(1, Int(ceil(engine.chronoCooldown))))S"
        }
        let accent = active ? LEDChannel.mint.color : (ready ? LEDChannel.indigo.color : Color.white.opacity(0.28))

        return Button {
            engine.triggerChronoSlowMo()
        } label: {
            HStack(spacing: 5) {
                Circle()
                    .fill(active ? LEDChannel.mint.color : (ready ? LEDChannel.mint.color : Color.white.opacity(0.35)))
                    .frame(width: 6, height: 6)
                Text(labelText)
                    .font(.system(size: 10.5, weight: .black, design: .monospaced))
                    .foregroundStyle(active || ready ? .white : .white.opacity(0.48))
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(active ? LEDChannel.mint.color.opacity(0.28) : (ready ? Color.black.opacity(0.78) : Color.black.opacity(0.55)))
            )
            .overlay(
                Capsule()
                    .strokeBorder(accent.opacity(active ? 0.9 : (ready ? 0.75 : 0.35)), lineWidth: ready || active ? 1.4 : 1.0)
            )
        }
        .buttonStyle(.plain)
        .disabled(!ready)
        .keyboardShortcut("c", modifiers: [])
        .accessibilityLabel("Trigger Chrono Slow-Mo")
    }

    private var modDraftOverlayView: some View {
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                Text("MOD DRAFT")
                    .font(.system(size: 21, weight: .black, design: .monospaced))
                    .tracking(2.5)
                    .foregroundStyle(.white)
                Text("BOSS CLEARED · PICK 1 RUN UPGRADE")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(LEDChannel.cyan.color)
            }

            VStack(spacing: 10) {
                ForEach(engine.draftChoices) { mod in
                    Button {
                        engine.selectRunMod(mod)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(mod.accent.color)
                                    .frame(width: 8, height: 8)
                                Text(mod.title)
                                    .font(.system(size: 13, weight: .black, design: .monospaced))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text(mod.shortTag)
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundStyle(.black)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(mod.accent.color))
                            }
                            Text(mod.description)
                                .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.78))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(mod.accent.color.opacity(0.11))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(mod.accent.color.opacity(0.65), lineWidth: 1.4)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            if !engine.activeMods.isEmpty {
                Text("ACTIVE MODS: \(engine.activeMods.count)/\(RunMod.allCases.count)")
                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
        .padding(18)
        .frame(maxWidth: 296)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(red: 0.05, green: 0.05, blue: 0.06).opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(LEDChannel.cyan.color.opacity(0.55), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.78), radius: 24)
    }

    private func watchHandoffBanner(_ snapshot: RunHandoffSnapshot) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "applewatch.radiowaves.left.and.right")
                .font(.caption)
                .foregroundStyle(LEDChannel.cyan.color)
            VStack(alignment: .leading, spacing: 1) {
                Text("WATCH RUN READY · WAVE \(String(format: "%02d", snapshot.wave))")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white)
                Text("SCORE \(snapshot.score) · \(snapshot.lives) HEARTS")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Button("CONTINUE") {
                engine.resumeFromHandoff(snapshot)
                watchSync.clearPendingHandoff()
            }
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundStyle(.black)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(LEDChannel.cyan.color))
            .buttonStyle(.plain)

            Button {
                watchSync.clearPendingHandoff()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.55))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.08, green: 0.11, blue: 0.13))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(LEDChannel.cyan.color.opacity(0.45), lineWidth: 1)
        )
    }

    private var compactOuterHeader: some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text("PEW PEW")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(.white)
                HStack(spacing: 5) {
                    Circle()
                        .fill((engine.overdriveChannel ?? engine.accentChannel).color)
                        .frame(width: 7, height: 7)
                    Text("W\(String(format: "%02d", engine.wave)) · \(engine.activeSectorEvent != .none ? engine.activeSectorEvent.shortBadge : engine.accentChannel.displayName)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.65))
                }
            }

            Spacer()

            compactPill("\(settings.trophySystem.compactBadge) \(store.uniqueCocktailsCount)/\(SpaceCocktail.menu.count)", active: true) {
                if engine.mode == .playing { engine.mode = .paused }
                showSpaceBarSheet = true
            }
            compactPill(settings.musicEnabled ? "BGM" : "MUTE", active: settings.musicEnabled) {
                settings.musicEnabled.toggle()
            }
            compactPill("⚙", active: true) {
                if engine.mode == .playing { engine.mode = .paused }
                showSettingsSheet = true
            }
            compactPill(engine.mode == .paused ? "▶" : "❚❚", active: engine.mode != .paused) {
                engine.togglePause()
            }
        }
    }

    private var compactOuterFooter: some View {
        HStack {
            compactPill(settings.autoFire ? "AUTO" : "TAP", active: settings.autoFire) {
                settings.autoFire.toggle()
            }
            compactPill("⊞ TABLE", active: true) {
                if engine.mode == .playing { engine.mode = .paused }
                showPeriodicTableSheet = true
            }
            compactPill("? RULES", active: true) {
                if engine.mode == .playing { engine.mode = .paused }
                showRulesSheet = true
            }
            Spacer()
            HStack(spacing: 5) {
                ForEach(LEDChannel.allCases) { ch in
                    let unlocked = LEDChannel.unlocked(forWave: engine.wave).contains(ch)
                    Circle()
                        .fill(ch.color)
                        .frame(width: 6.5, height: 6.5)
                        .opacity(unlocked ? 1 : 0.22)
                }
            }
            Spacer()
            Text("LV \(engine.nextCocktailMilestone)")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(engine.nextCocktail.liquidColor.opacity(0.9))
        }
    }

    private func compactPill(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(active ? .white : .white.opacity(0.45))
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(active ? 0.12 : 0.05)))
                .overlay(Capsule().strokeBorder(Color.white.opacity(active ? 0.2 : 0.08), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Wiring

    private func wireEngineHooks() {
        engine.onEvent = { event in
            audio.triggerEvent(event)
            if settings.hapticsEnabled {
                haptics.handle(event)
            }
        }
    }

    private func syncAudioState() {
        audio.updateMusicState(
            TronSynthAudioEngine.MusicState(
                mode: engine.mode,
                wave: engine.wave,
                isBoss: engine.boss != nil,
                isOverdrive: engine.overdriveChannel != nil,
                musicEnabled: settings.musicEnabled,
                musicVolume: settings.musicVolume,
                sfxEnabled: settings.sfxEnabled,
                sfxVolume: settings.sfxVolume,
                synthGenre: settings.synthGenre,
                musicIntensity: settings.musicIntensity
            )
        )
    }
}
