import UIKit

/// 以 393 × 852 的设计稿为基准，统一提供尺寸缩放与首页响应式布局参数。
///
/// `w/h/s` 适合没有容器上下文的普通页面；首页使用 `metrics(for:)`，这样在
/// iPad 分屏、横竖屏切换时会根据当前窗口宽度计算，而不是错误地使用整块屏幕。
enum UIAdapter {
    static let designWidth: CGFloat = 393
    static let designHeight: CGFloat = 852
    static let maximumHomeContentWidth: CGFloat = 1_024

    static var widthScale: CGFloat {
        UIScreen.main.bounds.width / designWidth
    }

    static var heightScale: CGFloat {
        UIScreen.main.bounds.height / designHeight
    }

    static func w(_ value: CGFloat) -> CGFloat { value * widthScale }
    static func h(_ value: CGFloat) -> CGFloat { value * heightScale }
    static func s(_ value: CGFloat) -> CGFloat { value * min(widthScale, heightScale) }

    struct Metrics {
        let availableSize: CGSize

        var contentWidth: CGFloat {
            min(max(availableSize.width, 0), UIAdapter.maximumHomeContentWidth)
        }

        var usesRegularWidth: Bool { contentWidth >= 600 }

        /// 手机允许随屏幕小幅缩放，iPad 则限制放大倍数，避免字体、圆角和图标过大。
        var widthScale: CGFloat {
            let upperBound: CGFloat = usesRegularWidth ? 1.22 : 1.12
            return min(max(contentWidth / designWidth, 0.84), upperBound)
        }

        var heightScale: CGFloat {
            min(max(availableSize.height / designHeight, 0.84), 1.16)
        }

        var uniformScale: CGFloat { min(widthScale, heightScale) }

        func w(_ value: CGFloat) -> CGFloat { value * widthScale }
        func h(_ value: CGFloat) -> CGFloat { value * heightScale }
        func s(_ value: CGFloat) -> CGFloat { value * uniformScale }

        var homeSideInset: CGFloat { usesRegularWidth ? 24 : w(16) }

        var recommendationColumns: Int {
            if contentWidth >= 940 { return 4 }
            if contentWidth >= 600 { return 3 }
            return 2
        }

        var gameColumns: Int {
            contentWidth >= 700 ? 4 : 3
        }

        var dockWidth: CGFloat {
            if usesRegularWidth { return min(420, contentWidth - 64) }
            return min(w(311), contentWidth - 32)
        }

        var dockHeight: CGFloat { min(s(64), 72) }
    }

    static func metrics(for availableSize: CGSize) -> Metrics {
        Metrics(availableSize: availableSize)
    }
}
