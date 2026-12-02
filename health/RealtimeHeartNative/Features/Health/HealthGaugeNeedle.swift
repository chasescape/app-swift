import SnapKit
import UIKit

/// 半环仪表指针：绕圆心摆百分比落点；针身再绕针尖做素材倾角修正。
enum HealthGaugeNeedle {
    /// 针尖相对径向的固定倾角。UIKit：负值=逆时针。
    static let artBiasDegrees: CGFloat = -15

    private static let pivotFromBottom: CGFloat = 4.3
    private static let tipRadius: CGFloat = 33
    private static let needleSize = CGSize(width: 7, height: 10)

    @discardableResult
    static func attach(to wrap: UIView, gauge: UIView, percent: Int) -> UIView {
        let needleHost = UIView()
        needleHost.isUserInteractionEnabled = false
        wrap.addSubview(needleHost)
        needleHost.snp.makeConstraints {
            $0.centerX.equalTo(gauge)
            $0.centerY.equalTo(gauge.snp.bottom).offset(-pivotFromBottom)
            $0.width.equalTo(12)
            $0.height.equalTo(tipRadius * 2)
        }

        // tipPivot.center == 针尖；transform 绕该点转，针尖不动
        let tipPivot = UIView()
        tipPivot.isUserInteractionEnabled = false
        tipPivot.backgroundColor = .clear
        needleHost.addSubview(tipPivot)
        tipPivot.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.centerY.equalTo(needleHost.snp.top)
            $0.width.height.equalTo(1)
        }

        let raw = UIImage(named: "health_home_gauge_needle")
        let image: UIImage? = {
            guard let raw, let cg = raw.cgImage else { return raw }
            return UIImage(cgImage: cg, scale: 3, orientation: .up)
        }()
        let needle = UIImageView(image: image)
        needle.contentMode = .scaleToFill
        tipPivot.addSubview(needle)
        needle.snp.makeConstraints {
            $0.width.equalTo(needleSize.width)
            $0.height.equalTo(needleSize.height)
            $0.centerX.equalToSuperview()
            // 针尖贴 tipPivot.center（1pt 高时 top≈center）
            $0.top.equalTo(tipPivot.snp.centerY)
        }

        // 1) 圆心旋转：只负责百分比落点
        let arcDegrees = HealthMetricBands.gaugeNeedleDegrees(
            percent: Double(percent),
            needleArtBiasDegrees: 0
        )
        needleHost.transform = CGAffineTransform(rotationAngle: arcDegrees * .pi / 180)

        // 2) 针尖为圆心：针身逆时针 15°
        tipPivot.transform = CGAffineTransform(rotationAngle: artBiasDegrees * .pi / 180)
        return needleHost
    }
}
