import UIKit
import SnapKit
import VeryFriendlyBoardBaseSDK

/// A copyable AI suggestion styled as the blue result pill from the Figma card.
final class AIReplySearchOptionCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier = "AIReplySearchOptionCollectionViewCell"
    private static let font = UIFont.systemFont(ofSize: adaptView(adapt: 14), weight: .regular)
    private static let minimumHeight = adaptView(adapt: 42)

    private var optionText = ""
    private var copyHandler: ((String) -> Void)?
    private let pillView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hex: "7B95FF")
        view.layer.cornerRadius = adaptView(adapt: 21)
        return view
    }()
    private let textLabel: UILabel = {
        let label = UILabel()
        label.font = font
        label.textColor = .white
        label.textAlignment = .left
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        return label
    }()
    private let copyButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "copy_icon"), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(pillView)
        pillView.addSubview(textLabel)
        pillView.addSubview(copyButton)
        copyButton.addTarget(self, action: #selector(copyTapped), for: .touchUpInside)
        pillView.snp.makeConstraints { $0.edges.equalToSuperview() }
        copyButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(adaptView(adapt: 10))
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: adaptView(adapt: 20), height: adaptView(adapt: 20)))
        }
        textLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(adaptView(adapt: 16))
            make.trailing.equalTo(copyButton.snp.leading).offset(adaptView(adapt: -8))
            make.top.bottom.equalToSuperview().inset(adaptView(adapt: 6))
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with option: AIReplyExpressOptionModel, onCopy: ((String) -> Void)? = nil) {
        optionText = option.text
        textLabel.text = option.text
        copyHandler = onCopy
    }

    static func height(for option: AIReplyExpressOptionModel, width: CGFloat) -> CGFloat {
        let rect = (option.text as NSString).boundingRect(
            with: CGSize(width: max(width - adaptView(adapt: 54), 0), height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil
        )
        return max(minimumHeight, ceil(rect.height) + adaptView(adapt: 12))
    }

    @objc private func copyTapped() {
        AICopyToastPresenter.copy(optionText, in: self)
        copyHandler?(optionText)
    }
}
