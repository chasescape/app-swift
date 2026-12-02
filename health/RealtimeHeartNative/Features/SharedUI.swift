import SnapKit
import UIKit

enum AppColor {
    static let background = UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1)
    static let primary = UIColor(red: 61 / 255, green: 179 / 255, blue: 176 / 255, alpha: 1)
    static let text = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
}

extension UIViewController {
    func installBackground(_ imageName: String? = nil) {
        view.backgroundColor = AppColor.background
        guard let imageName else { return }
        let assetName = imageName.replacingOccurrences(of: ".png", with: "")
        guard let image = UIImage(named: assetName) else { return }
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        view.insertSubview(imageView, at: 0)
        imageView.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview(); $0.height.equalTo(view.snp.width).multipliedBy(0.8) }
    }

    func makeTitle(_ title: String) {
        navigationItem.title = title
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = AppColor.text
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: AppColor.text]
    }
}

final class MetricCard: UIView {
    init(title: String, value: String, unit: String) {
        super.init(frame: .zero)
        backgroundColor = .white.withAlphaComponent(0.72)
        layer.cornerRadius = 20
        let titleLabel = UILabel(); titleLabel.text = title; titleLabel.textColor = .secondaryLabel; titleLabel.font = .systemFont(ofSize: 14)
        let valueLabel = UILabel(); valueLabel.text = value; valueLabel.textColor = AppColor.text; valueLabel.font = .systemFont(ofSize: 32, weight: .bold)
        let unitLabel = UILabel(); unitLabel.text = unit; unitLabel.textColor = .secondaryLabel; unitLabel.font = .systemFont(ofSize: 13)
        addSubview(titleLabel); addSubview(valueLabel); addSubview(unitLabel)
        titleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(16) }
        valueLabel.snp.makeConstraints { $0.leading.equalToSuperview().inset(16); $0.bottom.equalToSuperview().inset(16) }
        unitLabel.snp.makeConstraints { $0.leading.equalTo(valueLabel.snp.trailing).offset(4); $0.bottom.equalTo(valueLabel).offset(-4); $0.trailing.lessThanOrEqualToSuperview().inset(12) }
    }
    required init?(coder: NSCoder) { nil }
}

final class PrimaryButton: UIButton {
    init(title: String) {
        super.init(frame: .zero)
        configuration = .filled(); configuration?.title = title; configuration?.baseBackgroundColor = AppColor.primary; configuration?.baseForegroundColor = .white
        configuration?.cornerStyle = .capsule
        titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
    }
    required init?(coder: NSCoder) { nil }
}

final class HealthInformationButton: UIButton {
    init(title: String = "方法说明与参考资料") {
        super.init(frame: .zero)
        var configuration = UIButton.Configuration.tinted()
        configuration.title = title
        configuration.image = UIImage(systemName: "book.closed.fill")
        configuration.imagePadding = 8
        configuration.baseBackgroundColor = AppColor.primary.withAlphaComponent(0.14)
        configuration.baseForegroundColor = AppColor.primary
        configuration.cornerStyle = .medium
        self.configuration = configuration
        contentHorizontalAlignment = .leading
        titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
    }

    required init?(coder: NSCoder) { nil }
}

struct HealthReference {
    let source: String
    let title: String
    let url: String
}

enum HealthInformationTopic {
    case pulseEstimate
    case bodyMassIndex
    case healthRecords

    var title: String {
        switch self {
        case .pulseEstimate: "脉率估算说明"
        case .bodyMassIndex: "BMI 计算说明"
        case .healthRecords: "健康记录说明"
        }
    }

    var sections: [(title: String, body: String)] {
        switch self {
        case .pulseEstimate:
            [
                (
                    "估算原理",
                    "后置摄像头和闪光灯采集指尖反射光的周期性变化，本地算法根据光电容积脉搏波（PPG）信号估算每分钟脉搏次数。本应用只使用平均脉率结果。"
                ),
                (
                    "结果边界",
                    "结果是消费级设备产生的脉率估算值，不是心电图，也不用于检测心律失常。本应用不会通过摄像头提供其他健康指标。"
                ),
                (
                    "影响因素与安全提示",
                    "手指移动、按压过重、手指温度、皮肤状态和不同设备的摄像头特性都可能影响结果。请勿依据本结果作出医疗决定；如感到不适或需要判断健康状况，请使用合规医疗设备并咨询医生。"
                )
            ]
        case .bodyMassIndex:
            [
                (
                    "计算方式",
                    "BMI 按体重（千克）÷ 身高（米）的平方计算。本应用只展示计算值，不根据 BMI 自动判断健康状况或提供治疗建议。"
                ),
                (
                    "使用限制",
                    "BMI 是基于身高和体重的概括性指标，不能直接反映个人体脂、肌肉量或具体健康状态。需要健康评估时请咨询医生。"
                )
            ]
        case .healthRecords:
            [
                (
                    "数据来源",
                    "血压和血糖均由用户根据外部设备读数手动录入。本应用不会使用手机传感器测量血压或血糖。"
                ),
                (
                    "展示方式",
                    "近 7 天概览仅进行记录次数、算术平均值和变化趋势展示，不自动判断偏高、偏低或作出诊断。不同人群的判断标准可能不同，请由医生结合规范测量和个人情况解释。"
                )
            ]
        }
    }

    var references: [HealthReference] {
        switch self {
        case .pulseEstimate:
            [
                HealthReference(
                    source: "JMIR",
                    title: "智能手机摄像头 PPG 脉率研究",
                    url: "https://pmc.ncbi.nlm.nih.gov/articles/PMC5368348/"
                ),
                HealthReference(
                    source: "JMIR",
                    title: "智能手机 PPG 脉率研究 Meta 分析",
                    url: "https://pmc.ncbi.nlm.nih.gov/articles/PMC6834218/"
                )
            ]
        case .bodyMassIndex:
            [
                HealthReference(
                    source: "WHO",
                    title: "肥胖与超重：BMI 定义及计算方式",
                    url: "https://www.who.int/news-room/fact-sheets/detail/obesity-and-overweight"
                )
            ]
        case .healthRecords:
            [
                HealthReference(
                    source: "WHO",
                    title: "高血压信息",
                    url: "https://www.who.int/news-room/fact-sheets/detail/hypertension"
                ),
                HealthReference(
                    source: "WHO",
                    title: "糖尿病与血糖信息",
                    url: "https://www.who.int/news-room/fact-sheets/detail/diabetes"
                )
            ]
        }
    }
}

final class HealthInformationViewController: UIViewController {
    private let topic: HealthInformationTopic

    init(topic: HealthInformationTopic) {
        self.topic = topic
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        makeTitle(topic.title)
        view.backgroundColor = AppColor.background

        let scrollView = UIScrollView()
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        scrollView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        stack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
            $0.width.equalTo(scrollView).offset(-32)
        }

        topic.sections.forEach { section in
            stack.addArrangedSubview(informationCard(title: section.title, body: section.body))
        }

        let referenceTitle = UILabel()
        referenceTitle.text = "资料来源"
        referenceTitle.font = .systemFont(ofSize: 18, weight: .bold)
        referenceTitle.textColor = AppColor.text
        stack.addArrangedSubview(referenceTitle)

        topic.references.enumerated().forEach { index, reference in
            stack.addArrangedSubview(referenceButton(reference, index: index))
        }
    }

    private func informationCard(title: String, body: String) -> UIView {
        let card = UIView()
        card.backgroundColor = .white.withAlphaComponent(0.9)
        card.layer.cornerRadius = 18
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = AppColor.text
        let bodyLabel = UILabel()
        bodyLabel.text = body
        bodyLabel.numberOfLines = 0
        bodyLabel.font = .systemFont(ofSize: 14)
        bodyLabel.textColor = .secondaryLabel
        card.addSubview(titleLabel)
        card.addSubview(bodyLabel)
        titleLabel.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(16) }
        bodyLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.leading.trailing.bottom.equalToSuperview().inset(16)
        }
        return card
    }

    private func referenceButton(_ reference: HealthReference, index: Int) -> UIButton {
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.plain()
        configuration.title = "\(reference.source) · \(reference.title)"
        configuration.image = UIImage(systemName: "arrow.up.right.square")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 8
        configuration.baseForegroundColor = AppColor.primary
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
        button.configuration = configuration
        button.contentHorizontalAlignment = .leading
        button.backgroundColor = .white.withAlphaComponent(0.9)
        button.layer.cornerRadius = 14
        button.tag = index
        button.addTarget(self, action: #selector(openReference(_:)), for: .touchUpInside)
        return button
    }

    @objc private func openReference(_ sender: UIButton) {
        guard topic.references.indices.contains(sender.tag) else { return }
        let reference = topic.references[sender.tag]
        navigationController?.pushViewController(
            WebViewController(title: reference.source, url: reference.url),
            animated: true
        )
    }
}

extension UILabel {
    /// 富文本协议链接：触点 → 字符下标（订阅 / 付费 / 挽留协议行共用）。
    func agreementLinkCharacterIndex(at point: CGPoint) -> Int? {
        guard let attributedText, bounds.contains(point) else { return nil }
        let textStorage = NSTextStorage(attributedString: attributedText)
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: bounds.size)
        textContainer.lineFragmentPadding = 0
        textContainer.maximumNumberOfLines = numberOfLines
        textContainer.lineBreakMode = lineBreakMode
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)
        layoutManager.ensureLayout(for: textContainer)
        let used = layoutManager.usedRect(for: textContainer)
        var adjusted = point
        adjusted.y -= (bounds.height - used.height) * 0.5 - used.origin.y
        guard used.insetBy(dx: -4, dy: -4).contains(adjusted) else { return nil }
        return layoutManager.characterIndex(
            for: adjusted,
            in: textContainer,
            fractionOfDistanceBetweenInsertionPoints: nil
        )
    }
}
