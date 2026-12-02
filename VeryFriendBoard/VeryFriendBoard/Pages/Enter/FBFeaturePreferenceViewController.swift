import UIKit
import SnapKit
import CoreText

/// Kept separate from the artwork names so subsequent entry and paywall flows
/// can read the user's choice without depending on this screen's UI.
enum FBFeaturePreference: String {
    case screenReading
    case loveKeyboard

    private static let defaultsKey = "veryFriendBoard.onboarding.featurePreference"

    static var saved: FBFeaturePreference? {
        UserDefaults.standard.string(forKey: defaultsKey).flatMap(FBFeaturePreference.init(rawValue:))
    }

    var analyticsValue: String {
        switch self {
        case .screenReading: return "屏幕点读"
        case .loveKeyboard: return "恋爱键盘"
        }
    }

    func save() {
        UserDefaults.standard.set(rawValue, forKey: Self.defaultsKey)
    }
}

final class FBFeaturePreferenceViewController: UIViewController, UIScrollViewDelegate {
    var onCompletion: ((FBFeaturePreference) -> Void)?

    private var selectedPreference: FBFeaturePreference?
    private var hasCompleted = false
    private var hasTrackedPageShown = false
    private var artworkTopConstraint: Constraint?
    private var subtitleTopConstraint: Constraint?
    private var titleTopConstraint: Constraint?

    private let backgroundView: UIImageView = {
        let view = UIImageView(image: UIImage(named: "feature_preference_bg"))
        view.contentMode = .scaleToFill
        return view
    }()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let artworkView: FBFeaturePreferenceArtworkView = {
        let source = UIImage(named: "feature_preference_hero")
        let silhouette = UIImage(named: "feature_preference_hero_mask")
        let image: UIImage?
        if let source, let silhouette {
            // Preserve the original colors of the solid foreground separately
            // from the soft glow, which is composited over the page background.
            let format = UIGraphicsImageRendererFormat()
            format.scale = source.scale
            format.opaque = false
            let bounds = CGRect(origin: .zero, size: source.size)
            image = UIGraphicsImageRenderer(size: source.size, format: format).image { _ in
                source.draw(in: bounds)
                silhouette.draw(in: bounds, blendMode: .destinationIn, alpha: 1)
            }
        } else {
            image = source
        }
        return FBFeaturePreferenceArtworkView(source: source, foreground: image)
    }()
    private let optionsStack = UIStackView()

    private let skipButton: UIButton = {
        let button = UIButton(type: .custom)
        let label = FBFeaturePreferenceTextLabel()
        let font = UIFont(name: "PingFangSC-Regular", size: adaptView(adapt: 16))
            ?? .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.minimumLineHeight = adaptView(adapt: 16)
        paragraph.maximumLineHeight = adaptView(adapt: 16)
        label.font = font
        label.textColor = UIColor(hex: "666666")
        label.textAlignment = .center
        label.attributedText = NSAttributedString(string: "跳过", attributes: [
            .font: font, .foregroundColor: UIColor(hex: "666666"),
            .paragraphStyle: paragraph, .kern: 0
        ])
        label.isUserInteractionEnabled = false
        button.addSubview(label)
        label.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(adaptView(adapt: 32))
            make.height.equalTo(adaptView(adapt: 16))
        }
        button.isAccessibilityElement = true
        button.accessibilityLabel = "跳过"
        button.accessibilityIdentifier = "featurePreference.skip"
        return button
    }()

    private let titleLabel: UILabel = {
        let label = FBFeaturePreferenceTextLabel()
        let font = UIFont(name: "PingFangSC-Semibold", size: adaptView(adapt: 24))
            ?? .systemFont(ofSize: adaptView(adapt: 24), weight: .semibold)
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.minimumLineHeight = adaptView(adapt: 24)
        paragraph.maximumLineHeight = adaptView(adapt: 24)
        label.font = font
        label.textColor = UIColor(hex: "333333")
        label.numberOfLines = 1
        label.textAlignment = .center
        label.attributedText = NSAttributedString(string: "定制我的专属键盘", attributes: [
            .font: font, .foregroundColor: UIColor(hex: "333333"),
            .paragraphStyle: paragraph, .kern: 0
        ])
        label.accessibilityTraits = .header
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = FBFeaturePreferenceTextLabel()
        let font = UIFont(name: "PingFangSC-Regular", size: adaptView(adapt: 16))
            ?? .systemFont(ofSize: adaptView(adapt: 16), weight: .regular)
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = adaptView(adapt: 24)
        paragraph.maximumLineHeight = adaptView(adapt: 24)
        paragraph.alignment = .left
        label.font = font
        label.textColor = UIColor(hex: "777777")
        label.numberOfLines = 2
        label.textAlignment = .left
        label.attributedText = NSAttributedString(
            string: "选择你更喜欢的功能\n我们根据您的选择为您定制您的专属键盘",
            attributes: [.font: font, .paragraphStyle: paragraph, .kern: 0,
                         .foregroundColor: UIColor(hex: "777777")]
        )
        return label
    }()

    private let continueButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("立即定制", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: adaptView(adapt: 14), weight: .semibold)
        button.backgroundColor = UIColor(hex: "5C77FF")
        button.accessibilityIdentifier = "featurePreference.continue"
        return button
    }()

    private let readingOption = FBFeaturePreferenceOptionControl(
        title: "屏幕点读", subtitle: "点击文字，轻松听内容",
        imageName: "feature_preference_reading", identifier: "featurePreference.screenReading"
    )
    private let loveOption = FBFeaturePreferenceOptionControl(
        title: "恋爱键盘", subtitle: "AI帮回复，高情商聊天",
        imageName: "feature_preference_love", identifier: "featurePreference.loveKeyboard"
    )

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: "DFE1F8")
        setupViews()
        setupConstraints()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !hasTrackedPageShown else { return }
        hasTrackedPageShown = true
        BuryUploadUtil.featureCustomizationActivity(activityState: "定制专属键盘-展示")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .darkContent }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        // Scroll content begins 48 design points below the safe-area top.
        // Keep the illustration at design y=194, independent of notch height.
        artworkTopConstraint?.update(offset: adaptView(adapt: 194 - 48) - view.safeAreaInsets.top)
        subtitleTopConstraint?.update(offset: adaptView(adapt: 146 - 48) - view.safeAreaInsets.top)
        titleTopConstraint?.update(offset: adaptView(adapt: 106 - 48) - view.safeAreaInsets.top)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        continueButton.layer.cornerRadius = continueButton.bounds.height / 2
        artworkView.setNeedsDisplay()
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        artworkView.setNeedsDisplay()
    }

    private func setupViews() {
        [backgroundView, scrollView, skipButton, continueButton].forEach(view.addSubview)
        scrollView.addSubview(contentView)
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = false
        scrollView.delegate = self
        artworkView.backgroundImageView = backgroundView
        artworkView.isAccessibilityElement = false
        optionsStack.axis = .vertical
        optionsStack.spacing = adaptView(adapt: 12)
        optionsStack.addArrangedSubview(readingOption)
        optionsStack.addArrangedSubview(loveOption)
        [titleLabel, subtitleLabel, artworkView, optionsStack].forEach(contentView.addSubview)

        readingOption.addTarget(self, action: #selector(selectReading), for: .touchUpInside)
        loveOption.addTarget(self, action: #selector(selectLove), for: .touchUpInside)
        skipButton.addTarget(self, action: #selector(skip), for: .touchUpInside)
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
    }

    private func setupConstraints() {
        backgroundView.snp.makeConstraints { $0.edges.equalToSuperview() }
        skipButton.snp.makeConstraints { make in
            // A 44-point tap target centered on the 32×16 design text box.
            make.centerY.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 12.55 + 8))
            make.leading.equalToSuperview().offset(adaptView(adapt: 327 - 6))
            make.width.height.equalTo(adaptView(adapt: 44))
        }
        continueButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(adaptView(adapt: 22))
            make.height.equalTo(adaptView(adapt: 48))
        }
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(adaptView(adapt: 48))
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(continueButton.snp.top).offset(-adaptView(adapt: 16))
        }
        contentView.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide)
            make.width.equalTo(scrollView.frameLayoutGuide)
        }
        titleLabel.snp.makeConstraints { make in
            titleTopConstraint = make.top.equalToSuperview()
                .offset(adaptView(adapt: 106 - 48) - view.safeAreaInsets.top).constraint
            make.leading.equalToSuperview().offset(adaptView(adapt: 21))
            make.width.equalTo(adaptView(adapt: 192))
            make.height.equalTo(adaptView(adapt: 24))
        }
        subtitleLabel.snp.makeConstraints { make in
            subtitleTopConstraint = make.top.equalToSuperview()
                .offset(adaptView(adapt: 146 - 48) - view.safeAreaInsets.top).constraint
            make.leading.equalToSuperview().offset(adaptView(adapt: 21))
            make.width.equalTo(adaptView(adapt: 288))
            make.height.equalTo(adaptView(adapt: 48))
        }
        artworkView.snp.makeConstraints { make in
            artworkTopConstraint = make.top.equalToSuperview()
                .offset(adaptView(adapt: 194 - 48) - view.safeAreaInsets.top).constraint
            make.leading.equalToSuperview().offset(adaptView(adapt: 37))
            make.width.equalTo(adaptView(adapt: 301))
            make.height.equalTo(adaptView(adapt: 231))
        }
        optionsStack.snp.makeConstraints { make in
            make.top.equalTo(artworkView.snp.bottom)
            make.leading.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.bottom.equalToSuperview().inset(adaptView(adapt: 16))
        }
        [readingOption, loveOption].forEach { option in
            option.snp.makeConstraints { $0.height.equalTo(adaptView(adapt: 84)) }
        }
    }

    @objc private func selectReading() { select(.screenReading) }
    @objc private func selectLove() { select(.loveKeyboard) }

    private func select(_ preference: FBFeaturePreference) {
        guard !hasCompleted else { return }
        selectedPreference = preference
        readingOption.isSelected = preference == .screenReading
        loveOption.isSelected = preference == .loveKeyboard
    }

    @objc private func skip() {
        complete(with: .loveKeyboard, activityState: "定制专属键盘-跳过")
    }

    @objc private func continueTapped() {
        guard let preference = selectedPreference else {
            let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
            animation.values = [0, -8, 8, -6, 6, -3, 3, 0].map { adaptView(adapt: $0) }
            animation.duration = 0.4
            optionsStack.layer.add(animation, forKey: "selectionRequired")
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            UIAccessibility.post(notification: .announcement, argument: "请先选择你更喜欢的功能")
            return
        }
        complete(with: preference, activityState: "定制专属键盘-立即定制")
    }

    private func complete(with preference: FBFeaturePreference, activityState: String) {
        guard !hasCompleted else { return }
        hasCompleted = true
        preference.save()
        BuryUploadUtil.featureCustomizationActivity(activityState: activityState, preference: preference)
        onCompletion?(preference)
    }
}

/// The JPG's purple atmosphere is retained in the first pass. Drawing the
/// original foreground over it restores the white keys without tinting them.
private final class FBFeaturePreferenceArtworkView: UIView {
    weak var backgroundImageView: UIImageView?
    private let source: UIImage?
    private let foreground: UIImage?

    init(source: UIImage?, foreground: UIImage?) {
        self.source = source
        self.foreground = foreground
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func draw(_ rect: CGRect) {
        if let backgroundImageView {
            backgroundImageView.image?.draw(in: convert(backgroundImageView.bounds, from: backgroundImageView))
        }
        source?.draw(in: bounds, blendMode: .multiply, alpha: 1)
        foreground?.draw(in: bounds)
    }
}

private final class FBFeaturePreferenceOptionControl: UIControl {
    private let titleLabel = FBFeaturePreferenceTextLabel()
    private let subtitleLabel = FBFeaturePreferenceTextLabel()
    private let selectionImageView = UIImageView()
    private let artwork: UIImage?

    override var isSelected: Bool {
        didSet { updateSelection() }
    }

    init(title: String, subtitle: String, imageName: String, identifier: String) {
        artwork = UIImage(named: imageName)
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
        layer.cornerRadius = adaptView(adapt: 16)
        layer.borderWidth = adaptView(adapt: 1)
        isAccessibilityElement = true
        accessibilityLabel = title
        accessibilityValue = subtitle
        accessibilityIdentifier = identifier

        titleLabel.font = UIFont(name: "PingFangSC-Medium", size: adaptView(adapt: 18))
            ?? .systemFont(ofSize: adaptView(adapt: 18), weight: .medium)
        titleLabel.textColor = UIColor(hex: "333333")
        subtitleLabel.font = UIFont(name: "PingFangSC-Regular", size: adaptView(adapt: 14))
            ?? .systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
        subtitleLabel.textColor = UIColor(hex: "888888")
        for (label, text, lineHeight) in [(titleLabel, title, 18.0), (subtitleLabel, subtitle, 14.0)] {
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center
            paragraph.minimumLineHeight = adaptView(adapt: lineHeight)
            paragraph.maximumLineHeight = adaptView(adapt: lineHeight)
            label.numberOfLines = 1
            label.textAlignment = .center
            label.attributedText = NSAttributedString(string: text, attributes: [
                .font: label.font!,
                .foregroundColor: label.textColor!,
                .paragraphStyle: paragraph,
                .kern: 0
            ])
        }
        selectionImageView.contentMode = .scaleAspectFit
        [titleLabel, subtitleLabel, selectionImageView].forEach {
            $0.isUserInteractionEnabled = false
            addSubview($0)
        }
        selectionImageView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(adaptView(adapt: 16))
            make.size.equalTo(adaptView(adapt: 20))
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 20))
            make.leading.equalToSuperview().offset(adaptView(adapt: 84))
            make.width.equalTo(adaptView(adapt: 72))
            make.height.equalTo(adaptView(adapt: 18))
        }
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(adaptView(adapt: 50))
            make.leading.equalTo(titleLabel)
            make.width.equalTo(adaptView(adapt: 140))
            make.height.equalTo(adaptView(adapt: 14))
        }
        updateSelection()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func updateSelection() {
        layer.borderColor = (isSelected ? UIColor(hex: "7C89FF") : UIColor.white.withAlphaComponent(0.9)).cgColor
        selectionImageView.image = UIImage(systemName: isSelected ? "checkmark.circle.fill" : "circle")
        selectionImageView.tintColor = UIColor(hex: isSelected ? "5C77FF" : "AAAABB")
        accessibilityTraits = isSelected ? [.button, .selected] : [.button]
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        UIColor(hex: isSelected ? "FCFAFF" : "F9F8FF").setFill()
        let cardPath = UIBezierPath(roundedRect: bounds, cornerRadius: layer.cornerRadius)
        cardPath.fill()
        if let context = UIGraphicsGetCurrentContext() {
            context.saveGState()
            cardPath.addClip()
            // Overlapping elliptical color fields produce the diffuse finish;
            // their centers sit near/outside the top edge to keep the body light.
            drawDiffuseColor("E1E7FF", center: CGPoint(x: 0, y: 0.12),
                             radius: CGSize(width: 0.58, height: 1.35), in: context)
            drawDiffuseColor("F2E8FC", center: CGPoint(x: 0.50, y: -0.20),
                             radius: CGSize(width: 0.46, height: 1.25), in: context)
            drawDiffuseColor("C8B9FD", center: CGPoint(x: 1, y: -0.55),
                             radius: CGSize(width: 0.50, height: 1.40), in: context)
            context.restoreGState()
        }
        artwork?.draw(
            in: CGRect(x: adaptView(adapt: 16), y: (bounds.height - adaptView(adapt: 53)) / 2,
                       width: adaptView(adapt: 53), height: adaptView(adapt: 53)),
            blendMode: .multiply, alpha: 1
        )
    }

    private func drawDiffuseColor(_ hex: String, center: CGPoint, radius: CGSize, in context: CGContext) {
        let color = UIColor(hex: hex)
        guard let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: [color.cgColor, color.withAlphaComponent(0.35).cgColor,
                     color.withAlphaComponent(0).cgColor] as CFArray,
            locations: [0, 0.55, 1]
        ) else { return }
        context.saveGState()
        context.translateBy(x: bounds.width * center.x, y: bounds.height * center.y)
        context.scaleBy(x: bounds.width * radius.width, y: bounds.height * radius.height)
        context.drawRadialGradient(gradient, startCenter: .zero, startRadius: 0,
                                   endCenter: .zero, endRadius: 1, options: [])
        context.restoreGState()
    }
}

/// Draw explicit design lines without UILabel adding font leading or wrapping
/// an exactly fitting Chinese line because of fractional screen-scale rounding.
private final class FBFeaturePreferenceTextLabel: UILabel {
    override func drawText(in rect: CGRect) {
        guard let attributedText, let context = UIGraphicsGetCurrentContext() else {
            super.drawText(in: rect)
            return
        }
        let strings = attributedText.string.components(separatedBy: "\n")
        let paragraph = attributedText.length > 0
            ? attributedText.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle : nil
        let lineHeight = (paragraph?.maximumLineHeight ?? 0) > 0
            ? paragraph!.maximumLineHeight : bounds.height / CGFloat(strings.count)
        context.saveGState()
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1, y: -1)
        context.textMatrix = .identity
        var offset = 0
        for (index, string) in strings.prefix(numberOfLines > 0 ? numberOfLines : strings.count).enumerated() {
            let length = (string as NSString).length
            let text = attributedText.attributedSubstring(from: NSRange(location: offset, length: length))
            let line = CTLineCreateWithAttributedString(text)
            let ink = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
            let x: CGFloat
            switch textAlignment {
            case .center: x = (bounds.width - ink.width) / 2 - ink.minX
            case .right: x = bounds.width - ink.width - ink.minX
            default: x = -ink.minX
            }
            context.textPosition = CGPoint(
                x: x,
                y: bounds.height - lineHeight * (CGFloat(index) + 0.5) - ink.height / 2 - ink.minY
            )
            CTLineDraw(line, context)
            offset += length + 1
        }
        context.restoreGState()
    }
}
