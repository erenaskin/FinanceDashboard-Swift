//
//  CoinDetailViewController.swift
//  FinanceDashboardApp
//
//  Created by Eren AŞKIN on 28.12.2025.
//

import UIKit
import FinanceDashboardAPI

class CoinDetailViewController: UIViewController {
    
    private let coin: Coin
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // UI Bileşenleri
    private let iconImageView = UIImageView()
    private let priceLabel = UILabel()
    private let changeLabel = UILabel()
    private let chartContainer = UIView()
    private let chartView = SparklineChartView()
    private let mainStack = UIStackView()
    private let timeControl = UISegmentedControl(items: ["1D", "1W", "1M", "1Y"])
    private let activityIndicator = UIActivityIndicatorView(style: .medium)

    init(coin: Coin) {
        self.coin = coin
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Sayfa başlığına isim ve kod eklendi
        self.title = "\(coin.name) (\(coin.symbol.uppercased()))"
        let blurEffect = UIBlurEffect(style: .systemMaterial)
        
        setupBaseUI()
        setupHeroHeaderAndChart()
        setupTimeControl()
        setupStatsGrid()
        fetchChartData(days: "7")
        setupNavigationBar()
    }
    private func setupNavigationBar() {
        let isFav = WishlistManager.shared.isFavorite(coinId: coin.id)
        let imageName = isFav ? "star.fill" : "star"
        let starButton = UIBarButtonItem(image: UIImage(systemName: imageName), style: .plain, target: self, action: #selector(favoriteTapped))
        starButton.tintColor = UIColor.systemYellow
        navigationItem.rightBarButtonItem = starButton
    }

    @objc private func favoriteTapped() {
        WishlistManager.shared.toggleFavorite(coinId: coin.id)
        setupNavigationBar() // İkonu güncelle (star <-> star.fill)
        
        // Hafif bir titreşim verelim (Haptic Feedback)
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    // MARK: - Data Logic
    @objc private func timeChanged() {
        let days: String
        switch timeControl.selectedSegmentIndex {
        case 0: days = "1"
        case 1: days = "7"
        case 2: days = "30"
        case 3: days = "365"
        default: days = "7"
        }
        fetchChartData(days: days)
    }

    private func fetchChartData(days: String) {
        activityIndicator.startAnimating()
        chartView.alpha = 0.3
        
        NetworkManager.shared.fetchHistory(coinId: coin.id, days: days) { [weak self] result in
            DispatchQueue.main.async {
                self?.activityIndicator.stopAnimating()
                self?.chartView.alpha = 1.0
                
                switch result {
                case .success(let chartData):
                    let isPos = self?.coin.priceChangePercentage24h ?? 0 >= 0
                    self?.chartView.configure(with: chartData.chartData, color: isPos ? .systemGreen : .systemRed)
                case .failure(let error):
                    print("Grafik hatası: \(error)")
                }
            }
        }
    }

    // MARK: - UI Setup
    private func setupBaseUI() {
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }

    private func setupHeroHeaderAndChart() {
        // 1. Header (İkon & Fiyat)
        iconImageView.contentMode = .scaleAspectFit
        ImageLoader.shared.loadImage(from: coin.image) { [weak self] img in self?.iconImageView.image = img }
        
        priceLabel.text = "$\(coin.currentPrice.formatted())"
        priceLabel.font = .systemFont(ofSize: 34, weight: .black)
        
        let isPos = coin.priceChangePercentage24h >= 0
        changeLabel.text = "\(isPos ? "▲" : "▼") \(abs(coin.priceChangePercentage24h).formatted())%"
        changeLabel.textColor = isPos ? .systemGreen : .systemRed
        changeLabel.font = .systemFont(ofSize: 18, weight: .bold)
        
        let headerStack = UIStackView(arrangedSubviews: [iconImageView, priceLabel, changeLabel])
        headerStack.axis = .vertical; headerStack.alignment = .center; headerStack.spacing = 8
        
        contentView.addSubview(headerStack)
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        
        // 2. Chart Container (Glassmorphism)
        chartContainer.backgroundColor = .secondarySystemGroupedBackground.withAlphaComponent(0.4)
        chartContainer.layer.cornerRadius = 24
        chartContainer.clipsToBounds = false
        
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        let blurView = UIVisualEffectView(effect: blurEffect)
        blurView.frame = chartContainer.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blurView.layer.cornerRadius = 24
        blurView.clipsToBounds = true
        chartContainer.insertSubview(blurView, at: 0)
        
        contentView.addSubview(chartContainer)
        chartContainer.addSubview(chartView)
        chartContainer.addSubview(activityIndicator)
        
        chartContainer.translatesAutoresizingMaskIntoConstraints = false
        chartView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            headerStack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconImageView.heightAnchor.constraint(equalToConstant: 80),
            iconImageView.widthAnchor.constraint(equalToConstant: 80),

            // GRAFİK KONTEYNERI: Eksenlerin sığması için yükseklik 300 yapıldı
            chartContainer.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 40),
            chartContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            chartContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            chartContainer.heightAnchor.constraint(equalToConstant: 300),
            
            // GRAFİK VİEW: Üst ve altta "Safe Zone" oluşturuldu (Top 40, Bottom 60)
            chartView.topAnchor.constraint(equalTo: chartContainer.topAnchor, constant: 40),
            chartView.leadingAnchor.constraint(equalTo: chartContainer.leadingAnchor, constant: 16),
            chartView.trailingAnchor.constraint(equalTo: chartContainer.trailingAnchor, constant: -16),
            chartView.bottomAnchor.constraint(equalTo: chartContainer.bottomAnchor, constant: -60),
            
            activityIndicator.centerXAnchor.constraint(equalTo: chartContainer.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: chartContainer.centerYAnchor)
        ])
    }

    private func setupTimeControl() {
        timeControl.selectedSegmentIndex = 1
        timeControl.addTarget(self, action: #selector(timeChanged), for: .valueChanged)
        
        contentView.addSubview(timeControl)
        timeControl.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            timeControl.topAnchor.constraint(equalTo: chartContainer.bottomAnchor, constant: 32),
            timeControl.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            timeControl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            timeControl.heightAnchor.constraint(equalToConstant: 36)
        ])
    }

    private func setupStatsGrid() {
        mainStack.axis = .vertical; mainStack.spacing = 24
        
        let marketSection = createSectionStack(title: "Market Statistics", views: [
            createRow(v1: StatTileView(title: "Market Cap", value: coin.marketCap?.formatted() ?? "-"),
                      v2: StatTileView(title: "Rank", value: "#\(Int(coin.marketCapRank ?? 0))")),
            createRow(v1: StatTileView(title: "24h High", value: "$\(coin.high24h ?? 0)"),
                      v2: StatTileView(title: "24h Low", value: "$\(coin.low24h ?? 0)"))
        ])
        
        let supplySection = createSectionStack(title: "Supply Info", views: [
            createRow(v1: StatTileView(title: "Circulating", value: coin.circulatingSupply?.formatted() ?? "-"),
                      v2: StatTileView(title: "Total", value: coin.totalSupply?.formatted() ?? "-"))
        ])

        mainStack.addArrangedSubview(marketSection)
        mainStack.addArrangedSubview(supplySection)
        
        contentView.addSubview(mainStack)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: timeControl.bottomAnchor, constant: 32),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }

    private func createRow(v1: UIView, v2: UIView) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: [v1, v2])
        stack.axis = .horizontal; stack.distribution = .fillEqually; stack.spacing = 12
        stack.heightAnchor.constraint(equalToConstant: 70).isActive = true
        return stack
    }

    private func createSectionStack(title: String, views: [UIView]) -> UIStackView {
        let label = UILabel()
        label.text = title; label.font = .systemFont(ofSize: 20, weight: .bold)
        let stack = UIStackView(arrangedSubviews: [label] + views)
        stack.axis = .vertical; stack.spacing = 12
        return stack
    }
}


extension CoinDetailViewController: HeroTransitionable {
    var heroImageView: UIImageView? {
        // Detay sayfasındaki büyük ikon
        return iconImageView
    }
}
