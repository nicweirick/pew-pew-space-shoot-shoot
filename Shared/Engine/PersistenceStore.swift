import Foundation
import Observation

/// Persists Best Score, Earned Space Cocktails, Star Dust, Equipped Pre-Flight Drink,
/// Selected Ship Chassis, and Daily Seed Best Scores locally and syncs across iPhone Duo & Apple Watch.
@MainActor
@Observable
public final class PersistenceStore {
    public private(set) var bestScore: Int = 0
    public private(set) var blitzBestScore: Int = 0
    public private(set) var earnedCocktails: [String: Int] = [:]
    public private(set) var earnedMilestones: [Int: Int] = [:]
    public private(set) var starDust: Int = 0
    public private(set) var equippedCocktailID: String?
    public private(set) var secondaryCocktailID: String?
    public private(set) var selectedShipSkinID: String = ShipSkin.delta.rawValue
    public private(set) var selectedPaletteID: String = DisplayPalette.midnight.rawValue
    public private(set) var discoveredFusions: Set<String> = []
    public private(set) var dailyBestScores: [String: Int] = [:]
    public var difficultyMode: DifficultyMode {
        didSet {
            guard oldValue != difficultyMode else { return }
            defaults.set(difficultyMode.rawValue, forKey: difficultyKey)
            if !isMergingRemote {
                onProgressChanged?()
            }
        }
    }

    /// Optional callback fired whenever progress changes so WatchConnectivity can push updates.
    public var onProgressChanged: (() -> Void)?

    private var isMergingRemote: Bool = false
    private let defaults: UserDefaults
    private let bestScoreKey = "pew_pew_best_score_v1"
    private let blitzBestKey = "pew_pew_blitz_best_v1"
    private let cocktailsKey = "pew_pew_space_bar_v1"
    private let milestonesKey = "pew_pew_milestones_v1"
    private let starDustKey = "pew_pew_star_dust_v1"
    private let equippedCocktailKey = "pew_pew_equipped_cocktail_v1"
    private let secondaryCocktailKey = "pew_pew_secondary_cocktail_v1"
    private let shipSkinKey = "pew_pew_ship_skin_v1"
    private let paletteKey = "pew_pew_display_palette_v1"
    private let fusionsKey = "pew_pew_discovered_fusions_v1"
    private let dailyBestKey = "pew_pew_daily_best_v1"
    private let difficultyKey = "pew_pew_difficulty_mode_v1"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let savedDifficulty = defaults.string(forKey: difficultyKey).flatMap(DifficultyMode.init(rawValue:)) ?? .sober
        self.difficultyMode = savedDifficulty
        self.bestScore = defaults.integer(forKey: bestScoreKey)
        self.blitzBestScore = defaults.integer(forKey: blitzBestKey)
        if let saved = defaults.dictionary(forKey: cocktailsKey) as? [String: Int] {
            self.earnedCocktails = saved
        }
        if let savedM = defaults.dictionary(forKey: milestonesKey) as? [String: Int] {
            var parsed: [Int: Int] = [:]
            for (k, v) in savedM where v > 0 {
                if let w = Int(k), w >= 10, w <= 1000, w % 10 == 0 {
                    parsed[w] = v
                }
            }
            self.earnedMilestones = parsed
        }
        migrateLegacyMilestones()
        self.starDust = defaults.integer(forKey: starDustKey)
        self.equippedCocktailID = defaults.string(forKey: equippedCocktailKey)
        self.secondaryCocktailID = defaults.string(forKey: secondaryCocktailKey)
        if let savedSkin = defaults.string(forKey: shipSkinKey), ShipSkin(rawValue: savedSkin) != nil {
            self.selectedShipSkinID = savedSkin
        }
        if let savedPalette = defaults.string(forKey: paletteKey), DisplayPalette(rawValue: savedPalette) != nil {
            self.selectedPaletteID = savedPalette
        }
        if let savedFusions = defaults.stringArray(forKey: fusionsKey) {
            self.discoveredFusions = Set(savedFusions)
        }
        if let savedDaily = defaults.dictionary(forKey: dailyBestKey) as? [String: Int] {
            self.dailyBestScores = savedDaily
        }
        validateSelections()
    }

    private func migrateLegacyMilestones() {
        for drink in SpaceCocktail.menu {
            let cnt = max(0, earnedCocktails[drink.id] ?? 0)
            for i in 0..<min(cnt, 10) {
                let w = drink.milestone + i * 100
                if (earnedMilestones[w] ?? 0) == 0 {
                    earnedMilestones[w] = 1
                }
            }
        }
    }

    private func persistMilestones() {
        let strMap = Dictionary(uniqueKeysWithValues: earnedMilestones.map { (String($0.key), $0.value) })
        defaults.set(strMap, forKey: milestonesKey)
    }

    public func milestoneCount(forWave wave: Int) -> Int {
        max(0, earnedMilestones[wave] ?? 0)
    }

    public var totalUniqueMilestonesEarned: Int {
        stride(from: 10, through: 1000, by: 10).filter { (earnedMilestones[$0] ?? 0) > 0 }.count
    }

    public var uniqueCocktailsCount: Int {
        SpaceCocktail.menu.filter { (earnedCocktails[$0.id] ?? 0) > 0 }.count
    }

    public var earnedCocktailList: [SpaceCocktail] {
        SpaceCocktail.menu.filter { (earnedCocktails[$0.id] ?? 0) > 0 }
    }

    public var equippedCocktail: SpaceCocktail? {
        guard let id = equippedCocktailID, (earnedCocktails[id] ?? 0) > 0 else { return nil }
        return SpaceCocktail.byID(id)
    }

    public var secondaryCocktail: SpaceCocktail? {
        guard let id = secondaryCocktailID, id != equippedCocktailID, (earnedCocktails[id] ?? 0) > 0 else { return nil }
        return SpaceCocktail.byID(id)
    }

    public var activeFusion: TrophyFusion? {
        TrophyFusion.resolve(primary: equippedCocktail, secondary: secondaryCocktail)
    }

    /// True if the given perk ID is active in EITHER primary Slot 1 or fused Slot 2.
    public func hasPerk(_ id: String) -> Bool {
        equippedCocktail?.id == id || secondaryCocktail?.id == id
    }

    public var selectedShipSkin: ShipSkin {
        ShipSkin(rawValue: selectedShipSkinID) ?? .delta
    }

    public var selectedPalette: DisplayPalette {
        DisplayPalette(rawValue: selectedPaletteID) ?? .midnight
    }

    public var todayDailyBest: Int {
        dailyBestScores[DailySeedHelper.todayKey()] ?? 0
    }

    public func count(for cocktail: SpaceCocktail) -> Int {
        earnedCocktails[cocktail.id] ?? 0
    }

    public func prestigeCount(for cocktail: SpaceCocktail) -> Int {
        max(0, count(for: cocktail) - 1)
    }

    public func isUnlocked(_ skin: ShipSkin) -> Bool {
        skin.isUnlocked(uniqueDrinks: uniqueCocktailsCount, starDust: starDust, bestScore: bestScore)
    }

    public func isUnlocked(_ palette: DisplayPalette) -> Bool {
        palette.isUnlocked(starDust: starDust, bestScore: bestScore)
    }

    public func recordScore(_ score: Int) {
        guard score > bestScore else { return }
        bestScore = score
        defaults.set(bestScore, forKey: bestScoreKey)
        onProgressChanged?()
    }

    public func recordBlitzScore(_ score: Int) {
        guard score > blitzBestScore else { return }
        blitzBestScore = score
        defaults.set(blitzBestScore, forKey: blitzBestKey)
        onProgressChanged?()
    }

    public func recordDailyScore(_ score: Int, key: String = DailySeedHelper.todayKey()) {
        guard score > (dailyBestScores[key] ?? 0) else { return }
        dailyBestScores[key] = score
        defaults.set(dailyBestScores, forKey: dailyBestKey)
        onProgressChanged?()
    }

    public func addStarDust(_ amount: Int) {
        guard amount > 0 else { return }
        starDust += amount
        defaults.set(starDust, forKey: starDustKey)
        onProgressChanged?()
    }

    public func recordCocktail(_ cocktail: SpaceCocktail, completedWave: Int? = nil) {
        earnedCocktails[cocktail.id, default: 0] += 1
        defaults.set(earnedCocktails, forKey: cocktailsKey)
        let targetWave = completedWave ?? cocktail.milestone
        let effWave = SpaceCocktail.effectiveCatalogWave(forWave: targetWave)
        if effWave >= 10 && effWave <= 1000 && effWave % 10 == 0 {
            earnedMilestones[effWave, default: 0] += 1
            persistMilestones()
        }
        // Auto-equip the player's very first drink so they immediately feel Trophy Perks!
        if equippedCocktailID == nil {
            equippedCocktailID = cocktail.id
            defaults.set(cocktail.id, forKey: equippedCocktailKey)
        }
        onProgressChanged?()
    }

    /// 2-Slot Cocktail / Alloy Mixer:
    /// - Tap an unlocked trophy to equip Slot 1
    /// - Tap a second unlocked trophy to MIX into Slot 2 (discovering secret recipes!)
    /// - Tap an already-equipped trophy to remove it
    public func equipCocktail(_ cocktail: SpaceCocktail?) {
        guard let cocktail else {
            equippedCocktailID = nil
            secondaryCocktailID = nil
            defaults.removeObject(forKey: equippedCocktailKey)
            defaults.removeObject(forKey: secondaryCocktailKey)
            onProgressChanged?()
            return
        }
        guard count(for: cocktail) > 0 else { return }

        if equippedCocktailID == cocktail.id {
            equippedCocktailID = secondaryCocktailID
            secondaryCocktailID = nil
        } else if secondaryCocktailID == cocktail.id {
            secondaryCocktailID = nil
        } else if equippedCocktailID == nil {
            equippedCocktailID = cocktail.id
        } else {
            secondaryCocktailID = cocktail.id
        }

        if let id = equippedCocktailID {
            defaults.set(id, forKey: equippedCocktailKey)
        } else {
            defaults.removeObject(forKey: equippedCocktailKey)
        }
        if let sid = secondaryCocktailID {
            defaults.set(sid, forKey: secondaryCocktailKey)
        } else {
            defaults.removeObject(forKey: secondaryCocktailKey)
        }

        if let fusion = activeFusion, fusion.isSecretRecipe {
            discoveredFusions.insert(fusion.id)
            defaults.set(Array(discoveredFusions), forKey: fusionsKey)
        }
        onProgressChanged?()
    }

    public func selectShipSkin(_ skin: ShipSkin) {
        guard isUnlocked(skin) else { return }
        selectedShipSkinID = skin.rawValue
        defaults.set(selectedShipSkinID, forKey: shipSkinKey)
        onProgressChanged?()
    }

    public func selectPalette(_ palette: DisplayPalette) {
        guard isUnlocked(palette) else { return }
        selectedPaletteID = palette.rawValue
        defaults.set(selectedPaletteID, forKey: paletteKey)
        onProgressChanged?()
    }

    public func selectDifficulty(_ mode: DifficultyMode) {
        difficultyMode = mode
    }

    public func syncDictionary() -> [String: Any] {
        let milestonesPayload = Dictionary(uniqueKeysWithValues: earnedMilestones.map { (String($0.key), $0.value) })
        var dict: [String: Any] = [
            "bestScore": bestScore,
            "blitzBestScore": blitzBestScore,
            "cocktails": earnedCocktails,
            "milestones": milestonesPayload,
            "starDust": starDust,
            "shipSkinID": selectedShipSkinID,
            "paletteID": selectedPaletteID,
            "difficultyMode": difficultyMode.rawValue,
            "discoveredFusions": Array(discoveredFusions),
            "dailyBestScores": dailyBestScores,
        ]
        if let equippedCocktailID {
            dict["equippedCocktailID"] = equippedCocktailID
        }
        if let secondaryCocktailID {
            dict["secondaryCocktailID"] = secondaryCocktailID
        }
        return dict
    }

    /// Merges remote progress from paired iPhone or Apple Watch without losing higher counts.
    public func mergeRemote(payload: [String: Any]) {
        isMergingRemote = true
        defer { isMergingRemote = false }

        var didChange = false

        if let remoteBest = payload["bestScore"] as? Int, remoteBest > bestScore {
            bestScore = remoteBest
            defaults.set(bestScore, forKey: bestScoreKey)
            didChange = true
        }
        if let remoteBlitz = payload["blitzBestScore"] as? Int, remoteBlitz > blitzBestScore {
            blitzBestScore = remoteBlitz
            defaults.set(blitzBestScore, forKey: blitzBestKey)
            didChange = true
        }
        if let remoteDust = payload["starDust"] as? Int, remoteDust > starDust {
            starDust = remoteDust
            defaults.set(starDust, forKey: starDustKey)
            didChange = true
        }
        if let remoteCocktails = payload["cocktails"] as? [String: Int] {
            for (id, count) in remoteCocktails where count > (earnedCocktails[id] ?? 0) {
                earnedCocktails[id] = count
                didChange = true
            }
            if didChange {
                defaults.set(earnedCocktails, forKey: cocktailsKey)
            }
        }
        if let remoteMilestones = payload["milestones"] as? [String: Int] {
            var milestonesChanged = false
            for (k, count) in remoteMilestones {
                if let w = Int(k), w >= 10, w <= 1000, w % 10 == 0, count > (earnedMilestones[w] ?? 0) {
                    earnedMilestones[w] = count
                    milestonesChanged = true
                }
            }
            if milestonesChanged {
                persistMilestones()
            }
        }
        migrateLegacyMilestones()
        if let remoteFusions = payload["discoveredFusions"] as? [String] {
            let before = discoveredFusions.count
            discoveredFusions.formUnion(remoteFusions)
            if discoveredFusions.count > before {
                defaults.set(Array(discoveredFusions), forKey: fusionsKey)
            }
        }
        if let remoteDaily = payload["dailyBestScores"] as? [String: Int] {
            var dailyChanged = false
            for (k, v) in remoteDaily where v > (dailyBestScores[k] ?? 0) {
                dailyBestScores[k] = v
                dailyChanged = true
            }
            if dailyChanged {
                defaults.set(dailyBestScores, forKey: dailyBestKey)
            }
        }
        if let remoteEquip = payload["equippedCocktailID"] as? String,
           (earnedCocktails[remoteEquip] ?? 0) > 0 {
            equippedCocktailID = remoteEquip
            defaults.set(remoteEquip, forKey: equippedCocktailKey)
        }
        if let remoteSecond = payload["secondaryCocktailID"] as? String,
           remoteSecond != equippedCocktailID,
           (earnedCocktails[remoteSecond] ?? 0) > 0 {
            secondaryCocktailID = remoteSecond
            defaults.set(remoteSecond, forKey: secondaryCocktailKey)
        }
        if let remoteSkin = payload["shipSkinID"] as? String,
           let skin = ShipSkin(rawValue: remoteSkin),
           isUnlocked(skin) {
            selectedShipSkinID = remoteSkin
            defaults.set(remoteSkin, forKey: shipSkinKey)
        }
        if let remotePal = payload["paletteID"] as? String,
           let pal = DisplayPalette(rawValue: remotePal),
           isUnlocked(pal) {
            selectedPaletteID = remotePal
            defaults.set(remotePal, forKey: paletteKey)
        }
        if let remoteDiff = payload["difficultyMode"] as? String,
           let diff = DifficultyMode(rawValue: remoteDiff) {
            difficultyMode = diff
        }
        validateSelections()
    }

    private func validateSelections() {
        if let id = equippedCocktailID, (earnedCocktails[id] ?? 0) <= 0 {
            equippedCocktailID = nil
        }
        if let sid = secondaryCocktailID, (earnedCocktails[sid] ?? 0) <= 0 || sid == equippedCocktailID {
            secondaryCocktailID = nil
        }
        if !isUnlocked(selectedShipSkin) {
            selectedShipSkinID = ShipSkin.delta.rawValue
        }
        if !isUnlocked(selectedPalette) {
            selectedPaletteID = DisplayPalette.midnight.rawValue
        }
    }

    /// Clears saved high score, Space Bar trophies, Star Dust, Fusions, Palettes, and Daily records when confirmed in Settings.
    public func resetAllProgress() {
        bestScore = 0
        blitzBestScore = 0
        earnedCocktails = [:]
        earnedMilestones = [:]
        starDust = 0
        equippedCocktailID = nil
        secondaryCocktailID = nil
        selectedShipSkinID = ShipSkin.delta.rawValue
        selectedPaletteID = DisplayPalette.midnight.rawValue
        discoveredFusions = []
        dailyBestScores = [:]
        defaults.removeObject(forKey: bestScoreKey)
        defaults.removeObject(forKey: blitzBestKey)
        defaults.removeObject(forKey: cocktailsKey)
        defaults.removeObject(forKey: milestonesKey)
        defaults.removeObject(forKey: starDustKey)
        defaults.removeObject(forKey: equippedCocktailKey)
        defaults.removeObject(forKey: secondaryCocktailKey)
        defaults.removeObject(forKey: shipSkinKey)
        defaults.removeObject(forKey: paletteKey)
        defaults.removeObject(forKey: fusionsKey)
        defaults.removeObject(forKey: dailyBestKey)
        onProgressChanged?()
    }
}
