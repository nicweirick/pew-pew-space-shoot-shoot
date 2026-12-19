#if os(watchOS)
import SwiftUI

/// Compact wrist Settings menu for Apple Watch (Crown sensitivity, Auto-Pew, Haptics, OLED Grid, Briefing).
public struct WatchSettingsView: View {
    @Bindable public var settings: GameSettings
    public let store: PersistenceStore
    @State private var confirmReset: Bool = false

    public init(settings: GameSettings, store: PersistenceStore) {
        self.settings = settings
        self.store = store
    }

    public var body: some View {
        List {
            Section("DIFFICULTY") {
                Picker(
                    "Mode",
                    selection: Binding(
                        get: { store.difficultyMode },
                        set: { store.difficultyMode = $0 }
                    )
                ) {
                    ForEach(DifficultyMode.allCases) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                Text(store.difficultyMode.tagline)
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(store.difficultyMode.accentColor)
            }

            Section("CONTROLS") {
                Toggle("Auto-Pew", isOn: $settings.autoFire)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Crown Speed \(String(format: "%.1f×", settings.controlSensitivity))")
                        .font(.system(.caption2, design: .monospaced))
                    Slider(value: $settings.controlSensitivity, in: 0.7...1.8, step: 0.1)
                        .tint(LEDChannel.amber.color)
                }
            }

            Section("FEEL & DISPLAY") {
                Picker("Trophies", selection: $settings.trophySystem) {
                    ForEach(TrophySystem.allCases) { system in
                        Text(system.displayName).tag(system)
                    }
                }
                Toggle("Haptics", isOn: $settings.hapticsEnabled)
                Toggle("LED Grid", isOn: $settings.showLEDGrid)
                Toggle("Screen Shake", isOn: $settings.screenShakeEnabled)
                Toggle("Intro Briefing", isOn: $settings.showBriefing)
            }

            Section("DATA") {
                Button("Reset Progress", role: .destructive) {
                    confirmReset = true
                }
            }
        }
        .font(.system(.caption2, design: .monospaced))
        .navigationTitle("SETTINGS")
        .confirmationDialog("Reset score & \(settings.trophySystem.pluralNoun.lowercased())?", isPresented: $confirmReset) {
            Button("Reset All", role: .destructive) {
                store.resetAllProgress()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
#endif
