import SnapKit
import UIKit

/// TOI™ 技术原理（Figma `1697:22255`）：全屏沉浸，无系统导航栏
final class HealthTOIPrincipleViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stepsGradient = CAGradientLayer()
    private weak var stepsCard: UIView?

    private static let pageBg = UIColor(red: 232 / 255, green: 238 / 255, blue: 238 / 255, alpha: 1)
    private static let titleColor = UIColor(red: 51 / 255, green: 51 / 255, blue: 51 / 255, alpha: 1)
    private static let bodyColor = UIColor(red: 102 / 255, green: 102 / 255, blue: 102 / 255, alpha: 1)

    private static let steps: [(title: String, body: String)] = [
        (
            "1、视频采集",
            "TOI™使用任何普通摄像头，包括智能手机、笔记本或平板电脑上的摄像头，获取被测对象的图像。"
        ),
        (
            "2、人脸检测和追踪",
            "TOI™能自动检测和追踪人脸并识别关键的兴趣区域(ROIs)。"
        ),
        (
            "3、提取血液数据",
            "人的皮肤是半透明的，光线因为波长不同经过不同的皮层反射出来，从而能被用于揭示人面部的血流信息。这些包含在普通的视频图像中的信息可以被提取出来。TOI™提取出这些血流信息之后，将其加密上传云端，由DeepAffex™深度情感人工智能引擎作进一步处理。"
        ),
        (
            "4、信号处理和深度学习",
            "摄像头采集并提取出的面部血流数据将上传至云端，交由 DeepAffex™ 引擎开展进一步精细化信号处理；依托经过海量样本训练、基于深度学习构建的人工智能模型，系统可自动解析数据特征，分析并预测出用户多项生理指标与心理情绪状态"
        ),
        (
            "5、结果显示",
            "DeepAffex™引擎处理后的结果将发回您的设备，以供查看和进一步分析。DeepAffex™提供的结果示例如下: 心率，血压，心理压力。"
        ),
    ]

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        HGAnalytics.BloodPressureTab.track(HGAnalyticsState.BloodTab.principleShow)
    }

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        hidesBottomBarWhenPushed = true
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        hidesBottomBarWhenPushed = true
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        edgesForExtendedLayout = .all
        extendedLayoutIncludesOpaqueBars = true
        view.backgroundColor = Self.pageBg
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.hidesBackButton = true
        build()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        navigationController?.interactivePopGestureRecognizer?.delegate = nil
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 返回「我的」等带栏页面时恢复导航栏
        if isMovingFromParent || isBeingDismissed {
            navigationController?.setNavigationBarHidden(false, animated: animated)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let card = stepsCard {
            stepsGradient.frame = card.bounds
        }
    }

    @objc private func popBack() {
        navigationController?.popViewController(animated: true)
    }

    private func build() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.backgroundColor = .clear
        scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalTo(view)
        }

        let hero = UIImageView(image: UIImage(named: "toi_principle_hero_banner"))
        hero.contentMode = .scaleAspectFill
        hero.clipsToBounds = true
        contentView.addSubview(hero)
        hero.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(contentView.snp.width).multipliedBy(436.0 / 375.0)
        }

        // Figma：patent.top = 325 / 375 * width
        let patentTop = UIView()
        patentTop.isUserInteractionEnabled = false
        contentView.addSubview(patentTop)
        patentTop.snp.makeConstraints {
            $0.top.leading.equalToSuperview()
            $0.width.equalToSuperview()
            $0.height.equalTo(contentView.snp.width).multipliedBy(325.0 / 375.0)
        }

        let patent = UIImageView(image: UIImage(named: "toi_principle_patent_card"))
        patent.contentMode = .scaleAspectFit
        patent.clipsToBounds = true
        contentView.addSubview(patent)
        patent.snp.makeConstraints {
            $0.top.equalTo(patentTop.snp.bottom)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(patent.snp.width).multipliedBy(257.0 / 343.0)
        }

        // Figma：steps.top = 598 / 375 * width
        let stepsTop = UIView()
        stepsTop.isUserInteractionEnabled = false
        contentView.addSubview(stepsTop)
        stepsTop.snp.makeConstraints {
            $0.top.leading.equalToSuperview()
            $0.width.equalToSuperview()
            $0.height.equalTo(contentView.snp.width).multipliedBy(598.0 / 375.0)
        }

        let card = makeStepsCard()
        stepsCard = card
        contentView.addSubview(card)
        card.snp.makeConstraints {
            $0.top.equalTo(stepsTop.snp.bottom)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(40)
        }

        // 叠在内容上的返回（对齐 Figma：safeArea 下、leading 16、32×32）
        let back = UIButton(type: .system)
        back.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        back.tintColor = AppColor.text
        back.backgroundColor = .clear
        back.addTarget(self, action: #selector(popBack), for: .touchUpInside)
        view.addSubview(back)
        back.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(6)
            $0.size.equalTo(32)
        }
    }

    private func makeStepsCard() -> UIView {
        let card = UIView()
        card.layer.cornerRadius = 20
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.cgColor
        card.clipsToBounds = true
        stepsGradient.colors = [
            UIColor.white.withAlphaComponent(0.43).cgColor,
            UIColor.white.withAlphaComponent(0.8).cgColor
        ]
        stepsGradient.startPoint = CGPoint(x: 0.5, y: 0)
        stepsGradient.endPoint = CGPoint(x: 0.5, y: 1)
        card.layer.insertSublayer(stepsGradient, at: 0)

        let title = UILabel()
        title.text = "TOI™能揭出丰富的健康信息"
        title.font = .systemFont(ofSize: 16, weight: .medium)
        title.textColor = Self.titleColor
        title.numberOfLines = 0
        card.addSubview(title)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        for step in Self.steps {
            stack.addArrangedSubview(makeStepBlock(title: step.title, body: step.body))
        }
        card.addSubview(stack)

        title.snp.makeConstraints {
            $0.top.equalToSuperview().offset(26)
            $0.leading.trailing.equalToSuperview().inset(16)
        }
        stack.snp.makeConstraints {
            $0.top.equalTo(title.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(28)
        }
        return card
    }

    private func makeStepBlock(title: String, body: String) -> UIView {
        let box = UIView()
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        titleLabel.textColor = Self.titleColor

        let bodyLabel = UILabel()
        bodyLabel.text = body
        bodyLabel.font = .systemFont(ofSize: 14)
        bodyLabel.textColor = Self.bodyColor
        bodyLabel.numberOfLines = 0

        box.addSubview(titleLabel)
        box.addSubview(bodyLabel)
        titleLabel.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
        }
        bodyLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(4)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        return box
    }
}
