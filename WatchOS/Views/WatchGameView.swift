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
        ZStack(alignment: .bottom) {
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

            // Minimal wrist overlay bar on Title / Paused / Game Over screens
            if engine.mode == .title || engine.mode == .paused || engine.mode == .gameover {
                VStack(spacing: 5) {
                    if engine.mode == .title || engine.mode == .gameover {
                        Button {
                            engine.startGame(mode: .blitz)
                        } label: {
                            Label("60S BLITZ · 2× ★", systemImage: "bolt.fill")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(LEDChannel.solar.color)
                    } else if engine.mode == .paused {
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
                                handoffSentToast ? "SENT TO IPHONE" : "CONTINUE ON IPHONE",
                                systemImage: "iphone.and.arrow.forward"
                            )
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(LEDChannel.cyan.color)
                    }

                    HStack(spacing: 6) {
                        Button {
                            showSpaceBar = true
                        } label: {
                            Label(
                                "\(store.uniqueCocktailsCount)/\(SpaceCocktail.menu.count)",
                                systemImage: settings.trophySystem == .elements ? "atom" : "wineglass.fill"
                            )
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        }
                        .buttonStyle(.bordered)
                        .tint(engine.nextCocktail.liquidColor)

                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 11, weight: .semibold))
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
}
#endif
