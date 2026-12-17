import SwiftUI

/// Collectible dot-matrix Space Cocktails unlocked every 10 levels cleared in Endless Mode.
/// Sprite legend: '1' = white glass, 'L' = primary LED liquid, 'R' = accent garnish.
public struct SpaceCocktail: Identifiable, Hashable, Sendable {
    public let id: String
    public let milestone: Int
    public let name: String
    public let shortName: String
    public let tagline: String
    public let liquidColor: Color
    public let garnishColor: Color
    public let sprite: [String]

    public static let menu: [SpaceCocktail] = [
        SpaceCocktail(
            id: "margarita",
            milestone: 10,
            name: "SPACE MARGARITA",
            shortName: "MARGARITA",
            tagline: "SALTED NEBULA RIM",
            liquidColor: LEDChannel.green.color,
            garnishColor: .white,
            sprite: [
                "00000000LL0",
                "11111111111",
                "01LLLLLLL10",
                "001LLLLL100",
                "0001LLL1000",
                "00001110000",
                "00000100000",
                "00000100000",
                "00000100000",
                "00111111100",
            ]
        ),
        SpaceCocktail(
            id: "grog",
            milestone: 20,
            name: "SPACE GROG",
            shortName: "SPACE GROG",
            tagline: "ZERO-G PIRATE BREW",
            liquidColor: LEDChannel.amber.color,
            garnishColor: LEDChannel.red.color,
            sprite: [
                "00000001000",
                "00111111000",
                "01LLLLLL100",
                "01LLLLLL111",
                "01LL11LL101",
                "01LLLLLL101",
                "01LLLLLL111",
                "01LLLLLL100",
                "01111111100",
                "00000000000",
            ]
        ),
        SpaceCocktail(
            id: "champagne",
            milestone: 30,
            name: "SPACE CHAMPAGNE",
            shortName: "CHAMPAGNE",
            tagline: "STARLIGHT BUBBLES",
            liquidColor: LEDChannel.cyan.color,
            garnishColor: .white,
            sprite: [
                "0000L000000",
                "00010101000",
                "0001LLL1000",
                "0001L1L1000",
                "0001LLL1000",
                "00001L10000",
                "00000100000",
                "00000100000",
                "00000100000",
                "00111111100",
            ]
        ),
        SpaceCocktail(
            id: "manhattan",
            milestone: 40,
            name: "SPACE MANHATTAN",
            shortName: "MANHATTAN",
            tagline: "RED GIANT CHERRY",
            liquidColor: LEDChannel.red.color,
            garnishColor: LEDChannel.amber.color,
            sprite: [
                "00000000100",
                "11111111111",
                "01LLLRLLL10",
                "001LLLLL100",
                "0001LLL1000",
                "00001L10000",
                "00000100000",
                "00000100000",
                "00000100000",
                "00111111100",
            ]
        ),
        SpaceCocktail(
            id: "cosmo",
            milestone: 50,
            name: "SPACE COSMO",
            shortName: "SPACE COSMO",
            tagline: "HYPER MAGENTA TWIST",
            liquidColor: LEDChannel.magenta.color,
            garnishColor: LEDChannel.cyan.color,
            sprite: [
                "000000000RR",
                "11111111111",
                "01LLLLLLL10",
                "001LLLLL100",
                "0001LLL1000",
                "00001L10000",
                "00000100000",
                "00000100000",
                "00000100000",
                "00111111100",
            ]
        ),
        SpaceCocktail(
            id: "oldfashioned",
            milestone: 60,
            name: "SPACE OLD FASHIONED",
            shortName: "OLD FASHND",
            tagline: "COMET ICE ON ROCKS",
            liquidColor: LEDChannel.amber.color,
            garnishColor: LEDChannel.red.color,
            sprite: [
                "00000000000",
                "01000000010",
                "01001110R10",
                "01LL111LL10",
                "01LL111LL10",
                "01LLLLLLL10",
                "01LLLLLLL10",
                "01LLLLLLL10",
                "01111111110",
                "00000000000",
            ]
        ),
        SpaceCocktail(
            id: "negroni",
            milestone: 70,
            name: "SPACE NEGRONI",
            shortName: "NEGRONI",
            tagline: "SOLAR CITRUS TWIST",
            liquidColor: LEDChannel.red.color,
            garnishColor: LEDChannel.amber.color,
            sprite: [
                "0000000RR00",
                "0100000R010",
                "01LL111LL10",
                "01LL111LL10",
                "01LLLLLLL10",
                "01LLLLLLL10",
                "01LLLLLLL10",
                "01LLLLLLL10",
                "01111111110",
                "00000000000",
            ]
        ),
        SpaceCocktail(
            id: "maitai",
            milestone: 80,
            name: "SPACE MAI TAI",
            shortName: "MAI TAI",
            tagline: "ORBITAL TIKI PARASOL",
            liquidColor: LEDChannel.green.color,
            garnishColor: LEDChannel.amber.color,
            sprite: [
                "00000RRRR00",
                "000000R1000",
                "00111111100",
                "01LLLLLLL10",
                "01LLLLLLL10",
                "001LLLLL100",
                "001LLLLL100",
                "0001LLL1000",
                "00001110000",
                "00111111100",
            ]
        ),
        SpaceCocktail(
            id: "espressomartini",
            milestone: 90,
            name: "SPACE ESPRESSO MARTINI",
            shortName: "ESPRESSO",
            tagline: "DARK MATTER ROAST",
            liquidColor: LEDChannel.amber.color,
            garnishColor: .white,
            sprite: [
                "00000000000",
                "111R1R1R111",
                "01LLLLLLL10",
                "001LLLLL100",
                "0001LLL1000",
                "00001L10000",
                "00000100000",
                "00000100000",
                "00000100000",
                "00111111100",
            ]
        ),
        SpaceCocktail(
            id: "supernova",
            milestone: 100,
            name: "SUPERNOVA ROYAL",
            shortName: "SUPERNOVA",
            tagline: "LEVEL 100 GRAND CHALICE",
            liquidColor: LEDChannel.magenta.color,
            garnishColor: LEDChannel.cyan.color,
            sprite: [
                "00000R00000",
                "00R0RRR0R00",
                "01111111110",
                "01LLLRLLL10",
                "001LLLLL100",
                "0001LLL1000",
                "00001R10000",
                "00000100000",
                "00011111000",
                "01111111110",
            ]
        ),
    ]

    /// Short tactical buff label displayed when equipping this trophy in the Space Bar or Element Vault.
    public var perkTitle: String {
        switch id {
        case "margarita": return "OVERDRIVE +2.5S"
        case "grog": return "POWERUP MAGNET"
        case "champagne": return "SCORE +25%"
        case "manhattan": return "BOSS BREAKER +35%"
        case "cosmo": return "2X COLOR CHAIN"
        case "oldfashioned": return "OLED SHIELD"
        case "negroni": return "CRYO SLOW SHOTS"
        case "maitai": return "TWIN LASER START"
        case "espressomartini": return "TURBO THRUST +20%"
        case "supernova": return "ROYAL OVERDRIVE"
        default: return "COSMIC BOOST"
        }
    }

    /// Detailed description of how the trophy modifies a run (and scales with Prestige Pours / Purity).
    public var perkDetail: String {
        switch id {
        case "margarita": return "Color-Chain Overdrive lasts longer (+0.5s per extra tier)."
        case "grog": return "Drops magnetize to your ship + higher Heart & Twin odds."
        case "champagne": return "Bubbly +25% score multiplier (+5% per extra tier)."
        case "manhattan": return "Bonus damage against Sector Bosses & Armored Amber foes."
        case "cosmo": return "Only 2 same-color kills needed to trigger LED Overdrive."
        case "oldfashioned": return "Start with a rechargeable 1-hit OLED Shield (every 2 waves)."
        case "negroni": return "Your shots chill enemies, slowing their march & dive."
        case "maitai": return "Start every wave with 8 seconds of Twin Laser active."
        case "espressomartini": return "+20% fire rate & snappier ship thruster response."
        case "supernova": return "Begin every wave already charged in a random LED Overdrive."
        default: return "Enhances your flight systems."
        }
    }

    /// Paired Space Unit (Periodic Table & Beyond) for this LV 10–100 milestone slot.
    public var spaceUnit: SpaceUnitInfo {
        SpaceUnitInfo.byTierID[id] ?? SpaceUnitInfo.silver
    }

    public func displayName(for system: TrophySystem) -> String {
        system == .elements ? spaceUnit.name : name
    }

    public func displayShortName(for system: TrophySystem) -> String {
        system == .elements ? spaceUnit.shortName : shortName
    }

    public func displayTagline(for system: TrophySystem) -> String {
        system == .elements ? spaceUnit.tagline : tagline
    }

    public func displaySprite(for system: TrophySystem) -> [String] {
        system == .elements ? spaceUnit.sprite : sprite
    }

    /// Deadpan dry-humor encouragement shown on the LV 10–100 milestone celebration screen.
    public var drinkEncouragement: String {
        switch id {
        case "margarita":
            return "Well done. Drink up, lick the rim, and get back out there to pew pew shoot shoot."
        case "grog":
            return "Ahoy, pilot. Zero-G pirates do not sleep. Chug it and go zap something."
        case "champagne":
            return "Fancy. Pop the cork, dodge the debris, and keep saving the planet."
        case "manhattan":
            return "Classy work. Eat the cherry, straighten your helmet, back to the grid."
        case "cosmo":
            return "Halfway to 100. Very glamorous. Now go vaporize more polygons."
        case "oldfashioned":
            return "Stirred, not shaken by alien lasers. Sip slowly, shoot quickly."
        case "negroni":
            return "Bitter, bold, slightly dangerous. Just like Wave 71. Good luck."
        case "maitai":
            return "Tiny umbrella deployed. Enjoy the breeze, then back to space chaos."
        case "espressomartini":
            return "Caffeinated and questionably responsible. 10 waves left to legend."
        case "supernova":
            return "Level 100. Earth built you a statue. Refill the glass and keep going."
        default:
            return "Well done. Take a sip and get back out there to pew pew shoot shoot."
        }
    }

    public func displayEncouragement(for system: TrophySystem) -> String {
        system == .elements ? spaceUnit.encouragement : drinkEncouragement
    }

    /// Returns the trophy unlocked at a multiple-of-10 wave.
    /// Levels 10–100 award 10 unique trophies; Level 110+ awards endless prestige pours / pure isotopes.
    public static func forCompletedWave(_ completedWave: Int) -> SpaceCocktail {
        let tierIndex = max(0, (completedWave / 10) - 1)
        return menu[tierIndex % menu.count]
    }

    public static func byID(_ id: String?) -> SpaceCocktail? {
        guard let id else { return nil }
        return menu.first { $0.id == id }
    }

    /// True once the player passes Level 100 and enters endless prestige tiers (LV 110+).
    public static func isPrestigePour(completedWave: Int) -> Bool {
        completedWave > menu.count * 10
    }
}

/// Player-selectable trophy theme: Space Drinks (Space Bar) vs Space Units (Periodic Table & Beyond).
/// Earned progress across LV 10–100 is shared seamlessly when toggling between themes.
public enum TrophySystem: String, CaseIterable, Identifiable, Sendable {
    case drinks
    case elements

    public var id: String { rawValue }

    public var displayName: String {
        self == .elements ? "SPACE UNITS" : "SPACE DRINKS"
    }

    public var cabinetTitle: String {
        self == .elements ? "ELEMENT VAULT" : "SPACE BAR"
    }

    public var compactBadge: String {
        self == .elements ? "VAULT" : "BAR"
    }

    public var hangarSheetTitle: String {
        self == .elements ? "VAULT & HANGAR" : "BAR & HANGAR"
    }

    public var briefingLine: String {
        self == .elements ? "UNITS EVERY 10 LVLS." : "DRINKS EVERY 10 LVLS."
    }

    public var titleHint: String {
        self == .elements ? "ELEMENT EVERY 10 LVLS" : "COCKTAIL EVERY 10 LVLS"
    }

    public var preFlightLabel: String {
        self == .elements ? "PRE-FLIGHT UNIT" : "PRE-FLIGHT DRINK"
    }

    public var earnedVerb: String {
        self == .elements ? "MINED" : "SERVED"
    }

    public var singularNoun: String {
        self == .elements ? "UNIT" : "DRINK"
    }

    public var pluralNoun: String {
        self == .elements ? "UNITS" : "DRINKS"
    }

    public var radioSender: String {
        self == .elements ? "LAB" : "BARTENDER"
    }

    public func celebrationHeader(prestige: Bool) -> String {
        if self == .elements {
            return prestige ? "PURE ISOTOPE!" : "MINED!"
        }
        return prestige ? "PRESTIGE POUR!" : "CHEERS!"
    }
}

/// Periodic Table & Beyond cosmic elements mapped 1-to-1 with the 10 LV 10–100 trophy tiers.
public struct SpaceUnitInfo: Hashable, Sendable {
    public let symbol: String
    public let atomicNumber: String
    public let name: String
    public let shortName: String
    public let tagline: String
    public let encouragement: String
    public let sprite: [String]

    public var badge: String { "\(symbol) · \(atomicNumber)" }

    public static let silver = SpaceUnitInfo(
        symbol: "Ag",
        atomicNumber: "47",
        name: "SPACE SILVER (Ag)",
        shortName: "SILVER",
        tagline: "AG-47 ORBITAL BULLION",
        encouragement: "Well done. Pocket the silver, polish the hull, and get back to pew pew shoot shoot.",
        sprite: [
            "00000000000",
            "00011111000",
            "001LLLLL100",
            "01111111110",
            "01LLRLLLL10",
            "11111111111",
            "1LLLLLLLLL1",
            "1LLRRRRLLL1",
            "11111111111",
            "00000000000",
        ]
    )

    public static let byTierID: [String: SpaceUnitInfo] = [
        "margarita": silver,
        "grog": SpaceUnitInfo(
            symbol: "Au",
            atomicNumber: "79",
            name: "SPACE GOLD (Au)",
            shortName: "GOLD",
            tagline: "AU-79 24K ASTEROID BAR",
            encouragement: "24K asteroid gold. Do not spend it all in one galaxy. Back to work.",
            sprite: [
                "00000R00000",
                "00011111000",
                "001LLLLL100",
                "011LLLLL110",
                "01LL111LL10",
                "11LLLLLLL11",
                "1LLLLRLLLL1",
                "1LLLLLLLLL1",
                "11111111111",
                "00000000000",
            ]
        ),
        "champagne": SpaceUnitInfo(
            symbol: "Ti",
            atomicNumber: "22",
            name: "TITANIUM (Ti)",
            shortName: "TITANIUM",
            tagline: "TI-22 ZERO-G HULL ALLOY",
            encouragement: "Aerospace grade. Shiny, lightweight, alien-proof. Mostly. Go fly.",
            sprite: [
                "00000100000",
                "00011L11000",
                "001LLRLL100",
                "01LL1L1LL10",
                "01LLLLLLL10",
                "01LLLLLLL10",
                "01LL1L1LL10",
                "001LLLLL100",
                "00011L11000",
                "00000100000",
            ]
        ),
        "manhattan": SpaceUnitInfo(
            symbol: "Co",
            atomicNumber: "27",
            name: "COBALT (Co)",
            shortName: "COBALT",
            tagline: "CO-27 RED GIANT SHARD",
            encouragement: "Pure cobalt shard. Handle with gloves and return to laser duty.",
            sprite: [
                "00000100000",
                "00001L10000",
                "0001LRL1000",
                "001LLLLL100",
                "01LLLRLLL10",
                "01LLLLLLL10",
                "001LLLLL100",
                "0001LLL1000",
                "00001L10000",
                "00000100000",
            ]
        ),
        "cosmo": SpaceUnitInfo(
            symbol: "Pt",
            atomicNumber: "78",
            name: "PLATINUM (Pt)",
            shortName: "PLATINUM",
            tagline: "PT-78 GRID CATALYST",
            encouragement: "Level 50 platinum. Earth accountants are weeping tears of joy.",
            sprite: [
                "00001110000",
                "0001LRL1000",
                "001LLLLL100",
                "01LLR1RLL10",
                "11LL1L1LL11",
                "01LLR1RLL10",
                "001LLLLL100",
                "0001LRL1000",
                "00001110000",
                "00000000000",
            ]
        ),
        "oldfashioned": SpaceUnitInfo(
            symbol: "Ir",
            atomicNumber: "77",
            name: "IRIDIUM (Ir)",
            shortName: "IRIDIUM",
            tagline: "IR-77 METEOR SHIELD CORE",
            encouragement: "Meteor-grade iridium. Dinosaurs hated it, you will love it. Carry on.",
            sprite: [
                "00111111100",
                "01LLLLLLL10",
                "11L11111L11",
                "1LL1RRR1LL1",
                "1LL1R1R1LL1",
                "1LL1RRR1LL1",
                "11L11111L11",
                "01LLLLLLL10",
                "00111111100",
                "00000000000",
            ]
        ),
        "negroni": SpaceUnitInfo(
            symbol: "U",
            atomicNumber: "92",
            name: "URANIUM (U-235)",
            shortName: "URANIUM",
            tagline: "U-92 GLOWING FUEL ROD",
            encouragement: "Nicely mined. It is glowing green, which probably means it works. Go zap.",
            sprite: [
                "00011111000",
                "001RRRRR100",
                "001LLLLL100",
                "001L111L100",
                "001LLLLL100",
                "001L111L100",
                "001LLLLL100",
                "001RRRRR100",
                "00011111000",
                "00000000000",
            ]
        ),
        "maitai": SpaceUnitInfo(
            symbol: "Pu",
            atomicNumber: "94",
            name: "PLUTONIUM (Pu)",
            shortName: "PLUTONIUM",
            tagline: "PU-94 ATOMIC ORBITAL",
            encouragement: "Heavy actinide acquired. Great for reactors, terrible for carry-on luggage.",
            sprite: [
                "00011011000",
                "00100100100",
                "0100LLL0010",
                "100LLRLL001",
                "100LR1RL001",
                "100LLRLL001",
                "0100LLL0010",
                "00100100100",
                "00011011000",
                "00000000000",
            ]
        ),
        "espressomartini": SpaceUnitInfo(
            symbol: "Nt",
            atomicNumber: "126",
            name: "NEUTRONIUM (Nt)",
            shortName: "NEUTRONIUM",
            tagline: "BEYOND TABLE · STAR CORE",
            encouragement: "Off the periodic table. Weighs a billion tons. Please do not drop it.",
            sprite: [
                "00000R00000",
                "00101L10100",
                "0101LLL1010",
                "001LLRLL100",
                "01LLR1RLL10",
                "001LLRLL100",
                "0101LLL1010",
                "00101L10100",
                "00000R00000",
                "00000000000",
            ]
        ),
        "supernova": SpaceUnitInfo(
            symbol: "Ub",
            atomicNumber: "∞",
            name: "UNOBTAINIUM (Ub)",
            shortName: "UNOBTAINIUM",
            tagline: "BEYOND TABLE · LV100 CORE",
            encouragement: "Level 100 unobtainium. Scientists said it was fake. Prove them wrong more.",
            sprite: [
                "00000R00000",
                "00111111100",
                "0100LLL0010",
                "100LLRLL001",
                "1RLLR1RLLR1",
                "100LLRLL001",
                "0100LLL0010",
                "00111111100",
                "00000R00000",
                "00000000000",
            ]
        ),
    ]
}
