import UIKit

class VipGradientLabel: UILabel {
    
    // 渐变颜色设置
    var colors: [UIColor] = [
        UIColor(red: 0.42, green: 0.26, blue: 0, alpha: 1),
        UIColor(red: 0.25, green: 0.16, blue: 0.02, alpha: 1)
    ]

    override func drawText(in rect: CGRect) {
        // 1. 先将文字绘制到一张透明图片上，作为遮罩（Mask）
        // 这样可以完美保留 UILabel 原有的文字对齐、换行等所有特性
        let renderer = UIGraphicsImageRenderer(bounds: rect)
        let maskImage = renderer.image { ctx in
            // 只需要文字的形状，所以颜色不重要
            super.drawText(in: rect)
        }

        guard let cgContext = UIGraphicsGetCurrentContext(),
              let cgMaskImage = maskImage.cgImage else { return }

        // 保存状态
        cgContext.saveGState()

        // 2. 核心步骤：翻转坐标系
        // 因为 Core Graphics 的坐标原点在左下角，而 UIKit 在左上角
        cgContext.translateBy(x: 0, y: rect.height)
        cgContext.scaleBy(x: 1.0, y: -1.0)

        // 3. 将当前绘图区域剪裁（Clip）成文字的形状
        // 这一步之后，你画任何东西都只会在文字范围内显示
        cgContext.clip(to: rect, mask: cgMaskImage)

        // 4. 绘制渐变色
        let cgColors = colors.map { $0.cgColor } as CFArray
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let gradient = CGGradient(colorsSpace: colorSpace, colors: cgColors, locations: nil) else { return }

        // 从左往右画渐变
        cgContext.drawLinearGradient(gradient,
                                     start: CGPoint(x: rect.minX, y: 0),
                                     end: CGPoint(x: rect.maxX, y: 0),
                                     options: [])

        // 恢复状态
        cgContext.restoreGState()
    }
}
