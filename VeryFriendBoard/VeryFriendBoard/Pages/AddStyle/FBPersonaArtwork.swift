import UIKit

struct FBPersonaStyleArtwork {
    let key: String
    let name: String
    var portraitRect: CGRect = .zero
    var normalImageName: String { key }
    var selectedImageName: String { "\(key)_selected" }
    var portraitImageName: String? { key == "custom_style" ? nil : "chat_style_portrait_\(key)" }
}

/// Shared portrait mapping for style selection, persona cards and chat examples.
/// All pictures come from the supplied assets; no generated image is persisted
/// as a user-uploaded avatar.
enum FBPersonaArtwork {
    static let styles: [FBPersonaStyleArtwork] = [
        .init(key: "wgqp", name: "玩梗俏皮", portraitRect: CGRect(x: 100, y: 0, width: 1000, height: 1160)),
        .init(key: "wrgq", name: "温柔共情", portraitRect: CGRect(x: 260, y: 30, width: 780, height: 910)),
        .init(key: "sdhp", name: "沙雕活泼", portraitRect: CGRect(x: 80, y: 0, width: 350, height: 407)),
        .init(key: "nxzy", name: "暖心治愈", portraitRect: CGRect(x: 30, y: 0, width: 500, height: 580)),
        .init(key: "tszb", name: "坦率直白", portraitRect: CGRect(x: 200, y: 30, width: 270, height: 315)),
        .init(key: "gljj", name: "干练简洁", portraitRect: CGRect(x: 140, y: 25, width: 390, height: 453)),
        .init(key: "wyxn", name: "文艺细腻", portraitRect: CGRect(x: 170, y: 40, width: 650, height: 755)),
        .init(key: "qhlm", name: "谦和礼貌", portraitRect: CGRect(x: 80, y: 0, width: 365, height: 424)),
        .init(key: "custom_style", name: "自定义")
    ]
    private static let cache = NSCache<NSString, UIImage>()

    private static func style(for name: String?) -> FBPersonaStyleArtwork {
        styles.first { $0.name == name && $0.portraitImageName != nil } ?? styles[2]
    }

    static func cardImage(for styleName: String? = nil, tilted: Bool = false) -> UIImage? {
        let artwork = style(for: styleName)
        let key = "card-\(artwork.key)-\(tilted)" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        guard let portrait = portraitImage(for: artwork) else { return nil }
        let size = CGSize(width: 160, height: 190)
        let card = UIGraphicsImageRenderer(size: size).image { _ in
            let rect = CGRect(x: 3, y: 3, width: 154, height: 184)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: 22)
            path.addClip()
            drawBackground(in: rect)
            drawAspectFill(portrait, in: rect)
            UIColor.white.setStroke()
            path.lineWidth = 5
            path.stroke()
        }
        let result: UIImage
        if tilted {
            result = UIGraphicsImageRenderer(size: CGSize(width: 200, height: 230)).image { context in
                context.cgContext.translateBy(x: 100, y: 115)
                context.cgContext.rotate(by: -.pi / 24)
                context.cgContext.setShadow(offset: CGSize(width: 0, height: 4), blur: 5, color: UIColor.black.withAlphaComponent(0.25).cgColor)
                card.draw(in: CGRect(x: -80, y: -95, width: 160, height: 190))
            }
        } else { result = card }
        cache.setObject(result, forKey: key)
        return result
    }

    static var managerCollage: UIImage? {
        let key = "manager-collage" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        guard let left = cardImage(for: "玩梗俏皮"),
              let right = cardImage(for: "温柔共情"),
              let center = cardImage(for: "沙雕活泼") else { return nil }
        let image = UIGraphicsImageRenderer(size: CGSize(width: 227, height: 155)).image { context in
            func draw(_ image: UIImage, center: CGPoint, size: CGSize, angle: CGFloat) {
                let cg = context.cgContext
                cg.saveGState()
                cg.translateBy(x: center.x, y: center.y)
                cg.rotate(by: angle)
                cg.setShadow(offset: CGSize(width: 0, height: 2), blur: 2, color: UIColor.black.withAlphaComponent(0.18).cgColor)
                image.draw(in: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height))
                cg.restoreGState()
            }
            draw(left, center: CGPoint(x: 49, y: 91), size: CGSize(width: 77, height: 103), angle: -.pi / 12)
            draw(right, center: CGPoint(x: 183, y: 91), size: CGSize(width: 77, height: 103), angle: .pi / 12)
            draw(center, center: CGPoint(x: 114, y: 76), size: CGSize(width: 108, height: 146), angle: 0)
        }
        cache.setObject(image, forKey: key)
        return image
    }

    static func roundAvatar(for styleName: String) -> UIImage? {
        let artwork = style(for: styleName)
        let key = "round-\(artwork.key)" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        guard let portrait = portraitImage(for: artwork) else { return nil }
        let image = UIGraphicsImageRenderer(size: CGSize(width: 80, height: 80)).image { _ in
            let rect = CGRect(x: 0, y: 0, width: 80, height: 80)
            UIBezierPath(ovalIn: rect).addClip()
            UIColor(hex: "A6B5FF").setFill()
            UIRectFill(rect)
            drawAspectFill(portrait, in: rect)
        }
        cache.setObject(image, forKey: key)
        return image
    }

    private static func portraitImage(for artwork: FBPersonaStyleArtwork) -> UIImage? {
        guard let name = artwork.portraitImageName, let source = UIImage(named: name)?.cgImage,
              let crop = source.cropping(to: artwork.portraitRect) else { return nil }
        return UIImage(cgImage: crop)
    }

    private static func drawAspectFill(_ image: UIImage, in rect: CGRect) {
        let scale = max(rect.width / image.size.width, rect.height / image.size.height)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        image.draw(in: CGRect(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2, width: size.width, height: size.height))
    }

    private static func drawBackground(in rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext(),
              let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [UIColor(hex: "A196C8").cgColor, UIColor(hex: "B9B3DA").cgColor] as CFArray, locations: [0, 1]) else { return }
        context.drawLinearGradient(gradient, start: rect.origin, end: CGPoint(x: rect.maxX, y: rect.maxY), options: [])
    }
}
