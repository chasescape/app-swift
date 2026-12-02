import SnapKit
import UIKit

/// Adjacent photos share parallel sloping edges. Images themselves remain upright.
final class HairComparisonPhotos: UIView {
  private let photos: [HairComparisonPhoto]
  init(works: [HairWork], onSelect: ((HairWork) -> Void)? = nil) {
    photos = works.map { work in
      let photo = HairComparisonPhoto(imageName: work.imageName)
      photo.accessibilityLabel = "查看" + work.title
      if let onSelect {
        photo.addAction(UIAction { _ in onSelect(work) }, for: .touchUpInside)
      } else {
        photo.isUserInteractionEnabled = false
      }
      return photo
    }
    super.init(frame: .zero)
    photos.forEach(addSubview)
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  override func layoutSubviews() {
    super.layoutSubviews()
    guard !photos.isEmpty else { return }
    if photos.count == 3 {
      // Three equal-height photos form one flat row. Both inner seams flare outward
      // toward the bottom, giving the middle photo the wider base in the reference.
      let gap = bounds.width * 7 / 540
      let slant = bounds.width * 16 / 540
      let leftTopSeam = bounds.width / 3 - slant / 4
      let leftBottomSeam = leftTopSeam - slant
      let rightTopSeam = bounds.width * 2 / 3 + slant / 4
      let rightBottomSeam = rightTopSeam + slant
      let radius = bounds.width * 30 / 540
      let leftTopRight = leftTopSeam - gap / 2
      let leftBottomRight = leftBottomSeam - gap / 2
      photos[0].frame = CGRect(x: 0, y: 0, width: leftTopRight, height: bounds.height)
      photos[0].setShape(corners: [
        CGPoint(x: 0, y: 0), CGPoint(x: leftTopRight, y: 0),
        CGPoint(x: leftBottomRight, y: bounds.height), CGPoint(x: 0, y: bounds.height)
      ], radius: radius)
      let centerLeft = leftBottomSeam + gap / 2
      let centerRight = rightBottomSeam - gap / 2
      photos[1].frame = CGRect(
        x: centerLeft, y: 0, width: centerRight - centerLeft, height: bounds.height)
      photos[1].setShape(corners: [
        CGPoint(x: leftTopSeam + gap / 2 - centerLeft, y: 0),
        CGPoint(x: rightTopSeam - gap / 2 - centerLeft, y: 0),
        CGPoint(x: centerRight - centerLeft, y: bounds.height),
        CGPoint(x: 0, y: bounds.height)
      ], radius: radius)
      let rightTopLeft = rightTopSeam + gap / 2
      let rightBottomLeft = rightBottomSeam + gap / 2
      photos[2].frame = CGRect(
        x: rightTopLeft, y: 0, width: bounds.width - rightTopLeft, height: bounds.height)
      photos[2].setShape(corners: [
        CGPoint(x: 0, y: 0), CGPoint(x: bounds.width - rightTopLeft, y: 0),
        CGPoint(x: bounds.width - rightTopLeft, y: bounds.height),
        CGPoint(x: rightBottomLeft - rightTopLeft, y: bounds.height)
      ], radius: radius)
      return
    }
    let gap = bounds.width / 358 * 6
    let slant = bounds.height * 0.075
    let width = (bounds.width - gap * CGFloat(photos.count - 1)) / CGFloat(photos.count)
    for (index, photo) in photos.enumerated() {
      let first = index == 0, last = index == photos.count - 1
      let left = CGFloat(index) * (width + gap) - (first ? 0 : slant / 2)
      let right = CGFloat(index) * (width + gap) + width + (last ? 0 : slant / 2)
      photo.frame = CGRect(x: left, y: 0, width: right - left, height: bounds.height)
      photo.setShape(leftInset: first ? 0 : slant, rightInset: last ? 0 : slant,
        radius: bounds.width / 358 * 20)
    }
  }
}

private final class HairComparisonPhoto: UIButton {
  private let photo: UIImageView
  private let silhouette = CAShapeLayer()
  init(imageName: String) {
    photo = hairImage(imageName)
    super.init(frame: .zero)
    addSubview(photo)
    photo.isUserInteractionEnabled = false
    photo.snp.makeConstraints { $0.edges.equalToSuperview() }
    layer.mask = silhouette
  }
  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  func setShape(leftInset: CGFloat, rightInset: CGFloat, radius: CGFloat) {
    let corners = [CGPoint(x: leftInset, y: 0), CGPoint(x: bounds.width, y: 0),
      CGPoint(x: bounds.width - rightInset, y: bounds.height), CGPoint(x: 0, y: bounds.height)]
    setShape(corners: corners, radius: radius)
  }
  func setShape(corners: [CGPoint], radius: CGFloat) {
    let path = UIBezierPath()
    func tangent(_ corner: CGPoint, toward point: CGPoint) -> CGPoint {
      let dx = point.x - corner.x, dy = point.y - corner.y
      let length = hypot(dx, dy)
      let distance = min(radius, length / 2)
      guard length > 0 else { return corner }
      return CGPoint(x: corner.x + dx / length * distance, y: corner.y + dy / length * distance)
    }
    for index in 0..<4 {
      let corner = corners[index]
      let start = tangent(corner, toward: corners[(index + 3) % 4])
      let end = tangent(corner, toward: corners[(index + 1) % 4])
      if index == 0 { path.move(to: start) } else { path.addLine(to: start) }
      path.addQuadCurve(to: end, controlPoint: corner)
    }
    path.close()
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    silhouette.frame = bounds
    silhouette.path = path.cgPath
    CATransaction.commit()
  }
  override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
    super.point(inside: point, with: event) && (silhouette.path?.contains(point) ?? false)
  }
}
