import UIKit

enum HealthMeasuringHaptics {
    /// 开测（需能明显感知，仍属轻档）
    static func measuringStarted() {
        fire(style: .medium, intensity: 0.9)
    }

    /// 测量过程中周期脉冲（扫线 / 采集中）
    static func measuringPulse() {
        fire(style: .light, intensity: 0.72)
    }

    /// 首次出心率
    static func heartRateAppeared() {
        fire(style: .medium, intensity: 0.75)
    }

    private static func fire(style: UIImpactFeedbackGenerator.FeedbackStyle, intensity: CGFloat) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        if #available(iOS 13.0, *) {
            generator.impactOccurred(intensity: intensity)
        } else {
            generator.impactOccurred()
        }
    }
}
