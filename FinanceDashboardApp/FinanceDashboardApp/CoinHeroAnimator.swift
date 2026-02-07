//
//  CoinHeroAnimator.swift
//  FinanceDashboardApp
//
//  Created by Eren AŞKIN on 29.12.2025.
//

import UIKit

// Sabit ismini değiştirdik (animDuration) çakışmayı önlemek için
private let animDuration: TimeInterval = 0.4

final class CoinHeroAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    
    let operation: UINavigationController.Operation
    
    init(operation: UINavigationController.Operation) {
        self.operation = operation
        super.init()
    }
    
    // Protokol Metodu
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return animDuration // Buradaki hata giderildi
    }
    
    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard let fromVC = transitionContext.viewController(forKey: .from),
              let toVC = transitionContext.viewController(forKey: .to) else {
            transitionContext.completeTransition(false)
            return
        }
        
        // DÜZELTME: containerView artık Optional değil, doğrudan let ile alıyoruz
        let containerView = transitionContext.containerView
        containerView.backgroundColor = .systemGroupedBackground
        
        let sourceVC = operation == .push ? fromVC : toVC
        let destinationVC = operation == .push ? toVC : fromVC
        
        guard let sourceImageView = (sourceVC as? HeroTransitionable)?.heroImageView,
              let destinationImageView = (destinationVC as? HeroTransitionable)?.heroImageView else {
            defaultFadeTransition(using: transitionContext, from: fromVC, to: toVC, containerView: containerView)
            return
        }
        
        if operation == .push {
            containerView.addSubview(toVC.view)
            toVC.view.frame = transitionContext.finalFrame(for: toVC)
            toVC.view.alpha = 0
            toVC.view.transform = CGAffineTransform(translationX: 0, y: 20)
        } else {
            containerView.insertSubview(toVC.view, belowSubview: fromVC.view)
        }

        let sourceFrame = sourceImageView.superview?.convert(sourceImageView.frame, to: containerView) ?? .zero
        let destFrame = destinationImageView.superview?.convert(destinationImageView.frame, to: containerView) ?? .zero
        
        let snapshotImageView = UIImageView(image: sourceImageView.image)
        snapshotImageView.frame = sourceFrame
        snapshotImageView.contentMode = sourceImageView.contentMode
        snapshotImageView.layer.cornerRadius = sourceImageView.layer.cornerRadius
        snapshotImageView.clipsToBounds = true
        
        sourceImageView.isHidden = true
        destinationImageView.isHidden = true
        
        containerView.addSubview(snapshotImageView)
        
        // Animasyon parametrelerini güncelledik
        UIView.animate(withDuration: animDuration, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: [], animations: {
            snapshotImageView.frame = destFrame
            snapshotImageView.layer.cornerRadius = destinationImageView.layer.cornerRadius
            
            if self.operation == .push {
                toVC.view.alpha = 1
                toVC.view.transform = .identity
            } else {
                fromVC.view.alpha = 0
            }
            
        }) { _ in
            sourceImageView.isHidden = false
            destinationImageView.isHidden = false
            snapshotImageView.removeFromSuperview()
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
    }
    
    private func defaultFadeTransition(using transitionContext: UIViewControllerContextTransitioning, from fromVC: UIViewController, to toVC: UIViewController, containerView: UIView) {
        containerView.addSubview(toVC.view)
        toVC.view.alpha = 0
        UIView.animate(withDuration: 0.3, animations: {
            toVC.view.alpha = 1
        }) { _ in
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
    }
}

protocol HeroTransitionable: AnyObject {
    var heroImageView: UIImageView? { get }
}
