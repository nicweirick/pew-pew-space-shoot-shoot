import SwiftUI

public enum GameMode: Sendable, Equatable {
    case title
    case briefing
    case playing
    case paused
    case cocktail
    case gameover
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

public struct PlayerState: Sendable {
    public var x: Double = 180
    public var y: Double = 474
    public var targetX: Double = 180
    public var targetY: Double = 474
    public var fireCooldown: Double = 0
    public var invuln: Double = 0
    public var twinTimer: Double = 0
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
