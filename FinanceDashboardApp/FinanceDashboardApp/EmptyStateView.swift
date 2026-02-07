//
//  EmptyStateView.swift
//  FinanceDashboardApp
//
//  Created by Eren AŞKIN on 29.12.2025.
//

import UIKit

class EmptyStateView: UIView {
    
    private let imageView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()

    init(message: String, imageName: String) {
        super.init(frame: .zero)
        setupUI(message: message, imageName: imageName)
    }
    
    required init?(coder: NSCoder) { fatalError() }

    private func setupUI(message: String, imageName: String) {
        // İkon Ayarları
        imageView.image = UIImage(systemName: imageName)
        imageView.tintColor = .tertiaryLabel
        imageView.contentMode = .scaleAspectFit
        
        // Başlık Ayarları (Kısa ve Net)
        titleLabel.text = "No Results Found"
        titleLabel.font = .systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = .label
        
        // Mesaj Ayarları
        messageLabel.text = message
        messageLabel.font = .systemFont(ofSize: 15, weight: .medium)
        messageLabel.textColor = .secondaryLabel
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        
        let stack = UIStackView(arrangedSubviews: [imageView, titleLabel, messageLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            imageView.heightAnchor.constraint(equalToConstant: 80),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -50),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 40),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -40)
        ])
    }
}
