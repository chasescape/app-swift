import UIKit

struct HairStyle {
  let id: Int
  let title: String
  let category: String
  let imageName: String
  let tall: Bool
  // Image fill geometry exported by Figma, relative to the visible photo slot.
  let imageRect: CGRect
  var remoteImageURL: URL? = nil
  var remoteTemplate: HairRemoteTemplate? = nil

  static func remote(_ template: HairRemoteTemplate, categoryName: String) -> HairStyle {
    HairStyle(id: template.styleID,
      title: template.name.isEmpty ? "发型模板" : template.name,
      category: categoryName, imageName: "", tall: true,
      imageRect: CGRect(x: 0, y: 0, width: 1, height: 1),
      remoteImageURL: template.templateURL, remoteTemplate: template)
  }
  static let samples = [
    HairStyle(
      id: 0, title: "锁骨层次", category: "中长发", imageName: "imgRectangle279335673", tall: true,
      imageRect: CGRect(x: -0.1922, y: -0.0367, width: 1.3324, height: 1.3581)),
    HairStyle(
      id: 1, title: "自然微卷", category: "短发", imageName: "imgRectangle279335671", tall: false,
      imageRect: CGRect(x: 0, y: -0.038, width: 1, height: 1.3359)),
    HairStyle(
      id: 2, title: "自然微卷", category: "长发", imageName: "imgRectangle279335675", tall: false,
      imageRect: CGRect(x: -0.1368, y: -0.3945, width: 1.2736, height: 2.2626)),
    HairStyle(
      id: 3, title: "锁骨层次", category: "短发", imageName: "imgRectangle279335674", tall: true,
      imageRect: CGRect(x: -0.0903, y: 0.0008, width: 1.1806, height: 1.0547)),
  ]
  // Figma 37:28807: feed order fills the shorter column, rather than pairing equal-height rows.
  static let bangsStyles =
    [samples[0], samples[1], samples[3], samples[2]] + [
      HairStyle(
        id: 4, title: "锁骨层次", category: "长发", imageName: "design_f5697", tall: true,
        imageRect: CGRect(x: -0.0903, y: 0.0008, width: 1.1806, height: 1.0547)),
      HairStyle(
        id: 5, title: "自然微卷", category: "卷发", imageName: "design_7dbac", tall: false,
        imageRect: CGRect(x: 0, y: 0.0003, width: 1, height: 1.2545)),
    ]
  static let catalog = samples + Array(bangsStyles.suffix(2))
}

extension HairFavoriteStore {
  var styles: [HairStyle] {
    entries.map { HairStyle.remote($0.template, categoryName: $0.categoryName) }
  }

  @discardableResult
  func toggle(_ style: HairStyle) -> Bool {
    guard let template = style.remoteTemplate else { return false }
    return toggle(template, categoryName: style.category)
  }

  func remember(_ styles: [HairStyle]) {
    for style in styles {
      if let template = style.remoteTemplate { remember(template, categoryName: style.category) }
    }
  }
}
