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

// MARK: - Unlockable Pocket Hardware Display Modes (Star Dust)

public enum DisplayPalette: String, CaseIterable, Identifiable, Sendable {
    case midnight
    case amberCRT
    case dotLCD
    case starkGlyph

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .midnight: return "MIDNIGHT OLED"
        case .amberCRT: return "1982 AMBER CRT"
        case .dotLCD: return "DOT-MATRIX LCD"
        case .starkGlyph: return "STARK GLYPH"
        }
    }

    public var subtitle: String {
        switch self {
        case .midnight: return "10 DISPLAY-P3 LEDS"
        case .amberCRT: return "PHOSPHOR MONOCHROME"
        case .dotLCD: return "OLIVE HANDHELD MATRIX"
        case .starkGlyph: return "WHITE + CRIMSON DOT"
        }
    }

    public var dustCost: Int {
        switch self {
        case .midnight: return 0
        case .amberCRT: return 180
        case .dotLCD: return 260
        case .starkGlyph: return 360
        }
    }

    public func isUnlocked(starDust: Int, bestScore: Int) -> Bool {
        dustCost == 0 || starDust >= dustCost || bestScore >= dustCost * 12
    }

    public var backgroundColor: Color {
        switch self {
        case .midnight: return Color(red: 0.067, green: 0.067, blue: 0.067)
        case .amberCRT: return Color(red: 0.075, green: 0.045, blue: 0.015)
        case .dotLCD: return Color(red: 0.065, green: 0.145, blue: 0.065)
        case .starkGlyph: return Color(red: 0.04, green: 0.04, blue: 0.045)
        }
    }

    public var primaryInk: Color {
        switch self {
        case .midnight, .starkGlyph: return .white
        case .amberCRT: return Color(red: 1.0, green: 0.84, blue: 0.45)
        case .dotLCD: return Color(red: 0.78, green: 0.94, blue: 0.28)
        }
    }

    public var previewColor: Color {
        switch self {
        case .midnight: return LEDChannel.cyan.color
        case .amberCRT: return LEDChannel.amber.color
        case .dotLCD: return Color(red: 0.61, green: 0.74, blue: 0.06)
        case .starkGlyph: return LEDChannel.red.color
        }
    }

    /// Maps an LED channel color into the active pocket hardware display palette.
    public func color(for channel: LEDChannel) -> Color {
        switch self {
        case .midnight:
            return channel.color
        case .amberCRT:
            switch channel {
            case .red, .rose, .solar: return Color(red: 1.0, green: 0.54, blue: 0.06)
            case .amber, .volt: return Color(red: 1.0, green: 0.76, blue: 0.18)
            default: return Color(red: 1.0, green: 0.66, blue: 0.10)
            }
        case .dotLCD:
            switch channel {
            case .red, .magenta, .rose: return Color(red: 0.82, green: 0.96, blue: 0.24)
            case .amber, .solar, .volt: return Color(red: 0.68, green: 0.84, blue: 0.16)
            default: return Color(red: 0.56, green: 0.76, blue: 0.14)
            }
        case .starkGlyph:
            switch channel {
            case .red, .rose, .magenta, .solar: return LEDChannel.red.color
            default: return Color(white: 0.92)
            }
        }
    }
}

// MARK: - Playable Real-Time Synthesizer Genres

public enum SynthGenre: String, CaseIterable, Identifiable, Sendable {
    case tronGrid
    case outrun
    case acid303

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .tronGrid: return "TRON GRID"
        case .outrun: return "OUTRUN 1984"
        case .acid303: return "ACID 303"
        }
    }

    public var subtitle: String {
        switch self {
        case .tronGrid: return "124 BPM · C-MINOR ANALOG"
        case .outrun: return "116 BPM · RETRO SYNTHWAVE"
        case .acid303: return "134 BPM · SQUELCH TECHNO"
        }
    }
}

/// Soundtrack intensity layer override (purely musical — never alters gameplay difficulty).
public enum MusicIntensity: String, CaseIterable, Identifiable, Codable, Sendable {
    case auto
    case grid
    case drive
    case boss

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .auto: return "AUTO"
        case .grid: return "GRID"
        case .drive: return "DRIVE"
        case .boss: return "BOSS"
        }
    }

    public var subtitle: String {
        switch self {
        case .auto: return "ADAPTS TO WAVE, OVERDRIVE & BOSS"
        case .grid: return "STEADY MINIMAL PULSE GROOVE"
        case .drive: return "FULL SYNTH LEAD & HI-HAT DRIVE"
        case .boss: return "MAX TEMPO BOSS PROGRESSION"
        }
    }
}

// MARK: - Cocktail & Alloy Mixing (The Space Shaker / Cosmic Forge)

public struct TrophyFusion: Identifiable, Hashable, Sendable {
    public let id: String
    public let pairKey: String
    public let drinkName: String
    public let elementName: String
    public let quip: String
    public let isSecretRecipe: Bool

    public func displayName(for system: TrophySystem) -> String {
        system == .elements ? elementName : drinkName
    }

    public static func canonicalKey(_ a: String, _ b: String) -> String {
        a < b ? "\(a)+\(b)" : "\(b)+\(a)"
    }

    public static let secretRecipes: [TrophyFusion] = [
        TrophyFusion(id: "carajillo", pairKey: canonicalKey("margarita", "espressomartini"), drinkName: "SPACE CARAJILLO", elementName: "SILVER NEUTRONIUM (Ag·Nt)", quip: "Questionable life choice. Incredible DPS.", isSecretRecipe: true),
        TrophyFusion(id: "blackvelvet", pairKey: canonicalKey("grog", "champagne"), drinkName: "BLACK VELVET PIRATE", elementName: "GILDED TITANIUM (Au·Ti)", quip: "Zero-G treasure magnet with bubbles.", isSecretRecipe: true),
        TrophyFusion(id: "atomictiki", pairKey: canonicalKey("negroni", "maitai"), drinkName: "ATOMIC TIKI", elementName: "CRITICAL MASS (U·Pu)", quip: "The Geiger counter is now the soundtrack.", isSecretRecipe: true),
        TrophyFusion(id: "electrum", pairKey: canonicalKey("margarita", "grog"), drinkName: "NEBULA SWIZZLE", elementName: "ELECTRUM ALLOY (Ag·Au)", quip: "Ancient bullion. Modern laser problem.", isSecretRecipe: true),
        TrophyFusion(id: "doublerye", pairKey: canonicalKey("manhattan", "oldfashioned"), drinkName: "DOUBLE RYE SHIELD", elementName: "COBALT IRIDIUM (Co·Ir)", quip: "Armor-piercing class. Shield included.", isSecretRecipe: true),
        TrophyFusion(id: "kirroyale", pairKey: canonicalKey("cosmo", "supernova"), drinkName: "GALACTIC KIR ROYALE", elementName: "PLATINUM UNOBTAINIUM (Pt·Ub)", quip: "Earth accountants and aliens both fainted.", isSecretRecipe: true),
        TrophyFusion(id: "bellini", pairKey: canonicalKey("champagne", "cosmo"), drinkName: "STARLIGHT BELLINI", elementName: "TITANIUM PLATINUM (Ti·Pt)", quip: "2x chains. +25% score. Very fancy.", isSecretRecipe: true),
        TrophyFusion(id: "boulevardier", pairKey: canonicalKey("manhattan", "negroni"), drinkName: "BOULEVARDIER ZERO", elementName: "COBALT URANIUM (Co·U)", quip: "Bosses move slower and hurt faster.", isSecretRecipe: true),
        TrophyFusion(id: "tikirocks", pairKey: canonicalKey("oldfashioned", "maitai"), drinkName: "TIKI ON THE ROCKS", elementName: "IRIDIUM PLUTONIUM (Ir·Pu)", quip: "Twin lasers behind a meteor shield.", isSecretRecipe: true),
        TrophyFusion(id: "darkstormy", pairKey: canonicalKey("grog", "espressomartini"), drinkName: "DARK & STORMY SHOT", elementName: "GOLD NEUTRONIUM (Au·Nt)", quip: "Caffeinated pirate magnetism.", isSecretRecipe: true),
        TrophyFusion(id: "cadillac", pairKey: canonicalKey("margarita", "cosmo"), drinkName: "NEON CADILLAC", elementName: "SILVER PLATINUM (Ag·Pt)", quip: "2-kill Overdrives that refuse to end.", isSecretRecipe: true),
        TrophyFusion(id: "midnightsn", pairKey: canonicalKey("espressomartini", "supernova"), drinkName: "MIDNIGHT SUPERNOVA", elementName: "NEUTRON UNOBTAINIUM (Nt·Ub)", quip: "Peak caffeine. Peak physics.", isSecretRecipe: true),
    ]

    public static func resolve(primary: SpaceCocktail?, secondary: SpaceCocktail?) -> TrophyFusion? {
        guard let a = primary, let b = secondary, a.id != b.id else { return nil }
        let key = canonicalKey(a.id, b.id)
        if let found = secretRecipes.first(where: { $0.pairKey == key }) {
            return found
        }
        return TrophyFusion(
            id: "custom_\(key)",
            pairKey: key,
            drinkName: "HOUSE MIX: \(a.shortName) + \(b.shortName)",
            elementName: "ALLOY: \(a.spaceUnit.symbol)·\(b.spaceUnit.symbol)",
            quip: "Experimental blend. Both flight perks active.",
            isSecretRecipe: false
        )
    }
}

// MARK: - Run Mode, Dare Seed Codes & Daily Planet Defense

public enum RunMode: String, Sendable, Equatable {
    case endless
    case daily
    case blitz
    case dare

    public var label: String {
        switch self {
        case .endless: return "ENDLESS"
        case .daily: return "DAILY SEED"
        case .blitz: return "60S BLITZ"
        case .dare: return "DARE SEED"
        }
    }
}

public struct DareSeedHelper: Sendable {
    private static let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")

    public static func randomCode() -> String {
        let chars = (0..<4).map { _ in alphabet.randomElement() ?? "X" }
        return "PEW-\(String(chars))"
    }

    public static func normalize(_ raw: String) -> String {
        let cleaned = raw.uppercased().filter { alphabet.contains($0) }
        let suffix = cleaned.hasPrefix("PEW") && cleaned.count >= 7
            ? String(cleaned.dropFirst(3).prefix(4))
            : String(cleaned.prefix(4))
        guard suffix.count == 4 else { return randomCode() }
        return "PEW-\(suffix)"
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

    public static func seedValue(for key: String) -> UInt32 {
        var h: UInt32 = 2166136261
        for b in key.utf8 {
            h ^= UInt32(b)
            h = h &* 16777619
        }
        return h == 0 ? 0x9E3779B9 : h
    }
}

/// Deterministic 32-bit Mulberry32 generator bit-for-bit identical to Web/Android JS
/// so cross-platform Dare Seeds (PEW-XXXX) and Daily Seeds generate the exact same runs!
public struct SeededGenerator: Sendable {
    private var state: UInt32

    public init(seed: UInt32) {
        self.state = seed == 0 ? 0x9E3779B9 : seed
    }

    public mutating func nextUInt32() -> UInt32 {
        state = state &+ 0x6D2B79F5
        var t = (state ^ (state >> 15)) &* (state | 1)
        t ^= t &+ ((t ^ (t >> 7)) &* (t | 61))
        return t ^ (t >> 14)
    }

    public mutating func nextUnit() -> Double {
        Double(nextUInt32()) / 4294967296.0
    }

    public mutating func nextRange(_ range: ClosedRange<Double>) -> Double {
        range.lowerBound + nextUnit() * (range.upperBound - range.lowerBound)
    }

    public mutating func nextInt(in range: ClosedRange<Int>) -> Int {
        let span = UInt32(max(1, range.upperBound - range.lowerBound + 1))
        return range.lowerBound + Int(nextUInt32() % span)
    }
}

// MARK: - Live Earth Approval Headlines

public struct EarthApprovalHelper: Sendable {
    public static func gameOverHeadline(wave: Int, approval: Int, mode: RunMode, system: TrophySystem) -> String {
        if mode == .blitz {
            return approval >= 90
                ? "60-SEC BLITZ COMPLETE. COFFEE STILL HOT."
                : "BLITZ OVER. EARTH APPRECIATES THE HUSTLE."
        }
        if wave <= 1 {
            return "ALIENS CONFUSED. THEY BARELY UNPACKED."
        }
        if approval >= 98 {
            return "EARTH BUILT YOU TWO STATUES. NO NOTES."
        }
        if wave >= 10 {
            return system == .elements
                ? "PILOT MINED SPACE ORE MID-INVASION. MARKETS UP."
                : "PILOT STOPPED FOR DRINKS MID-INVASION. APPROVAL UP."
        }
        if approval >= 80 {
            return "CONGRESS CANCELLED PANIC MEETING. GOOD JOB."
        }
        if approval < 55 {
            return "COMMITTEE FORMED TO REVIEW YOUR AIM."
        }
        return "PLANET STILL SPINNING. MODEST APPLAUSE."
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
            "NEW LED CHANNEL DETECTED: \(channel.displayName).",
            "EARTH SAYS HI. ALSO PLEASE HURRY.",
            "RADAR LOOKS BUSY. YOU GOT THIS.",
            "NO PRESSURE. ONLY 8 BILLION FANS.",
            "TIP: 3 SAME-COLOR KILLS = OVERDRIVE.",
        ]
        let text = lines[(max(1, wave) - 1) % lines.count]
        return RadioTransmission(sender: "CONTROL", text: text, accent: channel)
    }

    public static func earthNewsLine(_ headline: String, accent: LEDChannel = .green) -> RadioTransmission {
        RadioTransmission(sender: "EARTH NEWS", text: headline, accent: accent)
    }

    public static func bossLine(wave: Int, channel: LEDChannel, archetype: BossArchetype = .dreadnought, system: TrophySystem = .drinks) -> RadioTransmission {
        let text: String
        switch archetype {
        case .dreadnought:
            text = "DREADNOUGHT INCOMING. WATCH THE TWIN TURRETS."
        case .prismSerpent:
            text = "PRISM SERPENT DETECTED. RICOCHETS INCOMING."
        case .hiveCarrier:
            text = "HIVE CARRIER ONLINE. CLEAR THOSE ESCORT DRONES."
        case .solarReactor:
            text = "SOLAR REACTOR! DODGE THE VERTICAL CORE BEAM."
        case .apexMonolith:
            text = system == .elements
                ? "APEX MONOLITH. SHIFTING LEDS. MINE THAT ELEMENT."
                : "APEX MONOLITH. SHIFTING LEDS. EARN THAT DRINK."
        }
        return RadioTransmission(
            sender: "CONTROL",
            text: text,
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

    public static func cocktailLine(_ cocktail: SpaceCocktail, completedWave: Int = 10, prestige: Bool, system: TrophySystem = .drinks) -> RadioTransmission {
        let label = cocktail.tieredShortName(forWave: completedWave, system: system)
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

    public static func dareLine(code: String) -> RadioTransmission {
        RadioTransmission(sender: "CONTROL", text: "DARE SEED \(code). BEAT THEIR SCORE.", accent: .amber)
    }

    public static func blitzLine() -> RadioTransmission {
        RadioTransmission(sender: "CONTROL", text: "60S COFFEE BLITZ! 2X STAR DUST LIVE.", accent: .solar)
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
    public let earthApproval: Int
    public let earthHeadline: String
    public let dareCode: String
    public let fusionName: String?
    public let difficulty: DifficultyMode
    public let grazes: Int
    public let mods: [RunMod]

    public init(
        dateLabel: String,
        mode: RunMode,
        wave: Int,
        score: Int,
        bestScore: Int,
        bestOverdriveCount: Int,
        starDustEarned: Int,
        drinksEarnedThisRun: [SpaceCocktail],
        equippedCocktail: SpaceCocktail?,
        shipSkin: ShipSkin,
        trophySystem: TrophySystem,
        earthApproval: Int = 78,
        earthHeadline: String = "PLANET STILL SPINNING.",
        dareCode: String = "PEW-0000",
        fusionName: String? = nil,
        difficulty: DifficultyMode = .sober,
        grazes: Int = 0,
        mods: [RunMod] = []
    ) {
        self.dateLabel = dateLabel
        self.mode = mode
        self.wave = wave
        self.score = score
        self.bestScore = bestScore
        self.bestOverdriveCount = bestOverdriveCount
        self.starDustEarned = starDustEarned
        self.drinksEarnedThisRun = drinksEarnedThisRun
        self.equippedCocktail = equippedCocktail
        self.shipSkin = shipSkin
        self.trophySystem = trophySystem
        self.earthApproval = earthApproval
        self.earthHeadline = earthHeadline
        self.dareCode = dareCode
        self.fusionName = fusionName
        self.difficulty = difficulty
        self.grazes = grazes
        self.mods = mods
    }

    public var highestEarnedDrink: SpaceCocktail? {
        drinksEarnedThisRun.max(by: { $0.milestone < $1.milestone })
    }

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
        let modsText = mods.isEmpty
            ? "NONE"
            : mods.map { $0.shortTag }.joined(separator: ", ")
        let perkText = fusionName
            ?? equippedCocktail?.displayShortName(for: trophySystem)
            ?? (trophySystem == .elements ? "RAW HULL" : "SOBER FLIGHT")
        let trophyRowLabel = trophySystem == .elements ? "SPACE UNITS " : "DRINKS      "
        return """
        ================================
          PEW PEW SPACE SHOOT SHOOT
            BAR TAB RECEIPT · \(dateLabel)
        ================================
        MODE        : \(mode.label) (\(difficulty.displayName))
        DARE CODE   : \(dareCode)
        SHIP        : \(shipSkin.name)
        PRE-FLIGHT  : \(perkText)
        --------------------------------
        WAVE REACHED: LV \(String(format: "%02d", wave))
        FINAL SCORE : \(score)
        BEST SCORE  : \(bestScore)
        OVERDRIVES  : \(bestOverdriveCount)
        GRAZES      : \(grazes)
        ACTIVE MODS : \(modsText)
        STAR DUST   : +\(starDustEarned)
        \(trophyRowLabel): \(trophiesText)
        EARTH APPRV : \(earthApproval)%
        --------------------------------
        EARTH NEWS  : "\(earthHeadline)"
        PILOT RANK  : \(pilotRank)
        ================================
        BEAT MY RUN: https://nicweirick.github.io/pew-pew-space-shoot-shoot/?seed=\(dareCode)
        """
    }
}
