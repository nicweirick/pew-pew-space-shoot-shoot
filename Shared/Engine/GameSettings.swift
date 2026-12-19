import Foundation
import Observation

/// Persistent player preferences shared across iPhone, iPhone Duo, and Apple Watch.
@MainActor
@Observable
public final class GameSettings {
    private let defaults: UserDefaults

    public var musicEnabled: Bool {
        didSet { defaults.set(musicEnabled, forKey: Keys.musicEnabled) }
    }
    public var musicVolume: Double {
        didSet { defaults.set(musicVolume, forKey: Keys.musicVolume) }
    }
    public var sfxEnabled: Bool {
        didSet { defaults.set(sfxEnabled, forKey: Keys.sfxEnabled) }
    }
    public var sfxVolume: Double {
        didSet { defaults.set(sfxVolume, forKey: Keys.sfxVolume) }
    }
    public var autoFire: Bool {
        didSet { defaults.set(autoFire, forKey: Keys.autoFire) }
    }
    public var controlSensitivity: Double {
        didSet { defaults.set(controlSensitivity, forKey: Keys.controlSensitivity) }
    }
    public var hapticsEnabled: Bool {
        didSet { defaults.set(hapticsEnabled, forKey: Keys.hapticsEnabled) }
    }
    public var showLEDGrid: Bool {
        didSet { defaults.set(showLEDGrid, forKey: Keys.showLEDGrid) }
    }
    public var screenShakeEnabled: Bool {
        didSet { defaults.set(screenShakeEnabled, forKey: Keys.screenShakeEnabled) }
    }
    public var showBriefing: Bool {
        didSet { defaults.set(showBriefing, forKey: Keys.showBriefing) }
    }
    public var trophySystem: TrophySystem {
        didSet { defaults.set(trophySystem.rawValue, forKey: Keys.trophySystem) }
    }
    public var synthGenre: SynthGenre {
        didSet { defaults.set(synthGenre.rawValue, forKey: Keys.synthGenre) }
    }
    public var musicIntensity: MusicIntensity {
        didSet { defaults.set(musicIntensity.rawValue, forKey: Keys.musicIntensity) }
    }

    private enum Keys {
        static let musicEnabled = "pew_set_music_enabled"
        static let musicVolume = "pew_set_music_volume"
        static let sfxEnabled = "pew_set_sfx_enabled"
        static let sfxVolume = "pew_set_sfx_volume"
        static let autoFire = "pew_set_auto_fire"
        static let controlSensitivity = "pew_set_sensitivity"
        static let hapticsEnabled = "pew_set_haptics"
        static let showLEDGrid = "pew_set_led_grid"
        static let screenShakeEnabled = "pew_set_shake"
        static let showBriefing = "pew_set_briefing"
        static let trophySystem = "pew_set_trophy_system"
        static let synthGenre = "pew_set_synth_genre"
        static let musicIntensity = "pew_set_music_intensity"
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.musicEnabled = defaults.object(forKey: Keys.musicEnabled) as? Bool ?? true
        self.musicVolume = defaults.object(forKey: Keys.musicVolume) as? Double ?? 0.85
        self.sfxEnabled = defaults.object(forKey: Keys.sfxEnabled) as? Bool ?? true
        self.sfxVolume = defaults.object(forKey: Keys.sfxVolume) as? Double ?? 0.90
        self.autoFire = defaults.object(forKey: Keys.autoFire) as? Bool ?? true
        self.controlSensitivity = defaults.object(forKey: Keys.controlSensitivity) as? Double ?? 1.0
        self.hapticsEnabled = defaults.object(forKey: Keys.hapticsEnabled) as? Bool ?? true
        self.showLEDGrid = defaults.object(forKey: Keys.showLEDGrid) as? Bool ?? true
        self.screenShakeEnabled = defaults.object(forKey: Keys.screenShakeEnabled) as? Bool ?? true
        self.showBriefing = defaults.object(forKey: Keys.showBriefing) as? Bool ?? true
        let savedSystem = defaults.string(forKey: Keys.trophySystem)
        self.trophySystem = savedSystem.flatMap(TrophySystem.init(rawValue:)) ?? .drinks
        let savedGenre = defaults.string(forKey: Keys.synthGenre)
        self.synthGenre = savedGenre.flatMap(SynthGenre.init(rawValue:)) ?? .tronGrid
        let savedIntensity = defaults.string(forKey: Keys.musicIntensity)
        self.musicIntensity = savedIntensity.flatMap(MusicIntensity.init(rawValue:)) ?? .auto
    }
}
