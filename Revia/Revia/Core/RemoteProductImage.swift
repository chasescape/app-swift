import UIKit

final class RemoteProductImage: UIImageView {
    private static let cache: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.totalCostLimit = 40 * 1024 * 1024; cache.countLimit = 160
        return cache
    }()
    private var task: URLSessionDataTask?
    private var representedURL: URL?
    var onImageLoaded: ((UIImage) -> Void)?
    func load(_ url: URL) {
        task?.cancel(); representedURL = url
        if let cached = Self.cache.object(forKey: url as NSURL) { image = cached; onImageLoaded?(cached); return }
        image = UIImage(systemName: "photo"); tintColor = Palette.tertiary
        task = URLSession.shared.dataTask(with: url) { [weak self] data, response, _ in
            guard let data = data, data.count <= 20_000_000, let response = response as? HTTPURLResponse,
                  (200..<300).contains(response.statusCode), let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                Self.cache.setObject(image, forKey: url as NSURL, cost: data.count)
                guard self?.representedURL == url else { return }
                self?.image = image
                self?.onImageLoaded?(image)
            }
        }
        task?.resume()
    }
    deinit { task?.cancel() }
}
