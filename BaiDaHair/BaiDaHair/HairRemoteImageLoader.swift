import UIKit

enum HairRemoteImageLoader {
  private static let cache = NSCache<NSURL, UIImage>()

  static func cachedImage(for url: URL) -> UIImage? {
    cache.object(forKey: url as NSURL)
  }

  static func load(_ url: URL, completion: @escaping (UIImage?) -> Void) {
    if let cached = cache.object(forKey: url as NSURL) {
      completion(cached)
      return
    }
    URLSession.shared.dataTask(with: url) { data, response, _ in
      let image: UIImage?
      if let response = response as? HTTPURLResponse,
        (200..<300).contains(response.statusCode), let data {
        image = UIImage(data: data)
      } else {
        image = nil
      }
      if let image { cache.setObject(image, forKey: url as NSURL) }
      DispatchQueue.main.async { completion(image) }
    }.resume()
  }
}
