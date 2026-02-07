//
//  NetworkManager.swift
//  FinanceDashboardAPI
//
//  Created by Eren AŞKIN on 28.12.2025.
//

import Foundation

public class NetworkManager {
    public static let shared = NetworkManager()
    
    private let apiKey = "CG-iUwN7UVpv8vEmsGuSPehdTqN"
    
    private init() {}

    public func fetchCoins(completion: @escaping (Result<[Coin], Error>) -> Void) {
        // CoinGecko Demo API kullanıyorsan URL farklı olabilir, genel yapıyı kuruyoruz
        let urlString = "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&sparkline=true&order=market_cap_desc&per_page=20&page=1"
        
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        // API Key'i Header olarak ekliyoruz (CoinGecko için 'x-cg-demo-api-key' yaygındır)
        request.addValue(apiKey, forHTTPHeaderField: "x-cg-demo-api-key")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else { return }
            do {
                let coins = try JSONDecoder().decode([Coin].self, from: data)
                DispatchQueue.main.async { completion(.success(coins)) }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    public func fetchHistory(coinId: String, days: String, completion: @escaping (Result<MarketChart, Error>) -> Void) {
        let urlString = "https://api.coingecko.com/api/v3/coins/\(coinId)/market_chart?vs_currency=usd&days=\(days)"
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.addValue(apiKey, forHTTPHeaderField: "x-cg-demo-api-key")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error { completion(.failure(error)); return }
            guard let data = data else { return }
            do {
                let chartData = try JSONDecoder().decode(MarketChart.self, from: data)
                DispatchQueue.main.async { completion(.success(chartData)) }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
