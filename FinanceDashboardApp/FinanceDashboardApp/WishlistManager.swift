//
//  WishlistManager.swift
//  FinanceDashboardApp
//
//  Created by Eren AŞKIN on 29.12.2025.
//

import Foundation
import WidgetKit

class WishlistManager {
    static let shared = WishlistManager()
    // ÖNEMLİ: Kendi App Group ID'ni buraya yaz
    private let defaults = UserDefaults(suiteName: "group.com.erenaskin.FinanceApp")
    private let key = "favorite_coins"

    func getFavorites() -> Set<String> {
        let array = defaults?.stringArray(forKey: key) ?? []
        return Set(array)
    }
    func isFavorite(coinId: String) -> Bool {
        return getFavorites().contains(coinId)
    }

    func toggleFavorite(coinId: String) {
        var favorites = getFavorites()
        if favorites.contains(coinId) {
            favorites.remove(coinId)
        } else {
            favorites.insert(coinId)
        }
        defaults?.set(Array(favorites), forKey: key)
        
        // ÖNEMLİ: Favori değiştiğinde Widget'ı uyar
        WidgetCenter.shared.reloadAllTimelines()
    }
}
