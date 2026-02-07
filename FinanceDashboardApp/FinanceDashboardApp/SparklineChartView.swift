//
//  SparklineChartView.swift
//  FinanceDashboardApp
//
//  Created by Eren AŞKIN on 28.12.2025.
//

import UIKit

class SparklineChartView: UIView {
    private var dataPoints: [(date: Date, price: Double)] = []
    private let lineLayer = CAShapeLayer()
    private let gradientLayer = CAGradientLayer()
    private let gradientMaskLayer = CAShapeLayer()
    
    private let cursorLine = UIView()
    private let indicatorDot = UIView()
    private let tooltipView = ModernTooltipView(frame: CGRect(x: 0, y: 0, width: 110, height: 45))
    
    // Eksen Etiketleri
    private let minPriceLabel = UILabel()
    private let maxPriceLabel = UILabel()
    private let startDateLabel = UILabel()
    private let endDateLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
        setupInteractivity()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupLayers() {
        self.backgroundColor = .clear
        self.clipsToBounds = false
        
        // Etiketlerin Genel Ayarları
        [minPriceLabel, maxPriceLabel, startDateLabel, endDateLabel].forEach {
            $0.font = .systemFont(ofSize: 10, weight: .bold)
            $0.textColor = .secondaryLabel
            addSubview($0)
        }
        
        layer.addSublayer(gradientLayer)
        gradientLayer.mask = gradientMaskLayer
        
        lineLayer.fillColor = UIColor.clear.cgColor
        lineLayer.lineWidth = 3.0
        lineLayer.lineCap = .round
        layer.addSublayer(lineLayer)
    }

    private func setupInteractivity() {
        cursorLine.backgroundColor = .systemGray.withAlphaComponent(0.4)
        cursorLine.alpha = 0
        addSubview(cursorLine)
        
        indicatorDot.backgroundColor = .white
        indicatorDot.layer.borderWidth = 3
        indicatorDot.layer.borderColor = UIColor.systemGreen.cgColor
        indicatorDot.layer.cornerRadius = 6
        indicatorDot.alpha = 0
        addSubview(indicatorDot)
        
        tooltipView.alpha = 0
        addSubview(tooltipView)
        bringSubviewToFront(tooltipView)

        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        self.addGestureRecognizer(panGesture)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let location = gesture.location(in: self)
        switch gesture.state {
        case .began, .changed: showCursor(at: location)
        case .ended, .cancelled: hideCursor()
        default: break
        }
    }

    private func showCursor(at location: CGPoint) {
        guard !dataPoints.isEmpty else { return }
        let index = max(0, min(dataPoints.count - 1, Int((location.x / bounds.width) * CGFloat(dataPoints.count - 1))))
        let point = dataPoints[index]
        let prices = dataPoints.map { $0.price }
        
        let xPos = CGFloat(index) / CGFloat(dataPoints.count - 1) * bounds.width
        let minP = prices.min() ?? 0
        let maxP = prices.max() ?? 1
        let yPos = (1 - CGFloat((point.price - minP) / (maxP - minP > 0 ? maxP - minP : 1))) * bounds.height

        let df = DateFormatter(); df.dateFormat = "HH:mm, d MMM"
        tooltipView.update(price: "$\(point.price.formatted())", date: df.string(from: point.date))
        
        cursorLine.alpha = 1
        cursorLine.frame = CGRect(x: xPos, y: 0, width: 1.5, height: bounds.height)
        
        indicatorDot.alpha = 1
        indicatorDot.center = CGPoint(x: xPos, y: yPos)
        
        tooltipView.alpha = 1
        tooltipView.center = CGPoint(x: max(55, min(bounds.width - 55, xPos)), y: yPos - 50)
        
        bringSubviewToFront(tooltipView)
        UISelectionFeedbackGenerator().selectionChanged()
    }

    private func hideCursor() {
        UIView.animate(withDuration: 0.3) {
            self.cursorLine.alpha = 0
            self.tooltipView.alpha = 0
            self.indicatorDot.alpha = 0
        }
    }

    func configure(with data: [(date: Date, price: Double)], color: UIColor) {
        self.dataPoints = data
        let prices = data.map { $0.price }
        layoutIfNeeded()
        
        let width = bounds.width; let height = bounds.height
        guard width > 0 && height > 0, prices.count > 1 else { return }

        indicatorDot.layer.borderColor = color.cgColor
        
        // 1. Eksen Etiketlerini Güncelle ve Konumlandır (Geri gelen kısım)
        let minP = prices.min() ?? 0
        let maxP = prices.max() ?? 1
        
        maxPriceLabel.text = "$\(maxP.formatted())"
        minPriceLabel.text = "$\(minP.formatted())"
        
        let df = DateFormatter()
        df.dateFormat = "d MMM"
        startDateLabel.text = df.string(from: data.first?.date ?? Date())
        endDateLabel.text = df.string(from: data.last?.date ?? Date())
        
        // Etiket Konumları
        maxPriceLabel.frame = CGRect(x: 0, y: -22, width: width, height: 16)
        minPriceLabel.frame = CGRect(x: 0, y: height + 6, width: width, height: 16)
        startDateLabel.frame = CGRect(x: 0, y: height + 24, width: 100, height: 14)
        endDateLabel.frame = CGRect(x: width - 100, y: height + 24, width: 100, height: 14)
        endDateLabel.textAlignment = .right
        
        // 2. Çizim İşlemleri
        let linePath = UIBezierPath()
        let maskPath = UIBezierPath()
        let range = maxP - minP
        
        for i in 0..<prices.count {
            let x = CGFloat(i) / CGFloat(prices.count - 1) * width
            let y = (1 - CGFloat((prices[i] - minP) / (range > 0 ? range : 1))) * height
            let p = CGPoint(x: x, y: y)
            i == 0 ? linePath.move(to: p) : linePath.addLine(to: p)
            i == 0 ? maskPath.move(to: p) : maskPath.addLine(to: p)
        }
        
        maskPath.addLine(to: CGPoint(x: width, y: height))
        maskPath.addLine(to: CGPoint(x: 0, y: height)); maskPath.close()
        
        lineLayer.path = linePath.cgPath
        lineLayer.strokeColor = color.cgColor
        gradientLayer.colors = [color.withAlphaComponent(0.4).cgColor, color.withAlphaComponent(0).cgColor]
        gradientLayer.frame = bounds
        gradientMaskLayer.path = maskPath.cgPath
        lineLayer.frame = bounds
        
        let alphaValue: CGFloat = traitCollection.userInterfaceStyle == .dark ? 0.5 : 0.3
        gradientLayer.colors = [color.withAlphaComponent(alphaValue).cgColor, color.withAlphaComponent(0).cgColor]
    }
}
