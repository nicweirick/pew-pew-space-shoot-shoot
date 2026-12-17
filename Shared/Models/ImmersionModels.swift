import Foundation
import SwiftUI

// MARK: - Unlockable Dot-Matrix Ship Chassis

public enum ShipSkin: String, CaseIterable, Identifiable, Sendable {
    case delta
    case interceptor
    case lightCycle
    case saucer

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .delta: return "CLASSIC DELTA"
        case .interceptor: return "TWIN INTERCEPTOR"
        case .lightCycle: return "LIGHT-WING"
        case .saucer: return "RETRO SAUCER"
        }
    }

    public var unlockRequirement: String {
        switch self {
        case .delta: return "STANDARD ISSUE"
        case .interceptor: return "1 DRINK OR 300 DUST"
        case .lightCycle: return "3 DRINKS OR 1000 DUST"
        case .saucer: return "5 DRINKS OR 2500 DUST"
        }
    }

    public func isUnlocked(uniqueDrinks: Int, starDust: Int, bestScore: Int) -> Bool {
        switch self {
        case .delta:
            return true
        case .interceptor:
            return uniqueDrinks >= 1 || starDust >= 300 || bestScore >= 2500
        case .lightCycle:
            return uniqueDrinks >= 3 || starDust >= 1000 || bestScore >= 10000
        case .saucer:
            return uniqueDrinks >= 5 || starDust >= 2500 || bestScore >= 25000
        }
    }

    /// 7x7 dot-matrix preview sprite ('1' = bright white, 'A' = accent LED).
    public var previewSprite: [String] {
        switch self {
        case .delta:
            return [
                "0001000",
                "0011100",
                "001A100",
                "0111110",
                "011A110",
                "1111111",
                "100A001",
            ]
        case .interceptor:
            return [
                "0010100",
                "0010100",
                "011A110",
                "1111111",
                "101A101",
                "1011101",
                "0010100",
            ]
        case .lightCycle:
            return [
                "000A000",
                "001A100",
                "0111110",
                "11A1A11",
                "1011101",
                "100A001",
                "0010100",
            ]
        case .saucer:
            return [
                "0011100",
                "01AAA10",
                "1111111",
                "1A1A1A1",
                "0111110",
                "0010100",
                "0000000",
            ]
        }
    }
}

// MARK: - Cosmic Sector Events (Phone / Web Endless Variety)

public enum SectorEvent: String, CaseIterable, Sendable {
    case none
    case blackout
    case asteroidBelt
    case prismSurge

    public var title: String {
        switch self {
        case .none: return ""
        case .blackout: return "BLACKOUT SECTOR"
        case .asteroidBelt: return "ASTEROID BELT"
        case .prismSurge: return "PRISM SURGE"
        }
    }

    public var shortBadge: String {
        switch self {
        case .none: return ""
        case .blackout: return "BLACKOUT"
        case .asteroidBelt: return "METEORS"
        case .prismSurge: return "PRISM"
        }
    }

    public var accent: LEDChannel {
        switch self {
        case .none: return .red
        case .blackout: return .indigo
        case .asteroidBelt: return .amber
        case .prismSurge: return .rose
        }
    }
}

// MARK: - Run Mode & Daily Planet Defense Seed

public enum RunMode: String, Sendable, Equatable {
    case endless
    case daily

    public var label: String {
        switch self {
        case .endless: return "ENDLESS"
        case .daily: return "DAILY SEED"
        }
    }
}

public struct DailySeedHelper: Sendable {
    public static func todayKey(date: Date = Date()) -> String {
        let cal = Calendar(identifier: .gregorian)
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 2026
        let m = comps.month ?? 1
        let d = comps.day ?? 1
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    public static func shortDateLabel(date: Date = Date()) -> String {
        let cal = Calendar(identifier: .gregorian)
        let comps = cal.dateComponents([.month, .day], from: date)
        return String(format: "%02d/%02d", comps.month ?? 1, comps.day ?? 1)
    }

    public static func seedValue(for key: String) -> UInt64 {
        var h: UInt64 = 14695981039346656037
        for b in key.utf8 {
            h ^= UInt64(b)
            h &*= 1099511628211
        }
        return h == 0 ? 0x9E3779B97F4A7C15 : h
    }
}

/// Deterministic SplitMix64 generator used for Daily Planet Defense runs.
public struct SeededGenerator: Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    public mutating func nextUInt64() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    public mutating func nextUnit() -> Double {
        Double(nextUInt64() >> 11) * (1.0 / Double(1 << 53))
    }

    public mutating func nextRange(_ range: ClosedRange<Double>) -> Double {
        range.lowerBound + nextUnit() * (range.upperBound - range.lowerBound)
    }

    public mutating func nextInt(in range: ClosedRange<Int>) -> Int {
        let span = UInt64(range.upperBound - range.lowerBound + 1)
        return range.lowerBound + Int(nextUInt64() % span)
    }
}

// MARK: - Deadpan Dot-Matrix Radio Chatter

public struct RadioTransmission: Identifiable, Sendable {
    public let id = UUID()
    public let sender: String
    public let text: String
    public let accent: LEDChannel
    public let timestamp: Date

    public init(sender: String, text: String, accent: LEDChannel, timestamp: Date = Date()) {
        self.sender = sender
        self.text = text
        self.accent = accent
        self.timestamp = timestamp
    }

    public static func waveLine(wave: Int, channel: LEDChannel) -> RadioTransmission {
        let lines: [String] = [
            "PLANET STILL INTACT. KEEP GOING.",
            "NEW LED CHANNEL DETECTED: \(channel.name).",
            "EARTH SAYS HI. ALSO PLEASE HURRY.",
            "RADAR LOOKS BUSY. YOU GOT THIS.",
            "NO PRESSURE. ONLY 8 BILLION FANS.",
            "TIP: 3 SAME-COLOR KILLS = OVERDRIVE.",
        ]
        let text = lines[(max(1, wave) - 1) % lines.count]
        return RadioTransmission(sender: "CONTROL", text: text, accent: channel)
    }

    public static func bossLine(wave: Int, channel: LEDChannel, system: TrophySystem = .drinks) -> RadioTransmission {
        let lines: [String] = [
            "BIG GUY INCOMING. DO NOT SCRATCH PAINT.",
            "SECTOR DREADNOUGHT. AIM FOR THE CORE.",
            system == .elements ? "BOSS DETECTED. MINE THAT ELEMENT." : "BOSS DETECTED. TIME TO EARN THAT DRINK.",
            "HEAVY SIGNAL. TURN UP THE SYNTH.",
        ]
        return RadioTransmission(
            sender: "CONTROL",
            text: lines[(wave / 5) % lines.count],
            accent: channel
        )
    }

    public static func eventLine(_ event: SectorEvent, system: TrophySystem = .drinks) -> RadioTransmission {
        switch event {
        case .none:
            return RadioTransmission(sender: "CONTROL", text: "ALL SYSTEMS NOMINAL.", accent: .cyan)
        case .blackout:
            return RadioTransmission(sender: "CONTROL", text: "GRID BLACKOUT. RADAR HALO ACTIVE.", accent: .indigo)
        case .asteroidBelt:
            return RadioTransmission(sender: "CONTROL", text: "METEOR SHOWER. BONUS STAR DUST.", accent: .amber)
        case .prismSurge:
            return RadioTransmission(
                sender: system.radioSender,
                text: system == .elements ? "PRISM SURGE! HARVEST THOSE CHAINS." : "PRISM SURGE! MIX THOSE CHAINS.",
                accent: .rose
            )
        }
    }

    public static func hitLine(livesRemaining: Int) -> RadioTransmission {
        if livesRemaining <= 1 {
            return RadioTransmission(sender: "CONTROL", text: "HULL CRITICAL. NO MORE DENTS.", accent: .red)
        }
        return RadioTransmission(sender: "CONTROL", text: "MINOR HULL DENT. WE WILL BUFF IT OUT.", accent: .red)
    }

    public static func overdriveLine(_ channel: LEDChannel) -> RadioTransmission {
        RadioTransmission(sender: "CONTROL", text: "\(channel.weaponName) ONLINE. VERY SHINY.", accent: channel)
    }

    public static func cocktailLine(_ cocktail: SpaceCocktail, prestige: Bool, system: TrophySystem = .drinks) -> RadioTransmission {
        let label = cocktail.displayShortName(for: system)
        if system == .elements {
            if prestige {
                return RadioTransmission(sender: "LAB", text: "PURE ISOTOPE MINED: \(label)!", accent: .magenta)
            }
            return RadioTransmission(sender: "LAB", text: "EARTH MINED YOU SOME \(label).", accent: .green)
        }
        if prestige {
            return RadioTransmission(sender: "BARTENDER", text: "TOP-SHELF POUR: \(label)!", accent: .magenta)
        }
        return RadioTransmission(sender: "BARTENDER", text: "EARTH BOUGHT YOU A \(label).", accent: .green)
    }

    public static func dailyLine(dateLabel: String) -> RadioTransmission {
        RadioTransmission(sender: "CONTROL", text: "DAILY SEED \(dateLabel). SAME SKY FOR ALL.", accent: .cyan)
    }
}

// MARK: - Watch -> iPhone Live Run Handoff

public struct RunHandoffSnapshot: Sendable, Equatable {
    public let wave: Int
    public let score: Int
    public let lives: Int
    public let equippedCocktailID: String?
    public let shipSkinID: String
    public let bestChain: Int
    public let createdAt: TimeInterval

    public init(
        wave: Int,
        score: Int,
        lives: Int,
        equippedCocktailID: String?,
        shipSkinID: String,
        bestChain: Int,
        createdAt: TimeInterval = Date().timeIntervalSince1970
    ) {
        self.wave = wave
        self.score = score
        self.lives = lives
        self.equippedCocktailID = equippedCocktailID
        self.shipSkinID = shipSkinID
        self.bestChain = bestChain
        self.createdAt = createdAt
    }

    public var dictionary: [String: Any] {
        var dict: [String: Any] = [
            "wave": wave,
            "score": score,
            "lives": lives,
            "shipSkinID": shipSkinID,
            "bestChain": bestChain,
            "createdAt": createdAt,
        ]
        if let equippedCocktailID {
            dict["equippedCocktailID"] = equippedCocktailID
        }
        return dict
    }

    public static func from(dictionary: [String: Any]) -> RunHandoffSnapshot? {
        guard let wave = dictionary["wave"] as? Int,
              let score = dictionary["score"] as? Int,
              let lives = dictionary["lives"] as? Int,
              wave >= 1, lives >= 1 else {
            return nil
        }
        return RunHandoffSnapshot(
            wave: wave,
            score: score,
            lives: lives,
            equippedCocktailID: dictionary["equippedCocktailID"] as? String,
            shipSkinID: dictionary["shipSkinID"] as? String ?? ShipSkin.delta.rawValue,
            bestChain: dictionary["bestChain"] as? Int ?? 0,
            createdAt: dictionary["createdAt"] as? TimeInterval ?? Date().timeIntervalSince1970
        )
    }
}

// MARK: - Shareable Dot-Matrix Mission Receipt

public struct MissionReceipt: Identifiable, Sendable {
    public let id = UUID()
    public let dateLabel: String
    public let mode: RunMode
    public let wave: Int
    public let score: Int
    public let bestScore: Int
    public let bestOverdriveCount: Int
    public let starDustEarned: Int
    public let drinksEarnedThisRun: [SpaceCocktail]
    public let equippedCocktail: SpaceCocktail?
    public let shipSkin: ShipSkin
    public let trophySystem: TrophySystem

    public var pilotRank: String {
        switch wave {
        case 50...: return trophySystem == .elements ? "COSMIC ALCHEMIST" : "GALACTIC BARTENDER"
        case 30..<50: return "NEBULA LEGEND"
        case 20..<30: return "GRID ACE"
        case 10..<20: return trophySystem == .elements ? "ASTEROID MINER" : "BAR REGULAR"
        case 5..<10: return "SECTOR DEFENDER"
        default: return "MOSTLY HARMLESS"
        }
    }

    public var planetStatus: String {
        if wave >= 10 {
            return trophySystem == .elements ? "SAVED (VAULT STOCKED)" : "SAVED (DRINKS ON EARTH)"
        }
        return "STILL SPINNING"
    }

    public func formattedShareText() -> String {
        let trophiesText = drinksEarnedThisRun.isEmpty
            ? "NONE (KEEP SHOOTING)"
            : drinksEarnedThisRun.map { $0.displayShortName(for: trophySystem) }.joined(separator: ", ")
        let perkText = equippedCocktail?.displayShortName(for: trophySystem)
            ?? (trophySystem == .elements ? "RAW HULL" : "SOBER FLIGHT")
        let trophyRowLabel = trophySystem == .elements ? "SPACE UNITS " : "DRINKS      "
        return """
        ================================
          PEW PEW SPACE SHOOT SHOOT
           MISSION RECEIPT · \(dateLabel)
        ================================
        MODE        : \(mode.label)
        SHIP        : \(shipSkin.name)
        PRE-FLIGHT  : \(perkText)
        --------------------------------
        WAVE REACHED: LV \(String(format: "%02d", wave))
        FINAL SCORE : \(score)
        BEST SCORE  : \(bestScore)
        OVERDRIVES  : \(bestOverdriveCount)
        STAR DUST   : +\(starDustEarned)
        \(trophyRowLabel): \(trophiesText)
        --------------------------------
        PILOT RANK  : \(pilotRank)
        PLANET      : \(planetStatus)
        ================================
        """
    }
}
