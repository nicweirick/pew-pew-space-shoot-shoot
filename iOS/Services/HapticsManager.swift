#if os(iOS)
import UIKit

/// Tactile haptics tuned for iPhone & iPhone Duo with distinct textures for
/// Overdrive lasers, Boss charges, OLED shield breaks, Sector Events, and fizzy Cocktail pours.
@MainActor
public final class HapticsManager {
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notification = UINotificationFeedbackGenerator()

    public init() {
        lightImpact.prepare()
        rigidImpact.prepare()
        heavyImpact.prepare()
        notification.prepare()
    }

    public func handle(_ event: GameEvent) {
        switch event {
        case .pew(let channel):
            // Subtle crisp micro-tick when firing an LED Overdrive weapon
            if channel != nil {
                rigidImpact.impactOccurred(intensity: 0.22)
            }
        case .explosion(let big):
            if big {
                heavyImpact.impactOccurred(intensity: 0.92)
            } else {
                lightImpact.impactOccurred(intensity: 0.45)
            }
        case .playerHit:
            notification.notificationOccurred(.error)
        case .shieldBreak:
            rigidImpact.impactOccurred(intensity: 0.85)
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 55_000_000)
                self?.lightImpact.impactOccurred(intensity: 0.5)
            }
        case .chainPip:
            lightImpact.impactOccurred(intensity: 0.62)
        case .overdrive:
            heavyImpact.impactOccurred(intensity: 1.0)
        case .bossCharge:
            heavyImpact.impactOccurred(intensity: 0.75)
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 90_000_000)
                self?.rigidImpact.impactOccurred(intensity: 0.65)
            }
        case .sectorEvent:
            rigidImpact.impactOccurred(intensity: 0.7)
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 75_000_000)
                self?.rigidImpact.impactOccurred(intensity: 0.7)
            }
        case .cocktailUnlocked:
            // Fizzy sparkling cocktail pour haptic cascade
            notification.notificationOccurred(.success)
            Task { @MainActor [weak self] in
                for step in 0..<3 {
                    try? await Task.sleep(nanoseconds: UInt64(90_000_000 + step * 55_000_000))
                    self?.lightImpact.impactOccurred(intensity: 0.35 + CGFloat(step) * 0.12)
                }
            }
        case .powerUp:
            lightImpact.impactOccurred(intensity: 0.7)
        case .gameOver:
            notification.notificationOccurred(.warning)
        case .marchBeat, .briefingBlip:
            break
        }
    }
}
#endif
