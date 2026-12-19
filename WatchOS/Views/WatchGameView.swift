#if os(watchOS)
import SwiftUI
import WatchKit

/// Apple Watch micro-arcade experience with silky Digital Crown paddle steering,
/// touch-drag fallback, Taptic Engine haptics, synced Space Bar collection,
/// and 1-tap Handoff to continue your Scout Run on iPhone Duo.
public struct WatchGameView: View {
    @Environment(\.scenePhase) private var scenePhase

    @State private var store: PersistenceStore
    @State private var settings: GameSettings
    @State private var engine: GameEngine
    @State private var watchSync: WatchSyncManager

    @State private var crownValue: Double = 0
    @State private var lastCrownValue: Double = 0
    @State private var showSpaceBar: Bool = false
    @State private var showSettings: Bool = false
    @State private var handoffSentToast: Bool = false

    public init() {
        let persistence = PersistenceStore()
        let gameSettings = GameSettings()
        let gameEngine = GameEngine(store: persistence, settings: gameSettings, isWatch: true)
        _store = State(initialValue: persistence)
        _settings = State(initialValue: gameSettings)
        _engine = State(initialValue: gameEngine)
        _watchSync = State(initialValue: WatchSyncManager(store: persistence))
    }

    public var body: some View {
        ZStack {
            DotMatrixGameCanvas(engine: engine, cornerRadius: 24, showLEDGrid: true)
                .ignoresSafeArea()
                .focusable(true)
                .digitalCrownRotation(
                    $crownValue,
                    from: -100_000,
                    through: 100_000,
                    by: 1.0,
                    sensitivity: .high,
                    isContinuous: true,
                    isHapticFeedbackEnabled: false
                )
                .onChange(of: crownValue) { _, newValue in
                    let delta = newValue - lastCrownValue
                    lastCrownValue = newValue
                    if engine.mode == .playing {
                        engine.movePlayerByCrown(delta: delta)
                    }
                }

            // Easy in-game Pause button + Chrono Slow-Mo trigger (with Apple Watch Double Tap wrist gesture!)
            if engine.mode == .playing {
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            engine.togglePause()
                        } label: {
                            Text("❚❚")
                                .font(.system(size: 10, weight: .black, design: .monospaced))
                                .foregroundStyle(.white)
                                .frame(width: 28, height: 26)
                                .background(Capsule().fill(Color.black.opacity(0.72)))
                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.32), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Pause Game")
                    }
                    Spacer()
                    HStack {
                        Spacer()
                        watchChronoButton
                    }
                }
                .padding(.top, 6)
                .padding(.trailing, 6)
                .padding(.bottom, 6)
            }

            // Interactive 2-Card OLED Mid-Run Mod Draft Overlay
            if engine.mode == .draft {
                VStack(spacing: 6) {
                    Text("PICK 1 MOD")
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .foregroundStyle(LEDChannel.cyan.color)

                    ForEach(engine.draftChoices) { mod in
                        Button {
                            if settings.hapticsEnabled {
                                WKInterfaceDevice.current().play(.success)
                            }
                            engine.selectRunMod(mod)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(mod.accent.color)
                                        .frame(width: 6, height: 6)
                                    Text(mod.title)
                                        .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                }
                                Text(mod.description)
                                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.76))
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(mod.accent.color.opacity(0.14))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(mod.accent.color.opacity(0.7), lineWidth: 1.1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.black.opacity(0.92))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(LEDChannel.cyan.color.opacity(0.5), lineWidth: 1.2)
                )
                .padding(.horizontal, 6)
            }

            // Crisp Watch Pause Overlay (RESUME / RESTART / HANDOFF)
            if engine.mode == .paused {
                VStack(spacing: 6) {
                    Text("PAUSED")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundStyle(.white)
                    Text("W\(String(format: "%02d", engine.wave)) · \(store.difficultyMode.displayName)")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(store.difficultyMode.accentColor)

                    HStack(spacing: 6) {
                        Button("RESUME") {
                            engine.mode = .playing
                        }
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .buttonStyle(.borderedProminent)
                        .tint(.white)
                        .foregroundStyle(.black)

                        Button("RESTART") {
                            engine.startGame(mode: engine.runMode, dareCode: engine.runMode == .dare ? engine.activeDareCode : nil)
                        }
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .buttonStyle(.bordered)
                        .tint(LEDChannel.amber.color)
                    }

                    Button {
                        watchSync.sendRunHandoff(engine.makeHandoffSnapshot())
                        handoffSentToast = true
                        WKInterfaceDevice.current().play(.success)
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 2_000_000_000)
                            handoffSentToast = false
                        }
                    } label: {
                        Label(
                            handoffSentToast ? "SENT TO IPHONE" : "IPHONE HANDOFF",
                            systemImage: "iphone.and.arrow.forward"
                        )
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    }
                    .buttonStyle(.bordered)
                    .tint(LEDChannel.cyan.color)

                    HStack(spacing: 6) {
                        Button("TITLE") {
                            engine.returnToTitle()
                        }
                        .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                        .buttonStyle(.bordered)

                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.black.opacity(0.88))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(store.difficultyMode.accentColor.opacity(0.5), lineWidth: 1.2)
                )
                .padding(.horizontal, 6)
            }

            // Minimal wrist overlay bar on Title / Game Over screens
            if engine.mode == .title || engine.mode == .gameover {
                VStack(spacing: 4) {
                    Spacer()

                    if engine.mode == .title {
                        Button {
                            let all = DifficultyMode.allCases
                            let idx = all.firstIndex(of: store.difficultyMode) ?? 0
                            store.selectDifficulty(all[(idx + 1) % all.count])
                        } label: {
                            Text("MODE: \(store.difficultyMode.displayName)")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundStyle(.black)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(store.difficultyMode.accentColor))
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        engine.startGame(mode: .blitz)
                    } label: {
                        Label("60S BLITZ · 2× ★", systemImage: "bolt.fill")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(LEDChannel.solar.color)

                    HStack(spacing: 6) {
                        Button {
                            showSpaceBar = true
                        } label: {
                            Label(
                                "\(store.uniqueCocktailsCount)/\(SpaceCocktail.menu.count)",
                                systemImage: settings.trophySystem == .elements ? "atom" : "wineglass.fill"
                            )
                            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                        }
                        .buttonStyle(.bordered)
                        .tint(engine.nextCocktail.liquidColor)

                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 10.5, weight: .semibold))
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(.bottom, 6)
            }
        }
        .sheet(isPresented: $showSpaceBar) {
            WatchSpaceBarView(store: store, trophySystem: settings.trophySystem)
        }
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                WatchSettingsView(settings: settings, store: store)
            }
        }
        .onAppear {
            wireWatchHaptics()
            engine.startLoop()
        }
        .onDisappear {
            engine.stopLoop()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                if engine.mode == .playing { engine.mode = .paused }
                engine.stopLoop()
            } else {
                engine.startLoop()
            }
        }
    }

    private func wireWatchHaptics() {
        engine.onEvent = { event in
            guard settings.hapticsEnabled else { return }
            let device = WKInterfaceDevice.current()
            switch event {
            case .chainPip:
                device.play(.click)
            case .overdrive:
                device.play(.directionUp)
            case .cocktailUnlocked:
                device.play(.success)
            case .explosion(let big):
                if big { device.play(.click) }
            case .playerHit:
                device.play(.failure)
            case .shieldBreak:
                device.play(.directionDown)
            case .bossCharge, .sectorEvent:
                device.play(.notification)
            case .gameOver:
                device.play(.retry)
            case .powerUp:
                device.play(.notification)
            case .pew, .marchBeat, .briefingBlip:
                break
            }
        }
    }

    private var watchChronoButton: some View {
        let active = engine.chronoTimer > 0
        let ready = engine.isChronoReady
        let label = active
            ? "SLOW"
            : (ready ? "CHRONO" : "\(max(1, Int(ceil(engine.chronoCooldown))))S")

        return Button {
            engine.triggerChronoSlowMo()
        } label: {
            HStack(spacing: 3) {
                Circle()
                    .fill(active || ready ? LEDChannel.mint.color : Color.white.opacity(0.35))
                    .frame(width: 5, height: 5)
                Text(label)
                    .font(.system(size: 8.5, weight: .black, design: .monospaced))
                    .foregroundStyle(active || ready ? .white : .white.opacity(0.45))
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(active ? LEDChannel.mint.color.opacity(0.32) : Color.black.opacity(0.74))
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        (active || ready ? LEDChannel.mint.color : Color.white.opacity(0.28)).opacity(0.8),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(!ready)
        .watchDoubleTapChronoShortcut()
        .accessibilityLabel("Trigger Chrono Slow-Mo")
    }
}

private extension View {
    @ViewBuilder
    func watchDoubleTapChronoShortcut() -> some View {
        #if os(watchOS)
        if #available(watchOS 11.0, *) {
            self.handGestureShortcut(.primaryAction)
        } else {
            self
        }
        #else
        self
        #endif
    }
}
#endif
