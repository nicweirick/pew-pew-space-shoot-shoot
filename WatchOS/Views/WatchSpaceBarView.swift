#if os(watchOS)
import SwiftUI

/// Digital-Crown scrollable Space Bar / Element Vault cabinet on Apple Watch.
public struct WatchSpaceBarView: View {
    public let store: PersistenceStore
    public var trophySystem: TrophySystem = .drinks

    public init(store: PersistenceStore, trophySystem: TrophySystem = .drinks) {
        self.store = store
        self.trophySystem = trophySystem
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Text(trophySystem.cabinetTitle)
                    .font(.system(.headline, design: .monospaced).weight(.bold))
                    .foregroundStyle(.white)

                Text("1 EVERY 10 LVLS")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.55))

                ForEach(SpaceCocktail.menu) { drink in
                    let count = store.count(for: drink)
                    let unlocked = count > 0
                    let highestWave = drink.highestUnlockedWave(forCount: count)
                    HStack(spacing: 10) {
                        DotMatrixCocktailIcon(cocktail: drink, unlocked: unlocked, trophySystem: trophySystem, size: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(unlocked ? drink.tieredShortName(forWave: highestWave, system: trophySystem) : "LEVEL \(drink.milestone)")
                                .font(.system(.caption2, design: .monospaced).weight(.bold))
                                .foregroundStyle(unlocked ? drink.liquidColor : .white.opacity(0.4))
                            Text(unlocked ? "\(trophySystem.earnedVerb) ×\(count)" : (trophySystem == .elements ? drink.spaceUnit.badge : "LOCKED"))
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(.white.opacity(unlocked ? 0.65 : 0.25))
                        }
                        Spacer()
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.white.opacity(unlocked ? 0.08 : 0.03))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(unlocked ? drink.liquidColor.opacity(0.4) : Color.white.opacity(0.08), lineWidth: 1)
                    )
                }
            }
            .padding(.horizontal, 6)
        }
        .background(Color.black.ignoresSafeArea())
    }
}
#endif
