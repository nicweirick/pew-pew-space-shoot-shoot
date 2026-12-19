import SwiftUI

public enum GameMode: Sendable, Equatable {
    case title
    case briefing
    case playing
    case paused
    case draft
    case cocktail
    case gameover
}

public enum RunMod: String, CaseIterable, Identifiable, Codable, Sendable {
    case ricochetRails
    case grazeMagnet
    case chainLightning
    case revengePulse
    case tungstenCore
    case chronoReserve

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .ricochetRails: return "RICOCHET RAILS"
        case .grazeMagnet: return "GRAZE MAGNET"
        case .chainLightning: return "CHAIN LIGHTNING"
        case .revengePulse: return "REVENGE PULSE"
        case .tungstenCore: return "TUNGSTEN CORE"
        case .chronoReserve: return "CHRONO RESERVE"
        }
    }

    public var description: String {
        switch self {
        case .ricochetRails: return "YOUR LASERS BOUNCE OFF WALLS ONCE"
        case .grazeMagnet: return "PULLS ORBS + 2X GRAZE OVERDRIVE"
        case .chainLightning: return "EVERY 6TH SHOT ARCS TO NEARBY FOE"
        case .revengePulse: return "TAKING A HIT WIPES ENEMY BULLETS"
        case .tungstenCore: return "CENTER SHOTS DEAL +1 BOSS/ARMOR DMG"
        case .chronoReserve: return "+2S OVERDRIVE & FASTER CHRONO"
        }
    }

    public var shortTag: String {
        switch self {
        case .ricochetRails: return "RICOCHET"
        case .grazeMagnet: return "MAGNET"
        case .chainLightning: return "VOLT ARC"
        case .revengePulse: return "PULSE"
        case .tungstenCore: return "TUNGSTEN"
        case .chronoReserve: return "CHRONO+"
        }
    }

    public var accent: LEDChannel {
        switch self {
        case .ricochetRails: return .cyan
        case .grazeMagnet: return .mint
        case .chainLightning: return .volt
        case .revengePulse: return .rose
        case .tungstenCore: return .amber
        case .chronoReserve: return .indigo
        }
    }
}

public enum GameEvent: Sendable {
    case pew(LEDChannel?)
    case explosion(big: Bool)
    case playerHit
    case shieldBreak
    case chainPip(Int)
    case overdrive(LEDChannel)
    case powerUp
    case cocktailUnlocked(SpaceCocktail)
    case sectorEvent(SectorEvent)
    case bossCharge
    case gameOver
    case marchBeat(Int)
    case briefingBlip
}

public enum DifficultyMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case sober
    case tipsy
    case blackout

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .sober: return "SOBER"
        case .tipsy: return "TIPSY"
        case .blackout: return "BLACKOUT"
        }
    }

    public var speedMult: Double {
        switch self {
        case .sober: return 1.0
        case .tipsy: return 1.28
        case .blackout: return 1.65
        }
    }

    public var fireRateMult: Double {
        switch self {
        case .sober: return 1.0
        case .tipsy: return 1.38
        case .blackout: return 1.85
        }
    }

    public var bulletSpeedMult: Double {
        switch self {
        case .sober: return 1.0
        case .tipsy: return 1.24
        case .blackout: return 1.55
        }
    }

    public var bossHpMult: Double {
        switch self {
        case .sober: return 1.0
        case .tipsy: return 1.25
        case .blackout: return 1.65
        }
    }

    public var scoreMult: Double {
        switch self {
        case .sober: return 1.0
        case .tipsy: return 1.5
        case .blackout: return 3.0
        }
    }

    public var dropMult: Double {
        switch self {
        case .sober: return 1.0
        case .tipsy: return 0.85
        case .blackout: return 0.62
        }
    }

    public var maxEnemyBullets: Int {
        switch self {
        case .sober: return 12
        case .tipsy: return 15
        case .blackout: return 22
        }
    }

    public var shootersPerStep: Int {
        self == .blackout ? 2 : 1
    }

    public var aimedShotChance: Double {
        switch self {
        case .sober: return 0.0
        case .tipsy: return 0.16
        case .blackout: return 0.42
        }
    }

    public var bossPhase2Ratio: Double {
        switch self {
        case .sober: return 0.50
        case .tipsy: return 0.55
        case .blackout: return 0.65
        }
    }

    public var startingLives: Int {
        switch self {
        case .sober: return 3
        case .tipsy: return 3
        case .blackout: return 2
        }
    }

    public var tagline: String {
        switch self {
        case .sober: return "CLASSIC TUNING · 1.0× SCORE"
        case .tipsy: return "FASTER WAVES · 1.5× SCORE"
        case .blackout: return "2 HEARTS · CHAOS · 2.5× SCORE"
        }
    }

    public var accentColor: Color {
        switch self {
        case .sober: return LEDChannel.green.color
        case .tipsy: return LEDChannel.amber.color
        case .blackout: return LEDChannel.red.color
        }
    }
}

public enum BossArchetype: String, CaseIterable, Sendable {
    case dreadnought
    case prismSerpent
    case hiveCarrier
    case solarReactor
    case apexMonolith

    public var displayName: String {
        switch self {
        case .dreadnought: return "DREADNOUGHT"
        case .prismSerpent: return "PRISM SERPENT"
        case .hiveCarrier: return "HIVE CARRIER"
        case .solarReactor: return "SOLAR REACTOR"
        case .apexMonolith: return "APEX MONOLITH"
        }
    }

    public static func forBossTier(_ tier: Int) -> BossArchetype {
        let all = Self.allCases
        return all[max(0, tier - 1) % all.count]
    }
}

public struct PlayerState: Sendable {
    public var x: Double = 180
    public var y: Double = 474
    public var targetX: Double = 180
    public var targetY: Double = 474
    public var fireCooldown: Double = 0
    public var invuln: Double = 0
    /// Persistent weapon upgrade tier: 1 = SINGLE, 2 = TWIN, 3 = TRIPLE.
    public var weaponTier: Int = 1
    /// 6-second rapid-fire Overclock bonus when collecting a weapon upgrade at Tier 3.
    public var overclockTimer: Double = 0
    public var shieldActive: Bool = false
}

public struct PlayerBullet: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var vx: Double
    public var vy: Double
    public var channel: LEDChannel?
    public var pierce: Int = 0
    public var damage: Int = 1
    public var homing: Bool = false
    public var splashRadius: Double = 0
    public var chainArc: Bool = false
    public var wideHit: Bool = false
    public var bounces: Int = 0
    public var hitIDs: Set<UUID> = []
}

public enum EnemyBulletKind: Sendable {
    case bolt
    case bar
    case orb
}

public struct EnemyBullet: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var vx: Double
    public var vy: Double
    public var kind: EnemyBulletKind
    public var channel: LEDChannel
    public var bounces: Int = 0
    public var grazed: Bool = false
}

public struct RogueDrone: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var vy: Double
    public var colorKey: LEDChannel
    public var hackProgress: Double = 0

    public init(x: Double, y: Double, vy: Double = 32, colorKey: LEDChannel, hackProgress: Double = 0) {
        self.x = x
        self.y = y
        self.vy = vy
        self.colorKey = colorKey
        self.hackProgress = hackProgress
    }
}

public struct WingmanBuddy: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var colorKey: LEDChannel
    public var fireCooldown: Double = 0.58
    public var side: Double = 1.0

    public init(x: Double, y: Double, colorKey: LEDChannel, fireCooldown: Double = 0.58, side: Double = 1.0) {
        self.x = x
        self.y = y
        self.colorKey = colorKey
        self.fireCooldown = fireCooldown
        self.side = side
    }
}

public enum InvaderKind: Sendable {
    case block
    case crab
    case armored
    case weaver
    case ricochet
    case phase
    case burster
    case cryo
    case warp
    case spark
    case apex
}

public struct Invader: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var channel: LEDChannel
    public var kind: InvaderKind
    public var hp: Int
    public var maxHp: Int
    public var size: Double
    public var points: Int
    public var weavePhase: Double
    public var hitFlash: Double = 0

    public var renderedX: Double {
        kind == .weaver ? x + sin(weavePhase) * 9.0 : x
    }
}

public struct SectorBoss: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var vx: Double
    public var hp: Int
    public var maxHp: Int
    public var colorIndex: Int
    public var channel: LEDChannel
    public var colorSwitchTimer: Double
    public var attackTimer: Double
    public var hitFlash: Double = 0
    public var archetype: BossArchetype = .dreadnought
    public var phase: Int = 1
    public var waveTime: Double = 0
    public var summonTimer: Double = 3.8
    public var blinkTimer: Double = 2.8
    public var beamTelegraphTimer: Double = 0
    public var beamActiveTimer: Double = 0
    public var beamX: Double = 180
}

public enum AsteroidSize: Sendable {
    case large
    case small

    public var radius: Double { self == .large ? 15 : 9 }
}

public struct Asteroid: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var vx: Double
    public var vy: Double
    public var channel: LEDChannel
    public var size: AsteroidSize
    public var hp: Int
    public var rot: Double
    public var rotSpeed: Double
    public var hitFlash: Double = 0
}

public struct BonusUFO: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var vx: Double
    public var channel: LEDChannel
}

public enum PowerUpKind: Sendable {
    case twin
    case heart
    case shield
    /// Ultra-rare special power-up: Super Overdrive + Twin Pew + Bullet Wipe -> triggers "PEW PEW!" banner
    case overcharge
    /// Ultra-rare special power-up: Screen-clearing Cosmic Nova Blast + OLED Shield -> triggers "PEW PEW!" banner
    case novaBlast

    public var isSpecial: Bool {
        self == .overcharge || self == .novaBlast
    }
}

public struct PowerUp: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var vy: Double
    public var kind: PowerUpKind
    public var pulse: Double = 0
}

public struct DotParticle: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var vx: Double
    public var vy: Double
    public var life: Double
    public var maxLife: Double
    public var radius: Double
    public var color: Color
}

public struct PulseRing: Identifiable, Sendable {
    public let id = UUID()
    public var x: Double
    public var y: Double
    public var radius: Double = 8
    public var maxRadius: Double
    public var color: Color
    public var life: Double
    public var maxLife: Double
}

public struct FloatingText: Identifiable, Sendable {
    public let id = UUID()
    public var text: String
    public var x: Double
    public var y: Double
    public var life: Double
    public var maxLife: Double
    public var color: Color
}

public struct StarDot: Sendable {
    public var x: Double
    public var y: Double
    public var speed: Double
    public var alpha: Double
}
