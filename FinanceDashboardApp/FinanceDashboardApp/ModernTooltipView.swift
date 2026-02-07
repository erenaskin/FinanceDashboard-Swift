//
//  ModernTooltipView.swift
//  FinanceDashboardApp
//
//  Created by Eren AŞKIN on 29.12.2025.
//

import UIKit

// MARK: - Modern Tooltip Bileşeni
class ModernTooltipView: UIView {
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterial))
    private let priceLabel = UILabel()
    private let dateLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupUI() {
        layer.cornerRadius = 12
        clipsToBounds = true
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        
        blurView.frame = bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(blurView)
        
        priceLabel.font = .systemFont(ofSize: 13, weight: .bold)
        dateLabel.font = .systemFont(ofSize: 10, weight: .medium)
        dateLabel.textColor = .secondaryLabel
        
        let stack = UIStackView(arrangedSubviews: [priceLabel, dateLabel])
        stack.axis = .vertical; stack.alignment = .center; stack.spacing = 2
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    func update(price: String, date: String) {
        priceLabel.text = price
        dateLabel.text = date
    }
}
