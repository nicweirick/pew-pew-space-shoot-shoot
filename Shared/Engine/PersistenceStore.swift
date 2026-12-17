import Foundation
import Observation

/// Persists Best Score, Earned Space Cocktails, Star Dust, Equipped Pre-Flight Drink,
/// Selected Ship Chassis, and Daily Seed Best Scores locally and syncs across iPhone Duo & Apple Watch.
@MainActor
@Observable
public final class PersistenceStore {
    public private(set) var bestScore: Int = 0
    public private(set) var earnedCocktails: [String: Int] = [:]
    public private(set) var starDust: Int = 0
    public private(set) var equippedCocktailID: String?
    public private(set) var selectedShipSkinID: String = ShipSkin.delta.rawValue
    public private(set) var dailyBestScores: [String: Int] = [:]

    /// Optional callback fired whenever progress changes so WatchConnectivity can push updates.
    public var onProgressChanged: (() -> Void)?

    private let defaults: UserDefaults
    private let bestScoreKey = "pew_pew_best_score_v1"
    private let cocktailsKey = "pew_pew_space_bar_v1"
    private let starDustKey = "pew_pew_star_dust_v1"
    private let equippedCocktailKey = "pew_pew_equipped_cocktail_v1"
    private let shipSkinKey = "pew_pew_ship_skin_v1"
    private let dailyBestKey = "pew_pew_daily_best_v1"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.bestScore = defaults.integer(forKey: bestScoreKey)
        if let saved = defaults.dictionary(forKey: cocktailsKey) as? [String: Int] {
            self.earnedCocktails = saved
        }
        self.starDust = defaults.integer(forKey: starDustKey)
        self.equippedCocktailID = defaults.string(forKey: equippedCocktailKey)
        if let savedSkin = defaults.string(forKey: shipSkinKey), ShipSkin(rawValue: savedSkin) != nil {
            self.selectedShipSkinID = savedSkin
        }
        if let savedDaily = defaults.dictionary(forKey: dailyBestKey) as? [String: Int] {
            self.dailyBestScores = savedDaily
        }
        validateSelections()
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

    public var selectedShipSkin: ShipSkin {
        ShipSkin(rawValue: selectedShipSkinID) ?? .delta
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

    public func recordScore(_ score: Int) {
        guard score > bestScore else { return }
        bestScore = score
        defaults.set(bestScore, forKey: bestScoreKey)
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

    public func recordCocktail(_ cocktail: SpaceCocktail) {
        earnedCocktails[cocktail.id, default: 0] += 1
        defaults.set(earnedCocktails, forKey: cocktailsKey)
        // Auto-equip the player's very first drink so they immediately feel Cocktail Perks!
        if equippedCocktailID == nil {
            equippedCocktailID = cocktail.id
            defaults.set(cocktail.id, forKey: equippedCocktailKey)
        }
        onProgressChanged?()
    }

    public func equipCocktail(_ cocktail: SpaceCocktail?) {
        if let cocktail {
            guard count(for: cocktail) > 0 else { return }
            if equippedCocktailID == cocktail.id {
                equippedCocktailID = nil
                defaults.removeObject(forKey: equippedCocktailKey)
            } else {
                equippedCocktailID = cocktail.id
                defaults.set(cocktail.id, forKey: equippedCocktailKey)
            }
        } else {
            equippedCocktailID = nil
            defaults.removeObject(forKey: equippedCocktailKey)
        }
        onProgressChanged?()
    }

    public func selectShipSkin(_ skin: ShipSkin) {
        guard isUnlocked(skin) else { return }
        selectedShipSkinID = skin.rawValue
        defaults.set(selectedShipSkinID, forKey: shipSkinKey)
        onProgressChanged?()
    }

    public func syncDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "bestScore": bestScore,
            "cocktails": earnedCocktails,
            "starDust": starDust,
            "shipSkinID": selectedShipSkinID,
            "dailyBestScores": dailyBestScores,
        ]
        if let equippedCocktailID {
            dict["equippedCocktailID"] = equippedCocktailID
        }
        return dict
    }

    /// Merges remote progress from paired iPhone or Apple Watch without losing higher counts.
    public func mergeRemote(payload: [String: Any]) {
        var didChange = false

        if let remoteBest = payload["bestScore"] as? Int, remoteBest > bestScore {
            bestScore = remoteBest
            defaults.set(bestScore, forKey: bestScoreKey)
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
        if let remoteSkin = payload["shipSkinID"] as? String,
           let skin = ShipSkin(rawValue: remoteSkin),
           isUnlocked(skin) {
            selectedShipSkinID = remoteSkin
            defaults.set(remoteSkin, forKey: shipSkinKey)
        }
        validateSelections()
    }

    private func validateSelections() {
        if let id = equippedCocktailID, (earnedCocktails[id] ?? 0) <= 0 {
            equippedCocktailID = nil
        }
        if !isUnlocked(selectedShipSkin) {
            selectedShipSkinID = ShipSkin.delta.rawValue
        }
    }

    /// Clears saved high score, Space Bar trophies, Star Dust, and Daily records when confirmed by the player in Settings.
    public func resetAllProgress() {
        bestScore = 0
        earnedCocktails = [:]
        starDust = 0
        equippedCocktailID = nil
        selectedShipSkinID = ShipSkin.delta.rawValue
        dailyBestScores = [:]
        defaults.removeObject(forKey: bestScoreKey)
        defaults.removeObject(forKey: cocktailsKey)
        defaults.removeObject(forKey: starDustKey)
        defaults.removeObject(forKey: equippedCocktailKey)
        defaults.removeObject(forKey: shipSkinKey)
        defaults.removeObject(forKey: dailyBestKey)
        onProgressChanged?()
    }
}
