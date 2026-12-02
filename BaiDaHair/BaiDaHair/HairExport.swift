import Photos
import SnapKit
import UIKit

enum HairExport {
  static func saveVideo(_ url: URL, from owner: UIViewController) {
    if HairStore.shared.saveShouldFail {
      HairStore.shared.saveShouldFail = false
      showFailure(from: owner) { saveVideo(url, from: owner) }
      return
    }
    PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
      guard status == .authorized || status == .limited else {
        DispatchQueue.main.async {
          showFailure(from: owner, message: "请在系统设置中允许写入相册后重试。") { saveVideo(url, from: owner) }
        }
        return
      }
      PHPhotoLibrary.shared().performChanges({
        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
      }) { ok, _ in
        DispatchQueue.main.async {
          if ok {
            let alert = UIAlertController(title: "已保存到相册", message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "完成", style: .default))
            owner.present(alert, animated: true)
          } else {
            showFailure(from: owner) { saveVideo(url, from: owner) }
          }
        }
      }
    }
  }
  static func shareVideo(_ url: URL, from owner: UIViewController) {
    let share = UIActivityViewController(activityItems: [url], applicationActivities: nil)
    share.popoverPresentationController?.sourceView = owner.view
    share.popoverPresentationController?.sourceRect = CGRect(
      x: owner.view.bounds.midX, y: owner.view.bounds.maxY - 60, width: 1, height: 1)
    owner.present(share, animated: true)
  }
  static func save(_ image: UIImage, from owner: UIViewController) {
    if HairStore.shared.saveShouldFail {
      HairStore.shared.saveShouldFail = false
      showFailure(from: owner) { save(image, from: owner) }
      return
    }
    PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
      guard status == .authorized || status == .limited else {
        DispatchQueue.main.async {
          showFailure(from: owner, message: "尚未获得相册写入权限，请在系统设置中允许后重试。") { save(image, from: owner) }
        }
        return
      }
      PHPhotoLibrary.shared().performChanges({
        PHAssetChangeRequest.creationRequestForAsset(from: image)
      }) { ok, _ in
        DispatchQueue.main.async {
          if ok {
            let alert = UIAlertController(title: "已保存到相册", message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "完成", style: .default))
            owner.present(alert, animated: true)
          } else {
            showFailure(from: owner) { save(image, from: owner) }
          }
        }
      }
    }
  }
  static func share(_ image: UIImage, from owner: UIViewController) {
    let share = UIActivityViewController(activityItems: [image], applicationActivities: nil)
    share.popoverPresentationController?.sourceView = owner.view
    share.popoverPresentationController?.sourceRect = CGRect(
      x: owner.view.bounds.midX, y: owner.view.bounds.maxY - 60, width: 1, height: 1)
    owner.present(share, animated: true)
  }
  private static func showFailure(
    from owner: UIViewController, message: String = "内容已保留，重试只导出当前结果。", retry: @escaping () -> Void
  ) {
    let alert = HairConfirmationController(
      title: "保存失败", message: message, cancelTitle: "取消", confirmTitle: "重试保存",
      style: .saveFailure, onDelete: retry)
    owner.present(alert, animated: true)
  }
  static func document(_ stack: UIStackView) -> UIImage {
    let page = UIView()
    page.backgroundColor = .hairBackground
    page.addSubview(stack)
    stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(20) }
    return render(page, width: 390)
  }
  static func render(_ content: UIView, width: CGFloat = 390) -> UIImage {
    content.layoutIfNeeded()
    let size = content.systemLayoutSizeFitting(
      CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
      withHorizontalFittingPriority: .required, verticalFittingPriority: .fittingSizeLevel)
    content.bounds = CGRect(origin: .zero, size: CGSize(width: width, height: max(1, size.height)))
    content.layoutIfNeeded()
    let rendered = UIGraphicsImageRenderer(size: content.bounds.size).image { context in
      UIColor.hairBackground.setFill()
      context.fill(content.bounds)
      content.layer.render(in: context.cgContext)
    }
    #if DEBUG
      if ProcessInfo.processInfo.arguments.contains("-hair-export-check") {
        try? rendered.pngData()?.write(
          to: HairStore.directory.appendingPathComponent("qa-full-export.png"))
      }
    #endif
    return rendered
  }
}
