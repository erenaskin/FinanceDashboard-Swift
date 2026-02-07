//
//  FinanceWidgetAndProvider.swift
//  FinanceDashboardApp
//
//  Created by Eren AŞKIN on 29.12.2025.
//

import WidgetKit
import SwiftUI
import FinanceDashboardAPI

struct WatchlistEntry: TimelineEntry {
    let date: Date
    let favoriteCoins: [Coin]
    let images: [String: UIImage]
}

struct WatchlistProvider: TimelineProvider {
    func placeholder(in context: Context) -> WatchlistEntry {
        WatchlistEntry(date: Date(), favoriteCoins: [], images: [:])
    }

    func getSnapshot(in context: Context, completion: @escaping (WatchlistEntry) -> ()) {
        completion(WatchlistEntry(date: Date(), favoriteCoins: [], images: [:]))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WatchlistEntry>) -> ()) {
        let favIds = WishlistManager.shared.getFavorites()
        
        NetworkManager.shared.fetchCoins { result in
            if case .success(let allCoins) = result {
                let favCoins = allCoins.filter { favIds.contains($0.id) }
                // Büyük widget için limiti 5'e çıkardık
                let coinsToShow = Array(favCoins.prefix(5))
                
                fetchImages(for: coinsToShow) { imageDict in
                    let entry = WatchlistEntry(date: Date(), favoriteCoins: coinsToShow, images: imageDict)
                    let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600)))
                    completion(timeline)
                }
            } else {
                let entry = WatchlistEntry(date: Date(), favoriteCoins: [], images: [:])
                completion(Timeline(entries: [entry], policy: .atEnd))
            }
        }
    }
    
    private func fetchImages(for coins: [Coin], completion: @escaping ([String: UIImage]) -> Void) {
        let group = DispatchGroup()
        var dict = [String: UIImage]()
        for coin in coins {
            group.enter()
            guard let url = URL(string: coin.image) else { group.leave(); continue }
            URLSession.shared.dataTask(with: url) { data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    dict[coin.id] = image
                }
                group.leave()
            }.resume()
        }
        group.notify(queue: .main) { completion(dict) }
    }
}

struct FinanceWidgetEntryView : View {
    var entry: WatchlistProvider.Entry
    // Widget boyutunu algılamak için Environment değişkeni
    @Environment(\.widgetFamily) var family

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Watchlist")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .padding(.bottom, 6)
            
            if entry.favoriteCoins.isEmpty {
                Spacer()
                Text("No favorites found.").font(.system(size: 11)).foregroundColor(.gray).frame(maxWidth: .infinity)
                Spacer()
            } else {
                // Boyuta göre limit belirleme
                let limit = family == .systemLarge ? 5 : 3
                let displayCoins = Array(entry.favoriteCoins.prefix(limit))
                
                ForEach(displayCoins, id: \.id) { coin in
                    VStack(spacing: 0) {
                        HStack(spacing: 8) {
                            if let uiImage = entry.images[coin.id] {
                                Image(uiImage: uiImage).resizable().scaledToFit().frame(width: 22, height: 22).clipShape(Circle())
                            } else {
                                Circle().fill(Color.gray.opacity(0.2)).frame(width: 22, height: 22)
                            }
                            
                            VStack(alignment: .leading, spacing: 0) {
                                Text(coin.symbol.uppercased()).font(.system(size: 12, weight: .bold))
                                Text(coin.name).font(.system(size: 9)).foregroundColor(.secondary).lineLimit(1)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 1) {
                                Text("$\(coin.currentPrice.formatted())").font(.system(size: 12, weight: .semibold))
                                HStack(spacing: 2) {
                                    Image(systemName: coin.priceChangePercentage24h >= 0 ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill").font(.system(size: 7))
                                    Text("\(String(format: "%.2f", abs(coin.priceChangePercentage24h)))%").font(.system(size: 10, weight: .medium))
                                }.foregroundColor(coin.priceChangePercentage24h >= 0 ? .green : .red)
                            }
                        }
                        .padding(.vertical, family == .systemLarge ? 10 : 5) // Büyük boyda araları biraz daha açtık
                        
                        if coin.id != displayCoins.last?.id {
                            Divider().opacity(0.5)
                        }
                    }
                }
                Spacer()
            }
        }
        .padding(12)
        .containerBackground(for: .widget) { Color(.systemBackground) }
    }
}

struct FinanceWidget: Widget {
    let kind: String = "FinanceWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WatchlistProvider()) { entry in
            FinanceWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Finance Watchlist")
        .description("Track your favorites.")
        // Büyük boy (systemLarge) desteği eklendi
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
