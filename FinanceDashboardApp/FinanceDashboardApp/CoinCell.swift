import UIKit
import FinanceDashboardAPI

class CoinCell: UITableViewCell {
    
    // MARK: - UI Components
    
    // Ana kart container'ı (Gölge ve köşe yuvarlama için)
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground // Kart rengi (Açık/Koyu mod uyumlu)
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 6
        return view
    }()
    
    private let coinIcon: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.layer.cornerRadius = 20 // İkon boyutu 40 olacak, yarısı kadar radius
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray6 // Placeholder rengi
        return iv
    }()
    
    private let favoriteIcon: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "star.fill")
        iv.tintColor = .systemYellow
        iv.contentMode = .scaleAspectFit
        iv.isHidden = true
        return iv
    }()
    let coinHeroIcon: UIImageView = { // "private" kaldırıldı
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.layer.cornerRadius = 20 // İkon boyutu 40 olacak, yarısı kadar radius
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray6 // Placeholder rengi
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    // YENİ: Sembol (BTC, ETH) için label
    private let symbolLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel // Daha silik bir renk
        return label
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textAlignment = .right
        return label
    }()
    
    private let changeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textAlignment = .right
        return label
    }()

    // MARK: - Init & Setup
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setupUI() {
        backgroundColor = .clear // Hücrenin kendi arka planı şeffaf
        selectionStyle = .none // Tıklanınca grileşmeyi kapat
        
        contentView.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        // İsim ve Sembolü alt alta koymak için dikey StackView
        let nameStack = UIStackView(arrangedSubviews: [nameLabel, symbolLabel])
        nameStack.axis = .vertical
        nameStack.spacing = 2
        
        // Fiyat ve Değişimi alt alta koymak için dikey StackView
        let priceStack = UIStackView(arrangedSubviews: [priceLabel, changeLabel])
        priceStack.axis = .vertical
        priceStack.spacing = 2
        priceStack.alignment = .trailing
        
        // Ana yatay StackView (İkon | İsimler | Fiyatlar)
        let mainStack = UIStackView(arrangedSubviews: [coinIcon, nameStack, priceStack])
        mainStack.axis = .horizontal
        mainStack.spacing = 12
        mainStack.alignment = .center
        
        containerView.addSubview(mainStack)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        // AutoLayout Kısıtlamaları
        NSLayoutConstraint.activate([
            // Kart Container kısıtlamaları (Kenarlardan boşluk bırakarak kart görünümü veriyoruz)
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // İkon boyutu
            coinIcon.widthAnchor.constraint(equalToConstant: 40),
            coinIcon.heightAnchor.constraint(equalToConstant: 40),
            
            // Ana StackView kısıtlamaları (Kartın içine padding veriyoruz)
            mainStack.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            mainStack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12),
            mainStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            mainStack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12)
        ])
    }

    // MARK: - Configuration
    func configure(with coin: Coin) {
        // 1. İsim ve Sembol Kombinasyonu (Örn: Bitcoin BTC)
        let attributedText = NSMutableAttributedString(
            string: coin.name,
            attributes: [.font: UIFont.systemFont(ofSize: 16, weight: .bold), .foregroundColor: UIColor.label]
        )
        let symbolString = NSAttributedString(
            string: "  \(coin.symbol.uppercased())",
            attributes: [.font: UIFont.systemFont(ofSize: 12, weight: .medium), .foregroundColor: UIColor.secondaryLabel]
        )
        attributedText.append(symbolString)
        nameLabel.attributedText = attributedText
        
        // 2. Fiyat Formatlama
        let price = coin.currentPrice
        let priceFormat = price < 1.0 ? "%.4f" : "%.2f"
        priceLabel.text = "$\(String(format: priceFormat, price))"
        
        // 3. Değişim ve Renk/İkon
        let change = coin.priceChangePercentage24h
        let arrow = change >= 0 ? "▲" : "▼"
        let color: UIColor = change >= 0 ? .systemGreen : .systemRed
        
        let changeText = "\(arrow) \(String(format: "%.2f", abs(change)))%"
        let changeAttributedString = NSMutableAttributedString(string: changeText)
        changeAttributedString.addAttribute(.foregroundColor, value: color, range: NSRange(location: 0, length: changeText.count))
        changeLabel.attributedText = changeAttributedString
        
        // 4. Görsel Yükleme
        coinIcon.image = nil
        ImageLoader.shared.loadImage(from: coin.image) { [weak self] image in
            self?.coinIcon.image = image
        }
        favoriteIcon.isHidden = !WishlistManager.shared.isFavorite(coinId: coin.id)
    }
}
