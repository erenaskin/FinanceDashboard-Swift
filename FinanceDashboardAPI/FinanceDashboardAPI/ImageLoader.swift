//
//  ImageLoader.swift
//  FinanceDashboardAPI
//
//  Created by Eren AŞKIN on 28.12.2025.
//

import UIKit

public class ImageLoader {
    public static let shared = ImageLoader()
    private let cache = NSCache<NSString, UIImage>()
    
    private init() {}

    public func loadImage(from urlString: String, completion: @escaping (UIImage?) -> Void) {
        // 1. Önce önbelleğe (Cache) bak
        if let cachedImage = cache.object(forKey: urlString as NSString) {
            completion(cachedImage)
            return
        }
        
        // 2. Önbelleyte yoksa indir
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            
            // 3. İndirilen görseli önbelleğe al
            self?.cache.setObject(image, forKey: urlString as NSString)
            
            DispatchQueue.main.async {
                completion(image)
            }
        }.resume()
    }
}
