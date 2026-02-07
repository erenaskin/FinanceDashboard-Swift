//
//  Coin.swift
//  FinanceDashboardAPI
//
//  Created by Eren AŞKIN on 28.12.2025.
//

import Foundation

public struct Coin: Codable {
    public let id, symbol, name: String
    public let image: String
    public let currentPrice: Double
    public let marketCap, marketCapRank: Double?
    public let fullyDilutedValuation: Double?
    public let totalVolume, high24h, low24h: Double?
    public let priceChange24h, priceChangePercentage24h: Double
    public let marketCapChange24h, marketCapChangePercentage24h: Double?
    public let circulatingSupply, totalSupply, maxSupply: Double?
    public let ath, athChangePercentage: Double?
    public let athDate: String?
    public let atl, atlChangePercentage: Double?
    public let atlDate: String?
    public let sparklineIn7D: Sparkline?

    enum CodingKeys: String, CodingKey {
        case id, symbol, name, image, ath, atl
        case currentPrice = "current_price"
        case marketCap = "market_cap"
        case marketCapRank = "market_cap_rank"
        case fullyDilutedValuation = "fully_diluted_valuation"
        case totalVolume = "total_volume"
        case high24h = "high_24h"
        case low24h = "low_24h"
        case priceChange24h = "price_change_24h"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case marketCapChange24h = "market_cap_change_24h"
        case marketCapChangePercentage24h = "market_cap_change_percentage_24h"
        case circulatingSupply = "circulating_supply"
        case totalSupply = "total_supply"
        case maxSupply = "max_supply"
        case athChangePercentage = "ath_change_percentage"
        case athDate = "ath_date"
        case atlChangePercentage = "atl_change_percentage"
        case atlDate = "atl_date"
        case sparklineIn7D = "sparkline_in_7d"
    }
}
public struct Sparkline: Codable {
    public let price: [Double]?
}
