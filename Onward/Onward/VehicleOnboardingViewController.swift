import UIKit
import SnapKit

final class VehicleOnboardingViewController: UIViewController, UITextFieldDelegate {
    var onComplete: (() -> Void)?

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let finalWelcomeLabel = makeLabel("欢迎使用一路向前", size: 15, weight: .bold, color: AppColor.blue)
    private let introWelcomeLabel = makeLabel("欢迎使用一路向前", size: 30, weight: .bold, color: AppColor.blue)
    private let agreementButton = ExpandedHitButton(type: .system)
    private let completeButton = UIButton(type: .system)
    private let nameField = UITextField()
    private let plateField = UITextField()
    private let yearField = UITextField()
    private let mileageField = UITextField()
    private let energyControl = UISegmentedControl(items: ["纯电", "燃油", "混动"])
    private var revealViews: [UIView] = []
    private var didRunIntro = false
    private var hasAcceptedAgreement = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.surface
        buildUI()
        view.installKeyboardDismissGesture()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard !didRunIntro else { return }
        introWelcomeLabel.sizeToFit()
        introWelcomeLabel.center = CGPoint(x: view.bounds.midX, y: view.bounds.midY - 24)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        runIntroAnimationIfNeeded()
    }

    private func buildUI() {
        scrollView.keyboardDismissMode = .interactive
        scrollView.showsVerticalScrollIndicator = false
        contentStack.axis = .vertical
        contentStack.spacing = 18
        contentStack.isUserInteractionEnabled = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.bottom.equalToSuperview()
        }
        contentStack.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide).inset(UIEdgeInsets(top: 24, left: 24, bottom: 34, right: 24))
            make.width.equalTo(scrollView.frameLayoutGuide).offset(-48)
        }

        let title = makeLabel("先建立你的车辆档案", size: 32, weight: .bold, lines: 0)
        let subtitle = makeLabel("", size: 14, color: AppColor.muted, lines: 0)
        let subtitleStyle = NSMutableParagraphStyle()
        subtitleStyle.lineSpacing = 5
        subtitle.attributedText = NSAttributedString(
            string: "填写基础信息后，我们会为这辆车记录费用、保养和每一次重要变化。",
            attributes: [
                .font: UIFont.onward(14),
                .foregroundColor: AppColor.muted,
                .paragraphStyle: subtitleStyle
            ]
        )
        finalWelcomeLabel.alpha = 0
        contentStack.addArrangedSubview(finalWelcomeLabel)
        contentStack.setCustomSpacing(10, after: finalWelcomeLabel)
        contentStack.addArrangedSubview(title)
        contentStack.setCustomSpacing(12, after: title)
        contentStack.addArrangedSubview(subtitle)
        contentStack.setCustomSpacing(28, after: subtitle)

        let form = UIStackView()
        form.axis = .vertical
        form.spacing = 17
        form.backgroundColor = .white
        form.layer.cornerRadius = 24
        form.isLayoutMarginsRelativeArrangement = true
        form.layoutMargins = UIEdgeInsets(top: 22, left: 18, bottom: 22, right: 18)
        form.applyCardShadow(opacity: 0.06, radius: 18, y: 8)
        form.addArrangedSubview(field(title: "车辆名称 / 车型", placeholder: "例如：我的 Model 3", textField: nameField))
        form.addArrangedSubview(field(title: "车牌号", placeholder: "例如：沪 A·12345", textField: plateField))

        let pair = UIStackView()
        pair.axis = .horizontal
        pair.distribution = .fillEqually
        pair.spacing = 10
        pair.addArrangedSubview(field(title: "年份", placeholder: "例如：2026", textField: yearField, keyboard: .numberPad))
        pair.addArrangedSubview(field(title: "当前里程", placeholder: "例如：1200", textField: mileageField, keyboard: .numberPad))
        form.addArrangedSubview(pair)

        let energyStack = UIStackView()
        energyStack.axis = .vertical
        energyStack.spacing = 9
        energyStack.addArrangedSubview(makeLabel("能源类型", size: 11, weight: .semibold, color: UIColor(hex: 0x687586)))
        energyControl.selectedSegmentIndex = 0
        energyControl.selectedSegmentTintColor = .white
        energyControl.backgroundColor = UIColor(hex: 0xEEF2F7)
        energyControl.setTitleTextAttributes([.font: UIFont.onward(11, weight: .semibold)], for: .normal)
        energyControl.snp.makeConstraints { $0.height.equalTo(42) }
        energyStack.addArrangedSubview(energyControl)
        form.addArrangedSubview(energyStack)
        contentStack.addArrangedSubview(form)

        var configuration = UIButton.Configuration.filled()
        configuration.title = "完成并开始使用"
        configuration.image = UIImage(systemName: "arrow.right")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 9
        configuration.baseBackgroundColor = AppColor.navy
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .large
        completeButton.configuration = configuration
        completeButton.titleLabel?.font = .onward(14, weight: .bold)
        completeButton.addAction(UIAction { [weak self] _ in self?.save() }, for: .touchUpInside)
        completeButton.snp.makeConstraints { $0.height.equalTo(56) }
        contentStack.addArrangedSubview(completeButton)

        let agreement = agreementView()
        contentStack.setCustomSpacing(16, after: completeButton)
        contentStack.addArrangedSubview(agreement)

        revealViews = [title, subtitle, form, completeButton, agreement]
        revealViews.forEach { view in
            view.alpha = 0
            view.transform = CGAffineTransform(translationX: 0, y: 24).scaledBy(x: 0.97, y: 0.97)
        }

        introWelcomeLabel.textAlignment = .center
        introWelcomeLabel.accessibilityLabel = "欢迎使用一路向前"
        view.addSubview(introWelcomeLabel)
    }

    private func agreementView() -> UIView {
        let container = UIStackView()
        container.axis = .vertical
        container.alignment = .center
        container.spacing = 0

        let agreementRow = UIStackView()
        agreementRow.axis = .horizontal
        agreementRow.alignment = .center
        agreementRow.spacing = 6
        agreementButton.tintColor = AppColor.blue
        agreementButton.setPreferredSymbolConfiguration(
            UIImage.SymbolConfiguration(pointSize: 13, weight: .regular),
            forImageIn: .normal
        )
        agreementButton.setImage(UIImage(systemName: "circle"), for: .normal)
        agreementButton.imageView?.contentMode = .scaleAspectFit
        agreementButton.accessibilityLabel = "同意用户协议与隐私政策"
        agreementButton.addAction(UIAction { [weak self] _ in self?.toggleAgreement() }, for: .touchUpInside)
        agreementRow.addArrangedSubview(agreementButton)
        agreementButton.snp.makeConstraints { make in
            make.width.height.equalTo(18)
        }

        let textRow = UIStackView()
        textRow.axis = .horizontal
        textRow.alignment = .firstBaseline
        textRow.spacing = 0
        textRow.addArrangedSubview(makeLabel("我已阅读并同意", size: 11, weight: .medium, color: AppColor.muted))
        textRow.addArrangedSubview(agreementLinkButton("《用户协议》", document: .userAgreement))
        textRow.addArrangedSubview(makeLabel("和", size: 11, weight: .medium, color: AppColor.muted))
        textRow.addArrangedSubview(agreementLinkButton("《隐私政策》", document: .privacyPolicy))
        textRow.transform = CGAffineTransform(translationX: 0, y: 2)
        agreementRow.addArrangedSubview(textRow)
        container.addArrangedSubview(agreementRow)
        return container
    }

    private func agreementLinkButton(_ title: String, document: LegalDocument) -> UIButton {
        let button = UIButton(type: .system)
        button.contentEdgeInsets = .zero
        button.setAttributedTitle(
            NSAttributedString(
                string: title,
                attributes: [
                    .font: UIFont.onward(11, weight: .medium),
                    .foregroundColor: AppColor.blue,
                    .underlineStyle: NSUnderlineStyle.single.rawValue
                ]
            ),
            for: .normal
        )
        button.addAction(UIAction { [weak self] _ in self?.presentLegal(document) }, for: .touchUpInside)
        return button
    }

    private func presentLegal(_ document: LegalDocument) {
        let controller = LegalWebViewController(document: document)
        let navigationController = UINavigationController(rootViewController: controller)
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: true)
    }

    private func toggleAgreement() {
        hasAcceptedAgreement.toggle()
        let symbol = hasAcceptedAgreement ? "checkmark.circle.fill" : "circle"
        agreementButton.setImage(UIImage(systemName: symbol), for: .normal)
        agreementButton.accessibilityValue = hasAcceptedAgreement ? "已同意" : "未同意"
        UIView.animate(withDuration: 0.2) {
            self.agreementButton.transform = self.hasAcceptedAgreement ? CGAffineTransform(scaleX: 1.12, y: 1.12) : .identity
        } completion: { _ in
            UIView.animate(withDuration: 0.16) { self.agreementButton.transform = .identity }
        }
    }

    private func runIntroAnimationIfNeeded() {
        guard !didRunIntro else { return }
        didRunIntro = true
        view.layoutIfNeeded()
        let finalTextOrigin = finalWelcomeLabel.convert(CGPoint.zero, to: view)
        let finalTextSize = finalWelcomeLabel.intrinsicContentSize
        let targetCenter = CGPoint(
            x: finalTextOrigin.x + finalTextSize.width / 2,
            y: finalTextOrigin.y + finalTextSize.height / 2
        )

        UIView.animate(
            withDuration: 0.82,
            delay: 0.45,
            usingSpringWithDamping: 0.86,
            initialSpringVelocity: 0.15,
            options: [.curveEaseInOut]
        ) {
            self.introWelcomeLabel.center = targetCenter
            self.introWelcomeLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        } completion: { _ in
            self.finalWelcomeLabel.alpha = 1
            self.introWelcomeLabel.removeFromSuperview()
            self.revealContent()
        }
    }

    private func revealContent() {
        revealViews.enumerated().forEach { index, item in
            UIView.animate(
                withDuration: 0.58,
                delay: Double(index) * 0.075,
                usingSpringWithDamping: 0.78,
                initialSpringVelocity: 0.35,
                options: [.curveEaseOut]
            ) {
                item.alpha = 1
                item.transform = .identity
            }
        }
        let totalDelay = Double(max(revealViews.count - 1, 0)) * 0.075 + 0.35
        DispatchQueue.main.asyncAfter(deadline: .now() + totalDelay) { [weak self] in
            self?.contentStack.isUserInteractionEnabled = true
        }
    }

    private func field(title: String, placeholder: String, textField: UITextField, keyboard: UIKeyboardType = .default) -> UIView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 9
        stack.addArrangedSubview(makeLabel(title, size: 11, weight: .semibold, color: UIColor(hex: 0x687586)))
        textField.placeholder = placeholder
        textField.font = .onward(14, weight: .medium)
        textField.textColor = AppColor.ink
        textField.keyboardType = keyboard
        textField.autocorrectionType = .no
        textField.delegate = self
        textField.inputAccessoryView = keyboardToolbar()
        textField.backgroundColor = UIColor(hex: 0xF3F6FA)
        textField.layer.cornerRadius = 14
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        textField.leftViewMode = .always
        textField.snp.makeConstraints { $0.height.equalTo(50) }
        stack.addArrangedSubview(textField)
        return stack
    }

    private func keyboardToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.items = [
            UIBarButtonItem(systemItem: .flexibleSpace),
            UIBarButtonItem(title: "完成", style: .done, target: self, action: #selector(dismissKeyboard))
        ]
        return toolbar
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case nameField:
            plateField.becomeFirstResponder()
        case plateField:
            yearField.becomeFirstResponder()
        case yearField:
            mileageField.becomeFirstResponder()
        default:
            dismissKeyboard()
        }
        return true
    }

    private func save() {
        guard hasAcceptedAgreement else {
            let alert = UIAlertController(
                title: "请确认用户协议",
                message: "继续使用表示你已阅读并同意《用户协议》和《隐私政策》。",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "取消", style: .cancel))
            alert.addAction(UIAlertAction(title: "同意并继续", style: .default) { [weak self] _ in
                guard let self else { return }
                self.toggleAgreement()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                    self?.save()
                }
            })
            present(alert, animated: true)
            return
        }
        let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let plate = plateField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !name.isEmpty, !plate.isEmpty else {
            let alert = UIAlertController(title: "还差一点", message: "请填写车辆名称和车牌号。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "继续填写", style: .default))
            present(alert, animated: true)
            return
        }
        let vehicle = VehicleProfile(
            name: name,
            plate: plate,
            year: yearField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            energy: energyControl.titleForSegment(at: energyControl.selectedSegmentIndex) ?? "",
            mileage: mileageField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        )
        VehicleStore.add(vehicle)
        onComplete?()
    }
}

private final class ExpandedHitButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.insetBy(dx: -13, dy: -13).contains(point)
    }
}
