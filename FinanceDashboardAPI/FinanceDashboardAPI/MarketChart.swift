//
//  MarketChart.swift
//  FinanceDashboardAPI
//
//  Created by Eren AŞKIN on 29.12.2025.
//

import Foundation

public struct MarketChart: Codable {
    public let prices: [[Double]] // [Timestamp, Price]
    
    // Fiyat ve Tarih ikilisini tuple olarak dönen helper
    public var chartData: [(date: Date, price: Double)] {
        return prices.compactMap { point in
            guard point.count == 2 else { return nil }
            return (Date(timeIntervalSince1970: point[0] / 1000), point[1])
        }
    }
}
