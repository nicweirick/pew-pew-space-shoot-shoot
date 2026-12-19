import SwiftUI

/// Interactive Periodic Table display for all 100 unique rewards across Levels 10–1000
/// (Space Drinks or Periodic Table & Cosmic Space Units).
/// Tap any reward cell to read its description, see the exact level it came from,
/// and jump straight into replaying that level.
public struct PeriodicRewardTableView: View {
    public let store: PersistenceStore
    @Bindable public var settings: GameSettings
    public var onReplayLevel: ((Int) -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var selectedWave: Int = 10
    @State private var filter: TableFilter = .all

    public enum TableFilter: String, CaseIterable, Identifiable {
        case all = "ALL 100"
        case earned = "EARNED"
        case firstHalf = "LV 10–500"
        case secondHalf = "LV 510–1000"

        public var id: String { rawValue }
    }

    private let romanGroups = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]

    public init(
        store: PersistenceStore,
        settings: GameSettings = GameSettings(),
        onReplayLevel: ((Int) -> Void)? = nil
    ) {
        self.store = store
        self.settings = settings
        self.onReplayLevel = onReplayLevel
    }

    private var system: TrophySystem { settings.trophySystem }

    private var visibleWaves: [Int] {
        let all = Array(stride(from: 10, through: 1000, by: 10))
        switch filter {
        case .all:
            return all
        case .earned:
            return all.filter { store.milestoneCount(forWave: $0) > 0 }
        case .firstHalf:
            return all.filter { $0 <= 500 }
        case .secondHalf:
            return all.filter { $0 > 500 }
        }
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                // Theme Switcher (Space Drinks <-> Space Units)
                Picker("Trophy System", selection: $settings.trophySystem) {
                    ForEach(TrophySystem.allCases) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)

                // Selected Reward Inspector Card
                inspectorCard(forWave: selectedWave)
                    .padding(.horizontal, 16)

                // Filter Strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(TableFilter.allCases) { tab in
                            let active = filter == tab
                            let label = tab == .earned
                                ? "EARNED (\(store.totalUniqueMilestonesEarned))"
                                : tab.rawValue
                            Button {
                                filter = tab
                                if !visibleWaves.contains(selectedWave), let first = visibleWaves.first {
                                    selectedWave = first
                                }
                            } label: {
                                Text(label)
                                    .font(.system(size: 10.5, weight: active ? .bold : .medium, design: .monospaced))
                                    .foregroundStyle(active ? .white : .white.opacity(0.6))
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule().fill(active ? Color.white.opacity(0.14) : Color.clear)
                                    )
                                    .overlay(
                                        Capsule().strokeBorder(active ? Color.white : Color.white.opacity(0.2), lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }

                // Periodic Table Grid
                ScrollView(.vertical, showsIndicators: true) {
                    if filter == .earned {
                        earnedGrid
                    } else {
                        periodicMatrixGrid
                    }
                }
            }
            .padding(.top, 10)
            .background(Color(red: 0.05, green: 0.05, blue: 0.06).ignoresSafeArea())
            .navigationTitle(system == .elements ? "PERIODIC TABLE · UNITS" : "PERIODIC TABLE · DRINKS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("\(store.totalUniqueMilestonesEarned)/100")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(system == .elements ? LEDChannel.cyan.color : LEDChannel.green.color)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("DONE") { dismiss() }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                }
            }
            .onAppear {
                // Default to highest earned milestone, or LV 10 if none unlocked yet
                if let highest = stride(from: 1000, through: 10, by: -10).first(where: { store.milestoneCount(forWave: $0) > 0 }) {
                    selectedWave = highest
                } else {
                    selectedWave = 10
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func inspectorCard(forWave wave: Int) -> some View {
        let drink = SpaceCocktail.forCompletedWave(wave)
        let count = store.milestoneCount(forWave: wave)
        let unlocked = count > 0
        let accent = drink.tieredColor(forWave: wave)
        let meta = SpaceCocktail.periodicSymbol(forWave: wave, system: system)
        let slot = SpaceCocktail.milestoneIndex(forWave: wave)
        let name = drink.tieredDisplayName(forWave: wave, system: system)
        let tagline = drink.tieredTagline(forWave: wave, system: system)
        let desc = drink.tieredEncouragement(forWave: wave, system: system)

        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(red: 0.03, green: 0.03, blue: 0.04))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                        )
                    DotMatrixCocktailIcon(
                        cocktail: drink,
                        unlocked: unlocked,
                        trophySystem: system,
                        size: 56,
                        completedWave: wave
                    )
                }
                .frame(width: 72, height: 72)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("LEVEL \(wave)")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(unlocked ? accent : .white.opacity(0.75))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(unlocked ? accent.opacity(0.2) : Color.white.opacity(0.08)))

                        Text("#\(slot)/100")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.65))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.white.opacity(0.06)))

                        Text(unlocked ? (count > 1 ? "EARNED ×\(count)" : "EARNED") : "LOCKED")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(unlocked ? LEDChannel.green.color : .white.opacity(0.45))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(unlocked ? LEDChannel.green.color.opacity(0.16) : Color.white.opacity(0.06)))
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(unlocked ? name : "MYSTERY \(system.singularNoun) · LV \(wave)")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundStyle(unlocked ? accent : .white.opacity(0.55))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text(unlocked ? "\(meta.symbol) (\(meta.number))" : "?")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(unlocked ? accent.opacity(0.85) : .white.opacity(0.35))
                    }

                    Text(unlocked ? "\(tagline) · FROM LEVEL \(wave)" : "SECTOR \((wave - 1) / 100 + 1) · LEVEL \(wave) BOSS MILESTONE")
                        .font(.system(size: 9.5, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)

                    Text(unlocked
                        ? desc
                        : "Clear Level \(wave) to unlock this \(system == .elements ? "Space Unit" : "Space Drink"), read its full note, and enable direct level replay.")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.88))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Divider().overlay(Color.white.opacity(0.1))

            HStack {
                HStack(spacing: 6) {
                    Button {
                        stepSelection(-1)
                    } label: {
                        Text("◀ PREV")
                            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.white.opacity(0.06)))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                    }
                    .buttonStyle(.plain)

                    Button {
                        stepSelection(1)
                    } label: {
                        Text("NEXT ▶")
                            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.white.opacity(0.06)))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                Button {
                    guard unlocked else { return }
                    dismiss()
                    onReplayLevel?(wave)
                } label: {
                    Text(unlocked ? "▶ REPLAY LEVEL \(wave)" : "🔒 CLEAR LV \(wave)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(unlocked ? Color.black : Color.white.opacity(0.45))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(unlocked ? accent : Color.white.opacity(0.08)))
                }
                .buttonStyle(.plain)
                .disabled(!unlocked || onReplayLevel == nil)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(unlocked ? accent.opacity(0.08) : Color.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(unlocked ? accent.opacity(0.45) : Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private var earnedGrid: some View {
        Group {
            if visibleWaves.isEmpty {
                Text("No rewards earned yet — clear Level 10 to light up your first Periodic Table cell!")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [5, 5]))
                            .foregroundStyle(Color.white.opacity(0.18))
                    )
                    .padding(.horizontal, 16)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 8)], spacing: 8) {
                    ForEach(visibleWaves, id: \.self) { wave in
                        periodicCell(forWave: wave)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
    }

    private var periodicMatrixGrid: some View {
        let startPeriod = filter == .secondHalf ? 5 : 0
        let endPeriod = filter == .firstHalf ? 5 : 10
        return ScrollView(.horizontal, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 6) {
                // Group Header Row (I..X)
                HStack(spacing: 5) {
                    Text("LV")
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.4))
                        .frame(width: 30)
                    ForEach(romanGroups, id: \.self) { group in
                        Text(group)
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.42))
                            .frame(width: 60)
                    }
                }

                // 10 Periods (10 rows x 10 columns = 100 unique milestones)
                ForEach(startPeriod..<endPeriod, id: \.self) { period in
                    HStack(spacing: 5) {
                        VStack(spacing: 1) {
                            Text("P\(period + 1)")
                                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            Text("\(period * 100 + 10)")
                                .font(.system(size: 7.5, design: .monospaced))
                                .opacity(0.7)
                        }
                        .foregroundStyle(.white.opacity(0.4))
                        .frame(width: 30)

                        ForEach(0..<10, id: \.self) { col in
                            let wave = period * 100 + (col + 1) * 10
                            periodicCell(forWave: wave)
                                .frame(width: 60)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 22)
        }
    }

    @ViewBuilder
    private func periodicCell(forWave wave: Int) -> some View {
        let drink = SpaceCocktail.forCompletedWave(wave)
        let count = store.milestoneCount(forWave: wave)
        let unlocked = count > 0
        let isSelected = selectedWave == wave
        let accent = drink.tieredColor(forWave: wave)
        let meta = SpaceCocktail.periodicSymbol(forWave: wave, system: system)
        let shortName = drink.tieredShortName(forWave: wave, system: system)

        Button {
            selectedWave = wave
        } label: {
            VStack(spacing: 2) {
                HStack(spacing: 2) {
                    Text("\(wave)")
                        .font(.system(size: 8, weight: .medium, design: .monospaced))
                        .foregroundStyle(unlocked ? .white.opacity(0.78) : .white.opacity(0.32))
                    Spacer(minLength: 0)
                    Text(unlocked && count > 1 ? "×\(count)" : meta.number)
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(unlocked ? accent : .white.opacity(0.25))
                }

                Text(unlocked ? meta.symbol : "?")
                    .font(.system(size: 16, weight: .heavy, design: .monospaced))
                    .foregroundStyle(unlocked ? accent : .white.opacity(0.2))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.vertical, 1)

                Text(unlocked ? shortName : "LOCKED")
                    .font(.system(size: 7.5, weight: .medium, design: .monospaced))
                    .foregroundStyle(unlocked ? .white.opacity(0.85) : .white.opacity(0.26))
                    .lineLimit(1)
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 5)
            .frame(minHeight: 62)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(unlocked ? accent.opacity(0.14) : Color.white.opacity(0.02))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(
                        isSelected ? Color.white : (unlocked ? accent.opacity(0.6) : Color.white.opacity(0.12)),
                        style: StrokeStyle(lineWidth: isSelected ? 2 : 1, dash: unlocked || isSelected ? [] : [3, 3])
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func stepSelection(_ delta: Int) {
        let list = visibleWaves
        guard !list.isEmpty else { return }
        if let idx = list.firstIndex(of: selectedWave) {
            selectedWave = list[(idx + delta + list.count) % list.count]
        } else {
            selectedWave = list[0]
        }
    }
}
