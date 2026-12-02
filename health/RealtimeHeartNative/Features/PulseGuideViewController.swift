import SnapKit
import UIKit

final class PulseGuideViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        makeTitle("估算指引")
        installBackground("rth_zhengti_bg.png")

        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = true

        let contentStack = UIStackView()
        contentStack.axis = .vertical
        contentStack.spacing = 20

        let imageCard = makeGuideImageCard()

        let titleLabel = UILabel()
        titleLabel.text = "准备开始脉率估算"
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textColor = AppColor.text
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        let instructions = UILabel()
        instructions.text = "1. 用食指完全覆盖后置摄像头和闪光灯\n2. 保持手指稳定，避免按压过重\n3. 估算期间请保持安静、不要说话"
        instructions.numberOfLines = 0
        instructions.font = .preferredFont(forTextStyle: .body)
        instructions.adjustsFontForContentSizeCategory = true
        instructions.textColor = .secondaryLabel

        let information = HealthInformationButton(title: "估算原理、局限与资料来源")
        information.addTarget(self, action: #selector(showInformation), for: .touchUpInside)

        let start = PrimaryButton(title: "开始估算")
        start.addTarget(self, action: #selector(startMeasurement), for: .touchUpInside)

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        [imageCard, titleLabel, instructions, information, start].forEach(contentStack.addArrangedSubview)

        scrollView.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
        contentStack.snp.makeConstraints {
            $0.top.bottom.equalTo(scrollView.contentLayoutGuide).inset(24)
            $0.centerX.equalTo(scrollView.frameLayoutGuide)
            $0.width.equalTo(scrollView.frameLayoutGuide).offset(-40).priority(.high)
            $0.width.lessThanOrEqualTo(720)
        }
        imageCard.snp.makeConstraints {
            $0.height.equalTo(300)
        }
        information.snp.makeConstraints {
            $0.height.greaterThanOrEqualTo(50)
        }
        start.snp.makeConstraints {
            $0.height.equalTo(56)
        }

        contentStack.setCustomSpacing(24, after: imageCard)
        contentStack.setCustomSpacing(10, after: titleLabel)
        contentStack.setCustomSpacing(24, after: instructions)
        contentStack.setCustomSpacing(12, after: information)
    }

    private func makeGuideImageCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .white.withAlphaComponent(0.32)
        card.layer.cornerRadius = 24
        card.clipsToBounds = true

        let imageView = UIImageView(image: UIImage(named: "rth_pulse_guide_phone"))
        imageView.contentMode = .scaleAspectFit
        card.addSubview(imageView)
        imageView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(12)
        }
        return card
    }

    @objc private func showInformation() {
        let destination = HealthInformationViewController(topic: .pulseEstimate)
        destination.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(destination, animated: true)
    }

    @objc private func startMeasurement() {
        StartupStore.shared.completeFirstMeasurementGuide()
        let destination = MeasurementViewController()
        destination.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(destination, animated: true)
    }
}
