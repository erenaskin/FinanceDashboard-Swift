import UIKit
import FinanceDashboardAPI // Modülümüzden gelen Coin ve NetworkManager'ı kullanıyoruz

class MarketViewController: UIViewController {
    
    // MARK: - Properties
    private let tableView = UITableView()
    private var coins: [Coin] = []
    private var filteredCoins: [Coin] = []
    private var selectedCellImageView: UIImageView?
    
    private var showFavoritesOnly = false
    private var displayCoins: [Coin] {
            let baseList = isSearching ? filteredCoins : coins
            return showFavoritesOnly ? baseList.filter { WishlistManager.shared.isFavorite(coinId: $0.id) } : baseList
        }
    
    private let searchController = UISearchController(searchResultsController: nil)
        
        // Arama yapılıp yapılmadığını kontrol eden helper
        private var isSearching: Bool {
            return searchController.isActive && !searchBarIsEmpty
        }
        
        private var searchBarIsEmpty: Bool {
            return searchController.searchBar.text?.isEmpty ?? true
        }
    
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
        updateFilterButton()
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // YENİ: Navigasyon geçişlerini ben yöneteceğim diyoruz
        navigationController?.delegate = self
    }
    // MarketViewController.swift içinde
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData() // Favori durumlarını tazelemek için
    }
    
    private func updateFilterButton() {
        let imageName = showFavoritesOnly ? "star.circle.fill" : "star.circle"
        let filterButton = UIBarButtonItem(
            image: UIImage(systemName: imageName),
            style: .plain,
            target: self,
            action: #selector(filterTapped)
        )
        filterButton.tintColor = .systemYellow
        navigationItem.rightBarButtonItem = filterButton // Sol köşeye yerleştiriyoruz
    }

    @objc private func filterTapped() {
        showFavoritesOnly.toggle() // Durumu değiştir
        updateFilterButton()      // Buton ikonunu güncelle
        tableView.reloadData()
        handleEmptyState()
        
        
        
        
    // Listeyi tazele
        
        // Başarı hissi için hafif bir titreşim
        UISelectionFeedbackGenerator().selectionChanged()
    }
    
    private func handleEmptyState() {
        if displayCoins.isEmpty {
            let message: String
            let icon: String
            
            if showFavoritesOnly {
                message = "You haven't added any coins to your favorites yet. Start tracking by tapping the star icon!"
                icon = "star.slash"
            } else if isSearching {
                message = "We couldn't find any coins matching your search. Please try a different name or symbol."
                icon = "magnifyingglass"
            } else {
                message = "Loading market data..."
                icon = "arrow.clockwise.circle"
            }
            
            let emptyView = EmptyStateView(message: message, imageName: icon)
            tableView.backgroundView = emptyView
        } else {
            tableView.backgroundView = nil
        }
    }

    // MARK: - UI Setup
    private func setupUI() {
        // Modern arka plan rengi ve başlık ayarları
        title = "Markets"
        view.backgroundColor = .systemGroupedBackground // Kartların öne çıkması için grup arka planı
        navigationController?.navigationBar.prefersLargeTitles = true
        
        
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search coins..."
        navigationItem.searchController = searchController
        definesPresentationContext = true
        
        
        // TableView Kurulumu
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear // Şeffaf yaparak view arka planını gösterir
        tableView.separatorStyle = .none // Modern kart yapısı için çizgileri kaldırıyoruz
        
        // Delegeler ve Hücre Kaydı
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CoinCell.self, forCellReuseIdentifier: "CoinCell")
        
        // AutoLayout Kısıtlamaları
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    // MARK: - Data Logic
    private func loadData() {
        NetworkManager.shared.fetchCoins { [weak self] result in
            switch result {
            case .success(let fetchedCoins):
                self?.coins = fetchedCoins
                self?.tableView.reloadData()
            case .failure(let error):
                // Hata durumunda konsola yazdır ve kullanıcıya sessizce başarısız olduğunu bildir
                print("Veri çekme hatası: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - UITableViewDataSource
extension MarketViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return displayCoins.count // Akıllı listeyi kullan
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "CoinCell", for: indexPath) as? CoinCell else {
            return UITableViewCell()
        }
        
        let coin = displayCoins[indexPath.row]
        cell.configure(with: coin)
        return cell
    }
}
// MARK: - UITableViewDelegate
extension MarketViewController: UITableViewDelegate {
    
    // Hücreye tıklandığında detay ekranına git
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selectedCoin = displayCoins[indexPath.row]

        // YENİ: Tıklanan hücreyi ve içindeki resmi bul
        if let cell = tableView.cellForRow(at: indexPath) as? CoinCell {
            self.selectedCellImageView = cell.coinHeroIcon
        }

        let detailVC = CoinDetailViewController(coin: selectedCoin)
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    // MODERN DOKUNUŞ: Hücreye basıldığında küçülme animasyonu (Scale Effect)
    func tableView(_ tableView: UITableView, didHighlightRowAt indexPath: IndexPath) {
        guard let cell = tableView.cellForRow(at: indexPath) as? CoinCell else { return }
        UIView.animate(withDuration: 0.15) {
            cell.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        }
    }
    
    // Parmağı çektiğinde eski haline dönme
    func tableView(_ tableView: UITableView, didUnhighlightRowAt indexPath: IndexPath) {
        guard let cell = tableView.cellForRow(at: indexPath) as? CoinCell else { return }
        UIView.animate(withDuration: 0.15) {
            cell.transform = .identity
        }
    }
}

extension MarketViewController: UISearchResultsUpdating{
    func updateSearchResults(for searchController: UISearchController) {
            guard let searchText = searchController.searchBar.text?.lowercased() else { return }
            
            filteredCoins = coins.filter { coin in
                return coin.name.lowercased().contains(searchText) ||
                       coin.symbol.lowercased().contains(searchText)
            }
            
            tableView.reloadData()
            handleEmptyState()
        }
}

// 1. HeroTransitionable Protokolü: Animator'a kaynak resmi verir
extension MarketViewController: HeroTransitionable {
    var heroImageView: UIImageView? {
        return selectedCellImageView
    }
}

// 2. UINavigationControllerDelegate: Özel geçişi (Animator) devreye sokar
extension MarketViewController: UINavigationControllerDelegate {
    func navigationController(_ navigationController: UINavigationController, animationControllerFor operation: UINavigationController.Operation, from fromVC: UIViewController, to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        
        // Sadece CoinDetailViewController'a gidip gelirken bu özel geçişi kullan
        if fromVC is CoinDetailViewController || toVC is CoinDetailViewController {
            return CoinHeroAnimator(operation: operation)
        }
        
        return nil // Diğer sayfalarda standart geçişi kullan
    }
}
