import SwiftUI

/// The 10 Display-P3 OLED LED channels evenly spaced across the 360° color wheel,
/// unlocked one per wave across Waves 1–10. Each channel defines both an enemy
/// archetype and a 3× Color-Chain Overdrive special weapon.
public enum LEDChannel: String, CaseIterable, Codable, Sendable, Identifiable {
    case red
    case amber
    case cyan
    case green
    case magenta
    case solar
    case mint
    case indigo
    case volt
    case rose

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .red: return "RED"
        case .amber: return "AMBER"
        case .cyan: return "CYAN"
        case .green: return "GREEN"
        case .magenta: return "MAGENTA"
        case .solar: return "SOLAR"
        case .mint: return "MINT"
        case .indigo: return "INDIGO"
        case .volt: return "VOLT"
        case .rose: return "ROSE"
        }
    }

    public var enemyRole: String {
        switch self {
        case .red: return "CLASSIC"
        case .amber: return "ARMORED"
        case .cyan: return "WEAVERS"
        case .green: return "RICOCHET"
        case .magenta: return "PHASE"
        case .solar: return "BURSTER"
        case .mint: return "CRYO"
        case .indigo: return "WARP"
        case .volt: return "SPARK"
        case .rose: return "APEX"
        }
    }

    public var weaponName: String {
        switch self {
        case .red: return "RED RAPID"
        case .amber: return "AMBER PIERCE"
        case .cyan: return "CYAN SPREAD"
        case .green: return "GREEN SEEK"
        case .magenta: return "HYPER BEAM"
        case .solar: return "SOLAR NOVA"
        case .mint: return "MINT FREEZE"
        case .indigo: return "INDIGO WAVE"
        case .volt: return "VOLT CHAIN"
        case .rose: return "ROSE PRISM"
        }
    }

    public var weaponShortName: String {
        switch self {
        case .red: return "RAPID"
        case .amber: return "PIERCE"
        case .cyan: return "SPREAD"
        case .green: return "SEEK"
        case .magenta: return "HYPER"
        case .solar: return "NOVA"
        case .mint: return "FREEZE"
        case .indigo: return "WAVE"
        case .volt: return "CHAIN"
        case .rose: return "PRISM"
        }
    }

    public var weaponDescription: String {
        switch self {
        case .red: return "Hyper fire rate"
        case .amber: return "Piercing rail beam"
        case .cyan: return "Triple fan spread"
        case .green: return "Twin homing bolts"
        case .magenta: return "Spread + piercing rail"
        case .solar: return "Explosive splash blasts"
        case .mint: return "Slows enemies & bolts"
        case .indigo: return "Wide plasma sweepers"
        case .volt: return "Arcs to nearby targets"
        case .rose: return "5-way cosmic barrage"
        }
    }

    public var unlockWave: Int {
        switch self {
        case .red: return 1
        case .amber: return 2
        case .cyan: return 3
        case .green: return 4
        case .magenta: return 5
        case .solar: return 6
        case .mint: return 7
        case .indigo: return 8
        case .volt: return 9
        case .rose: return 10
        }
    }

    /// High-contrast Display-P3 wide-gamut OLED LED color.
    public var color: Color {
        switch self {
        case .red:     return Color(.displayP3, red: 0.90, green: 0.10, blue: 0.14)
        case .amber:   return Color(.displayP3, red: 1.00, green: 0.69, blue: 0.00)
        case .cyan:    return Color(.displayP3, red: 0.00, green: 0.85, blue: 1.00)
        case .green:   return Color(.displayP3, red: 0.22, green: 1.00, blue: 0.08)
        case .magenta: return Color(.displayP3, red: 0.88, green: 0.25, blue: 0.98)
        case .solar:   return Color(.displayP3, red: 1.00, green: 0.37, blue: 0.10)
        case .mint:    return Color(.displayP3, red: 0.18, green: 0.92, blue: 0.66)
        case .indigo:  return Color(.displayP3, red: 0.49, green: 0.36, blue: 1.00)
        case .volt:    return Color(.displayP3, red: 0.93, green: 1.00, blue: 0.00)
        case .rose:    return Color(.displayP3, red: 1.00, green: 0.18, blue: 0.53)
        }
    }

    public static func accent(forWave wave: Int) -> LEDChannel {
        let all = Self.allCases
        return all[max(0, wave - 1) % all.count]
    }

    public static func unlocked(forWave wave: Int) -> [LEDChannel] {
        let count = min(Self.allCases.count, max(1, wave))
        return Array(Self.allCases.prefix(count))
    }
}
