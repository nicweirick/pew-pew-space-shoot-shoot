import Foundation
import Observation
import SwiftUI

/// Core endless arcade simulation shared identically between iPhone (including iPhone Duo)
/// and Apple Watch. Runs on logical 360×540 coordinates so resizing between folded outer
/// display, unfolded inner display, Split View, and Apple Watch never resets game state.
@MainActor
@Observable
public final class GameEngine {
    public static let logicalWidth: Double = 360
    public static let logicalHeight: Double = 540

    // Public state observed by SwiftUI Canvas & companion panels
    public var mode: GameMode = .title
    public var score: Int = 0
    public var wave: Int = 1
    public var accentChannel: LEDChannel = .red
    public var lives: Int = 3
    public var maxLives: Int = 3
    public var autoFire: Bool = true
    public var time: Double = 0
    public var frameCounter: UInt64 = 0

    public var difficulty: DifficultyMode {
        store.difficultyMode
    }

    public var waveBannerTimer: Double = 0
    public var waveBannerSub: String = "CLASSIC"
    public var pewPewBannerTimer: Double = 0
    public var pewPewBannerSub: String = "SUPER OVERCHARGE!"
    public var pewPewBannerColor: Color = LEDChannel.solar.color
    public var shake: Double = 0
    public var hitFlash: Double = 0

    // Immersion Systems: Beat-Synced OLED, Cosmic Sector Events, Radio Chatter, Daily/Dare Seed, Earth Approval & 60s Blitz
    public var runMode: RunMode = .endless
    public var activeSectorEvent: SectorEvent = .none
    public var beatPulse: Double = 0
    public var activeRadio: RadioTransmission?
    public var radioTimer: Double = 0
    public var radioLog: [RadioTransmission] = []
    public var runOverdriveCount: Int = 0
    public var runStarDustEarned: Int = 0
    public var earthApproval: Int = 78
    public var activeDareCode: String = DareSeedHelper.randomCode()
    public var blitzTimer: Double = 60.0
    public let blitzDuration: Double = 60.0
    public var lastReceipt: MissionReceipt?
    private var waveTookDamage: Bool = false

    // Mid-Run 2-Card Mod Draft
    public var activeMods: Set<RunMod> = []
    public var draftChoices: [RunMod] = []
    public var shotsFiredCount: Int = 0

    // Bullet "Graze" Risk-Reward
    public var runGrazes: Int = 0
    public var grazeCharge: Int = 0

    // Dynamic Earth Approval Consequences
    public var lastApprovalDropWave: Int = 0
    public var emergencyTimer: Double = 0
    public var emergencyActive: Bool = false

    // Synth Beat-Drop Synesthesia (ON BEAT 2×)
    public var beatBarCount: Int = 0
    public var beatDropWindow: Double = 0
    public var beatDropPulse: Double = 0
    private var beatDropTextCooldown: Double = 0

    // Chrono Slow-Mo (Bullet Time + Apple Watch Double Tap)
    public var chronoTimer: Double = 0
    public var chronoCooldown: Double = 0
    public let chronoDuration: Double = 2.2

    public var chronoMaxCooldown: Double {
        activeMods.contains(.chronoReserve) ? 14.0 * 0.6 : 14.0
    }

    public var isChronoReady: Bool {
        mode == .playing && chronoTimer <= 0 && chronoCooldown <= 0
    }

    // Space Cocktail milestone state (every 10 levels!)
    public var activeCocktail: SpaceCocktail?
    public var cocktailClearedWave: Int = 0
    public var cocktailLockTimer: Double = 0
    public var runCocktailsEarned: [SpaceCocktail] = []

    // Color-Chain Overdrive (3× same color = special weapon; 2× with Space Cosmo / Platinum!)
    public var chainChannel: LEDChannel?
    public var chainCount: Int = 0
    public var overdriveChannel: LEDChannel?
    public var overdriveTimer: Double = 0
    public let baseOverdriveDuration: Double = 9.0

    public var overdriveDuration: Double {
        var dur = baseOverdriveDuration
        if store.hasPerk("margarita"), let drink = SpaceCocktail.byID("margarita") {
            dur += 2.5 + Double(store.prestigeCount(for: drink)) * 0.5
        }
        if activeMods.contains(.chronoReserve) {
            dur += 2.0
        }
        return dur
    }

    public var requiredChainKills: Int {
        store.hasPerk("cosmo") ? 2 : 3
    }

    public var activeShipSkin: ShipSkin {
        store.selectedShipSkin
    }

    public var activePalette: DisplayPalette {
        store.selectedPalette
    }

    // Entities
    public var player = PlayerState()
    public var bullets: [PlayerBullet] = []
    public var enemyBullets: [EnemyBullet] = []
    public var invaders: [Invader] = []
    public var invaderFrame: Int = 0
    public var boss: SectorBoss?
    public var rogueDrone: RogueDrone?
    public var wingman: WingmanBuddy?
    public var asteroids: [Asteroid] = []
    public var ufo: BonusUFO?
    public var powerups: [PowerUp] = []
    public var particles: [DotParticle] = []
    public var pulseRings: [PulseRing] = []
    public var floatingTexts: [FloatingText] = []
    public var stars: [StarDot] = []

    // External hooks (Audio engine on iOS, Haptics on iOS & watchOS)
    public let store: PersistenceStore
    public let settings: GameSettings
    public let isWatch: Bool
    public var onEvent: ((GameEvent) -> Void)?

    // Internal simulation timers & Daily/Dare Seed PRNG
    private var invaderDir: Double = 1
    private var invaderStepTimer: Double = 0.55
    private var invaderBeatCount: Int = 0
    private var waveInitialInvaderCount: Int = 8
    private var asteroidSpawnTimer: Double = 2.0
    private var ufoTimer: Double = 10.0
    private var beatAccum: Double = 0
    private var dailyRNG: SeededGenerator?

    private var timer: Timer?
    private var lastTickDate: Date?

    public init(store: PersistenceStore, settings: GameSettings = GameSettings(), isWatch: Bool = false) {
        self.store = store
        self.settings = settings
        self.isWatch = isWatch
        self.autoFire = settings.autoFire
        self.stars = (0..<28).map { _ in
            StarDot(
                x: Double.random(in: 0...Self.logicalWidth),
                y: Double.random(in: 0...Self.logicalHeight),
                speed: Double.random(in: 10...36),
                alpha: Double.random(in: 0.08...0.24)
            )
        }
    }

    public var nextCocktailMilestone: Int {
        max(10, Int(ceil(Double(wave) / 10.0)) * 10)
    }

    public var nextCocktail: SpaceCocktail {
        SpaceCocktail.forCompletedWave(nextCocktailMilestone)
    }

    private func nextUnitRandom() -> Double {
        if dailyRNG != nil {
            return dailyRNG!.nextUnit()
        }
        return Double.random(in: 0...1)
    }

    private func nextRangeRandom(_ range: ClosedRange<Double>) -> Double {
        if dailyRNG != nil {
            return dailyRNG!.nextRange(range)
        }
        return Double.random(in: range)
    }

    private func nextBoolRandom() -> Bool {
        nextUnitRandom() < 0.5
    }

    private func adjustEarthApproval(_ delta: Int) {
        earthApproval = max(0, min(110, earthApproval + delta))
    }

    private func emitRadio(_ transmission: RadioTransmission) {
        activeRadio = transmission
        radioTimer = 3.4
        radioLog.insert(transmission, at: 0)
        if radioLog.count > 12 {
            radioLog.removeLast(radioLog.count - 12)
        }
    }

    private func awardScore(_ basePoints: Int, dust: Int = 2) {
        var mult = difficulty.scoreMult
        if store.hasPerk("champagne"), let drink = SpaceCocktail.byID("champagne") {
            mult *= (1.25 + Double(store.prestigeCount(for: drink)) * 0.05)
        }
        let gained = Int((Double(basePoints) * mult).rounded())
        score += gained
        if runMode == .daily {
            store.recordDailyScore(score)
        } else if runMode == .blitz {
            store.recordBlitzScore(score)
        }
        store.recordScore(score)

        // 60s Coffee Blitz pays 2× Star Dust; Watch Scout Runs earn an extra +25%!
        var bonusDust = activeSectorEvent == .asteroidBelt ? dust * 2 : dust
        if runMode == .blitz { bonusDust *= 2 }
        let finalDust = isWatch ? max(1, Int((Double(bonusDust) * 1.25).rounded())) : bonusDust
        runStarDustEarned += finalDust
        store.addStarDust(finalDust)
    }

    // MARK: - Loop Lifecycle

    public func startLoop() {
        guard timer == nil else { return }
        lastTickDate = Date()
        // 120Hz ProMotion on iPhone Duo / iPhone Pro, battery-friendly 60Hz on Apple Watch
        let interval = isWatch ? (1.0 / 60.0) : (1.0 / 120.0)
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
    }

    public func stopLoop() {
        timer?.invalidate()
        timer = nil
        lastTickDate = nil
    }

    private func tick() {
        let now = Date()
        let rawDt = lastTickDate.map { now.timeIntervalSince($0) } ?? (1.0 / 60.0)
        lastTickDate = now
        let dt = min(0.05, max(0.001, rawDt))
        autoFire = settings.autoFire
        update(dt: dt)
        frameCounter &+= 1
    }

    // MARK: - Player Input API (Touch Drag, Duo Trackpad, Watch Digital Crown)

    public func handlePrimaryTap() {
        switch mode {
        case .title, .gameover:
            startGame(mode: runMode, dareCode: runMode == .dare ? activeDareCode : nil)
        case .briefing:
            if briefingTimer >= 0.3 {
                launchFromBriefing()
            }
        case .paused:
            mode = .playing
        case .draft:
            break
        case .cocktail:
            if cocktailLockTimer <= 0 {
                advanceAfterCocktail()
            }
        case .playing:
            if !settings.autoFire {
                tryFirePlayer()
            }
        }
    }

    public func togglePause() {
        if mode == .playing {
            mode = .paused
        } else if mode == .paused {
            mode = .playing
        }
    }

    public func returnToTitle() {
        mode = .title
        boss = nil
        ufo = nil
        rogueDrone = nil
        wingman = nil
        invaders = []
        bullets = []
        enemyBullets = []
        asteroids = []
        powerups = []
        draftChoices = []
        activeRadio = nil
        radioTimer = 0
        waveBannerTimer = 0
        pewPewBannerTimer = 0
        overdriveChannel = nil
        overdriveTimer = 0
        chainChannel = nil
        chainCount = 0
        activeSectorEvent = .none
        chronoTimer = 0
        chronoCooldown = 0
        emergencyActive = false
        emergencyTimer = 0
        beatDropWindow = 0
        beatDropPulse = 0
    }

    public func movePlayerBy(dx: Double, dy: Double) {
        guard mode == .playing else { return }
        let perkBoost = store.hasPerk("espressomartini") ? 1.18 : 1.0
        let sensitivity = (isWatch ? 1.35 : 1.18) * settings.controlSensitivity * perkBoost
        player.targetX = clamp(player.targetX + dx * sensitivity, 24, Self.logicalWidth - 24)
        player.targetY = clamp(player.targetY + dy * 0.9 * settings.controlSensitivity * perkBoost, Self.logicalHeight - 150, Self.logicalHeight - 44)
    }

    /// Digital Crown steering for Apple Watch: spins move ship smoothly along the flight lane.
    public func movePlayerByCrown(delta: Double) {
        guard mode == .playing else { return }
        let perkBoost = store.hasPerk("espressomartini") ? 1.18 : 1.0
        player.targetX = clamp(player.targetX + delta * 15.0 * settings.controlSensitivity * perkBoost, 24, Self.logicalWidth - 24)
    }

    public var briefingTimer: Double = 0
    public let briefingDuration: Double = 5.0
    private var lastBriefingBlipStep: Int = -1

    public func startGame(mode requestedRunMode: RunMode = .endless, dareCode: String? = nil, startingWave: Int = 1) {
        let targetWave = max(1, startingWave)
        runMode = requestedRunMode
        switch requestedRunMode {
        case .daily:
            let key = DailySeedHelper.todayKey()
            activeDareCode = "DAY-\(DailySeedHelper.shortDateLabel().replacingOccurrences(of: "/", with: ""))"
            dailyRNG = SeededGenerator(seed: DailySeedHelper.seedValue(for: key))
        case .dare:
            let norm = DareSeedHelper.normalize(dareCode ?? activeDareCode)
            activeDareCode = norm
            dailyRNG = SeededGenerator(seed: DailySeedHelper.seedValue(for: norm))
        case .endless, .blitz:
            let code = DareSeedHelper.randomCode()
            activeDareCode = code
            dailyRNG = SeededGenerator(seed: DailySeedHelper.seedValue(for: code))
        }

        briefingTimer = 0
        lastBriefingBlipStep = -1
        score = 0
        wave = targetWave
        accentChannel = LEDChannel.accent(forWave: targetWave)
        maxLives = difficulty.startingLives
        lives = maxLives
        shake = 0
        hitFlash = 0
        pewPewBannerTimer = 0
        earthApproval = 78
        waveTookDamage = false
        blitzTimer = blitzDuration
        chainChannel = nil
        chainCount = 0
        overdriveChannel = nil
        overdriveTimer = 0
        activeCocktail = nil
        activeSectorEvent = .none
        runCocktailsEarned = []
        runOverdriveCount = 0
        runStarDustEarned = 0
        lastReceipt = nil
        radioLog = []
        activeRadio = nil
        radioTimer = 0

        activeMods = []
        draftChoices = []
        shotsFiredCount = 0
        runGrazes = 0
        grazeCharge = 0
        rogueDrone = nil
        wingman = nil
        lastApprovalDropWave = 0
        emergencyTimer = 0
        emergencyActive = false
        beatBarCount = 0
        beatDropWindow = 0
        beatDropPulse = 0
        beatDropTextCooldown = 0
        chronoTimer = 0
        chronoCooldown = 0

        bullets = []
        enemyBullets = []
        asteroids = []
        powerups = []
        particles = []
        floatingTexts = []
        pulseRings = []
        boss = nil
        ufo = nil
        ufoTimer = 10
        asteroidSpawnTimer = 2.0

        player = PlayerState()
        player.invuln = targetWave > 1 ? 1.25 : 0.8
        player.fireCooldown = 0.1
        player.weaponTier = store.hasPerk("maitai") ? 2 : 1
        if targetWave > 1 {
            player.weaponTier = max(player.weaponTier, targetWave >= 30 ? 3 : 2)
        }
        player.overclockTimer = 0
        player.shieldActive = store.hasPerk("oldfashioned") || targetWave > 1

        if targetWave == 1 && settings.showBriefing && requestedRunMode == .endless {
            mode = .briefing
        } else {
            mode = .playing
            if targetWave > 1 {
                emitRadio(RadioTransmission(sender: "CONTROL", text: "REPLAY JUMP TO LEVEL \(targetWave)! BOSS INCOMING.", accent: accentChannel))
            } else if requestedRunMode == .daily {
                emitRadio(RadioTransmission.dailyLine(dateLabel: DailySeedHelper.shortDateLabel()))
            } else if requestedRunMode == .dare {
                emitRadio(RadioTransmission.dareLine(code: activeDareCode))
            } else if requestedRunMode == .blitz {
                emitRadio(RadioTransmission.blitzLine())
            }
            spawnWave(targetWave)
        }
    }

    /// Creates a portable snapshot of the current run for Apple Watch -> iPhone Duo Handoff.
    public func makeHandoffSnapshot() -> RunHandoffSnapshot {
        RunHandoffSnapshot(
            wave: wave,
            score: score,
            lives: max(1, lives),
            equippedCocktailID: store.equippedCocktailID,
            shipSkinID: store.selectedShipSkinID,
            bestChain: runOverdriveCount
        )
    }

    /// Resumes an active Apple Watch Scout Run seamlessly on iPhone Duo with full audio & arena.
    public func resumeFromHandoff(_ snapshot: RunHandoffSnapshot) {
        runMode = .endless
        dailyRNG = nil
        score = snapshot.score
        wave = max(1, snapshot.wave)
        maxLives = difficulty.startingLives
        lives = min(maxLives, max(1, snapshot.lives))
        runOverdriveCount = snapshot.bestChain
        runCocktailsEarned = []
        runStarDustEarned = 0
        lastReceipt = nil
        pewPewBannerTimer = 0
        activeMods = []
        draftChoices = []
        shotsFiredCount = 0
        runGrazes = 0
        grazeCharge = 0
        rogueDrone = nil
        wingman = nil
        lastApprovalDropWave = 0
        emergencyTimer = 0
        emergencyActive = false
        beatBarCount = 0
        beatDropWindow = 0
        beatDropPulse = 0
        beatDropTextCooldown = 0
        chronoTimer = 0
        chronoCooldown = 0
        bullets = []
        enemyBullets = []
        asteroids = []
        powerups = []
        particles = []
        floatingTexts = []
        pulseRings = []
        boss = nil
        ufo = nil
        player = PlayerState()
        player.invuln = 1.4
        player.weaponTier = store.hasPerk("maitai") ? 2 : 1
        player.overclockTimer = 0
        player.shieldActive = store.hasPerk("oldfashioned")
        mode = .playing
        emitRadio(RadioTransmission(
            sender: "CONTROL",
            text: "WATCH HANDOFF LOCKED. WAVE \(String(format: "%02d", wave)) LIVE.",
            accent: LEDChannel.accent(forWave: wave)
        ))
        spawnWave(wave)
    }

    public func launchFromBriefing() {
        guard mode == .briefing else { return }
        mode = .playing
        spawnWave(1)
    }

    public func advanceAfterCocktail() {
        mode = .playing
        activeCocktail = nil
        wave += 1
        spawnWave(wave)
    }

    /// Selects one of the offered mid-run mod upgrades after a non-trophy boss wave.
    public func selectRunMod(_ mod: RunMod) {
        guard mode == .draft else { return }
        activeMods.insert(mod)
        draftChoices = []
        mode = .playing
        spawnPulseRing(x: player.x, y: player.y, color: mod.accent.color, maxRadius: 96)
        spawnParticles(x: player.x, y: player.y, color: mod.accent.color, count: 16, speed: 160)
        addFloatingText("\(mod.shortTag) ONLINE!", x: player.x, y: player.y - 28, color: mod.accent.color)
        emitRadio(RadioTransmission(sender: "CONTROL", text: "MOD INSTALLED: \(mod.title).", accent: mod.accent))
        onEvent?(.overdrive(mod.accent))
        wave += 1
        spawnWave(wave)
    }

    /// Triggers Chrono Slow-Mo bullet time (2.2s at 0.35× enemy speed; 14s cooldown or 8.4s with Chrono Reserve).
    public func triggerChronoSlowMo() {
        guard mode == .playing, chronoTimer <= 0, chronoCooldown <= 0 else { return }
        chronoTimer = chronoDuration
        chronoCooldown = chronoMaxCooldown
        shake = max(shake, 4)
        spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.mint.color, maxRadius: 145)
        spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.indigo.color, maxRadius: 96)
        spawnParticles(x: player.x, y: player.y, color: LEDChannel.mint.color, count: 14, speed: 140)
        addFloatingText("CHRONO SLOW-MO!", x: player.x, y: player.y - 30, color: LEDChannel.mint.color)
        emitRadio(RadioTransmission(sender: "CONTROL", text: "CHRONO FIELD ENGAGED. BULLET TIME ONLINE.", accent: .mint))
        onEvent?(.overdrive(.mint))
    }

    // MARK: - Weapons

    public func tryFirePlayer() {
        guard player.fireCooldown <= 0 else { return }

        shotsFiredCount += 1
        let startBulletIdx = bullets.count

        let od = overdriveChannel
        let tier = max(1, min(3, player.weaponTier))
        let isOverclocked = player.overclockTimer > 0
        let espressoScale = store.hasPerk("espressomartini") ? 0.80 : 1.0
        let overclockScale = isOverclocked ? 0.72 : 1.0
        // Persistent Weapon Tier (1/2/3) + Overclock stack cleanly with ALL 10 Overdrive weapons!
        let tierCadenceScale = (od != nil && tier >= 2) ? (tier == 3 ? 0.84 : 0.90) : 1.0
        let fireScale = espressoScale * overclockScale * tierCadenceScale

        switch od {
        case .red:
            player.fireCooldown = 0.095 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 10, y: player.y - 13, vx: -36, vy: -535, channel: .red))
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -555, channel: .red))
                bullets.append(PlayerBullet(x: player.x + 10, y: player.y - 13, vx: 36, vy: -535, channel: .red))
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 14, vx: 0, vy: -545, channel: .red))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 14, vx: 0, vy: -545, channel: .red))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -550, channel: .red))
            }
            onEvent?(.pew(.red))

        case .amber:
            player.fireCooldown = 0.21 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 11, y: player.y - 14, vx: -28, vy: -570, channel: .amber, pierce: 2, damage: 2))
                bullets.append(PlayerBullet(x: player.x, y: player.y - 17, vx: 0, vy: -595, channel: .amber, pierce: 3, damage: 2))
                bullets.append(PlayerBullet(x: player.x + 11, y: player.y - 14, vx: 28, vy: -570, channel: .amber, pierce: 2, damage: 2))
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 7, y: player.y - 15, vx: 0, vy: -580, channel: .amber, pierce: 2, damage: 2))
                bullets.append(PlayerBullet(x: player.x + 7, y: player.y - 15, vx: 0, vy: -580, channel: .amber, pierce: 2, damage: 2))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -580, channel: .amber, pierce: 2, damage: 2))
            }
            onEvent?(.pew(.amber))

        case .cyan:
            player.fireCooldown = 0.21 * fireScale
            let spread: [Double] = tier >= 3 ? [-175, -88, 0, 88, 175] : (tier == 2 ? [-145, -52, 52, 145] : [-125, 0, 125])
            for vx in spread {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 14, vx: vx, vy: -480, channel: .cyan))
            }
            onEvent?(.pew(.cyan))

        case .green:
            player.fireCooldown = 0.20 * fireScale
            if tier >= 3 {
                for vx in [-95.0, -34.0, 34.0, 95.0] {
                    bullets.append(PlayerBullet(x: player.x + vx * 0.08, y: player.y - 14, vx: vx, vy: -440, channel: .green, homing: true))
                }
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 13, vx: -62, vy: -430, channel: .green, homing: true))
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -450, channel: .green, homing: true))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 13, vx: 62, vy: -430, channel: .green, homing: true))
            } else {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 13, vx: -55, vy: -430, channel: .green, homing: true))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 13, vx: 55, vy: -430, channel: .green, homing: true))
            }
            onEvent?(.pew(.green))

        case .magenta:
            player.fireCooldown = 0.16 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 6, y: player.y - 16, vx: 0, vy: -570, channel: .magenta, pierce: 3, damage: 2))
                bullets.append(PlayerBullet(x: player.x + 6, y: player.y - 16, vx: 0, vy: -570, channel: .magenta, pierce: 3, damage: 2))
                for vx in [-135.0, 0.0, 135.0] {
                    bullets.append(PlayerBullet(x: player.x, y: player.y - 12, vx: vx, vy: -495, channel: .magenta))
                }
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 6, y: player.y - 16, vx: 0, vy: -565, channel: .magenta, pierce: 2, damage: 2))
                bullets.append(PlayerBullet(x: player.x + 6, y: player.y - 16, vx: 0, vy: -565, channel: .magenta, pierce: 2, damage: 2))
                bullets.append(PlayerBullet(x: player.x - 10, y: player.y - 12, vx: -105, vy: -490, channel: .magenta))
                bullets.append(PlayerBullet(x: player.x + 10, y: player.y - 12, vx: 105, vy: -490, channel: .magenta))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -560, channel: .magenta, pierce: 2, damage: 2))
                bullets.append(PlayerBullet(x: player.x - 9, y: player.y - 12, vx: -95, vy: -490, channel: .magenta))
                bullets.append(PlayerBullet(x: player.x + 9, y: player.y - 12, vx: 95, vy: -490, channel: .magenta))
            }
            onEvent?(.pew(.magenta))

        case .solar:
            // SOLAR NOVA: Heavy explosive splash bolt damaging nearby enemies on impact
            player.fireCooldown = 0.24 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 10, y: player.y - 14, vx: -72, vy: -505, channel: .solar, damage: 2, splashRadius: 62))
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -520, channel: .solar, damage: 2, splashRadius: 62))
                bullets.append(PlayerBullet(x: player.x + 10, y: player.y - 14, vx: 72, vy: -505, channel: .solar, damage: 2, splashRadius: 62))
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 15, vx: -36, vy: -510, channel: .solar, damage: 2, splashRadius: 56))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 15, vx: 36, vy: -510, channel: .solar, damage: 2, splashRadius: 56))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -510, channel: .solar, damage: 2, splashRadius: 56))
            }
            onEvent?(.pew(.solar))

        case .mint:
            // MINT FREEZE: Fast cryo bolts (while active, slows all enemies & enemy bullets!)
            player.fireCooldown = 0.15 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 12, y: player.y - 13, vx: -45, vy: -530, channel: .mint))
                bullets.append(PlayerBullet(x: player.x - 4, y: player.y - 16, vx: 0, vy: -545, channel: .mint))
                bullets.append(PlayerBullet(x: player.x + 4, y: player.y - 16, vx: 0, vy: -545, channel: .mint))
                bullets.append(PlayerBullet(x: player.x + 12, y: player.y - 13, vx: 45, vy: -530, channel: .mint))
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 9, y: player.y - 14, vx: 0, vy: -530, channel: .mint))
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -545, channel: .mint))
                bullets.append(PlayerBullet(x: player.x + 9, y: player.y - 14, vx: 0, vy: -530, channel: .mint))
            } else {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 14, vx: 0, vy: -530, channel: .mint))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 14, vx: 0, vy: -530, channel: .mint))
            }
            onEvent?(.pew(.mint))

        case .indigo:
            // INDIGO WAVE: Wide piercing plasma wave bolt sweeping across columns
            player.fireCooldown = 0.20 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 12, y: player.y - 15, vx: -42, vy: -525, channel: .indigo, pierce: 2, damage: 2, wideHit: true))
                bullets.append(PlayerBullet(x: player.x + 12, y: player.y - 15, vx: 42, vy: -525, channel: .indigo, pierce: 2, damage: 2, wideHit: true))
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -525, channel: .indigo, pierce: 2, damage: 2, wideHit: true))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -520, channel: .indigo, pierce: 1, damage: 1, wideHit: true))
            }
            onEvent?(.pew(.indigo))

        case .volt:
            // VOLT CHAIN: High-velocity lightning bolts that arc to an adjacent target on hit
            player.fireCooldown = 0.14 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 11, y: player.y - 14, vx: -45, vy: -635, channel: .volt, chainArc: true))
                bullets.append(PlayerBullet(x: player.x, y: player.y - 17, vx: 0, vy: -650, channel: .volt, chainArc: true))
                bullets.append(PlayerBullet(x: player.x + 11, y: player.y - 14, vx: 45, vy: -635, channel: .volt, chainArc: true))
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 7, y: player.y - 15, vx: 0, vy: -640, channel: .volt, chainArc: true))
                bullets.append(PlayerBullet(x: player.x + 7, y: player.y - 15, vx: 0, vy: -640, channel: .volt, chainArc: true))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -640, channel: .volt, chainArc: true))
            }
            onEvent?(.pew(.volt))

        case .rose:
            // ROSE PRISM: Multi-way cosmic barrage with piercing center rail(s)
            player.fireCooldown = 0.17 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 6, y: player.y - 16, vx: 0, vy: -570, channel: .rose, pierce: 3, damage: 2))
                bullets.append(PlayerBullet(x: player.x + 6, y: player.y - 16, vx: 0, vy: -570, channel: .rose, pierce: 3, damage: 2))
                for vx in [-195.0, -110.0, 0.0, 110.0, 195.0] {
                    bullets.append(PlayerBullet(x: player.x, y: player.y - 13, vx: vx, vy: -500, channel: .rose))
                }
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 6, y: player.y - 16, vx: 0, vy: -565, channel: .rose, pierce: 2, damage: 2))
                bullets.append(PlayerBullet(x: player.x + 6, y: player.y - 16, vx: 0, vy: -565, channel: .rose, pierce: 2, damage: 2))
                for vx in [-165.0, -82.0, 82.0, 165.0] {
                    bullets.append(PlayerBullet(x: player.x, y: player.y - 13, vx: vx, vy: -495, channel: .rose))
                }
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -560, channel: .rose, pierce: 2, damage: 2))
                for vx in [-160.0, -78.0, 78.0, 160.0] {
                    bullets.append(PlayerBullet(x: player.x, y: player.y - 13, vx: vx, vy: -495, channel: .rose))
                }
            }
            onEvent?(.pew(.rose))

        case nil:
            player.fireCooldown = 0.23 * fireScale
            if tier >= 3 {
                bullets.append(PlayerBullet(x: player.x - 10, y: player.y - 13, vx: -55, vy: -480, channel: nil))
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -495, channel: nil))
                bullets.append(PlayerBullet(x: player.x + 10, y: player.y - 13, vx: 55, vy: -480, channel: nil))
            } else if tier == 2 {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 14, vx: 0, vy: -485, channel: nil))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 14, vx: 0, vy: -485, channel: nil))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -480, channel: nil))
            }
            onEvent?(.pew(nil))
        }

        // Run Mod: Chain Lightning — every 6th player volley spawns a chain-arc bolt
        if activeMods.contains(.chainLightning) && shotsFiredCount % 6 == 0 {
            bullets.append(PlayerBullet(x: player.x, y: player.y - 17, vx: 0, vy: -610, channel: .volt, chainArc: true))
        }

        // Run Mod: Ricochet Rails — player bullets bounce off left/right walls once
        if activeMods.contains(.ricochetRails) && startBulletIdx < bullets.count {
            for idx in startBulletIdx..<bullets.count {
                bullets[idx].bounces = 1
            }
        }
    }

    // MARK: - Core Simulation Update

    private func update(dt: Double) {
        time += dt

        // Beat-synced TRON pulse clock (adapts to selected SynthGenre!)
        let baseBpm: Double = switch settings.synthGenre {
        case .tronGrid: 124.0
        case .outrun: 116.0
        case .acid303: 134.0
        }
        let bpm: Double = boss != nil ? baseBpm + 8.0 : (overdriveChannel != nil ? baseBpm + 4.0 : baseBpm)
        let beatPeriod = 60.0 / bpm
        beatAccum += dt
        if beatAccum >= beatPeriod {
            beatAccum -= beatPeriod
            beatPulse = 1.0
            if mode == .playing {
                beatBarCount += 1
                if beatBarCount % 4 == 0 {
                    beatDropWindow = 0.36
                    beatDropPulse = 1.0
                }
            }
        } else {
            beatPulse = max(0, beatPulse - dt * 3.4)
        }
        if beatDropWindow > 0 { beatDropWindow = max(0, beatDropWindow - dt) }
        if beatDropPulse > 0 { beatDropPulse = max(0, beatDropPulse - dt * 2.6) }
        if beatDropTextCooldown > 0 { beatDropTextCooldown = max(0, beatDropTextCooldown - dt) }

        if radioTimer > 0 {
            radioTimer = max(0, radioTimer - dt)
            if radioTimer <= 0 {
                activeRadio = nil
            }
        }

        let starMult = mode == .playing ? (activeSectorEvent == .asteroidBelt ? 2.1 : 1.4) : 0.5
        for i in stars.indices {
            stars[i].y += stars[i].speed * dt * starMult
            if stars[i].y > Self.logicalHeight {
                stars[i].y = -2
                stars[i].x = Double.random(in: 0...Self.logicalWidth)
            }
        }

        if mode == .briefing {
            briefingTimer += dt
            let blipStep = Int(briefingTimer / 0.09)
            if briefingTimer < 4.2 && blipStep != lastBriefingBlipStep {
                lastBriefingBlipStep = blipStep
                onEvent?(.briefingBlip)
            }
            if briefingTimer >= briefingDuration {
                launchFromBriefing()
            }
            return
        }

        if mode == .cocktail {
            if cocktailLockTimer > 0 { cocktailLockTimer = max(0, cocktailLockTimer - dt) }
            updateParticles(dt: dt)
            return
        }

        if mode == .draft {
            updateParticles(dt: dt)
            updatePulseRings(dt: dt)
            return
        }

        guard mode == .playing else { return }

        if runMode == .blitz {
            blitzTimer = max(0, blitzTimer - dt)
            if blitzTimer <= 0 {
                finishRun()
                return
            }
        }

        if shake > 0 { shake = max(0, shake - dt * 38) }
        if hitFlash > 0 { hitFlash = max(0, hitFlash - dt) }
        if waveBannerTimer > 0 { waveBannerTimer = max(0, waveBannerTimer - dt) }
        if pewPewBannerTimer > 0 { pewPewBannerTimer = max(0, pewPewBannerTimer - dt) }
        if chronoTimer > 0 { chronoTimer = max(0, chronoTimer - dt) }
        if chronoCooldown > 0 { chronoCooldown = max(0, chronoCooldown - dt) }

        // Pause Overdrive & Overclock timers during wave transition banners so players never lose buff time!
        if overdriveChannel != nil && waveBannerTimer <= 0.6 {
            overdriveTimer -= dt
            if overdriveTimer <= 0 {
                overdriveChannel = nil
                overdriveTimer = 0
            }
        }
        if player.overclockTimer > 0 && waveBannerTimer <= 0.6 {
            player.overclockTimer = max(0, player.overclockTimer - dt)
        }

        if player.invuln > 0 { player.invuln = max(0, player.invuln - dt) }
        if player.fireCooldown > 0 { player.fireCooldown = max(0, player.fireCooldown - dt) }

        let lerp = 1.0 - exp(-26.0 * dt)
        player.x += (player.targetX - player.x) * lerp
        player.y += (player.targetY - player.y) * lerp

        if autoFire { tryFirePlayer() }

        updatePlayerBullets(dt: dt)
        updateEnemyBullets(dt: dt)
        updateInvaders(dt: dt)
        updateBoss(dt: dt)
        updateAsteroids(dt: dt)
        updateUFO(dt: dt)
        updateRogueDroneAndWingman(dt: dt)
        resolveBulletCollisions()
        updatePowerUps(dt: dt)
        updateEarthApprovalConsequences(dt: dt)

        // Check wave completion -> Earth Approval boost + Trophy on wave % 10 + 2-Card Mod Draft on wave % 5!
        if invaders.isEmpty && boss == nil {
            if !waveTookDamage {
                adjustEarthApproval(7)
                emitRadio(RadioTransmission.earthNewsLine("NO-HIT WAVE! CONGRESS CANCELLED PANIC MEETING.", accent: .green))
            } else {
                adjustEarthApproval(4)
            }
            if wave % 10 == 0 && runMode != .blitz {
                triggerCocktailReward(completedWave: wave)
                return
            }
            if wave % 5 == 0 && wave % 10 != 0 && runMode != .blitz {
                triggerModDraft()
                return
            }
            wave += 1
            spawnWave(wave)
            onEvent?(.powerUp)
        }

        updateParticles(dt: dt)
        updatePulseRings(dt: dt)
        updateFloatingTexts(dt: dt)
    }

    private func updatePlayerBullets(dt: Double) {
        for i in stride(from: bullets.count - 1, through: 0, by: -1) {
            if bullets[i].homing, let target = findNearestTarget(x: bullets[i].x, y: bullets[i].y) {
                let dx = target.x - bullets[i].x
                let dy = target.y - bullets[i].y
                let len = max(1, hypot(dx, dy))
                let desiredVx = (dx / len) * 440
                let desiredVy = min(-180, (dy / len) * 440)
                let factor = min(1.0, dt * 8.5)
                bullets[i].vx += (desiredVx - bullets[i].vx) * factor
                bullets[i].vy += (desiredVy - bullets[i].vy) * factor
            }
            bullets[i].x += bullets[i].vx * dt
            bullets[i].y += bullets[i].vy * dt

            if bullets[i].bounces > 0 {
                if bullets[i].x < 10 && bullets[i].vx < 0 {
                    bullets[i].x = 10
                    bullets[i].vx *= -1
                    bullets[i].bounces -= 1
                    spawnParticles(x: bullets[i].x, y: bullets[i].y, color: (bullets[i].channel ?? .cyan).color, count: 4, speed: 75)
                } else if bullets[i].x > Self.logicalWidth - 10 && bullets[i].vx > 0 {
                    bullets[i].x = Self.logicalWidth - 10
                    bullets[i].vx *= -1
                    bullets[i].bounces -= 1
                    spawnParticles(x: bullets[i].x, y: bullets[i].y, color: (bullets[i].channel ?? .cyan).color, count: 4, speed: 75)
                }
            }

            if bullets[i].y < -24 || bullets[i].x < -24 || bullets[i].x > Self.logicalWidth + 24 {
                bullets.remove(at: i)
            }
        }
    }

    private func updateEnemyBullets(dt: Double) {
        let chronoScale = chronoTimer > 0 ? 0.35 : 1.0
        let cryoScale = (overdriveChannel == .mint ? 0.52 : 1.0) * chronoScale
        let negroniScale = store.hasPerk("negroni") ? 0.82 : 1.0
        let speedScale = (isWatch ? 0.88 : 1.0) * cryoScale * negroniScale * difficulty.bulletSpeedMult
        for i in stride(from: enemyBullets.count - 1, through: 0, by: -1) {
            guard i < enemyBullets.count else { continue }
            enemyBullets[i].x += enemyBullets[i].vx * dt * speedScale
            enemyBullets[i].y += enemyBullets[i].vy * dt * speedScale

            if enemyBullets[i].bounces > 0 {
                if enemyBullets[i].x < 10 && enemyBullets[i].vx < 0 {
                    enemyBullets[i].vx *= -1
                    enemyBullets[i].bounces -= 1
                    spawnParticles(x: enemyBullets[i].x, y: enemyBullets[i].y, color: enemyBullets[i].channel.color, count: 4, speed: 65)
                } else if enemyBullets[i].x > Self.logicalWidth - 10 && enemyBullets[i].vx > 0 {
                    enemyBullets[i].vx *= -1
                    enemyBullets[i].bounces -= 1
                    spawnParticles(x: enemyBullets[i].x, y: enemyBullets[i].y, color: enemyBullets[i].channel.color, count: 4, speed: 65)
                }
            }

            if enemyBullets[i].y > Self.logicalHeight + 24 || enemyBullets[i].x < -24 || enemyBullets[i].x > Self.logicalWidth + 24 {
                enemyBullets.remove(at: i)
                continue
            }

            let halfW: Double = enemyBullets[i].kind == .bar ? 9 : 4.5
            let halfH: Double = enemyBullets[i].kind == .bar ? 4 : 7
            let pad: Double = isWatch ? 6.5 : 7.5
            if abs(enemyBullets[i].x - player.x) < halfW + pad && abs(enemyBullets[i].y - player.y) < halfH + pad {
                enemyBullets.remove(at: i)
                damagePlayer(fromBullet: true)
                if enemyBullets.isEmpty { break }
                continue
            }

            // Bullet "Graze" Risk-Reward: near-miss within 26px awards score, sparks, and Overdrive charge!
            if !enemyBullets[i].grazed && player.invuln <= 0 && hypot(enemyBullets[i].x - player.x, enemyBullets[i].y - player.y) < 26 {
                enemyBullets[i].grazed = true
                runGrazes += 1
                awardScore(25, dust: 3)
                let mx = (enemyBullets[i].x + player.x) * 0.5
                let my = (enemyBullets[i].y + player.y) * 0.5
                spawnParticles(x: mx, y: my, color: LEDChannel.cyan.color, count: 5, speed: 120)
                spawnParticles(x: mx, y: my, color: LEDChannel.volt.color, count: 4, speed: 135)
                addFloatingText("+25 GRAZE", x: player.x, y: player.y - 22, color: LEDChannel.cyan.color)

                let hasMagnet = activeMods.contains(.grazeMagnet)
                if overdriveChannel != nil {
                    let ext = hasMagnet ? 0.70 : 0.35
                    overdriveTimer = min(overdriveDuration, overdriveTimer + ext)
                    onEvent?(.chainPip(1))
                } else {
                    grazeCharge += 1
                    let threshold = hasMagnet ? 2 : 4
                    if grazeCharge >= threshold {
                        grazeCharge = 0
                        adjustEarthApproval(2)
                        let boostChannel = chainChannel ?? accentChannel
                        spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.volt.color, maxRadius: 56)
                        addFloatingText("GRAZE BOOST!", x: player.x, y: player.y - 36, color: LEDChannel.volt.color)
                        registerColorKill(boostChannel)
                    } else {
                        onEvent?(.chainPip(grazeCharge))
                    }
                }
            }
        }
    }

    private func updateInvaders(dt: Double) {
        guard !invaders.isEmpty else { return }

        let diff = difficulty
        let chronoScale = chronoTimer > 0 ? 0.35 : 1.0
        let cryoScale = (overdriveChannel == .mint ? 0.55 : 1.0) * (store.hasPerk("negroni") ? 0.82 : 1.0) * chronoScale
        let frac = min(1.0, Double(invaders.count) / Double(max(6, waveInitialInvaderCount)))
        let minFullStep = diff == .blackout ? 0.16 : (diff == .tipsy ? 0.22 : 0.30)
        let minFastStep = diff == .blackout ? 0.09 : (diff == .tipsy ? 0.115 : 0.14)
        let fullGridStep = max(minFullStep, 0.52 - Double(max(0, wave - 1)) * 0.011)
        let stepInterval = max(minFastStep, fullGridStep * (0.45 + 0.55 * frac))
        invaderStepTimer -= dt * cryoScale * diff.speedMult

        for i in invaders.indices {
            if invaders[i].hitFlash > 0 { invaders[i].hitFlash = max(0, invaders[i].hitFlash - dt) }
            if invaders[i].kind == .weaver || invaders[i].kind == .cryo {
                invaders[i].weavePhase += dt * 4.5 * cryoScale * diff.speedMult
            }
        }

        if invaderStepTimer <= 0 {
            invaderStepTimer = stepInterval
            invaderFrame = 1 - invaderFrame
            onEvent?(.marchBeat(invaderBeatCount))
            invaderBeatCount += 1

            let stepX = 11.0 * invaderDir
            let hitEdge = invaders.contains { ($0.x + stepX) < 24 || ($0.x + stepX) > Self.logicalWidth - 24 }
            if hitEdge {
                invaderDir *= -1
                let dropY = diff == .blackout ? 19.0 : 16.0
                for i in invaders.indices { invaders[i].y += dropY }
            } else {
                for i in invaders.indices {
                    invaders[i].x += stepX
                    if (invaders[i].kind == .phase || invaders[i].kind == .warp) && nextUnitRandom() < (diff == .blackout ? 0.22 : 0.14) {
                        let jump = (nextBoolRandom() ? -1.0 : 1.0) * 28.0
                        let nx = clamp(invaders[i].x + jump, 28, Self.logicalWidth - 28)
                        spawnParticles(x: invaders[i].x, y: invaders[i].y, color: invaders[i].channel.color, count: 5, speed: 70)
                        invaders[i].x = nx
                    }
                }
            }

            let shootCap = diff == .blackout ? 0.88 : (diff == .tipsy ? 0.72 : 0.62)
            let shootChance = min(shootCap, (0.18 + Double(wave) * 0.016) * diff.fireRateMult)
            let maxBullets = min(diff.maxEnemyBullets, Int(((3.0 + Double(wave) * 0.55) * diff.fireRateMult).rounded()))
            for _ in 0..<diff.shootersPerStep {
                if nextUnitRandom() < shootChance && enemyBullets.count < maxBullets {
                    let idx = Int(nextUnitRandom() * Double(invaders.count)) % invaders.count
                    fireInvaderShot(invaders[idx])
                }
            }
        }

        for i in invaders.indices {
            let dx = invaders[i].renderedX
            if abs(dx - player.x) < 18 && abs(invaders[i].y - player.y) < 18 {
                damagePlayer()
                invaders[i].y -= 36
            } else if invaders[i].y > Self.logicalHeight - 24 {
                damagePlayer()
                invaders[i].y = 84
            }
        }
    }

    private func updateBoss(dt: Double) {
        guard var b = boss else { return }
        let diff = difficulty
        let chronoScale = chronoTimer > 0 ? 0.35 : 1.0
        let cryoScale = (overdriveChannel == .mint ? 0.58 : 1.0) * (store.hasPerk("negroni") ? 0.85 : 1.0) * chronoScale
        if b.hitFlash > 0 { b.hitFlash = max(0, b.hitFlash - dt) }

        // Phase 2 Enrage (50% Sober / 55% Tipsy / 65% Blackout)
        if b.phase == 1 && Double(b.hp) <= Double(b.maxHp) * diff.bossPhase2Ratio {
            b.phase = 2
            b.vx *= diff == .blackout ? 1.32 : 1.25
            shake = max(shake, 8)
            spawnPulseRing(x: b.x, y: b.y, color: b.channel.color, maxRadius: 112)
            addFloatingText("\(b.archetype.displayName) P2!", x: b.x, y: b.y - 26, color: b.channel.color)
            emitRadio(RadioTransmission(
                sender: "CONTROL",
                text: "\(b.archetype.displayName) ENRAGED! PHASE 2.",
                accent: b.channel
            ))
            onEvent?(.bossCharge)
        }

        b.waveTime += dt * cryoScale
        let beamHolding = b.beamTelegraphTimer > 0 || b.beamActiveTimer > 0

        // Archetype-distinct movement & special mechanics
        switch b.archetype {
        case .dreadnought:
            b.x += b.vx * dt * cryoScale
            if b.x < 56 && b.vx < 0 { b.vx *= -1 }
            if b.x > Self.logicalWidth - 56 && b.vx > 0 { b.vx *= -1 }
            b.y = 112

        case .prismSerpent:
            let phaseSpeed = (b.phase == 2 ? 1.22 : 1.0) * diff.speedMult
            b.x = clamp(Self.logicalWidth / 2 + sin(b.waveTime * 1.15 * phaseSpeed) * 114.0, 56, Self.logicalWidth - 56)
            b.y = 112.0 + sin(b.waveTime * 2.3 * phaseSpeed) * 22.0
            if b.phase == 2 {
                b.blinkTimer -= dt * cryoScale * diff.fireRateMult
                if b.blinkTimer <= 0 {
                    b.blinkTimer = 2.9
                    spawnParticles(x: b.x, y: b.y, color: b.channel.color, count: 10, speed: 120)
                    b.waveTime += Double.pi * 0.72
                    b.x = clamp(Self.logicalWidth / 2 + sin(b.waveTime * 1.15 * phaseSpeed) * 114.0, 56, Self.logicalWidth - 56)
                    spawnPulseRing(x: b.x, y: b.y, color: b.channel.color, maxRadius: 48)
                    onEvent?(.bossCharge)
                }
            }

        case .hiveCarrier:
            b.x += b.vx * 0.85 * dt * cryoScale
            if b.x < 56 && b.vx < 0 { b.vx *= -1 }
            if b.x > Self.logicalWidth - 56 && b.vx > 0 { b.vx *= -1 }
            b.y = 108.0 + sin(b.waveTime * 1.3) * 8.0
            b.summonTimer -= dt * cryoScale * diff.fireRateMult
            if b.summonTimer <= 0 {
                b.summonTimer = b.phase == 2 ? 3.2 : 4.6
                let maxEscorts = 4
                if invaders.count < maxEscorts {
                    let countToSpawn = min(maxEscorts - invaders.count, b.phase == 2 ? 2 : 1)
                    for idx in 0..<countToSpawn {
                        let offset = countToSpawn == 2 ? (idx == 0 ? -38.0 : 38.0) : (nextBoolRandom() ? -32.0 : 32.0)
                        let sx = clamp(b.x + offset, 34, Self.logicalWidth - 34)
                        let sy = b.y + 42
                        let droneKind: InvaderKind = b.phase == 2 ? .weaver : .crab
                        invaders.append(makeInvader(x: sx, y: sy, channel: b.channel, kind: droneKind))
                        spawnParticles(x: sx, y: sy, color: b.channel.color, count: 8, speed: 95)
                    }
                    onEvent?(.bossCharge)
                }
            }

        case .solarReactor:
            if !beamHolding {
                b.x += b.vx * 0.78 * dt * cryoScale
                if b.x < 56 && b.vx < 0 { b.vx *= -1 }
                if b.x > Self.logicalWidth - 56 && b.vx > 0 { b.vx *= -1 }
            }
            b.y = 114.0 + sin(b.waveTime * 1.6) * 9.0

        case .apexMonolith:
            if !beamHolding {
                b.x += b.vx * 1.05 * dt * cryoScale
                if b.x < 56 && b.vx < 0 { b.vx *= -1 }
                if b.x > Self.logicalWidth - 56 && b.vx > 0 { b.vx *= -1 }
            }
            b.y = 110.0 + sin(b.waveTime * 1.8) * 12.0
        }

        // Telegraphed vertical CORE BEAM sequence (0.85s warning -> 0.55s lethal OLED laser column!)
        var hitPlayerWithBeam = false
        if b.beamTelegraphTimer > 0 {
            b.beamX = b.x
            b.beamTelegraphTimer -= dt * chronoScale
            if b.beamTelegraphTimer <= 0 {
                b.beamTelegraphTimer = 0
                b.beamActiveTimer = 0.55
                shake = max(shake, 7)
                spawnPulseRing(x: b.beamX, y: b.y + 22, color: b.channel.color, maxRadius: 74)
                onEvent?(.explosion(big: true))
            }
        } else if b.beamActiveTimer > 0 {
            b.beamX = b.x
            b.beamActiveTimer -= dt * chronoScale
            if abs(player.x - b.beamX) < 19.0 && player.y > b.y + 18 {
                hitPlayerWithBeam = true
            }
            if b.beamActiveTimer <= 0 {
                b.beamActiveTimer = 0
            }
        }

        // LED Channel Cycling (Apex Monolith cycles significantly faster!)
        b.colorSwitchTimer -= dt
        if b.colorSwitchTimer <= 0 {
            if b.archetype == .apexMonolith {
                b.colorSwitchTimer = b.phase == 2 ? 2.0 : 2.5
            } else {
                b.colorSwitchTimer = b.phase == 2 ? 3.2 : 4.0
            }
            let all = LEDChannel.allCases
            b.colorIndex = (b.colorIndex + 1) % all.count
            b.channel = all[b.colorIndex]
            spawnPulseRing(x: b.x, y: b.y, color: b.channel.color, maxRadius: 58)
            onEvent?(.bossCharge)
        }

        // Attack cadence scaled by Phase 2 + DifficultyMode
        let phaseCadence = b.phase == 2 ? (diff == .blackout ? 0.76 : 0.84) : 1.0
        b.attackTimer -= dt * cryoScale * diff.fireRateMult
        if b.attackTimer <= 0 && b.beamTelegraphTimer <= 0 && b.beamActiveTimer <= 0 {
            let minBossCd = diff == .blackout ? 0.50 : (diff == .tipsy ? 0.62 : 0.72)
            let baseCooldown = max(minBossCd, 1.32 - Double(wave) * 0.016)
            b.attackTimer = baseCooldown * phaseCadence
            fireBossPattern(&b)
        }

        boss = b
        if hitPlayerWithBeam {
            damagePlayer()
        }
    }

    private func updateAsteroids(dt: Double) {
        asteroidSpawnTimer -= dt
        let beltBoost = activeSectorEvent == .asteroidBelt
        let maxAsteroids = beltBoost ? 10 : (boss != nil ? 3 : min(6, 2 + Int(Double(wave) * 0.55)))
        if asteroidSpawnTimer <= 0 && asteroids.count < maxAsteroids {
            spawnAsteroid()
            let baseDelay = max(1.2, 3.0 - Double(wave) * 0.16)
            asteroidSpawnTimer = (beltBoost ? baseDelay * 0.42 : baseDelay) + nextRangeRandom(0...1.1)
        }

        let chronoScale = chronoTimer > 0 ? 0.35 : 1.0
        let cryoScale = (overdriveChannel == .mint ? 0.55 : 1.0) * (store.hasPerk("negroni") ? 0.85 : 1.0) * chronoScale
        let speedScale = (isWatch ? 0.90 : 1.0) * cryoScale * (0.85 + 0.15 * difficulty.speedMult)
        for i in stride(from: asteroids.count - 1, through: 0, by: -1) {
            asteroids[i].x += asteroids[i].vx * dt * speedScale
            asteroids[i].y += asteroids[i].vy * dt * speedScale
            asteroids[i].rot += asteroids[i].rotSpeed * dt * cryoScale
            if asteroids[i].hitFlash > 0 { asteroids[i].hitFlash = max(0, asteroids[i].hitFlash - dt) }

            let r = asteroids[i].size.radius
            if asteroids[i].x < r + 8 && asteroids[i].vx < 0 { asteroids[i].vx *= -1 }
            if asteroids[i].x > Self.logicalWidth - r - 8 && asteroids[i].vx > 0 { asteroids[i].vx *= -1 }

            if asteroids[i].y > Self.logicalHeight + 30 {
                asteroids.remove(at: i)
                continue
            }

            if hypot(asteroids[i].x - player.x, asteroids[i].y - player.y) < r + 7.5 {
                let a = asteroids.remove(at: i)
                spawnParticles(x: a.x, y: a.y, color: a.channel.color, count: 12, speed: 130)
                damagePlayer()
            }
        }
    }

    private func updateUFO(dt: Double) {
        if ufo == nil && boss == nil {
            ufoTimer -= dt
            if ufoTimer <= 0 {
                let leftToRight = nextBoolRandom()
                ufo = BonusUFO(
                    x: leftToRight ? -24 : Self.logicalWidth + 24,
                    y: 58,
                    vx: leftToRight ? 92 : -92,
                    channel: accentChannel
                )
                ufoTimer = nextRangeRandom(14...22)
            }
        } else if var u = ufo {
            u.x += u.vx * dt
            if u.x < -40 || u.x > Self.logicalWidth + 40 {
                ufo = nil
            } else {
                ufo = u
            }
        }
    }

    private func updateRogueDroneAndWingman(dt: Double) {
        // Hackable Alien Drone (player bullets never harm it; stay within 44px to hack!)
        if var drone = rogueDrone {
            let chronoScale = chronoTimer > 0 ? 0.35 : 1.0
            let cryoScale = (overdriveChannel == .mint ? 0.55 : 1.0) * chronoScale
            drone.y += drone.vy * dt * cryoScale

            if hypot(drone.x - player.x, drone.y - player.y) <= 44 {
                drone.hackProgress += dt / 0.85
                if Int(time * 24) % 3 == 0 {
                    spawnParticles(x: drone.x, y: drone.y, color: LEDChannel.cyan.color, count: 1, speed: 55)
                }
                if drone.hackProgress >= 1.0 {
                    let side: Double = player.x > Self.logicalWidth * 0.5 ? -1.0 : 1.0
                    wingman = WingmanBuddy(
                        x: drone.x,
                        y: drone.y,
                        colorKey: drone.colorKey,
                        fireCooldown: 0.35,
                        side: side
                    )
                    rogueDrone = nil
                    spawnPulseRing(x: drone.x, y: drone.y, color: LEDChannel.cyan.color, maxRadius: 72)
                    spawnParticles(x: drone.x, y: drone.y, color: .white, count: 14, speed: 145)
                    addFloatingText("WINGMAN HACKED!", x: player.x, y: player.y - 30, color: LEDChannel.cyan.color)
                    emitRadio(RadioTransmission(sender: "CONTROL", text: "WINGMAN HACKED! ALIEN FLIPPED TO YOUR SIDE.", accent: drone.colorKey))
                    onEvent?(.overdrive(drone.colorKey))
                } else {
                    rogueDrone = drone
                }
            } else if drone.y > Self.logicalHeight + 24 {
                rogueDrone = nil
            } else {
                rogueDrone = drone
            }
        }

        // Flipped Alien Wingman tracks beside ship and fires matching-channel bolts every 0.58s
        if var buddy = wingman {
            let targetX = clamp(player.x + buddy.side * 26, 18, Self.logicalWidth - 18)
            let targetY = player.y + 4
            let followLerp = 1.0 - exp(-12.0 * dt)
            buddy.x += (targetX - buddy.x) * followLerp
            buddy.y += (targetY - buddy.y) * followLerp

            buddy.fireCooldown -= dt
            if buddy.fireCooldown <= 0 && (!invaders.isEmpty || boss != nil || !asteroids.isEmpty || ufo != nil) {
                buddy.fireCooldown = 0.58
                bullets.append(PlayerBullet(
                    x: buddy.x,
                    y: buddy.y - 10,
                    vx: 0,
                    vy: -510,
                    channel: buddy.colorKey,
                    bounces: activeMods.contains(.ricochetRails) ? 1 : 0
                ))
                spawnParticles(x: buddy.x, y: buddy.y - 8, color: buddy.colorKey.color, count: 3, speed: 60)
            }
            wingman = buddy
        }
    }

    private func updateEarthApprovalConsequences(dt: Double) {
        // High Approval (>= 95%): Congress passes laser funding -> guaranteed Shield or Twin drop!
        if earthApproval >= 95 && wave >= lastApprovalDropWave + 2 {
            lastApprovalDropWave = wave
            let kind: PowerUpKind = !player.shieldActive ? .shield : (nextBoolRandom() ? .twin : .shield)
            let dropX = Self.logicalWidth / 2 + nextRangeRandom(-28...28)
            powerups.append(PowerUp(x: dropX, y: 72, vy: 78, kind: kind))
            spawnPulseRing(x: dropX, y: 72, color: LEDChannel.green.color, maxRadius: 56)
            addFloatingText("FUNDING DROP!", x: dropX, y: 84, color: LEDChannel.green.color)
            emitRadio(RadioTransmission.earthNewsLine("CONGRESS PASSED LASER FUNDING.", accent: .green))
            onEvent?(.powerUp)
        }

        // Low Approval (<= 45%): Plan B emergency 10s survival timer -> free Nova Blast core!
        if earthApproval <= 45 && !emergencyActive && runMode != .blitz {
            emergencyActive = true
            emergencyTimer = 10.0
            emitRadio(RadioTransmission.earthNewsLine("SWITCHING TO PLAN B. JUST KIDDING, YOU ARE PLAN B.", accent: .red))
            addFloatingText("PLAN B: SURVIVE 10S!", x: Self.logicalWidth / 2, y: 170, color: LEDChannel.red.color)
        }

        if emergencyActive {
            emergencyTimer -= dt
            if emergencyTimer <= 0 {
                emergencyActive = false
                emergencyTimer = 0
                adjustEarthApproval(10)
                powerups.append(PowerUp(x: Self.logicalWidth / 2, y: 74, vy: 74, kind: .novaBlast))
                spawnPulseRing(x: Self.logicalWidth / 2, y: 74, color: LEDChannel.magenta.color, maxRadius: 68)
                addFloatingText("PLAN B NOVA CORE!", x: Self.logicalWidth / 2, y: 92, color: LEDChannel.magenta.color)
                emitRadio(RadioTransmission.earthNewsLine("PLAN B WORKED! EMERGENCY NOVA CORE DEPLOYED.", accent: .magenta))
                onEvent?(.powerUp)
            }
        }
    }

    private func awardInvaderKillScore(_ inv: Invader, x: Double) {
        if beatDropWindow > 0 {
            awardScore(inv.points * 2, dust: 3)
            spawnPulseRing(x: x, y: inv.y, color: inv.channel.color, maxRadius: 42)
            if beatDropTextCooldown <= 0 {
                beatDropTextCooldown = 0.25
                addFloatingText("ON BEAT 2X", x: x, y: inv.y - 14, color: LEDChannel.volt.color)
            }
        } else {
            awardScore(inv.points, dust: 2)
        }
    }

    private func triggerSplashAndChain(originX: Double, originY: Double, bullet: PlayerBullet, excludeID: UUID) {
        if bullet.splashRadius > 0 {
            spawnPulseRing(x: originX, y: originY, color: LEDChannel.solar.color, maxRadius: bullet.splashRadius)
            for idx in stride(from: invaders.count - 1, through: 0, by: -1) {
                let other = invaders[idx]
                if other.id == excludeID { continue }
                if hypot(other.renderedX - originX, other.y - originY) <= bullet.splashRadius {
                    invaders[idx].hp -= 1
                    invaders[idx].hitFlash = 0.08
                    if invaders[idx].hp <= 0 {
                        awardInvaderKillScore(other, x: other.renderedX)
                        spawnParticles(x: other.renderedX, y: other.y, color: other.channel.color, count: 10, speed: 135)
                        invaders.remove(at: idx)
                    }
                }
            }
        }
        if bullet.chainArc {
            if let idx = invaders.indices.first(where: { invaders[$0].id != excludeID && hypot(invaders[$0].renderedX - originX, invaders[$0].y - originY) <= 74 }) {
                let target = invaders[idx]
                invaders[idx].hp -= 1
                invaders[idx].hitFlash = 0.1
                spawnParticles(x: target.renderedX, y: target.y, color: LEDChannel.volt.color, count: 8, speed: 120)
                if invaders[idx].hp <= 0 {
                    awardInvaderKillScore(target, x: target.renderedX)
                    invaders.remove(at: idx)
                }
            }
        }
    }

    private func resolveBulletCollisions() {
        let hasManhattan = store.hasPerk("manhattan")
        let hasTungsten = activeMods.contains(.tungstenCore)
        let hasGrog = store.hasPerk("grog")
        let hasChampagne = store.hasPerk("champagne")
        let powerUpChance = hasGrog ? 0.14 : 0.095

        for bi in stride(from: bullets.count - 1, through: 0, by: -1) {
            var removeBullet = false
            let b = bullets[bi]
            let hitHalfW = b.wideHit ? 14.0 : 0.0

            // 1. Invaders
            for ii in stride(from: invaders.count - 1, through: 0, by: -1) {
                guard ii < invaders.count else { continue }
                let inv = invaders[ii]
                if b.hitIDs.contains(inv.id) { continue }
                let ix = inv.renderedX
                if abs(b.x - ix) < inv.size * 0.65 + hitHalfW && abs(b.y - inv.y) < inv.size * 0.65 {
                    bullets[bi].hitIDs.insert(inv.id)
                    let armorBonus = (inv.kind == .armored ? ((hasManhattan ? 1 : 0) + (hasTungsten ? 1 : 0)) : 0)
                    invaders[ii].hp -= (b.damage + armorBonus)
                    invaders[ii].hitFlash = 0.08
                    let killed = invaders[ii].hp <= 0
                    if killed {
                        awardInvaderKillScore(inv, x: ix)
                        spawnParticles(x: ix, y: inv.y, color: inv.channel.color, count: 12, speed: 140)
                        spawnParticles(x: ix, y: inv.y, color: hasChampagne ? LEDChannel.cyan.color : .white, count: hasChampagne ? 7 : 4, speed: 95)
                        onEvent?(.explosion(big: false))
                        registerColorKill(inv.channel)
                        if nextUnitRandom() < powerUpChance { spawnPowerUp(x: ix, y: inv.y) }
                        invaders.remove(at: ii)
                    } else {
                        spawnParticles(x: ix, y: inv.y, color: .white, count: 6, speed: 85)
                    }
                    triggerSplashAndChain(originX: ix, originY: inv.y, bullet: b, excludeID: inv.id)

                    if bullets[bi].pierce > 0 {
                        bullets[bi].pierce -= 1
                    } else {
                        removeBullet = true
                        break
                    }
                }
            }
            if removeBullet {
                bullets.remove(at: bi)
                continue
            }

            // 2. Boss
            if var currentBoss = boss {
                if !bullets[bi].hitIDs.contains(currentBoss.id),
                   abs(b.x - currentBoss.x) < 38 && abs(b.y - currentBoss.y) < 24 {
                    bullets[bi].hitIDs.insert(currentBoss.id)
                    let bossDmg = b.damage + (hasManhattan ? 1 : 0) + (hasTungsten ? 1 : 0)
                    currentBoss.hp -= bossDmg
                    currentBoss.hitFlash = 0.07
                    spawnParticles(x: b.x, y: b.y, color: currentBoss.channel.color, count: 6, speed: 110)

                    if currentBoss.hp <= 0 {
                        awardScore(250, dust: 40)
                        adjustEarthApproval(8)
                        emitRadio(RadioTransmission.earthNewsLine("BOSS DOWN. MAYOR DECLARED LASER DAY.", accent: .cyan))
                        shake = 12
                        for ch in LEDChannel.allCases {
                            spawnParticles(x: currentBoss.x, y: currentBoss.y, color: ch.color, count: 10, speed: 200)
                        }
                        spawnPulseRing(x: currentBoss.x, y: currentBoss.y, color: currentBoss.channel.color, maxRadius: 140)
                        addFloatingText("+250 BOSS!", x: currentBoss.x, y: currentBoss.y, color: .white)
                        onEvent?(.explosion(big: true))
                        onEvent?(.overdrive(currentBoss.channel))
                        if lives < maxLives {
                            lives += 1
                            addFloatingText("+1 LIFE", x: player.x, y: player.y - 24, color: .white)
                        }
                        boss = nil
                    } else {
                        if currentBoss.hp % 5 == 0 {
                            registerColorKill(currentBoss.channel)
                        }
                        boss = currentBoss
                    }

                    if bullets[bi].pierce > 0 {
                        bullets[bi].pierce -= 1
                    } else {
                        bullets.remove(at: bi)
                        continue
                    }
                }
            }

            // 3. Asteroids
            for ai in stride(from: asteroids.count - 1, through: 0, by: -1) {
                let a = asteroids[ai]
                if bullets[bi].hitIDs.contains(a.id) { continue }
                if hypot(b.x - a.x, b.y - a.y) < a.size.radius + 5.5 {
                    bullets[bi].hitIDs.insert(a.id)
                    asteroids[ai].hp -= b.damage
                    asteroids[ai].hitFlash = 0.09

                    if asteroids[ai].hp <= 0 {
                        let pts = a.size == .large ? 15 : 10
                        awardScore(pts, dust: a.size == .large ? 4 : 2)
                        spawnParticles(x: a.x, y: a.y, color: a.channel.color, count: a.size == .large ? 15 : 9, speed: 145)
                        onEvent?(.explosion(big: a.size == .large))
                        registerColorKill(a.channel, fromAsteroid: true)

                        if a.size == .large {
                            shake = max(shake, 4)
                            spawnAsteroid(x: a.x - 6, y: a.y, size: .small, channel: a.channel, vx: -nextRangeRandom(78...122), vy: a.vy * 1.15)
                            spawnAsteroid(x: a.x + 6, y: a.y, size: .small, channel: a.channel, vx: nextRangeRandom(78...122), vy: a.vy * 1.15)
                        } else if nextUnitRandom() < (hasGrog ? 0.18 : 0.12) {
                            spawnPowerUp(x: a.x, y: a.y)
                        }
                        asteroids.remove(at: ai)
                    } else {
                        spawnParticles(x: b.x, y: b.y, color: .white, count: 5, speed: 90)
                    }

                    if bullets[bi].pierce > 0 {
                        bullets[bi].pierce -= 1
                    } else {
                        removeBullet = true
                        break
                    }
                }
            }
            if removeBullet {
                bullets.remove(at: bi)
                continue
            }

            // 4. Bonus UFO
            if let u = ufo, abs(b.x - u.x) < 20 && abs(b.y - u.y) < 12 {
                awardScore(50, dust: 15)
                spawnParticles(x: u.x, y: u.y, color: u.channel.color, count: 18, speed: 175)
                spawnParticles(x: u.x, y: u.y, color: .white, count: 10, speed: 140)
                addFloatingText("+50", x: u.x, y: u.y, color: u.channel.color)
                spawnPowerUp(x: u.x, y: u.y, fromUFO: true)
                onEvent?(.explosion(big: true))
                registerColorKill(u.channel)
                ufo = nil
                bullets.remove(at: bi)
            }
        }
    }

    private func updatePowerUps(dt: Double) {
        let hasGrog = store.hasPerk("grog")
        let hasGrazeMagnet = activeMods.contains(.grazeMagnet)
        let magnetRange: Double = hasGrazeMagnet ? 160 : (hasGrog ? 140 : 0)
        let magnetSpeed: Double = hasGrazeMagnet ? 205 : 165
        for i in stride(from: powerups.count - 1, through: 0, by: -1) {
            if magnetRange > 0 {
                let dx = player.x - powerups[i].x
                let dy = player.y - powerups[i].y
                let dist = hypot(dx, dy)
                if dist < magnetRange && dist > 1 {
                    powerups[i].x += (dx / dist) * magnetSpeed * dt
                    powerups[i].y += (dy / dist) * magnetSpeed * dt
                } else {
                    powerups[i].y += powerups[i].vy * dt
                }
            } else {
                powerups[i].y += powerups[i].vy * dt
            }
            powerups[i].pulse += dt * 7
            if powerups[i].y > Self.logicalHeight + 20 {
                powerups.remove(at: i)
                continue
            }
            if hypot(powerups[i].x - player.x, powerups[i].y - player.y) < 24 {
                let pw = powerups.remove(at: i)
                switch pw.kind {
                case .twin:
                    onEvent?(.powerUp)
                    if player.weaponTier < 3 {
                        player.weaponTier = min(3, player.weaponTier + 1)
                        let tierLabel = player.weaponTier == 3 ? "TRIPLE LASER!" : "TWIN LASER!"
                        addFloatingText(tierLabel, x: player.x, y: player.y - 24, color: .white)
                    } else {
                        player.overclockTimer = max(player.overclockTimer, 6.0)
                        awardScore(100, dust: 12)
                        addFloatingText("OVERCLOCK! +100", x: player.x, y: player.y - 24, color: LEDChannel.volt.color)
                        spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.volt.color, maxRadius: 72)
                    }
                    spawnParticles(x: pw.x, y: pw.y, color: .white, count: 10, speed: 120)

                case .heart:
                    onEvent?(.powerUp)
                    if lives < maxLives {
                        lives += 1
                        addFloatingText("+1 LIFE", x: player.x, y: player.y - 24, color: .white)
                    } else {
                        awardScore(50, dust: 8)
                        addFloatingText("+50", x: player.x, y: player.y - 24, color: .white)
                    }
                    spawnParticles(x: pw.x, y: pw.y, color: LEDChannel.red.color, count: 10, speed: 120)

                case .shield:
                    onEvent?(.powerUp)
                    if !player.shieldActive {
                        player.shieldActive = true
                        addFloatingText("OLED SHIELD", x: player.x, y: player.y - 24, color: LEDChannel.cyan.color)
                        spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.cyan.color, maxRadius: 72)
                    } else {
                        awardScore(75, dust: 10)
                        addFloatingText("+75 SHIELD", x: player.x, y: player.y - 24, color: LEDChannel.cyan.color)
                    }
                    spawnParticles(x: pw.x, y: pw.y, color: LEDChannel.cyan.color, count: 12, speed: 130)

                case .overcharge:
                    // Ultra-rare Special Power-Up -> Big "PEW PEW!" screen callout!
                    adjustEarthApproval(5)
                    let unlocked = LEDChannel.unlocked(forWave: wave)
                    let chosen = unlocked.last ?? .red
                    overdriveChannel = chosen
                    overdriveTimer = overdriveDuration + 2.0
                    runOverdriveCount += 1
                    if player.weaponTier < 3 {
                        player.weaponTier = min(3, player.weaponTier + 1)
                    } else {
                        player.overclockTimer = max(player.overclockTimer, 6.0)
                    }
                    player.shieldActive = true
                    for eb in enemyBullets {
                        spawnParticles(x: eb.x, y: eb.y, color: .white, count: 4, speed: 80)
                    }
                    enemyBullets.removeAll()
                    pewPewBannerTimer = 1.65
                    pewPewBannerSub = "SUPER OVERCHARGE!"
                    pewPewBannerColor = LEDChannel.solar.color
                    shake = max(shake, 8)
                    spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.solar.color, maxRadius: 150)
                    for ch in [LEDChannel.red, .amber, .cyan, .green, .magenta] {
                        spawnParticles(x: player.x, y: player.y, color: ch.color, count: 6, speed: 195)
                    }
                    emitRadio(RadioTransmission.earthNewsLine("WHAT WAS THAT BEAM? APPROVAL SURGING.", accent: .solar))
                    onEvent?(.overdrive(chosen))

                case .novaBlast:
                    // Ultra-rare Special Power-Up -> Big "PEW PEW!" screen callout!
                    adjustEarthApproval(5)
                    for eb in enemyBullets {
                        spawnParticles(x: eb.x, y: eb.y, color: .white, count: 4, speed: 80)
                    }
                    enemyBullets.removeAll()
                    player.shieldActive = true
                    // Cosmic shockwave damages all enemies & boss on screen
                    for idx in stride(from: invaders.count - 1, through: 0, by: -1) {
                        invaders[idx].hp -= 3
                        invaders[idx].hitFlash = 0.14
                        if invaders[idx].hp <= 0 {
                            let inv = invaders.remove(at: idx)
                            awardScore(inv.points, dust: 2)
                            spawnParticles(x: inv.renderedX, y: inv.y, color: inv.channel.color, count: 10, speed: 160)
                        }
                    }
                    if var b = boss {
                        b.hp -= 10
                        b.hitFlash = 0.18
                        if b.hp <= 0 {
                            awardScore(250, dust: 40)
                            adjustEarthApproval(8)
                            spawnPulseRing(x: b.x, y: b.y, color: b.channel.color, maxRadius: 140)
                            addFloatingText("+250 BOSS!", x: b.x, y: b.y, color: .white)
                            boss = nil
                        } else {
                            boss = b
                        }
                    }
                    for ai in stride(from: asteroids.count - 1, through: 0, by: -1) {
                        if asteroids[ai].size == .small {
                            let a = asteroids.remove(at: ai)
                            awardScore(10, dust: 2)
                            spawnParticles(x: a.x, y: a.y, color: a.channel.color, count: 8, speed: 130)
                        }
                    }
                    pewPewBannerTimer = 1.65
                    pewPewBannerSub = "COSMIC NOVA BLAST!"
                    pewPewBannerColor = LEDChannel.magenta.color
                    shake = max(shake, 10)
                    spawnPulseRing(x: Self.logicalWidth / 2, y: Self.logicalHeight / 2, color: LEDChannel.magenta.color, maxRadius: 230)
                    spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.amber.color, maxRadius: 160)
                    emitRadio(RadioTransmission.earthNewsLine("PEW PEW NOVA! SECTOR VAPORIZED.", accent: .magenta))
                    onEvent?(.explosion(big: true))
                    onEvent?(.overdrive(.magenta))
                }
            }
        }
    }

    // MARK: - Spawning & Milestones

    private func registerColorKill(_ channel: LEDChannel, fromAsteroid: Bool = false) {
        if let active = overdriveChannel {
            let bonus = (active == channel) ? 0.75 : 0.30
            overdriveTimer = min(overdriveDuration, overdriveTimer + bonus)
            return
        }

        // Smart color chains: stray asteroids never break an active invader color chain!
        if fromAsteroid && chainChannel != nil && chainChannel != channel && chainCount > 0 {
            return
        }

        if chainChannel == channel {
            chainCount += 1
        } else {
            chainChannel = channel
            chainCount = 1
        }

        if chainCount >= requiredChainKills {
            overdriveChannel = channel
            overdriveTimer = overdriveDuration
            runOverdriveCount += 1
            chainChannel = nil
            chainCount = 0
            shake = max(shake, 4)
            spawnPulseRing(x: player.x, y: player.y, color: channel.color, maxRadius: 92)
            spawnParticles(x: player.x, y: player.y, color: channel.color, count: 18, speed: 175)
            addFloatingText("\(channel.weaponName)!", x: player.x, y: player.y - 28, color: channel.color)
            emitRadio(RadioTransmission.overdriveLine(channel))
            onEvent?(.overdrive(channel))
        } else {
            onEvent?(.chainPip(chainCount))
        }
    }

    private func triggerCocktailReward(completedWave: Int) {
        let drink = SpaceCocktail.forCompletedWave(completedWave)
        store.recordCocktail(drink, completedWave: completedWave)
        runCocktailsEarned.append(drink)
        activeCocktail = drink
        cocktailClearedWave = completedWave
        cocktailLockTimer = 0.75
        awardScore(500, dust: 75)
        adjustEarthApproval(10)
        lives = maxLives
        enemyBullets.removeAll()
        bullets.removeAll()
        mode = .cocktail

        emitRadio(RadioTransmission.cocktailLine(
            drink,
            completedWave: completedWave,
            prestige: SpaceCocktail.isPrestigePour(completedWave: completedWave),
            system: settings.trophySystem
        ))
        spawnParticles(x: Self.logicalWidth / 2, y: 230, color: drink.tieredColor(forWave: completedWave), count: 26, speed: 190)
        spawnParticles(x: Self.logicalWidth / 2, y: 230, color: .white, count: 14, speed: 150)
        onEvent?(.cocktailUnlocked(drink))
    }

    private func triggerModDraft() {
        let unowned = RunMod.allCases.filter { !activeMods.contains($0) }
        if unowned.isEmpty {
            awardScore(250, dust: 25)
            player.shieldActive = true
            spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.amber.color, maxRadius: 96)
            addFloatingText("+250 MAX MODS!", x: player.x, y: player.y - 26, color: LEDChannel.amber.color)
            emitRadio(RadioTransmission(sender: "CONTROL", text: "ALL MODS OWNED! +250 & OLED SHIELD.", accent: .amber))
            onEvent?(.powerUp)
            wave += 1
            spawnWave(wave)
            return
        }

        var pool = unowned
        var picked: [RunMod] = []
        while picked.count < 2 && !pool.isEmpty {
            let idx = Int(nextUnitRandom() * Double(pool.count)) % pool.count
            picked.append(pool.remove(at: idx))
        }
        draftChoices = picked
        enemyBullets.removeAll()
        bullets.removeAll()
        mode = .draft
        emitRadio(RadioTransmission(sender: "CONTROL", text: "BOSS CLEARED! SELECT 1 RUN MOD.", accent: .cyan))
        onEvent?(.powerUp)
    }

    private func spawnWave(_ waveNum: Int) {
        accentChannel = LEDChannel.accent(forWave: waveNum)
        invaders = []
        boss = nil
        rogueDrone = nil
        enemyBullets.removeAll()
        waveTookDamage = false
        player.invuln = max(player.invuln, 0.55)
        invaderDir = 1
        invaderFrame = 0
        invaderStepTimer = max(0.32, 0.54 - Double(max(0, waveNum - 1)) * 0.011)
        waveBannerTimer = 2.0

        // Apply wave-start Pre-Flight Cocktail / Space Unit / Fusion perks
        if store.hasPerk("maitai") {
            player.weaponTier = max(player.weaponTier, 2)
        }
        if store.hasPerk("oldfashioned") && waveNum % 2 == 1 {
            player.shieldActive = true
        }
        if store.hasPerk("supernova") {
            let unlocked = LEDChannel.unlocked(forWave: waveNum)
            let chosen = unlocked[Int(nextUnitRandom() * Double(unlocked.count)) % unlocked.count]
            overdriveChannel = chosen
            overdriveTimer = overdriveDuration * 0.85
        }

        // Cosmic Sector Events on iPhone (Apple Watch stays pure & simple!)
        if !isWatch && waveNum >= 3 && waveNum % 3 == 0 && waveNum % 5 != 0 {
            let eventPool: [SectorEvent] = [.blackout, .asteroidBelt, .prismSurge]
            let chosenEvent = eventPool[((waveNum / 3) - 1) % eventPool.count]
            activeSectorEvent = chosenEvent
            emitRadio(RadioTransmission.eventLine(chosenEvent, system: settings.trophySystem))
            onEvent?(.sectorEvent(chosenEvent))
        } else {
            activeSectorEvent = .none
        }

        if waveNum % 5 == 0 {
            let tier = waveNum / 5
            let archetype = BossArchetype.forBossTier(tier)
            let isCocktailBoss = waveNum % 10 == 0
            let drink = SpaceCocktail.forCompletedWave(waveNum)
            waveBannerSub = isCocktailBoss
                ? "BEAT FOR \(drink.tieredShortName(forWave: waveNum, system: settings.trophySystem))"
                : archetype.displayName
            let startChannel = LEDChannel.allCases[(tier - 1) % LEDChannel.allCases.count]
            let effectiveTier = tier <= 20 ? Double(tier) : 20.0 + min(12.0, log2(Double(tier - 19)) * 2.2)
            let scaledHp = max(20, Int(((26.0 + effectiveTier * 10.0) * difficulty.bossHpMult).rounded()))
            let baseVx = (64 + min(70, Double(tier) * 8)) * difficulty.speedMult
            boss = SectorBoss(
                x: Self.logicalWidth / 2,
                y: 112,
                vx: baseVx,
                hp: scaledHp,
                maxHp: scaledHp,
                colorIndex: (tier - 1) % LEDChannel.allCases.count,
                channel: startChannel,
                colorSwitchTimer: archetype == .apexMonolith ? 2.5 : 4.2,
                attackTimer: 1.2,
                archetype: archetype,
                phase: 1,
                waveTime: 0,
                summonTimer: archetype == .hiveCarrier ? 2.8 : 4.0,
                blinkTimer: 2.8,
                beamTelegraphTimer: 0,
                beamActiveTimer: 0,
                beamX: Self.logicalWidth / 2
            )
            invaders.append(makeInvader(x: Self.logicalWidth / 2 - 96, y: 178, channel: .magenta, kind: .phase))
            invaders.append(makeInvader(x: Self.logicalWidth / 2 + 96, y: 178, channel: .magenta, kind: .phase))
            waveInitialInvaderCount = max(6, invaders.count)
            emitRadio(RadioTransmission.bossLine(
                wave: waveNum,
                channel: startChannel,
                archetype: archetype,
                system: settings.trophySystem
            ))
            return
        }

        // Hackable Alien Wingman: spawn a RogueDrone on non-boss waves where wave >= 2 && wave % 3 == 0 && wingman == nil
        if waveNum >= 2 && waveNum % 3 == 0 && wingman == nil {
            let droneX = nextRangeRandom(68...(Self.logicalWidth - 68))
            rogueDrone = RogueDrone(x: droneX, y: 66, vy: 32, colorKey: accentChannel, hackProgress: 0)
            emitRadio(RadioTransmission(sender: "CONTROL", text: "ROGUE DRONE SPOTTED! FLY CLOSE TO HACK.", accent: .cyan))
        }

        if activeSectorEvent != .none {
            waveBannerSub = activeSectorEvent.title
        } else {
            waveBannerSub = waveNum <= 10
                ? "NEW: \(accentChannel.displayName) \(accentChannel.enemyRole)"
                : "\(accentChannel.displayName) SECTOR"
            if runMode == .endless || waveNum > 1 {
                emitRadio(RadioTransmission.waveLine(wave: waveNum, channel: accentChannel))
            }
        }

        let unlocked = LEDChannel.unlocked(forWave: waveNum)
        let cols = min(isWatch ? 5 : 6, 4 + (waveNum - 1) / 2)
        let rows = min(4, 2 + waveNum / 2)
        let spacingX: Double = 48
        let spacingY: Double = 40
        let startX = Self.logicalWidth / 2 - (Double(cols - 1) * spacingX) / 2
        let startY: Double = 88

        for r in 0..<rows {
            for c in 0..<cols {
                let cellColor: LEDChannel
                if activeSectorEvent == .prismSurge {
                    let all = LEDChannel.allCases
                    cellColor = all[(r * cols + c + waveNum) % all.count]
                } else if waveNum == 1 {
                    cellColor = .red
                } else if r == 0 {
                    cellColor = accentChannel
                } else {
                    cellColor = unlocked[(r + waveNum) % unlocked.count]
                }

                let kind: InvaderKind
                switch cellColor {
                case .red: kind = (r == 0 && c % 2 == 1) ? .crab : .block
                case .amber: kind = .armored
                case .cyan: kind = .weaver
                case .green: kind = .ricochet
                case .magenta: kind = .phase
                case .solar: kind = .burster
                case .mint: kind = .cryo
                case .indigo: kind = .warp
                case .volt: kind = .spark
                case .rose: kind = .apex
                }
                invaders.append(makeInvader(
                    x: startX + Double(c) * spacingX,
                    y: startY + Double(r) * spacingY,
                    channel: cellColor,
                    kind: kind
                ))
            }
        }
        waveInitialInvaderCount = max(6, invaders.count)
    }

    private func makeInvader(x: Double, y: Double, channel: LEDChannel, kind: InvaderKind) -> Invader {
        let tierBoost = (wave - 1) / 10
        let baseHp = (kind == .armored || kind == .phase || kind == .warp || kind == .apex) ? 2 : 1
        let hp = baseHp + (tierBoost >= 2 && (kind == .armored || kind == .apex) ? 1 : 0)
        let points: Int
        switch channel {
        case .rose: points = 50
        case .volt, .indigo: points = 40
        case .mint, .solar: points = 35
        case .magenta: points = 30
        case .green: points = 25
        case .cyan, .amber: points = 20
        case .red: points = 10
        }
        return Invader(
            x: x, y: y, channel: channel, kind: kind, hp: hp, maxHp: hp,
            size: (kind == .block || kind == .armored) ? 20 : 22,
            points: points,
            weavePhase: nextRangeRandom(0...(Double.pi * 2))
        )
    }

    private func spawnAsteroid(
        x: Double? = nil,
        y: Double? = nil,
        size: AsteroidSize = .large,
        channel: LEDChannel? = nil,
        vx: Double? = nil,
        vy: Double? = nil
    ) {
        let unlocked = LEDChannel.unlocked(forWave: wave)
        let pickedUnlocked = unlocked[Int(nextUnitRandom() * Double(unlocked.count)) % unlocked.count]
        let chosenChannel = channel ?? (nextUnitRandom() < 0.55 ? accentChannel : pickedUnlocked)
        let speedBoost: Double = (chosenChannel == .green || chosenChannel == .volt) ? 1.25 : ((chosenChannel == .cyan || chosenChannel == .mint) ? 1.15 : 1.0)
        let drift = (nextUnitRandom() - 0.5) * (size == .large ? 74 : 128) * speedBoost
        let fall = (size == .large
            ? 56 + min(65, Double(wave) * 4.2) + nextRangeRandom(0...22)
            : 92 + min(75, Double(wave) * 5.0) + nextRangeRandom(0...30)) * speedBoost

        asteroids.append(Asteroid(
            x: x ?? nextRangeRandom(26...(Self.logicalWidth - 26)),
            y: y ?? -24,
            vx: vx ?? drift,
            vy: vy ?? fall,
            channel: chosenChannel,
            size: size,
            hp: size == .large ? ((chosenChannel == .amber || chosenChannel == .rose) ? 3 : 2) : 1,
            rot: nextRangeRandom(0...(Double.pi * 2)),
            rotSpeed: (nextBoolRandom() ? -1.0 : 1.0) * nextRangeRandom(1.2...2.8)
        ))
    }

    private func spawnPowerUp(x: Double, y: Double, fromUFO: Bool = false) {
        // Ultra-rare "PEW PEW!" Special Power-Ups (35% from Bonus UFOs, ~18% of normal drops!)
        let specialOdds = fromUFO ? 0.35 : (wave >= 5 ? 0.20 : 0.14)
        let kind: PowerUpKind
        if nextUnitRandom() < specialOdds {
            kind = nextBoolRandom() ? .overcharge : .novaBlast
        } else {
            let roll = nextUnitRandom()
            if !player.shieldActive && roll < 0.28 {
                kind = .shield
            } else if lives < maxLives && roll < 0.62 {
                kind = .heart
            } else {
                kind = .twin
            }
        }
        powerups.append(PowerUp(x: x, y: y, vy: kind.isSpecial ? 74 : 82, kind: kind))
    }

    private func fireInvaderShot(_ shooter: Invader) {
        let diff = difficulty
        let sx = shooter.renderedX
        let speedBase = 170 + min(85, Double(wave) * 4.5)
        if shooter.channel != .cyan && shooter.channel != .green && diff.aimedShotChance > 0 && nextUnitRandom() < diff.aimedShotChance {
            let dx = player.x - sx
            let dy = max(80, player.y - shooter.y)
            let len = max(1, hypot(dx, dy))
            let spd = speedBase + (diff == .blackout ? 48 : 30)
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 12, vx: (dx / len) * spd, vy: (dy / len) * spd, kind: .orb, channel: shooter.channel))
            return
        }
        switch shooter.channel {
        case .cyan:
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 10, vx: -55, vy: speedBase, kind: .bolt, channel: .cyan))
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 10, vx: 55, vy: speedBase, kind: .bolt, channel: .cyan))
        case .green:
            let dir = nextBoolRandom() ? -1.0 : 1.0
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 10, vx: dir * 115, vy: speedBase * 0.95, kind: .orb, channel: .green, bounces: 2))
        case .amber:
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 12, vx: 0, vy: speedBase * 0.9, kind: .bar, channel: .amber))
        case .magenta:
            let dx = player.x - sx
            let dy = max(80, player.y - shooter.y)
            let len = max(1, hypot(dx, dy))
            let spd = speedBase + 35
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 12, vx: (dx / len) * spd, vy: (dy / len) * spd, kind: .orb, channel: .magenta))
        case .solar:
            for vx in [-68.0, 0.0, 68.0] {
                enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 10, vx: vx, vy: speedBase * 0.95, kind: .bolt, channel: .solar))
            }
        case .mint:
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 12, vx: 0, vy: speedBase * 0.85, kind: .bar, channel: .mint))
        case .indigo:
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 10, vx: -90, vy: speedBase, kind: .orb, channel: .indigo, bounces: 1))
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 10, vx: 90, vy: speedBase, kind: .orb, channel: .indigo, bounces: 1))
        case .volt:
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 10, vx: 0, vy: speedBase + 75, kind: .bolt, channel: .volt))
        case .rose:
            let dx = player.x - sx
            let dy = max(80, player.y - shooter.y)
            let base = atan2(dy, dx)
            for off in [-0.18, 0.18] {
                enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 12, vx: cos(base + off) * (speedBase + 30), vy: sin(base + off) * (speedBase + 30), kind: .orb, channel: .rose))
            }
        case .red:
            let isBar = nextUnitRandom() < 0.45
            enemyBullets.append(EnemyBullet(x: sx, y: shooter.y + 12, vx: 0, vy: isBar ? speedBase * 0.92 : speedBase + 25, kind: isBar ? .bar : .bolt, channel: .red))
        }
    }

    private func fireBossPattern(_ b: inout SectorBoss) {
        let isBlackout = difficulty == .blackout
        let p2 = b.phase >= 2 || isBlackout
        if isBlackout {
            let sdx = player.x - b.x
            let sdy = max(90, player.y - b.y)
            let slen = max(1, hypot(sdx, sdy))
            enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 20, vx: (sdx / slen) * 235, vy: (sdy / slen) * 235, kind: .orb, channel: .red))
        }
        switch b.archetype {
        case .dreadnought:
            // Triple vertical bolts + amber shock bars; Phase 2 adds angled wing shots
            if nextUnitRandom() < 0.55 {
                for ox in [-28.0, 0.0, 28.0] {
                    enemyBullets.append(EnemyBullet(x: b.x + ox, y: b.y + 22, vx: 0, vy: 220, kind: .bolt, channel: b.channel))
                }
            } else {
                for ox in [-24.0, 24.0] {
                    enemyBullets.append(EnemyBullet(x: b.x + ox, y: b.y + 24, vx: 0, vy: 185, kind: .bar, channel: .amber))
                }
            }
            if p2 {
                enemyBullets.append(EnemyBullet(x: b.x - 32, y: b.y + 18, vx: -105, vy: 205, kind: .bolt, channel: b.channel))
                enemyBullets.append(EnemyBullet(x: b.x + 32, y: b.y + 18, vx: 105, vy: 205, kind: .bolt, channel: b.channel))
            }

        case .prismSerpent:
            // Wall-bouncing ricochet orbs + cyan fans
            if nextUnitRandom() < 0.52 {
                for vx in [-140.0, 140.0] {
                    enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 20, vx: vx, vy: 185, kind: .orb, channel: b.channel, bounces: 2))
                }
                if p2 {
                    enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 22, vx: 0, vy: 215, kind: .bolt, channel: .cyan))
                }
            } else {
                let fan: [Double] = p2 ? [-145, -72, 0, 72, 145] : [-105, 0, 105]
                for vx in fan {
                    enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 22, vx: vx, vy: 205, kind: .bolt, channel: .cyan))
                }
            }

        case .hiveCarrier:
            // Broad hangar spread (plus live escort drone deployment handled in updateBoss)
            let spread: [Double] = p2 ? [-140, -68, 0, 68, 140] : [-120, -45, 45, 120]
            for vx in spread {
                enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 22, vx: vx, vy: 195, kind: .bolt, channel: b.channel))
            }
            if p2 {
                enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 24, vx: 0, vy: 175, kind: .bar, channel: .amber))
            }

        case .solarReactor:
            // Rotating 6/8-way radial spirals + telegraphed vertical CORE BEAM!
            if nextUnitRandom() < (p2 ? 0.42 : 0.32) {
                b.beamTelegraphTimer = 0.85
                b.beamX = b.x
                spawnPulseRing(x: b.x, y: b.y + 12, color: b.channel.color, maxRadius: 68)
                addFloatingText("CORE BEAM!", x: b.x, y: b.y + 38, color: b.channel.color)
                onEvent?(.bossCharge)
                return
            }
            let count = p2 ? 8 : 6
            let baseAngle = b.waveTime * 1.65
            let spd = 195.0
            for i in 0..<count {
                let ang = baseAngle + (Double(i) / Double(count)) * (Double.pi * 2.0)
                let vy = sin(ang) * spd
                // Keep spiral projectiles sweeping mostly downward into the arena
                if vy > -35 {
                    enemyBullets.append(EnemyBullet(
                        x: b.x,
                        y: b.y + 14,
                        vx: cos(ang) * spd,
                        vy: max(75, vy + 95),
                        kind: .orb,
                        channel: b.channel
                    ))
                }
            }

        case .apexMonolith:
            // Aimed 3-shot tracking bursts + lattice waves + Phase 2 telegraphed CORE BEAM!
            if p2 && nextUnitRandom() < 0.34 {
                b.beamTelegraphTimer = 0.85
                b.beamX = b.x
                spawnPulseRing(x: b.x, y: b.y + 12, color: b.channel.color, maxRadius: 72)
                addFloatingText("CORE BEAM!", x: b.x, y: b.y + 38, color: b.channel.color)
                onEvent?(.bossCharge)
                return
            }
            if nextUnitRandom() < 0.58 {
                let dx = player.x - b.x
                let dy = max(100, player.y - b.y)
                let base = atan2(dy, dx)
                let offsets: [Double] = p2 ? [-0.30, -0.14, 0.0, 0.14, 0.30] : [-0.22, 0.0, 0.22]
                for off in offsets {
                    let ang = base + off
                    enemyBullets.append(EnemyBullet(
                        x: b.x,
                        y: b.y + 22,
                        vx: cos(ang) * 235,
                        vy: sin(ang) * 235,
                        kind: .orb,
                        channel: b.channel
                    ))
                }
            } else {
                for ox in [-34.0, 0.0, 34.0] {
                    enemyBullets.append(EnemyBullet(x: b.x + ox, y: b.y + 24, vx: ox * 1.8, vy: 195, kind: .bar, channel: b.channel))
                }
            }
        }
    }

    private func finishRun() {
        if runMode == .daily {
            store.recordDailyScore(score)
        } else if runMode == .blitz {
            store.recordBlitzScore(score)
        }
        store.recordScore(score)
        let headline = EarthApprovalHelper.gameOverHeadline(
            wave: wave,
            approval: earthApproval,
            mode: runMode,
            system: settings.trophySystem
        )
        let bestForMode: Int = switch runMode {
        case .daily: store.todayDailyBest
        case .blitz: store.blitzBestScore
        case .endless, .dare: store.bestScore
        }
        lastReceipt = MissionReceipt(
            dateLabel: DailySeedHelper.shortDateLabel(),
            mode: runMode,
            wave: wave,
            score: score,
            bestScore: bestForMode,
            bestOverdriveCount: runOverdriveCount,
            starDustEarned: runStarDustEarned,
            drinksEarnedThisRun: runCocktailsEarned,
            equippedCocktail: store.equippedCocktail,
            shipSkin: store.selectedShipSkin,
            trophySystem: settings.trophySystem,
            earthApproval: earthApproval,
            earthHeadline: headline,
            dareCode: activeDareCode,
            fusionName: store.activeFusion?.displayName(for: settings.trophySystem),
            difficulty: difficulty,
            grazes: runGrazes,
            mods: Array(activeMods).sorted(by: { $0.rawValue < $1.rawValue })
        )
        mode = .gameover
        onEvent?(.gameOver)
    }

    private func damagePlayer(fromBullet: Bool = false) {
        guard player.invuln <= 0 else { return }

        if player.shieldActive {
            player.shieldActive = false
            player.invuln = 1.2
            shake = 6
            spawnPulseRing(x: player.x, y: player.y, color: .white, maxRadius: 72)
            spawnParticles(x: player.x, y: player.y, color: LEDChannel.amber.color, count: 14, speed: 150)
            addFloatingText("SHIELD BLOCKED", x: player.x, y: player.y - 26, color: LEDChannel.amber.color)
            let shieldName = settings.trophySystem == .elements ? "IRIDIUM" : "OLD FASHIONED"
            emitRadio(RadioTransmission(sender: settings.trophySystem.radioSender, text: "\(shieldName) SHIELD HELD!", accent: .amber))
            onEvent?(.shieldBreak)
            return
        }

        // Hacked Wingman sacrifices itself to intercept an unshielded enemy bullet hit, protecting hearts & weaponTier!
        if fromBullet, let buddy = wingman {
            wingman = nil
            player.invuln = 1.2
            shake = 6
            spawnPulseRing(x: buddy.x, y: buddy.y, color: buddy.colorKey.color, maxRadius: 68)
            spawnParticles(x: buddy.x, y: buddy.y, color: .white, count: 16, speed: 155)
            addFloatingText("WINGMAN SAVED YOU!", x: player.x, y: player.y - 28, color: LEDChannel.cyan.color)
            emitRadio(RadioTransmission(sender: "CONTROL", text: "WINGMAN INTERCEPTED THE HIT! HEROIC LITTLE GUY.", accent: .cyan))
            onEvent?(.shieldBreak)
            return
        }

        // Run Mod: Revenge Pulse — taking an unshielded hit wipes all enemy bullets with a pulse ring
        if activeMods.contains(.revengePulse) {
            for eb in enemyBullets {
                spawnParticles(x: eb.x, y: eb.y, color: LEDChannel.rose.color, count: 4, speed: 95)
            }
            enemyBullets.removeAll()
            spawnPulseRing(x: player.x, y: player.y, color: LEDChannel.rose.color, maxRadius: 170)
            addFloatingText("REVENGE PULSE!", x: player.x, y: player.y - 42, color: LEDChannel.rose.color)
        }

        // Unshielded hull hit steps persistent Weapon Tier down by 1 (shield blocks preserve Weapon Tier 100%!)
        if player.weaponTier > 1 {
            player.weaponTier = max(1, player.weaponTier - 1)
            addFloatingText("WEAPON -1", x: player.x, y: player.y - 26, color: LEDChannel.amber.color)
        }

        waveTookDamage = true
        adjustEarthApproval(-7)
        lives -= 1
        shake = 10
        hitFlash = 0.25
        player.invuln = 1.6
        spawnParticles(x: player.x, y: player.y, color: .white, count: 16, speed: 170)
        spawnParticles(x: player.x, y: player.y, color: accentChannel.color, count: 10, speed: 140)

        if lives <= 0 {
            lives = 0
            finishRun()
        } else {
            emitRadio(RadioTransmission.hitLine(livesRemaining: lives))
            onEvent?(.playerHit)
        }
    }

    private func findNearestTarget(x: Double, y: Double) -> (x: Double, y: Double)? {
        var best: (x: Double, y: Double)?
        var bestDist = Double.infinity

        func consider(_ tx: Double, _ ty: Double) {
            guard ty <= y + 20 else { return }
            let d = hypot(tx - x, ty - y)
            if d < bestDist {
                bestDist = d
                best = (tx, ty)
            }
        }

        for inv in invaders { consider(inv.renderedX, inv.y) }
        for a in asteroids { consider(a.x, a.y) }
        if let b = boss { consider(b.x, b.y) }
        if let u = ufo { consider(u.x, u.y) }
        return best
    }

    private func spawnParticles(x: Double, y: Double, color: Color, count: Int, speed: Double) {
        for _ in 0..<count {
            let ang = Double.random(in: 0...(Double.pi * 2))
            let spd = Double.random(in: 0.3...1.15) * speed
            particles.append(DotParticle(
                x: x, y: y,
                vx: cos(ang) * spd, vy: sin(ang) * spd,
                life: Double.random(in: 0.25...0.6), maxLife: 0.6,
                radius: Bool.random() ? 2.2 : 1.5,
                color: color
            ))
        }
    }

    private func spawnPulseRing(x: Double, y: Double, color: Color, maxRadius: Double) {
        pulseRings.append(PulseRing(x: x, y: y, maxRadius: maxRadius, color: color, life: 0.42, maxLife: 0.42))
    }

    private func addFloatingText(_ text: String, x: Double, y: Double, color: Color) {
        floatingTexts.append(FloatingText(
            text: text,
            x: clamp(x, 44, Self.logicalWidth - 44),
            y: y,
            life: 0.95, maxLife: 0.95,
            color: color
        ))
    }

    private func updateParticles(dt: Double) {
        for i in stride(from: particles.count - 1, through: 0, by: -1) {
            particles[i].x += particles[i].vx * dt
            particles[i].y += particles[i].vy * dt
            particles[i].vx *= 0.96
            particles[i].vy *= 0.96
            particles[i].life -= dt
            if particles[i].life <= 0 { particles.remove(at: i) }
        }
    }

    private func updatePulseRings(dt: Double) {
        for i in stride(from: pulseRings.count - 1, through: 0, by: -1) {
            pulseRings[i].life -= dt
            pulseRings[i].radius = pulseRings[i].maxRadius * (1.0 - pulseRings[i].life / pulseRings[i].maxLife)
            if pulseRings[i].life <= 0 { pulseRings.remove(at: i) }
        }
    }

    private func updateFloatingTexts(dt: Double) {
        for i in stride(from: floatingTexts.count - 1, through: 0, by: -1) {
            floatingTexts[i].y -= 28 * dt
            floatingTexts[i].life -= dt
            if floatingTexts[i].life <= 0 { floatingTexts.remove(at: i) }
        }
    }

    private func clamp(_ v: Double, _ low: Double, _ high: Double) -> Double {
        max(low, min(high, v))
    }
}
