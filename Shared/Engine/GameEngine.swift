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
    public let maxLives: Int = 3
    public var autoFire: Bool = true
    public var time: Double = 0
    public var frameCounter: UInt64 = 0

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
    public let baseOverdriveDuration: Double = 7.5

    public var overdriveDuration: Double {
        if store.hasPerk("margarita"), let drink = SpaceCocktail.byID("margarita") {
            return baseOverdriveDuration + 2.5 + Double(store.prestigeCount(for: drink)) * 0.5
        }
        return baseOverdriveDuration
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
        var mult = 1.0
        if store.hasPerk("champagne"), let drink = SpaceCocktail.byID("champagne") {
            mult = 1.25 + Double(store.prestigeCount(for: drink)) * 0.05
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

    public func startGame(mode requestedRunMode: RunMode = .endless, dareCode: String? = nil) {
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
        wave = 1
        accentChannel = .red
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
        player.invuln = 0.8
        player.fireCooldown = 0.1
        player.shieldActive = store.hasPerk("oldfashioned")

        if settings.showBriefing && requestedRunMode == .endless {
            mode = .briefing
        } else {
            mode = .playing
            if requestedRunMode == .daily {
                emitRadio(RadioTransmission.dailyLine(dateLabel: DailySeedHelper.shortDateLabel()))
            } else if requestedRunMode == .dare {
                emitRadio(RadioTransmission.dareLine(code: activeDareCode))
            } else if requestedRunMode == .blitz {
                emitRadio(RadioTransmission.blitzLine())
            }
            spawnWave(1)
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
        lives = clamp(Double(snapshot.lives), 1, Double(maxLives)) == 0 ? 1 : min(maxLives, max(1, snapshot.lives))
        runOverdriveCount = snapshot.bestChain
        runCocktailsEarned = []
        runStarDustEarned = 0
        lastReceipt = nil
        pewPewBannerTimer = 0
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

    // MARK: - Weapons

    public func tryFirePlayer() {
        guard player.fireCooldown <= 0 else { return }

        let od = overdriveChannel
        let isTwin = player.twinTimer > 0
        let espressoScale = store.hasPerk("espressomartini") ? 0.80 : 1.0
        // TWIN PEW now stacks cleanly with ALL 10 Overdrive weapons (+18% fire rate + bonus bolts!)
        let fireScale = espressoScale * ((isTwin && od != nil) ? 0.82 : 1.0)

        switch od {
        case .red:
            player.fireCooldown = 0.095 * fireScale
            if isTwin {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 14, vx: 0, vy: -540, channel: .red))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 14, vx: 0, vy: -540, channel: .red))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -550, channel: .red))
            }
            onEvent?(.pew(.red))

        case .amber:
            player.fireCooldown = 0.21 * fireScale
            if isTwin {
                bullets.append(PlayerBullet(x: player.x - 7, y: player.y - 15, vx: 0, vy: -580, channel: .amber, pierce: 2, damage: 2))
                bullets.append(PlayerBullet(x: player.x + 7, y: player.y - 15, vx: 0, vy: -580, channel: .amber, pierce: 2, damage: 2))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -580, channel: .amber, pierce: 2, damage: 2))
            }
            onEvent?(.pew(.amber))

        case .cyan:
            player.fireCooldown = 0.21 * fireScale
            let spread: [Double] = isTwin ? [-145, -52, 52, 145] : [-125, 0, 125]
            for vx in spread {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 14, vx: vx, vy: -480, channel: .cyan))
            }
            onEvent?(.pew(.cyan))

        case .green:
            player.fireCooldown = 0.20 * fireScale
            bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 13, vx: -55, vy: -430, channel: .green, homing: true))
            bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 13, vx: 55, vy: -430, channel: .green, homing: true))
            if isTwin {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -450, channel: .green, homing: true))
            }
            onEvent?(.pew(.green))

        case .magenta:
            player.fireCooldown = 0.16 * fireScale
            bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -560, channel: .magenta, pierce: 2, damage: 2))
            bullets.append(PlayerBullet(x: player.x - 9, y: player.y - 12, vx: -95, vy: -490, channel: .magenta))
            bullets.append(PlayerBullet(x: player.x + 9, y: player.y - 12, vx: 95, vy: -490, channel: .magenta))
            onEvent?(.pew(.magenta))

        case .solar:
            // SOLAR NOVA: Heavy explosive splash bolt damaging nearby enemies on impact
            player.fireCooldown = 0.24 * fireScale
            if isTwin {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 15, vx: -36, vy: -510, channel: .solar, damage: 2, splashRadius: 56))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 15, vx: 36, vy: -510, channel: .solar, damage: 2, splashRadius: 56))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -510, channel: .solar, damage: 2, splashRadius: 56))
            }
            onEvent?(.pew(.solar))

        case .mint:
            // MINT FREEZE: Fast twin cryo bolts (while active, slows all enemies & enemy bullets!)
            player.fireCooldown = 0.15 * fireScale
            bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 14, vx: 0, vy: -530, channel: .mint))
            bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 14, vx: 0, vy: -530, channel: .mint))
            if isTwin {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -545, channel: .mint))
            }
            onEvent?(.pew(.mint))

        case .indigo:
            // INDIGO WAVE: Wide piercing plasma wave bolt sweeping across columns
            player.fireCooldown = 0.20 * fireScale
            bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -520, channel: .indigo, pierce: isTwin ? 2 : 1, damage: isTwin ? 2 : 1, wideHit: true))
            onEvent?(.pew(.indigo))

        case .volt:
            // VOLT CHAIN: High-velocity lightning bolts that arc to an adjacent target on hit
            player.fireCooldown = 0.14 * fireScale
            if isTwin {
                bullets.append(PlayerBullet(x: player.x - 7, y: player.y - 15, vx: 0, vy: -640, channel: .volt, chainArc: true))
                bullets.append(PlayerBullet(x: player.x + 7, y: player.y - 15, vx: 0, vy: -640, channel: .volt, chainArc: true))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -640, channel: .volt, chainArc: true))
            }
            onEvent?(.pew(.volt))

        case .rose:
            // ROSE PRISM: 5-way cosmic barrage with piercing center rail
            player.fireCooldown = 0.17 * fireScale
            bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -560, channel: .rose, pierce: 2, damage: 2))
            for vx in [-160.0, -78.0, 78.0, 160.0] {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 13, vx: vx, vy: -495, channel: .rose))
            }
            onEvent?(.pew(.rose))

        case nil:
            player.fireCooldown = 0.23 * fireScale
            if isTwin {
                bullets.append(PlayerBullet(x: player.x - 8, y: player.y - 14, vx: 0, vy: -480, channel: nil))
                bullets.append(PlayerBullet(x: player.x + 8, y: player.y - 14, vx: 0, vy: -480, channel: nil))
            } else {
                bullets.append(PlayerBullet(x: player.x, y: player.y - 16, vx: 0, vy: -480, channel: nil))
            }
            onEvent?(.pew(nil))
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
        } else {
            beatPulse = max(0, beatPulse - dt * 3.4)
        }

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

        if overdriveChannel != nil {
            overdriveTimer -= dt
            if overdriveTimer <= 0 {
                overdriveChannel = nil
                overdriveTimer = 0
            }
        }

        if player.invuln > 0 { player.invuln = max(0, player.invuln - dt) }
        if player.fireCooldown > 0 { player.fireCooldown = max(0, player.fireCooldown - dt) }
        if player.twinTimer > 0 { player.twinTimer = max(0, player.twinTimer - dt) }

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
        resolveBulletCollisions()
        updatePowerUps(dt: dt)

        // Check wave completion -> Earth Approval boost + every 10th wave awards a Trophy!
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
            if bullets[i].y < -24 || bullets[i].x < -24 || bullets[i].x > Self.logicalWidth + 24 {
                bullets.remove(at: i)
            }
        }
    }

    private func updateEnemyBullets(dt: Double) {
        let cryoScale = overdriveChannel == .mint ? 0.52 : 1.0
        let negroniScale = store.hasPerk("negroni") ? 0.82 : 1.0
        let speedScale = (isWatch ? 0.88 : 1.0) * cryoScale * negroniScale
        for i in stride(from: enemyBullets.count - 1, through: 0, by: -1) {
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
                damagePlayer()
            }
        }
    }

    private func updateInvaders(dt: Double) {
        guard !invaders.isEmpty else { return }

        let cryoScale = (overdriveChannel == .mint ? 0.55 : 1.0) * (store.hasPerk("negroni") ? 0.82 : 1.0)
        // Smooth difficulty curve: full-grid pace ramps gently down to 0.30s floor; last stragglers still sprint to 0.16s!
        let frac = min(1.0, Double(invaders.count) / Double(max(6, waveInitialInvaderCount)))
        let fullGridStep = max(0.30, 0.52 - Double(max(0, wave - 1)) * 0.011)
        let stepInterval = max(0.16, fullGridStep * (0.45 + 0.55 * frac))
        invaderStepTimer -= dt * cryoScale

        for i in invaders.indices {
            if invaders[i].hitFlash > 0 { invaders[i].hitFlash = max(0, invaders[i].hitFlash - dt) }
            if invaders[i].kind == .weaver || invaders[i].kind == .cryo { invaders[i].weavePhase += dt * 4.5 * cryoScale }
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
                for i in invaders.indices { invaders[i].y += 16 }
            } else {
                for i in invaders.indices {
                    invaders[i].x += stepX
                    if (invaders[i].kind == .phase || invaders[i].kind == .warp) && nextUnitRandom() < 0.14 {
                        let jump = (nextBoolRandom() ? -1.0 : 1.0) * 28.0
                        let nx = clamp(invaders[i].x + jump, 28, Self.logicalWidth - 28)
                        spawnParticles(x: invaders[i].x, y: invaders[i].y, color: invaders[i].channel.color, count: 5, speed: 70)
                        invaders[i].x = nx
                    }
                }
            }

            let shootChance = min(0.42, 0.17 + Double(wave) * 0.015)
            let maxBullets = min(8, 3 + Int(Double(wave) * 0.45))
            if nextUnitRandom() < shootChance && enemyBullets.count < maxBullets {
                let idx = Int(nextUnitRandom() * Double(invaders.count)) % invaders.count
                fireInvaderShot(invaders[idx])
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
        let cryoScale = (overdriveChannel == .mint ? 0.58 : 1.0) * (store.hasPerk("negroni") ? 0.85 : 1.0)
        if b.hitFlash > 0 { b.hitFlash = max(0, b.hitFlash - dt) }
        b.x += b.vx * dt * cryoScale
        if b.x < 56 && b.vx < 0 { b.vx *= -1 }
        if b.x > Self.logicalWidth - 56 && b.vx > 0 { b.vx *= -1 }

        b.colorSwitchTimer -= dt
        if b.colorSwitchTimer <= 0 {
            b.colorSwitchTimer = 4.0
            let all = LEDChannel.allCases
            b.colorIndex = (b.colorIndex + 1) % all.count
            b.channel = all[b.colorIndex]
            spawnPulseRing(x: b.x, y: b.y, color: b.channel.color, maxRadius: 58)
            onEvent?(.bossCharge)
        }

        b.attackTimer -= dt * cryoScale
        if b.attackTimer <= 0 {
            b.attackTimer = max(0.76, 1.34 - Double(wave) * 0.018)
            fireBossPattern(b)
        }

        boss = b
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

        let cryoScale = (overdriveChannel == .mint ? 0.55 : 1.0) * (store.hasPerk("negroni") ? 0.85 : 1.0)
        let speedScale = (isWatch ? 0.90 : 1.0) * cryoScale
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
                        awardScore(other.points, dust: 2)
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
                    awardScore(target.points, dust: 2)
                    invaders.remove(at: idx)
                }
            }
        }
    }

    private func resolveBulletCollisions() {
        let hasManhattan = store.hasPerk("manhattan")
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
                    let bonusDmg = (hasManhattan && inv.kind == .armored) ? 1 : 0
                    invaders[ii].hp -= (b.damage + bonusDmg)
                    invaders[ii].hitFlash = 0.08
                    let killed = invaders[ii].hp <= 0
                    if killed {
                        awardScore(inv.points, dust: 2)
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
                    let bossDmg = b.damage + (hasManhattan ? 1 : 0)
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
        for i in stride(from: powerups.count - 1, through: 0, by: -1) {
            if hasGrog {
                let dx = player.x - powerups[i].x
                let dy = player.y - powerups[i].y
                let dist = hypot(dx, dy)
                if dist < 140 && dist > 1 {
                    powerups[i].x += (dx / dist) * 165 * dt
                    powerups[i].y += (dy / dist) * 165 * dt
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
                    player.twinTimer = max(player.twinTimer, 8.0)
                    addFloatingText("TWIN PEW", x: player.x, y: player.y - 24, color: .white)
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
                    player.twinTimer = max(player.twinTimer, 10.0)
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
            if active == channel {
                overdriveTimer = min(overdriveDuration, overdriveTimer + 0.55)
            }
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
        store.recordCocktail(drink)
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

        emitRadio(RadioTransmission.cocktailLine(drink, prestige: SpaceCocktail.isPrestigePour(completedWave: completedWave), system: settings.trophySystem))
        spawnParticles(x: Self.logicalWidth / 2, y: 230, color: drink.liquidColor, count: 26, speed: 190)
        spawnParticles(x: Self.logicalWidth / 2, y: 230, color: .white, count: 14, speed: 150)
        onEvent?(.cocktailUnlocked(drink))
    }

    private func spawnWave(_ waveNum: Int) {
        accentChannel = LEDChannel.accent(forWave: waveNum)
        invaders = []
        boss = nil
        enemyBullets.removeAll()
        waveTookDamage = false
        player.invuln = max(player.invuln, 0.55)
        invaderDir = 1
        invaderFrame = 0
        invaderStepTimer = max(0.32, 0.54 - Double(max(0, waveNum - 1)) * 0.011)
        waveBannerTimer = 2.0

        // Apply wave-start Pre-Flight Cocktail / Space Unit / Fusion perks
        if store.hasPerk("maitai") {
            player.twinTimer = max(player.twinTimer, 8.0)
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
            let isCocktailBoss = waveNum % 10 == 0
            let drink = SpaceCocktail.forCompletedWave(waveNum)
            waveBannerSub = isCocktailBoss ? "BEAT FOR \(drink.displayShortName(for: settings.trophySystem))" : "SECTOR BOSS"
            let startChannel = LEDChannel.allCases[(tier - 1) % LEDChannel.allCases.count]
            boss = SectorBoss(
                x: Self.logicalWidth / 2,
                y: 112,
                vx: 64 + min(70, Double(tier) * 8),
                hp: 26 + tier * 10,
                maxHp: 26 + tier * 10,
                colorIndex: (tier - 1) % LEDChannel.allCases.count,
                channel: startChannel,
                colorSwitchTimer: 4.2,
                attackTimer: 1.25
            )
            invaders.append(makeInvader(x: Self.logicalWidth / 2 - 96, y: 178, channel: .magenta, kind: .phase))
            invaders.append(makeInvader(x: Self.logicalWidth / 2 + 96, y: 178, channel: .magenta, kind: .phase))
            waveInitialInvaderCount = max(6, invaders.count)
            emitRadio(RadioTransmission.bossLine(wave: waveNum, channel: startChannel, system: settings.trophySystem))
            return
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
        let sx = shooter.renderedX
        let speedBase = 170 + min(85, Double(wave) * 4.5)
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

    private func fireBossPattern(_ b: SectorBoss) {
        switch b.channel {
        case .red, .volt:
            let spd = b.channel == .volt ? 260.0 : 215.0
            for ox in [-26.0, 0.0, 26.0] {
                enemyBullets.append(EnemyBullet(x: b.x + ox, y: b.y + 22, vx: 0, vy: spd, kind: .bolt, channel: b.channel))
            }
        case .amber, .mint:
            for ox in [-24.0, 24.0] {
                enemyBullets.append(EnemyBullet(x: b.x + ox, y: b.y + 24, vx: 0, vy: 185, kind: .bar, channel: b.channel))
            }
        case .cyan, .solar:
            for vx in [-115.0, -45.0, 45.0, 115.0] {
                enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 22, vx: vx, vy: 205, kind: .bolt, channel: b.channel))
            }
        case .green, .indigo:
            for vx in [-135.0, 135.0] {
                enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 22, vx: vx, vy: 185, kind: .orb, channel: b.channel, bounces: 2))
            }
        case .magenta, .rose:
            let dx = player.x - b.x
            let dy = max(100, player.y - b.y)
            let base = atan2(dy, dx)
            let offsets = b.channel == .rose ? [-0.32, -0.14, 0.0, 0.14, 0.32] : [-0.24, 0.0, 0.24]
            for off in offsets {
                let ang = base + off
                enemyBullets.append(EnemyBullet(x: b.x, y: b.y + 22, vx: cos(ang) * 230, vy: sin(ang) * 230, kind: .orb, channel: b.channel))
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
            fusionName: store.activeFusion?.displayName(for: settings.trophySystem)
        )
        mode = .gameover
        onEvent?(.gameOver)
    }

    private func damagePlayer() {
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
