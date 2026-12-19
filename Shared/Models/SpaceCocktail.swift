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
        case "maitai": return "Start runs & waves at persistent Twin Laser (Tier 2+)."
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

    /// Full catalog entry for unique Level 110–1000 milestone rewards (90 entries paired with 10 base Lv 10–100 = 100 unique rewards).
    public struct MilestoneRewardEntry: Hashable, Sendable {
        public let spriteID: String
        public let hexColor: String
        public let drinkName: String
        public let drinkShort: String
        public let drinkTagline: String
        public let drinkToast: String
        public let unitBadge: String
        public let unitName: String
        public let unitShort: String
        public let unitTagline: String
        public let unitToast: String

        public var color: Color {
            let cleaned = hexColor.hasPrefix("#") ? String(hexColor.dropFirst()) : hexColor
            let value = UInt64(cleaned, radix: 16) ?? 0xFFFFFF
            let r = Double((value >> 16) & 0xFF) / 255.0
            let g = Double((value >> 8) & 0xFF) / 255.0
            let b = Double(value & 0xFF) / 255.0
            return Color(.displayP3, red: r, green: g, blue: b, opacity: 1.0)
        }
    }

    /// 90 unique Space Drinks & 90 unique Periodic Table / Cosmic Space Units across Levels 110–1000.
    public static let milestoneCatalog1000: [Int: MilestoneRewardEntry] = [
        110: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#2EE6A6", drinkName: "SPACE MOJITO", drinkShort: "MOJITO", drinkTagline: "MINT · LIME · RUM", drinkToast: "Fresh muddled mint and white rum in zero-G. Stay cool and keep zapping.", unitBadge: "H · 1", unitName: "HYDROGEN", unitShort: "HYDROGEN", unitTagline: "ELEMENT 1 · STAR FUEL", unitToast: "Element number one. Literally what stars are made of. Burn bright, pilot."),
        120: MilestoneRewardEntry(spriteID: "margarita", hexColor: "#39FF14", drinkName: "SPACE DAIQUIRI", drinkShort: "DAIQUIRI", drinkTagline: "RUM · LIME · CRISP", drinkToast: "Classic shaken rum and lime. Simple, razor-sharp, zero filler. Back to work.", unitBadge: "He · 2", unitName: "HELIUM", unitShort: "HELIUM", unitTagline: "ELEMENT 2 · NOBLE GAS", unitToast: "Inert noble gas acquired. Your radio voice is now two octaves higher."),
        130: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#FF2E88", drinkName: "SPACE PALOMA", drinkShort: "PALOMA", drinkTagline: "GRAPEFRUIT · TEQUILA", drinkToast: "Sparkling pink grapefruit and crisp blanco tequila. Refreshing enough to dodge lasers.", unitBadge: "Li · 3", unitName: "LITHIUM", unitShort: "LITHIUM", unitTagline: "ELEMENT 3 · CELL CORE", unitToast: "High-energy lithium cell secured. Your ship battery is now at 400 percent."),
        140: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#FFB000", drinkName: "WHISKEY SOUR", drinkShort: "WHISKEY SOUR", drinkTagline: "BOURBON · LEMON · FOAM", drinkToast: "Silky foam cap over bold bourbon and lemon. Sweet, tart, and merciless.", unitBadge: "Be · 4", unitName: "BERYLLIUM", unitShort: "BERYLLIUM", unitTagline: "ELEMENT 4 · MIRROR ALLOY", unitToast: "Space-telescope mirror metal. Shiny enough to blind an entire alien fleet."),
        150: MilestoneRewardEntry(spriteID: "grog", hexColor: "#FF5E1A", drinkName: "MOSCOW MULE", drinkShort: "MOSCOW MULE", drinkTagline: "COPPER MUG · GINGER", drinkToast: "Ice-cold copper mug packed with spicy ginger beer and lime. Kick like a mule.", unitBadge: "B · 5", unitName: "BORON", unitShort: "BORON", unitTagline: "ELEMENT 5 · HEAT SHIELD", unitToast: "Borosilicate heat-shield grade. Re-entry is now basically a warm breeze."),
        160: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#00D8FF", drinkName: "GIN AND TONIC", drinkShort: "GIN TONIC", drinkTagline: "BOTANICAL · QUININE", drinkToast: "Crisp gin, bitter tonic, and a wedge of lime. Clean, classic, zero nonsense.", unitBadge: "C · 6", unitName: "CARBON", unitShort: "CARBON", unitTagline: "ELEMENT 6 · DIAMOND GRID", unitToast: "Pure orbital diamond lattice. Hard enough to slice through boss armor."),
        170: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#FF5E1A", drinkName: "APEROL SPRITZ", drinkShort: "APEROL SPRITZ", drinkTagline: "PROSECCO · BITTER ORANGE", drinkToast: "Bright orange bubbles at orbital sunset. Effortlessly chic while saving Earth.", unitBadge: "N · 7", unitName: "NITROGEN", unitShort: "NITROGEN", unitTagline: "ELEMENT 7 · CRYO COOLANT", unitToast: "Liquid nitrogen coolant online. Your laser barrels will never overheat."),
        180: MilestoneRewardEntry(spriteID: "champagne", hexColor: "#EEFF00", drinkName: "FRENCH 75", drinkShort: "FRENCH 75", drinkTagline: "GIN · LEMON · BUBBLES", drinkToast: "Named after a field cannon, topped with dry champagne. Hits just like your lasers.", unitBadge: "O · 8", unitName: "OXYGEN", unitShort: "OXYGEN", unitTagline: "ELEMENT 8 · LIFE SUPPORT", unitToast: "Fresh breathable oxygen secured. Earth appreciates you keeping the lights on."),
        190: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#FFE066", drinkName: "PINA COLADA", drinkShort: "PINA COLADA", drinkTagline: "PINEAPPLE · COCONUT", drinkToast: "Blended pineapple, coconut cream, and rum. Getting caught in meteor rain never felt better.", unitBadge: "F · 9", unitName: "FLUORINE", unitShort: "FLUORINE", unitTagline: "ELEMENT 9 · HYPER REACTIVE", unitToast: "Most reactive element on the table. Do not sneeze near the containment pod."),
        200: MilestoneRewardEntry(spriteID: "grog", hexColor: "#FFB000", drinkName: "DARK N STORMY", drinkShort: "DARK N STORMY", drinkTagline: "DARK RUM · GINGER BEER", drinkToast: "Stormy dark rum floating over fiery ginger beer. Built for Level 200 turbulence.", unitBadge: "Ne · 10", unitName: "NEON", unitShort: "NEON", unitTagline: "ELEMENT 10 · ARCADE GLOW", unitToast: "Pure electric arcade neon. Your cockpit now looks like 1984 in outer space."),
        210: MilestoneRewardEntry(spriteID: "grog", hexColor: "#2EE6A6", drinkName: "MINT JULEP", drinkShort: "MINT JULEP", drinkTagline: "BOURBON · CRUSHED ICE", drinkToast: "Frosty silver cup packed with bourbon and slapped mint. Derby day in deep space.", unitBadge: "Na · 11", unitName: "SODIUM", unitShort: "SODIUM", unitTagline: "ELEMENT 11 · SOLAR FLARE", unitToast: "Bright yellow sodium flare. Keep it away from space water, trust the lab."),
        220: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#E51923", drinkName: "SPACE SAZERAC", drinkShort: "SAZERAC", drinkTagline: "RYE · ABSINTHE RINSE", drinkToast: "Absinthe-rinsed glass, rye whiskey, and Peychauds bitters. New Orleans meets orbit.", unitBadge: "Mg · 12", unitName: "MAGNESIUM", unitShort: "MAGNESIUM", unitTagline: "ELEMENT 12 · FLASH METAL", unitToast: "Blinding white magnesium flash. Great for fireworks, terrible for alien night vision."),
        230: MilestoneRewardEntry(spriteID: "negroni", hexColor: "#E51923", drinkName: "BOULEVARDIER", drinkShort: "BOULEVARDIER", drinkTagline: "BOURBON · CAMPARI", drinkToast: "Stirred bourbon, Campari, and sweet vermouth. Like a Negroni wearing a leather jacket.", unitBadge: "Al · 13", unitName: "ALUMINUM", unitShort: "ALUMINUM", unitTagline: "ELEMENT 13 · LIGHT HULL", unitToast: "Featherweight aerospace aluminum. Faster turns, sharper dodges, zero drag."),
        240: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#FF5E1A", drinkName: "PAPER PLANE", drinkShort: "PAPER PLANE", drinkTagline: "BOURBON · APEROL · AMARO", drinkToast: "Equal parts bourbon, Aperol, Amaro, and lemon. Aerodynamic perfection in a coupe.", unitBadge: "Si · 14", unitName: "SILICON", unitShort: "SILICON", unitTagline: "ELEMENT 14 · SYNTH CHIP", unitToast: "Pure crystalline silicon wafer. Your targeting computer just got an upgrade."),
        250: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#7C5CFF", drinkName: "SPACE AVIATION", drinkShort: "AVIATION", drinkTagline: "GIN · MARASCHINO · VIOLET", drinkToast: "Sky-violet gin classic built for high-altitude aces. Level 250 looks good on you.", unitBadge: "P · 15", unitName: "PHOSPHORUS", unitShort: "PHOSPHORUS", unitTagline: "ELEMENT 15 · CRT GLOW", unitToast: "Luminescent phosphorus sample. Literally why old-school arcade monitors glowed."),
        260: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#39FF14", drinkName: "THE LAST WORD", drinkShort: "LAST WORD", drinkTagline: "GIN · GREEN CHARTREUSE", drinkToast: "Herbal green Chartreuse, gin, lime, and maraschino. You always get the last shot.", unitBadge: "S · 16", unitName: "SULFUR", unitShort: "SULFUR", unitTagline: "ELEMENT 16 · VOLCANIC", unitToast: "Volcanic sulfur crystal from Io. Smells questionable, blasts aliens brilliantly."),
        270: MilestoneRewardEntry(spriteID: "margarita", hexColor: "#FFB000", drinkName: "SPACE SIDECAR", drinkShort: "SIDECAR", drinkTagline: "COGNAC · ORANGE · LEMON", drinkToast: "Crisp cognac, orange liqueur, and lemon with a sugar rim. Vintage speedster energy.", unitBadge: "Cl · 17", unitName: "CHLORINE", unitShort: "CHLORINE", unitTagline: "ELEMENT 17 · GREEN VAPOR", unitToast: "Emerald halogen canister sealed tight. Pool maintenance on Mars is covered."),
        280: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#EEFF00", drinkName: "PENICILLIN", drinkShort: "PENICILLIN", drinkTagline: "SCOTCH · HONEY · GINGER", drinkToast: "Smoky Islay scotch floated over honey-ginger lemon. Just what space command prescribed.", unitBadge: "Ar · 18", unitName: "ARGON", unitShort: "ARGON", unitTagline: "ELEMENT 18 · SHIELD GAS", unitToast: "Ultra-stable argon gas shield. Keeps your weld seams spotless under fire."),
        290: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#E51923", drinkName: "SPACE ZOMBIE", drinkShort: "ZOMBIE", drinkTagline: "TRIPLE RUM · TIKI FIRE", drinkToast: "Three rums, citrus, and falernum. Limit two per galaxy, pilot.", unitBadge: "K · 19", unitName: "POTASSIUM", unitShort: "POTASSIUM", unitTagline: "ELEMENT 19 · ELECTROLYTE", unitToast: "Space banana energy unlocked. Prevents thumb cramps past Wave 290."),
        300: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#E51923", drinkName: "HURRICANE", drinkShort: "HURRICANE", drinkTagline: "PASSIONFRUIT · DARK RUM", drinkToast: "Level 300 storm in a tall glass. Dark rum, passionfruit, and Category 5 firepower.", unitBadge: "Ca · 20", unitName: "CALCIUM", unitShort: "CALCIUM", unitTagline: "ELEMENT 20 · STRONG BONES", unitToast: "Reinforced calcium matrix. Your ship skeleton can now shrug off asteroids."),
        310: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#FFB000", drinkName: "PAINKILLER", drinkShort: "PAINKILLER", drinkTagline: "RUM · NUTMEG · COCONUT", drinkToast: "Dark rum, pineapple, orange, coconut, and freshly grated nutmeg. Bosses hate it.", unitBadge: "Sc · 21", unitName: "SCANDIUM", unitShort: "SCANDIUM", unitTagline: "ELEMENT 21 · JET ALLOY", unitToast: "Rare scandium-aluminum blend. Fighter-jet wings for a dot-matrix starship."),
        320: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#FF2E88", drinkName: "SINGAPORE SLING", drinkShort: "SINGAPORE SLING", drinkTagline: "GIN · CHERRY · PINEAPPLE", drinkToast: "Tall ruby gin sling loaded with cherry and citrus. Classy chaos at Level 320.", unitBadge: "V · 23", unitName: "VANADIUM", unitShort: "VANADIUM", unitTagline: "ELEMENT 23 · SPRING STEEL", unitToast: "Vanadium tool steel secured. Your cannons recoil like Swiss clockwork."),
        330: MilestoneRewardEntry(spriteID: "manhattan", hexColor: "#00D8FF", drinkName: "SPACE VESPER", drinkShort: "VESPER", drinkTagline: "GIN · VODKA · LILLET", drinkToast: "Gin, vodka, and Lillet with a lemon twist. Shaken icy cold for secret-agent piloting.", unitBadge: "Cr · 24", unitName: "CHROMIUM", unitShort: "CHROMIUM", unitTagline: "ELEMENT 24 · MIRROR CHROME", unitToast: "Mirror-bright chromium plating. Looking aggressively shiny in the asteroid belt."),
        340: MilestoneRewardEntry(spriteID: "manhattan", hexColor: "#39FF14", drinkName: "DIRTY MARTINI", drinkShort: "DIRTY MARTINI", drinkTagline: "GIN · OLIVE BRINE", drinkToast: "Ice-cold gin, dry vermouth, and savory olive brine. Three olives, zero hesitation.", unitBadge: "Mn · 25", unitName: "MANGANESE", unitShort: "MANGANESE", unitTagline: "ELEMENT 25 · ARMOR HARDENER", unitToast: "Impact-hardening manganese alloy. The harder they hit, the tougher you get."),
        350: MilestoneRewardEntry(spriteID: "manhattan", hexColor: "#F5F5F5", drinkName: "SPACE GIBSON", drinkShort: "GIBSON", drinkTagline: "DRY GIN · COCKTAIL ONION", drinkToast: "Crisp dry martini garnished with a pickled pearl onion. Unexpectedly distinguished.", unitBadge: "Fe · 26", unitName: "IRON CORE", unitShort: "IRON", unitTagline: "ELEMENT 26 · PLANET HEART", unitToast: "Solid planetary iron core. Heavy, dependable, and forged in dying stars."),
        360: MilestoneRewardEntry(spriteID: "champagne", hexColor: "#FF8A00", drinkName: "SPACE BELLINI", drinkShort: "BELLINI", drinkTagline: "PEACH PUREE · PROSECCO", drinkToast: "Velvety white peach topped with sparkling prosecco. Brunching above the atmosphere.", unitBadge: "Ni · 28", unitName: "NICKEL", unitShort: "NICKEL", unitTagline: "ELEMENT 28 · METEOR IRON", unitToast: "Meteorite nickel-iron chunk. Straight out of an asteroid you just vaporized."),
        370: MilestoneRewardEntry(spriteID: "champagne", hexColor: "#FFB000", drinkName: "SPACE MIMOSA", drinkShort: "MIMOSA", drinkTagline: "ORANGE JUICE · BUBBLES", drinkToast: "Chilled bubbly and fresh orange juice. Officially makes saving Earth a Sunday brunch.", unitBadge: "Cu · 29", unitName: "COPPER", unitShort: "COPPER", unitTagline: "ELEMENT 29 · SUPER WIRE", unitToast: "High-conductivity copper coils. Your plasma rails charge twice as cleanly."),
        380: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#E51923", drinkName: "BLOODY MARY", drinkShort: "BLOODY MARY", drinkTagline: "TOMATO · SPICE · CELERY", drinkToast: "Spicy tomato, horseradish, and a crisp celery stalk. Basically a full orbital breakfast.", unitBadge: "Zn · 30", unitName: "ZINC", unitShort: "ZINC", unitTagline: "ELEMENT 30 · ANTI-RUST", unitToast: "Galvanized zinc coating applied. Zero space rust guaranteed for 1000 waves."),
        390: MilestoneRewardEntry(spriteID: "grog", hexColor: "#FF5E1A", drinkName: "MICHELADA", drinkShort: "MICHELADA", drinkTagline: "LAGER · LIME · CHILI RIM", drinkToast: "Chilled lager, lime, savory spice, and a chili-salted rim. Built for hot laser streaks.", unitBadge: "Ga · 31", unitName: "GALLIUM", unitShort: "GALLIUM", unitTagline: "ELEMENT 31 · MELTS IN HAND", unitToast: "Liquid-metal gallium ingot. Melts in your palm, powers high-speed LEDs."),
        400: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#39FF14", drinkName: "CAIPIRINHA", drinkShort: "CAIPIRINHA", drinkTagline: "CACHACA · MUDDLED LIME", drinkToast: "Level 400 Brazilian classic: muddled lime, sugar, and crisp cachaca. Pure rhythm.", unitBadge: "Ge · 32", unitName: "GERMANIUM", unitShort: "GERMANIUM", unitTagline: "ELEMENT 32 · RETRO TRANSISTOR", unitToast: "Vintage germanium semiconductor. Makes your synth soundtrack sound even warmer."),
        410: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#F5F5F5", drinkName: "PISCO SOUR", drinkShort: "PISCO SOUR", drinkTagline: "PISCO · LIME · BITTERS", drinkToast: "Frothy lime pisco topped with three drops of aromatic bitters. Precision artwork.", unitBadge: "As · 33", unitName: "ARSENIC", unitShort: "ARSENIC", unitTagline: "ELEMENT 33 · LASER DIODE", unitToast: "Gallium-arsenide laser crystal. Pure red beam efficiency straight from the lab."),
        420: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#D49B4B", drinkName: "WHITE RUSSIAN", drinkShort: "WHITE RUSSIAN", drinkTagline: "VODKA · COFFEE · CREAM", drinkToast: "Rich coffee liqueur, vodka, and cold cream over ice. The pilot abides.", unitBadge: "Se · 34", unitName: "SELENIUM", unitShort: "SELENIUM", unitTagline: "ELEMENT 34 · PHOTO SENSOR", unitToast: "Light-sensitive selenium sensor. Locks onto cloaked aliens before they blink."),
        430: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#7C5CFF", drinkName: "BLACK RUSSIAN", drinkShort: "BLACK RUSSIAN", drinkTagline: "VODKA · COFFEE LIQUEUR", drinkToast: "Minimalist dark pour over a single giant cube. Sleek as an OLED screen.", unitBadge: "Br · 35", unitName: "BROMINE", unitShort: "BROMINE", unitTagline: "ELEMENT 35 · CRIMSON LIQUID", unitToast: "Deep crimson liquid bromine. Looks ominous, handles boss shields nicely."),
        440: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#FFB000", drinkName: "GODFATHER", drinkShort: "GODFATHER", drinkTagline: "SCOTCH · AMARETTO", drinkToast: "Smooth scotch stirred with roasted almond amaretto. An offer the aliens cannot refuse.", unitBadge: "Kr · 36", unitName: "KRYPTON", unitShort: "KRYPTON", unitTagline: "ELEMENT 36 · STROBE GAS", unitToast: "High-intensity krypton strobe. Not the comic rock, still ridiculously bright."),
        450: MilestoneRewardEntry(spriteID: "manhattan", hexColor: "#E51923", drinkName: "ROB ROY", drinkShort: "ROB ROY", drinkTagline: "SCOTCH · SWEET VERMOUTH", drinkToast: "Scotch Manhattan stirred cold with a cherry. Highland poise at Level 450.", unitBadge: "Rb · 37", unitName: "RUBIDIUM", unitShort: "RUBIDIUM", unitTagline: "ELEMENT 37 · ATOMIC CLOCK", unitToast: "Rubidium atomic-clock resonator. Your beat-drop timing is now nanosecond-exact."),
        460: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#FF8A00", drinkName: "RUSTY NAIL", drinkShort: "RUSTY NAIL", drinkTagline: "SCOTCH · HONEYED DRAMBUIE", drinkToast: "Scotch and spiced honey Drambuie over ice. Old-school grit for endless waves.", unitBadge: "Sr · 38", unitName: "STRONTIUM", unitShort: "STRONTIUM", unitTagline: "ELEMENT 38 · RED FLARE", unitToast: "Deep crimson strontium core. Gives every red explosion extra firework pop."),
        470: MilestoneRewardEntry(spriteID: "grog", hexColor: "#D49B4B", drinkName: "IRISH COFFEE", drinkShort: "IRISH COFFEE", drinkTagline: "WHISKEY · HOT COFFEE · CREAM", drinkToast: "Hot coffee, Irish whiskey, and floated cold cream. Warm fuel for cold space.", unitBadge: "Y · 39", unitName: "YTTRIUM", unitShort: "YTTRIUM", unitTagline: "ELEMENT 39 · YAG LASER", unitToast: "Yttrium-aluminum-garnet crystal. Industrial-grade laser beam perfection."),
        480: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#D49B4B", drinkName: "SPACE CARAJILLO", drinkShort: "CARAJILLO", drinkTagline: "ESPRESSO · LICOR 43", drinkToast: "Shaken espresso and vanilla-citrus Licor 43 over ice. Rocket fuel with manners.", unitBadge: "Zr · 40", unitName: "ZIRCONIUM", unitShort: "ZIRCONIUM", unitTagline: "ELEMENT 40 · HEAT CERAMIC", unitToast: "Ultra-tough zirconium ceramic. Laughs directly at Solar Reactor core beams."),
        490: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#2EE6A6", drinkName: "HUGO SPRITZ", drinkShort: "HUGO SPRITZ", drinkTagline: "ELDERFLOWER · MINT · BUBBLES", drinkToast: "Floral elderflower, fresh mint, and crisp prosecco. Alpine patio vibes in orbit.", unitBadge: "Nb · 41", unitName: "NIOBIUM", unitShort: "NIOBIUM", unitTagline: "ELEMENT 41 · SUPER MAGNET", unitToast: "Superconducting niobium coil. Your railgun now bends magnetic fields."),
        500: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#00D8FF", drinkName: "TOM COLLINS", drinkShort: "TOM COLLINS", drinkTagline: "GIN · LEMON · SODA", drinkToast: "Halfway to 1000! Tall sparkling gin and lemon fizz. Crisp victory lap.", unitBadge: "Mo · 42", unitName: "MOLYBDENUM", unitShort: "MOLYBDENUM", unitTagline: "ELEMENT 42 · TITAN STEEL", unitToast: "Level 500 molybdenum alloy. Halfway to 1000 and still barely breaking a sweat."),
        510: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#39FF14", drinkName: "SPACE GIMLET", drinkShort: "GIMLET", drinkTagline: "GIN · LIME CORDIAL", drinkToast: "Sharp gin and bright lime cordial served straight up. Zero distractions.", unitBadge: "Tc · 43", unitName: "TECHNETIUM", unitShort: "TECHNETIUM", unitTagline: "ELEMENT 43 · SYNTHETIC", unitToast: "First man-made element on the table. Custom-built just like your ship."),
        520: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#EEFF00", drinkName: "BEES KNEES", drinkShort: "BEES KNEES", drinkTagline: "GIN · HONEY · LEMON", drinkToast: "Prohibition-era honey, fresh lemon, and botanical gin. Smooth flying, ace.", unitBadge: "Ru · 44", unitName: "RUTHENIUM", unitShort: "RUTHENIUM", unitTagline: "ELEMENT 44 · PLATINUM GROUP", unitToast: "Rare ruthenium catalyst. Doubles the shine on every laser volley."),
        530: MilestoneRewardEntry(spriteID: "manhattan", hexColor: "#E040FB", drinkName: "FRENCH MARTINI", drinkShort: "FRENCH MARTINI", drinkTagline: "VODKA · RASPBERRY · PINEAPPLE", drinkToast: "Velvety pineapple foam and dark raspberry liqueur. Pure neon elegance.", unitBadge: "Rh · 45", unitName: "RHODIUM", unitShort: "RHODIUM", unitTagline: "ELEMENT 45 · RAREST SHINE", unitToast: "Precious rhodium mirror finish. Worth more per gram than Earth's entire budget."),
        540: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#FFB000", drinkName: "PASSION MARTINI", drinkShort: "PASSION MARTINI", drinkTagline: "VANILLA · PASSIONFRUIT", drinkToast: "Vibrant passionfruit, vanilla vodka, and a chilled bubbly sidecar. Bold move.", unitBadge: "Pd · 46", unitName: "PALLADIUM", unitShort: "PALLADIUM", unitTagline: "ELEMENT 46 · ARC REACTOR", unitToast: "Palladium catalyst core. Clean fusion vibes straight out of sci-fi."),
        550: MilestoneRewardEntry(spriteID: "manhattan", hexColor: "#EEFF00", drinkName: "LEMON DROP", drinkShort: "LEMON DROP", drinkTagline: "CITRUS VODKA · SUGAR RIM", drinkToast: "Zesty chilled lemon vodka with a crisp sugared rim. Tart, bright, electric.", unitBadge: "Cd · 48", unitName: "CADMIUM", unitShort: "CADMIUM", unitTagline: "ELEMENT 48 · QUANTUM DOT", unitToast: "Cadmium quantum-dot emitter. Literally what makes Display-P3 colors pop."),
        560: MilestoneRewardEntry(spriteID: "manhattan", hexColor: "#F5F5F5", drinkName: "LYCHEE MARTINI", drinkShort: "LYCHEE MARTINI", drinkTagline: "VODKA · SWEET LYCHEE", drinkToast: "Silky chilled lychee and crisp vodka. Smooth enough to thread any bullet gap.", unitBadge: "In · 49", unitName: "INDIUM", unitShort: "INDIUM", unitTagline: "ELEMENT 49 · OLED GLASS", unitToast: "Indium tin oxide — the actual conductive coating on your smartphone touchscreen!"),
        570: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#F5F5F5", drinkName: "RAMOS GIN FIZZ", drinkShort: "RAMOS FIZZ", drinkTagline: "GIN · ORANGE BLOSSOM · CLOUD", drinkToast: "Shaken into a towering citrus-cream cloud. The bartender's arms are tired, not yours.", unitBadge: "Sn · 50", unitName: "TIN ALLOY", unitShort: "TIN", unitTagline: "ELEMENT 50 · SOLDER METAL", unitToast: "Classic electronics solder tin. Holding retro arcade circuit boards together since 1978."),
        580: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#FF2E88", drinkName: "CLOVER CLUB", drinkShort: "CLOVER CLUB", drinkTagline: "GIN · RASPBERRY · LEMON", drinkToast: "Ruby raspberry, gin, and silky foam. Pre-prohibition class at Level 580.", unitBadge: "Sb · 51", unitName: "ANTIMONY", unitShort: "ANTIMONY", unitTagline: "ELEMENT 51 · FLAME GUARD", unitToast: "Heat-resistant antimony alloy. Keeps the cockpit cool under boss fire."),
        590: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#7C5CFF", drinkName: "SPACE BRAMBLE", drinkShort: "BRAMBLE", drinkTagline: "GIN · BLACKBERRY DRIZZLE", drinkToast: "Crushed ice marbled with dark blackberry liqueur over bright lemon gin.", unitBadge: "Te · 52", unitName: "TELLURIUM", unitShort: "TELLURIUM", unitTagline: "ELEMENT 52 · SOLAR CELL", unitToast: "Rare tellurium solar film. Charging your shields straight off distant suns."),
        600: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#2EE6A6", drinkName: "SOUTH SIDE", drinkShort: "SOUTH SIDE", drinkTagline: "GIN · MINT · LIME", drinkToast: "Level 600 minty gin coupe. Cool, crisp, and untouchable.", unitBadge: "I · 53", unitName: "IODINE", unitShort: "IODINE", unitTagline: "ELEMENT 53 · VIOLET VAPOR", unitToast: "Level 600 violet iodine crystal. Deep purple vapor, spotless radar."),
        610: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#E51923", drinkName: "EL DIABLO", drinkShort: "EL DIABLO", drinkTagline: "TEQUILA · CASSIS · GINGER", drinkToast: "Reposado tequila, dark creme de cassis, lime, and ginger beer. Devilish aim.", unitBadge: "Xe · 54", unitName: "XENON", unitShort: "XENON", unitTagline: "ELEMENT 54 · ION THRUSTER", unitToast: "Real NASA ion-thruster propellant. Blue xenon exhaust looks incredible."),
        620: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#FF5E1A", drinkName: "TEQUILA SUNRISE", drinkShort: "TEQUILA SUNRISE", drinkTagline: "TEQUILA · ORANGE · GRENADINE", drinkToast: "Layered sunset gradient in a tall glass. Watching dawn break over Wave 620.", unitBadge: "Cs · 55", unitName: "CESIUM", unitShort: "CESIUM", unitTagline: "ELEMENT 55 · MASTER CLOCK", unitToast: "Cesium-133 standard second. You are now literally synced with universal time."),
        630: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#00D8FF", drinkName: "RANCH WATER", drinkShort: "RANCH WATER", drinkTagline: "BLANCO · LIME · MINERAL FIZZ", drinkToast: "Crisp blanco tequila, fresh lime, and icy sparkling mineral water. West Texas in orbit.", unitBadge: "Ba · 56", unitName: "BARIUM", unitShort: "BARIUM", unitTagline: "ELEMENT 56 · GREEN FLARE", unitToast: "Brilliant emerald barium spark. Makes every green homing shot shine brighter."),
        640: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#FF5E1A", drinkName: "OAXACA FASHIONED", drinkShort: "OAXACA OLD FASH", drinkTagline: "TEQUILA · MEZCAL · AGAVE", drinkToast: "Reposado tequila and smoky mezcal stirred with agave and bitters. Pure smoke and fire.", unitBadge: "La · 57", unitName: "LANTHANUM", unitShort: "LANTHANUM", unitTagline: "ELEMENT 57 · OPTICS GLASS", unitToast: "High-index lanthanum optics. Crystal-clear HUD vision through Blackout fog."),
        650: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#FF2E88", drinkName: "NAKED AND FAMOUS", drinkShort: "NAKED FAMOUS", drinkTagline: "MEZCAL · APEROL · CHARTREUSE", drinkToast: "Smoky mezcal, bright Aperol, yellow Chartreuse, and lime. Modern legend status.", unitBadge: "Ce · 58", unitName: "CERIUM", unitShort: "CERIUM", unitTagline: "ELEMENT 58 · SPARK FLINT", unitToast: "Pyrophoric cerium flint. Throws bright sparks on every Bullet Graze."),
        660: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#E51923", drinkName: "JUNGLE BIRD", drinkShort: "JUNGLE BIRD", drinkTagline: "DARK RUM · CAMPARI · PINEAPPLE", drinkToast: "Bittersweet Campari meets lush pineapple and dark rum. Tropical menace.", unitBadge: "Nd · 60", unitName: "NEODYMIUM", unitShort: "NEODYMIUM", unitTagline: "ELEMENT 60 · MEGA MAGNET", unitToast: "Super-strong neodymium magnet. Power-ups practically teleport to your wings."),
        670: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#EEFF00", drinkName: "SPACE SATURN", drinkShort: "SATURN", drinkTagline: "GIN · PASSIONFRUIT · ALMOND", drinkToast: "Award-winning gin tiki with passionfruit, falernum, and orgeat. Rings included.", unitBadge: "Pm · 61", unitName: "PROMETHIUM", unitShort: "PROMETHIUM", unitTagline: "ELEMENT 61 · NUCLEAR GLOW", unitToast: "Self-luminous promethium dial. Glows softly in the darkest Blackout sector."),
        680: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#FF5E1A", drinkName: "PLANTERS PUNCH", drinkShort: "PLANTERS PUNCH", drinkTagline: "JAMAICAN RUM · CITRUS · SPICE", drinkToast: "Bold Jamaican rum, lime, grenadine, and aromatic bitters. Heavy tropical punch.", unitBadge: "Eu · 63", unitName: "EUROPIUM", unitShort: "EUROPIUM", unitTagline: "ELEMENT 63 · RED PHOSPHOR", unitToast: "Europium red phosphor — the exact element behind classic CRT arcade reds!"),
        690: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#FF8A00", drinkName: "BAHAMA MAMA", drinkShort: "BAHAMA MAMA", drinkTagline: "RUM · COFFEE · TROPICAL", drinkToast: "Coconut, dark rum, pineapple, and a splash of coffee liqueur. Island vacation denied, aliens inbound.", unitBadge: "Gd · 64", unitName: "GADOLINIUM", unitShort: "GADOLINIUM", unitTagline: "ELEMENT 64 · MAGNETIC SHIELD", unitToast: "Gadolinium flux shield. Absorbs stray radiation and Sector Boss tantrums."),
        700: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#00D8FF", drinkName: "BLUE HAWAII", drinkShort: "BLUE HAWAII", drinkTagline: "RUM · BLUE CURACAO · PINEAPPLE", drinkToast: "Level 700 neon-cyan tropical classic. Glows the exact shade of Cyan Spread.", unitBadge: "W · 74", unitName: "TUNGSTEN", unitShort: "TUNGSTEN", unitTagline: "ELEMENT 74 · ARMOR BREAKER", unitToast: "Level 700 pure tungsten. Highest melting point of any metal — melts bosses instead."),
        710: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#FF2E88", drinkName: "RUM RUNNER", drinkShort: "RUM RUNNER", drinkTagline: "RUM · BLACKBERRY · BANANA", drinkToast: "Fruity dark-and-light rum smuggler special. Outrunning alien patrols since Wave 1.", unitBadge: "Re · 75", unitName: "RHENIUM", unitShort: "RHENIUM", unitTagline: "ELEMENT 75 · JET TURBINE", unitToast: "Superalloy rhenium turbine blades. Built for blistering Mach-10 banking."),
        720: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#39FF14", drinkName: "TI PUNCH", drinkShort: "TI PUNCH", drinkTagline: "RHUM AGRICOLE · LIME COIN", drinkToast: "Martinique minimalist classic: grassy rhum agricole, cane syrup, squeezed lime coin.", unitBadge: "Os · 76", unitName: "OSMIUM", unitShort: "OSMIUM", unitTagline: "ELEMENT 76 · DENSEST METAL", unitToast: "Densest natural element on Earth. Do not set this ingot on your coffee table."),
        730: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#FF2E88", drinkName: "HEMINGWAY SPECIAL", drinkShort: "HEMINGWAY", drinkTagline: "RUM · GRAPEFRUIT · MARASCHINO", drinkToast: "Dry, sharp grapefruit-and-maraschino rum coupe. No sugar, all grit.", unitBadge: "Hg · 80", unitName: "MERCURY", unitShort: "MERCURY", unitTagline: "ELEMENT 80 · QUICKSILVER", unitToast: "Shimmering liquid quicksilver sealed in quartz. Reflexes as fluid as mercury."),
        740: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#E51923", drinkName: "AMERICANO", drinkShort: "AMERICANO", drinkTagline: "CAMPARI · VERMOUTH · SODA", drinkToast: "Bittersweet Campari, sweet vermouth, and sparkling soda. The parent of the Negroni.", unitBadge: "Tl · 81", unitName: "THALLIUM", unitShort: "THALLIUM", unitTagline: "ELEMENT 81 · INFRARED LENS", unitToast: "Infrared-transparent thallium glass. Spots incoming heat signatures early."),
        750: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#FF5E1A", drinkName: "GARIBALDI", drinkShort: "GARIBALDI", drinkTagline: "CAMPARI · FLUFFY ORANGE", drinkToast: "Three-quarters of the way to 1000! Bittersweet Campari topped with aerated orange.", unitBadge: "Pb · 82", unitName: "LEAD SHIELD", unitShort: "LEAD", unitTagline: "ELEMENT 82 · RADIATION WALL", unitToast: "Level 750 heavy lead shielding. Old-school protection against nuclear bosses."),
        760: MilestoneRewardEntry(spriteID: "champagne", hexColor: "#E040FB", drinkName: "KIR ROYALE", drinkShort: "KIR ROYALE", drinkTagline: "CHAMPAGNE · CREME DE CASSIS", drinkToast: "Dry champagne blushed with dark blackcurrant cassis. Royal treatment at Wave 760.", unitBadge: "Bi · 83", unitName: "BISMUTH", unitShort: "BISMUTH", unitTagline: "ELEMENT 83 · RAINBOW CRYSTAL", unitToast: "Iridescent stepped bismuth hopper crystal. Nature's own 10-channel LED art."),
        770: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#D49B4B", drinkName: "CUBA LIBRE", drinkShort: "CUBA LIBRE", drinkTagline: "AGED RUM · COLA · LIME", drinkToast: "Aged rum, crisp cola, and a bold squeeze of fresh lime over clinking ice.", unitBadge: "Po · 84", unitName: "POLONIUM", unitShort: "POLONIUM", unitTagline: "ELEMENT 84 · HEAT SOURCE", unitToast: "Polonium-210 thermal cell. Powers deep-space lunar rovers and stubborn pilots."),
        780: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#FFB000", drinkName: "LONG ISLAND", drinkShort: "LONG ISLAND", drinkTagline: "FIVE SPIRITS · LEMON · COLA", drinkToast: "Five spirits somehow tasting like iced tea. Questionable strategy, elite score.", unitBadge: "At · 85", unitName: "ASTATINE", unitShort: "ASTATINE", unitTagline: "ELEMENT 85 · RAREST ON EARTH", unitToast: "Less than a gram exists on Earth. You just found some in Sector 780."),
        790: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#FFB000", drinkName: "GOLD RUSH", drinkShort: "GOLD RUSH", drinkTagline: "BOURBON · HONEY · LEMON", drinkToast: "Rich bourbon shaken with wildflower honey and fresh lemon. Liquid bullion.", unitBadge: "Rn · 86", unitName: "RADON", unitShort: "RADON", unitTagline: "ELEMENT 86 · HEAVY NOBLE", unitToast: "Dense radioactive noble gas safely bottled. Earth's basement inspectors approve."),
        800: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#E51923", drinkName: "VIEUX CARRE", drinkShort: "VIEUX CARRE", drinkTagline: "RYE · COGNAC · BENEDICTINE", drinkToast: "Level 800 New Orleans masterpiece: rye, cognac, vermouth, and spiced Benedictine.", unitBadge: "Fr · 87", unitName: "FRANCIUM", unitShort: "FRANCIUM", unitTagline: "ELEMENT 87 · BLINK AND MISS", unitToast: "Level 800 francium atom. Half-life is 22 minutes — admire it quickly!"),
        810: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#D49B4B", drinkName: "SPACE TORONTO", drinkShort: "TORONTO", drinkTagline: "RYE · FERNET · BITTERS", drinkToast: "Stirred rye whiskey and bold herbal Fernet-Branca. Bartender's handshake in space.", unitBadge: "Ra · 88", unitName: "RADIUM", unitShort: "RADIUM", unitTagline: "ELEMENT 88 · GLOWING DIAL", unitToast: "Vintage luminous radium dial. Lights up the whole cockpit with zero batteries."),
        820: MilestoneRewardEntry(spriteID: "manhattan", hexColor: "#E51923", drinkName: "SPACE BROOKLYN", drinkShort: "BROOKLYN", drinkTagline: "RYE · DRY VERMOUTH · AMARO", drinkToast: "Stirred rye, dry vermouth, maraschino, and Amer Picon. Sharp borough swagger.", unitBadge: "Th · 90", unitName: "THORIUM", unitShort: "THORIUM", unitTagline: "ELEMENT 90 · THUNDER METAL", unitToast: "Named after Thor himself. Clean molten-salt reactor fuel for endless waves."),
        830: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#7C5CFF", drinkName: "NEW YORK SOUR", drinkShort: "NEW YORK SOUR", drinkTagline: "BOURBON SOUR · RED WINE FLOAT", drinkToast: "Whiskey sour crowned with a dramatic crimson red-wine float. Two layers, pure art.", unitBadge: "Np · 93", unitName: "NEPTUNIUM", unitShort: "NEPTUNIUM", unitTagline: "ELEMENT 93 · BEYOND URANIUM", unitToast: "First transuranic element secured. Officially off the natural map."),
        840: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#FF8A00", drinkName: "AMARO SOUR", drinkShort: "AMARO SOUR", drinkTagline: "HERBAL AMARO · LEMON · FOAM", drinkToast: "Velvety spiced Italian amaro balanced with bright lemon and frothy egg white.", unitBadge: "Am · 95", unitName: "AMERICIUM", unitShort: "AMERICIUM", unitTagline: "ELEMENT 95 · SMOKE SENSOR", unitToast: "Americium-241 sensor core. Detects smoldering alien wreckage from 10 sectors out."),
        850: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#FFB000", drinkName: "AMARETTO SOUR", drinkShort: "AMARETTO SOUR", drinkTagline: "ALMOND · BOURBON · LEMON", drinkToast: "Toasted almond liqueur fortified with cask-strength bourbon and tart lemon.", unitBadge: "Cm · 96", unitName: "CURIUM", unitShort: "CURIUM", unitTagline: "ELEMENT 96 · MARS ROVER", unitToast: "Curium-244 alpha spectrometer. Literally used by Mars rovers to scan rocks."),
        860: MilestoneRewardEntry(spriteID: "espressomartini", hexColor: "#FF5E1A", drinkName: "B52 SHOOTER", drinkShort: "B52", drinkTagline: "COFFEE · IRISH CREAM · ORANGE", drinkToast: "Three clean stacked layers of coffee, cream, and Grand Marnier. Bomber precision.", unitBadge: "Cf · 98", unitName: "CALIFORNIUM", unitShort: "CALIFORNIUM", unitTagline: "ELEMENT 98 · NEUTRON SPARK", unitToast: "Costs 27 million dollars a gram. Earth's treasury just asked you to slow down."),
        870: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#FF5E1A", drinkName: "SCORPION BOWL", drinkShort: "SCORPION BOWL", drinkTagline: "RUM · BRANDY · ALMOND · FLAME", drinkToast: "Communal tiki volcano meant for four pilots — you earned the entire bowl solo.", unitBadge: "Es · 99", unitName: "EINSTEINIUM", unitShort: "EINSTEINIUM", unitTagline: "ELEMENT 99 · RELATIVITY", unitToast: "Glows bright blue in the dark. Albert himself would tip his cap at Wave 870."),
        880: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#FFB000", drinkName: "FOG CUTTER", drinkShort: "FOG CUTTER", drinkTagline: "RUM · GIN · BRANDY · SHERRY", drinkToast: "Classic tiki powerhouse topped with nutty sherry. Cuts straight through Blackout waves.", unitBadge: "Fm · 100", unitName: "FERMIUM", unitShort: "FERMIUM", unitTagline: "ELEMENT 100 · HEAVYWEIGHT", unitToast: "Element 100 achieved at Wave 880. Born in pure cosmic plasma."),
        890: MilestoneRewardEntry(spriteID: "espressomartini", hexColor: "#D49B4B", drinkName: "SPACE MUDSLIDE", drinkShort: "MUDSLIDE", drinkTagline: "VODKA · COFFEE · IRISH CREAM", drinkToast: "Decadent frozen chocolate-coffee-cream dessert pour. Earned every calorie.", unitBadge: "No · 102", unitName: "NOBELIUM", unitShort: "NOBELIUM", unitTagline: "ELEMENT 102 · PRIZE WORTHY", unitToast: "Nobelium nucleus stabilized. The Nobel Committee just added an Arcade category."),
        900: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#39FF14", drinkName: "GRASSHOPPER", drinkShort: "GRASSHOPPER", drinkTagline: "CREME DE MENTHE · CACAO", drinkToast: "Level 900 glowing mint-chocolate retro classic. 100 waves left to immortality.", unitBadge: "Og · 118", unitName: "OGANESSON", unitShort: "OGANESSON", unitTagline: "ELEMENT 118 · TABLE FINALE", unitToast: "Element 118 — the final box on the entire Periodic Table! Now enter sci-fi space."),
        910: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#D49B4B", drinkName: "BRANDY ALEXANDER", drinkShort: "BRANDY ALEX", drinkTagline: "COGNAC · CACAO · NUTMEG", drinkToast: "Velvety cognac, dark creme de cacao, cream, and grated nutmeg. Smooth 900s cruise.", unitBadge: "Ad · 119", unitName: "ADAMANTIUM", unitShort: "ADAMANTIUM", unitTagline: "EXOTIC 119 · UNBREAKABLE", unitToast: "Indestructible sci-fi alloy secured. Alien claws do not stand a chance."),
        920: MilestoneRewardEntry(spriteID: "oldfashioned", hexColor: "#2EE6A6", drinkName: "SPACE STINGER", drinkShort: "STINGER", drinkTagline: "COGNAC · WHITE MENTHE", drinkToast: "Brisk cognac stirred with icy white creme de menthe. Sharp, cool, surgical.", unitBadge: "Vb · 120", unitName: "VIBRANIUM", unitShort: "VIBRANIUM", unitTagline: "EXOTIC 120 · KINETIC CORE", unitToast: "Absorbs every shockwave and feeds it right back into your overdrive bar."),
        930: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#FF2E88", drinkName: "PINK LADY", drinkShort: "PINK LADY", drinkTagline: "GIN · APPLEJACK · GRENADINE", drinkToast: "Crisp gin, applejack, lemon, and blush grenadine foam. Vintage glamour at Wave 930.", unitBadge: "Mi · 121", unitName: "MITHRIL", unitShort: "MITHRIL", unitTagline: "EXOTIC 121 · STAR SILVER", unitToast: "Light as a feather, harder than dragon scales. Forged in asteroid mines."),
        940: MilestoneRewardEntry(spriteID: "cosmo", hexColor: "#00D8FF", drinkName: "CORPSE REVIVER 2", drinkShort: "CORPSE REV 2", drinkTagline: "GIN · LILLET · ABSINTHE", drinkToast: "Zesty gin, Cointreau, Lillet, lemon, and absinthe mist. Brings tired thumbs back to life.", unitBadge: "Bs · 122", unitName: "BESKAR", unitShort: "BESKAR", unitTagline: "EXOTIC 122 · LASER PROOF", unitToast: "Pure Mandalorian-grade beskar ingots. Deflects blaster bolts in style. This is the way."),
        950: MilestoneRewardEntry(spriteID: "maitai", hexColor: "#39FF14", drinkName: "CHARTREUSE SWZ", drinkShort: "CHARTREUSE SWZ", drinkTagline: "GREEN CHARTREUSE · PINEAPPLE", drinkToast: "Crushed-ice emerald herbal swizzle with falernum and lime. Level 950 mastery.", unitBadge: "Nq · 123", unitName: "NAQUADAH", unitShort: "NAQUADAH", unitTagline: "EXOTIC 123 · STARGATE ORE", unitToast: "Hyper-dense stargate mineral. Amplifies every laser beam tenfold."),
        960: MilestoneRewardEntry(spriteID: "negroni", hexColor: "#FF5E1A", drinkName: "MEZCAL NEGRONI", drinkShort: "MEZCAL NEGRONI", drinkTagline: "SMOKY MEZCAL · CAMPARI", drinkToast: "Campari and sweet vermouth supercharged with smoky mezcal. Boldness at Wave 960.", unitBadge: "Tr · 124", unitName: "TIBERIUM", unitShort: "TIBERIUM", unitTagline: "EXOTIC 124 · GREEN CRYSTAL", unitToast: "Glowing emerald crystal harvested. Keep it in a sealed tray far from the snacks."),
        970: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#EEFF00", drinkName: "YUZU HIGHBALL", drinkShort: "YUZU HIGHBALL", drinkTagline: "JAPANESE WHISKY · YUZU FIZZ", drinkToast: "Razor-crisp Japanese whisky, sparkling soda, and bright aromatic yuzu. Tokyo arcade bliss.", unitBadge: "Dl · 125", unitName: "DILITHIUM", unitShort: "DILITHIUM", unitTagline: "EXOTIC 125 · WARP CRYSTAL", unitToast: "Warp-core dilithium matrix aligned. She can definitely take more speed, Captain."),
        980: MilestoneRewardEntry(spriteID: "grog", hexColor: "#F5F5F5", drinkName: "SAKE BOMB", drinkShort: "SAKE BOMB", drinkTagline: "CHILLED SAKE · CRISP LAGER", drinkToast: "Chopsticks balanced, table tapped, sake dropped cleanly into cold lager. 20 waves left!", unitBadge: "An · 127", unitName: "ANTIMATTER", unitShort: "ANTIMATTER", unitTagline: "EXOTIC 127 · PURE ENERGY", unitToast: "Magnetic bottle holding 1 milligram of antimatter. Do not drop the phone."),
        990: MilestoneRewardEntry(spriteID: "grog", hexColor: "#FFB000", drinkName: "HOT TODDY", drinkShort: "HOT TODDY", drinkTagline: "WHISKEY · HONEY · CLOVE", drinkToast: "Steaming whiskey, honey, lemon, and clove. One calm breath before Level 1000.", unitBadge: "Dm · 128", unitName: "DARK MATTER", unitShort: "DARK MATTER", unitTagline: "EXOTIC 128 · INVISIBLE MASS", unitToast: "27 percent of the universe, now sitting in your Element Vault. 10 waves to go!"),
        1000: MilestoneRewardEntry(spriteID: "supernova", hexColor: "#FF2E88", drinkName: "OMEGA AMBROSIA", drinkShort: "OMEGA AMBROSIA", drinkTagline: "LV 1000 · IMMORTAL POUR", drinkToast: "LEVEL 1000! Nectar of the arcade gods. Earth declared today a permanent holiday. You beat infinity.", unitBadge: "Zp · 129", unitName: "ZERO-POINT CORE", unitShort: "ZERO-POINT", unitTagline: "LV 1000 · COSMIC SINGULARITY", unitToast: "LEVEL 1000! Zero-Point vacuum energy harnessed. Physics has officially retired. Immortal pilot."),
    ]

    /// 0 for Lv 10–1000 (100 unique rewards), 1 for Lv 1010–2000 (OMEGA II), 2 for Lv 2010–3000 (OMEGA III), etc.
    public static func prestigeCycle(forWave completedWave: Int) -> Int {
        max(0, (max(1, completedWave) - 1) / 1000)
    }

    /// Maps any milestone wave (10, 20, ...) into its 10..1000 catalog slot.
    public static func effectiveCatalogWave(forWave completedWave: Int) -> Int {
        guard completedWave > 1000 else { return completedWave }
        return ((completedWave - 10) % 1000) + 10
    }

    /// 1...100 index within the 100-reward catalog (Lv 10 -> 1, Lv 1000 -> 100, Lv 1010 -> 1).
    public static func milestoneIndex(forWave completedWave: Int) -> Int {
        let eff = effectiveCatalogWave(forWave: completedWave)
        return max(1, min(100, eff / 10))
    }

    /// Returns the endless prestige prefix past Level 1000 ("OMEGA II", "OMEGA III", ...), or `nil` for Lv 10–1000.
    public static func prestigeTierPrefix(forWave completedWave: Int) -> String? {
        let cycle = prestigeCycle(forWave: completedWave)
        guard cycle > 0 else { return nil }
        return "OMEGA \(romanNumeral(cycle + 1))"
    }

    private static func romanNumeral(_ value: Int) -> String {
        guard value > 0 else { return "I" }
        let table: [(Int, String)] = [
            (100, "C"), (90, "XC"), (50, "L"), (40, "XL"),
            (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I"),
        ]
        var remaining = value
        var out = ""
        for (n, sym) in table {
            while remaining >= n {
                out += sym
                remaining -= n
            }
        }
        return out
    }

    private static func strippingLeadingSpace(_ raw: String) -> String {
        raw.hasPrefix("SPACE ") ? String(raw.dropFirst(6)) : raw
    }

    /// Highest milestone wave unlocked for this slot given how many times the player has earned it.
    public func highestUnlockedWave(forCount count: Int) -> Int {
        milestone + max(0, count - 1) * (Self.menu.count * 10)
    }

    /// Unique full trophy name across all 100 milestones (Lv 10–1000) plus endless Omega II+ prestige past Lv 1000.
    public func tieredDisplayName(forWave completedWave: Int, system: TrophySystem) -> String {
        let eff = Self.effectiveCatalogWave(forWave: completedWave)
        let prefix = Self.prestigeTierPrefix(forWave: completedWave)
        if let entry = Self.milestoneCatalog1000[eff] {
            let base = system == .elements ? entry.unitName : entry.drinkName
            if let prefix { return "\(prefix) \(base)" }
            return base
        }
        let base = displayName(for: system)
        if let prefix { return "\(prefix) \(Self.strippingLeadingSpace(base))" }
        return base
    }

    /// Unique compact trophy name across all 100 milestones (Lv 10–1000) plus endless Omega II+ prestige past Lv 1000.
    public func tieredShortName(forWave completedWave: Int, system: TrophySystem) -> String {
        let eff = Self.effectiveCatalogWave(forWave: completedWave)
        let prefix = Self.prestigeTierPrefix(forWave: completedWave)
        if let entry = Self.milestoneCatalog1000[eff] {
            let base = system == .elements ? entry.unitShort : entry.drinkShort
            if let prefix { return "\(prefix) \(base)" }
            return base
        }
        let base = displayShortName(for: system)
        if let prefix { return "\(prefix) \(Self.strippingLeadingSpace(base))" }
        return base
    }

    /// Milestone-aware tagline for celebration banners and Space Bar detail cards.
    public func tieredTagline(forWave completedWave: Int, system: TrophySystem) -> String {
        let eff = Self.effectiveCatalogWave(forWave: completedWave)
        if let prefix = Self.prestigeTierPrefix(forWave: completedWave) {
            return system == .elements ? "LV \(completedWave) \(prefix) GRADE" : "LV \(completedWave) \(prefix) POUR"
        }
        if let entry = Self.milestoneCatalog1000[eff] {
            return system == .elements ? entry.unitTagline : entry.drinkTagline
        }
        return displayTagline(for: system)
    }

    /// Milestone-specific LED accent color (matches each of the 100 unique Level 10–1000 rewards).
    public func tieredColor(forWave completedWave: Int) -> Color {
        let eff = Self.effectiveCatalogWave(forWave: completedWave)
        if let entry = Self.milestoneCatalog1000[eff] {
            return entry.color
        }
        return liquidColor
    }

    /// Milestone-specific dot-matrix glass or element sprite.
    public func tieredSprite(forWave completedWave: Int, system: TrophySystem) -> [String] {
        let eff = Self.effectiveCatalogWave(forWave: completedWave)
        if let entry = Self.milestoneCatalog1000[eff] {
            if system == .elements, let unit = SpaceUnitInfo.byTierID[entry.spriteID] {
                return unit.sprite
            }
            if let source = Self.byID(entry.spriteID) {
                return source.displaySprite(for: system)
            }
        }
        return displaySprite(for: system)
    }

    /// Optional atomic badge (e.g. "H · 1", "Og · 118", "Zp · 128") for Space Units mode.
    public func tieredBadge(forWave completedWave: Int, system: TrophySystem) -> String? {
        guard system == .elements else { return nil }
        let eff = Self.effectiveCatalogWave(forWave: completedWave)
        if let entry = Self.milestoneCatalog1000[eff] {
            return entry.unitBadge
        }
        return spaceUnit.badge
    }

    private static let drinkPeriodicSymbols: [Int: String] = [
        10: "Mg", 20: "Gr", 30: "Ch", 40: "Mn", 50: "Cs", 60: "Of", 70: "Ng", 80: "Mt", 90: "Em", 100: "Sn",
        110: "Mj", 120: "Dq", 130: "Pl", 140: "Ws", 150: "Mm", 160: "Gt", 170: "Ap", 180: "F7", 190: "Pc", 200: "Ds",
        210: "Ml", 220: "Sz", 230: "Bv", 240: "Pp", 250: "Av", 260: "Lw", 270: "Sc", 280: "Pn", 290: "Zm", 300: "Hr",
        310: "Pk", 320: "Ss", 330: "Vp", 340: "Dm", 350: "Gb", 360: "Bl", 370: "Mi", 380: "Bm", 390: "Mc", 400: "Cp",
        410: "Ps", 420: "Wr", 430: "Br", 440: "Gf", 450: "Rr", 460: "Rn", 470: "Ic", 480: "Cj", 490: "Hg", 500: "Tc",
        510: "Gm", 520: "Bk", 530: "Fm", 540: "Pm", 550: "Ld", 560: "Lm", 570: "Rf", 580: "Cc", 590: "Bb", 600: "Sd",
        610: "Ed", 620: "Ts", 630: "Rw", 640: "Ox", 650: "Nf", 660: "Jb", 670: "St", 680: "Pu", 690: "Bh", 700: "Bw",
        710: "Ru", 720: "Tp", 730: "Hm", 740: "Ac", 750: "Gd", 760: "Kr", 770: "Cl", 780: "Li", 790: "Go", 800: "Vc",
        810: "Tr", 820: "By", 830: "Ny", 840: "As", 850: "Am", 860: "B5", 870: "Sb", 880: "Fc", 890: "Ms", 900: "Gh",
        910: "Ba", 920: "Sg", 930: "Py", 940: "Cr", 950: "Cz", 960: "Mz", 970: "Yh", 980: "Sk", 990: "Ht", 1000: "Oa",
    ]

    /// Returns the Periodic Table cell symbol and table number (atomic number in Space Units, #1–#100 in Space Drinks).
    public static func periodicSymbol(forWave wave: Int, system: TrophySystem) -> (symbol: String, number: String) {
        let eff = effectiveCatalogWave(forWave: wave)
        let slot = milestoneIndex(forWave: eff)
        let drink = forCompletedWave(eff)
        if system == .elements {
            if let badge = drink.tieredBadge(forWave: eff, system: .elements) {
                let parts = badge.split(separator: "·").map { $0.trimmingCharacters(in: .whitespaces) }
                if parts.count >= 2 {
                    return (parts[0], parts[1])
                }
            }
            return (drink.spaceUnit.symbol, drink.spaceUnit.atomicNumber)
        }
        if let preset = drinkPeriodicSymbols[eff] {
            return (preset, "\(slot)")
        }
        let rawName = drink.tieredDisplayName(forWave: eff, system: .drinks)
        let stripped = strippingLeadingSpace(rawName)
        let ignored: Set<String> = ["AND", "THE", "DE", "A"]
        let words = stripped.split(separator: " ").map(String.init).filter { !$0.isEmpty && !ignored.contains($0) }
        let sym: String
        if words.count >= 2, let a = words[0].first, let b = words[1].first {
            sym = "\(String(a).uppercased())\(String(b).lowercased())"
        } else if let first = words.first {
            let chars = Array(first)
            let a = chars.first.map { String($0).uppercased() } ?? "D"
            let b = chars.count > 1 ? String(chars[1]).lowercased() : "x"
            sym = a + b
        } else {
            sym = "Dr"
        }
        return (sym, "\(slot)")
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

    /// Accurate bartender/scientist encouragement copy for all 100 unique milestones (Lv 10–1000) and Omega II+ prestige.
    public func tieredEncouragement(forWave completedWave: Int, system: TrophySystem) -> String {
        let eff = Self.effectiveCatalogWave(forWave: completedWave)
        let isPost1000 = completedWave > 1000
        let baseToast: String
        if let entry = Self.milestoneCatalog1000[eff] {
            baseToast = system == .elements ? entry.unitToast : entry.drinkToast
        } else {
            baseToast = displayEncouragement(for: system)
        }
        guard isPost1000 else { return baseToast }
        let name = tieredDisplayName(forWave: completedWave, system: system)
        return system == .elements
            ? "Level \(completedWave) \(name) mined! \(baseToast)"
            : "Level \(completedWave) \(name)! \(baseToast)"
    }

    /// Returns the base perk slot unlocked at a multiple-of-10 wave.
    /// Levels 10–1000 award 100 genuinely unique rewards; Level 1010+ enters endless Omega II+ prestige.
    public static func forCompletedWave(_ completedWave: Int) -> SpaceCocktail {
        let tierIndex = max(0, (completedWave / 10) - 1)
        return menu[tierIndex % menu.count]
    }

    public static func byID(_ id: String?) -> SpaceCocktail? {
        guard let id else { return nil }
        return menu.first { $0.id == id }
    }

    /// True once the player passes Level 1000 and enters endless Omega prestige tiers (LV 1010+).
    public static func isPrestigePour(completedWave: Int) -> Bool {
        completedWave > 1000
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
