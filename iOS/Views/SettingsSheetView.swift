import SwiftUI

/// Dot-matrix OLED Settings sheet for iPhone & iPhone Duo.
public struct SettingsSheetView: View {
    @Bindable public var settings: GameSettings
    public let store: PersistenceStore
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset: Bool = false

    public init(settings: GameSettings, store: PersistenceStore) {
        self.settings = settings
        self.store = store
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section("DIFFICULTY") {
                    Picker(
                        "Difficulty",
                        selection: Binding(
                            get: { store.difficultyMode },
                            set: { store.difficultyMode = $0 }
                        )
                    ) {
                        ForEach(DifficultyMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(store.difficultyMode.tagline)
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(store.difficultyMode.accentColor)
                }

                Section("AUDIO & SYNTH") {
                    Toggle("Live Synth Soundtrack (BGM)", isOn: $settings.musicEnabled)
                    if settings.musicEnabled {
                        Picker("Synth Genre", selection: $settings.synthGenre) {
                            ForEach(SynthGenre.allCases) { genre in
                                Text(genre.displayName).tag(genre)
                            }
                        }
                        .pickerStyle(.segmented)

                        Text(settings.synthGenre.subtitle)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("MUSIC INTENSITY")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.secondary)
                            Picker("Music Intensity", selection: $settings.musicIntensity) {
                                ForEach(MusicIntensity.allCases) { layer in
                                    Text(layer.displayName).tag(layer)
                                }
                            }
                            .pickerStyle(.segmented)
                            Text(settings.musicIntensity.subtitle)
                                .font(.system(size: 9.5, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Music Volume")
                                Spacer()
                                Text("\(Int(settings.musicVolume * 100))%")
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $settings.musicVolume, in: 0...1, step: 0.05)
                                .tint(LEDChannel.cyan.color)
                        }
                    }

                    Toggle("Sound Effects (SFX)", isOn: $settings.sfxEnabled)
                    if settings.sfxEnabled {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("SFX Volume")
                                Spacer()
                                Text("\(Int(settings.sfxVolume * 100))%")
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $settings.sfxVolume, in: 0...1, step: 0.05)
                                .tint(LEDChannel.red.color)
                        }
                    }
                }

                Section("CONTROLS & FEEL") {
                    Toggle("Auto-Pew (Auto-Fire)", isOn: $settings.autoFire)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Steering Sensitivity")
                            Spacer()
                            Text(String(format: "%.1f×", settings.controlSensitivity))
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $settings.controlSensitivity, in: 0.7...1.8, step: 0.1)
                            .tint(LEDChannel.amber.color)
                    }
                    Toggle("Haptic Feedback", isOn: $settings.hapticsEnabled)
                }

                Section("DISPLAY & IMMERSION") {
                    Picker("Trophy System", selection: $settings.trophySystem) {
                        ForEach(TrophySystem.allCases) { system in
                            Text(system.displayName).tag(system)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("OLED Dot-Matrix Grid", isOn: $settings.showLEDGrid)
                    Toggle("Screen Shake", isOn: $settings.screenShakeEnabled)
                    Toggle("Mission Briefing Intro", isOn: $settings.showBriefing)
                }

                Section("DATA") {
                    Button(role: .destructive) {
                        confirmReset = true
                    } label: {
                        HStack {
                            Text("Reset Score & \(settings.trophySystem.cabinetTitle)")
                            Spacer()
                            Text("\(store.uniqueCocktailsCount)/\(SpaceCocktail.menu.count)")
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .font(.system(.subheadline, design: .monospaced))
            .scrollContentBackground(.hidden)
            .background(Color(red: 0.04, green: 0.04, blue: 0.04))
            .navigationTitle("SETTINGS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("DONE") { dismiss() }
                        .font(.system(.caption, design: .monospaced).weight(.bold))
                }
            }
            .confirmationDialog(
                "Reset all saved progress?",
                isPresented: $confirmReset,
                titleVisibility: .visible
            ) {
                Button("Reset Score & \(settings.trophySystem.cabinetTitle)", role: .destructive) {
                    store.resetAllProgress()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This clears your high score, Star Dust, and all earned \(settings.trophySystem.pluralNoun.lowercased()) on this device.")
            }
        }
        .preferredColorScheme(.dark)
    }
}
