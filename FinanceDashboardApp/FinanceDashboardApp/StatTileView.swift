//
//  StatTileView.swift
//  FinanceDashboardApp
//
//  Created by Eren AŞKIN on 28.12.2025.
//

import Foundation
import UIKit

// İstatistik kartları için özel bileşen
class StatTileView: UIView {
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()

    init(title: String, value: String, isHighlight: Bool = false) {
        super.init(frame: .zero)
        setupUI(title: title, value: value, isHighlight: isHighlight)
    }
    
    required init?(coder: NSCoder) { fatalError() }

    private func setupUI(title: String, value: String, isHighlight: Bool) {
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 12
        
        titleLabel.text = title.uppercased()
        titleLabel.font = .systemFont(ofSize: 10, weight: .bold)
        titleLabel.textColor = .secondaryLabel
        
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        valueLabel.adjustsFontSizeToFitWidth = true
        
        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 4
        
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}
