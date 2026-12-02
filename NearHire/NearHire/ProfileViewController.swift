import UIKit
import SnapKit
import UniformTypeIdentifiers
import PhotosUI
import WebKit

final class ProfileViewController: ThemedViewController, UIDocumentPickerDelegate {
    private let stack = UIStackView()
    private let segmented = UISegmentedControl(items: ["浅色", "深色"])

    override func viewDidLoad() {
        super.viewDidLoad()
        let scroll = UIScrollView(); scroll.contentInsetAdjustmentBehavior = .never; view.addSubview(scroll); scroll.addSubview(stack)
        stack.axis = .vertical; stack.spacing = 12
        scroll.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.bottom.equalToSuperview() }
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 34, left: 18, bottom: 120, right: 18)); $0.width.equalToSuperview().offset(-36) }
        NotificationCenter.default.addObserver(self, selector: #selector(rebuild), name: .storeDidChange, object: nil)
        buildContent()
    }

    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); rebuild() }
    @objc private func rebuild() { guard isViewLoaded else { return }; stack.arrangedSubviews.forEach { $0.removeFromSuperview() }; buildContent() }

    private func buildContent() {
        let data = AppStore.shared.profile
        let avatar = UIImageView(); avatar.backgroundColor = .nhPurple; avatar.contentMode = .scaleAspectFill; avatar.round(30); avatar.snp.makeConstraints { $0.size.equalTo(60) }
        if let image = AppStore.shared.avatarImage {
            avatar.image = image
        } else {
            let initials = UILabel.make(data.initials, size: 14, weight: .bold, color: .nhBlack); initials.textAlignment = .center; avatar.addSubview(initials); initials.snp.makeConstraints { $0.edges.equalToSuperview() }
        }
        let kicker = UILabel.make("MY PROFILE", size: 10, weight: .bold, color: .nhPurple)
        let title = UILabel.make(data.name, size: 25, weight: .bold, color: AppTheme.current.foreground)
        let note = UILabel.make("资料仅保存在本机", size: 11, color: AppTheme.current.secondaryText)
        let text = UIStackView(arrangedSubviews: [kicker,title,note]); text.axis = .vertical; text.spacing = 3
        let edit = UIButton.symbol("pencil", tint: AppTheme.current.foreground); edit.backgroundColor = AppTheme.current.surface; edit.round(20); edit.addTarget(self, action: #selector(openEditor), for: .touchUpInside); edit.accessibilityLabel = "编辑个人资料"; edit.snp.makeConstraints { $0.size.equalTo(40) }
        let header = UIStackView(arrangedSubviews: [avatar,text,UIView(),edit]); header.spacing = 13; header.alignment = .center; stack.addArrangedSubview(header)

        let dark = AppTheme.current == .dark
        let cardText: UIColor = dark ? .nhBlack : .white
        let card = UIControl(); card.backgroundColor = dark ? .nhPurple : .nhBlack; card.round(20); card.snp.makeConstraints { $0.height.equalTo(190) }; card.addTarget(self, action: #selector(openEditor), for: .touchUpInside)
        let current = UILabel.make("当前目标  ·  点击编辑", size: 11, color: cardText.withAlphaComponent(0.58))
        let role = UILabel.make(data.targetRole, size: 25, weight: .bold, color: cardText); role.numberOfLines = 2
        let detail = UILabel.make("⌖ \(data.city) · \(data.salary) · \(data.experience)", size: 11, color: cardText.withAlphaComponent(0.58))
        let skills = UIStackView(arrangedSubviews: data.skills.prefix(4).map { PillLabel(text: $0, background: .white, textColor: .nhBlack) }); skills.spacing = 6
        [current,role,detail,skills].forEach(card.addSubview)
        current.snp.makeConstraints { $0.top.leading.equalToSuperview().inset(20) }; role.snp.makeConstraints { $0.top.equalTo(current.snp.bottom).offset(20); $0.leading.equalTo(current); $0.trailing.lessThanOrEqualToSuperview().inset(20) }; detail.snp.makeConstraints { $0.top.equalTo(role.snp.bottom).offset(8); $0.leading.equalTo(current) }; skills.snp.makeConstraints { $0.leading.bottom.equalToSuperview().inset(20) }
        stack.addArrangedSubview(card)

        let resumeCard = UIControl(); resumeCard.backgroundColor = AppTheme.current.surface; resumeCard.round(19); resumeCard.addTarget(self, action: #selector(selectResume), for: .touchUpInside); resumeCard.accessibilityLabel = AppStore.shared.resumeFileName == nil ? "上传简历" : "更换简历"
        let resumeIcon = UIImageView(image: UIImage(systemName: "doc.badge.plus")); resumeIcon.tintColor = AppTheme.current.foreground; resumeIcon.contentMode = .scaleAspectFit
        let resumeTitle = UILabel.make(AppStore.shared.resumeFileName == nil ? "上传简历" : "我的简历", size: 15, weight: .bold, color: AppTheme.current.foreground)
        let resumeHint = UILabel.make(AppStore.shared.resumeFileName ?? "支持 PDF、DOC、DOCX", size: 10, color: AppTheme.current.secondaryText); resumeHint.lineBreakMode = .byTruncatingMiddle
        let resumeText = UIStackView(arrangedSubviews: [resumeTitle, resumeHint]); resumeText.axis = .vertical; resumeText.spacing = 4
        let resumeAction = UILabel.make(AppStore.shared.resumeFileName == nil ? "选择文件" : "更换", size: 12, weight: .semibold, color: .nhPurple)
        let resumeArrow = UIImageView(image: UIImage(systemName: "chevron.right")); resumeArrow.tintColor = .secondaryLabel
        [resumeIcon, resumeText, resumeAction, resumeArrow].forEach(resumeCard.addSubview)
        resumeIcon.snp.makeConstraints { $0.leading.equalToSuperview().inset(16); $0.centerY.equalToSuperview(); $0.size.equalTo(24) }
        resumeText.snp.makeConstraints { $0.leading.equalTo(resumeIcon.snp.trailing).offset(12); $0.centerY.equalToSuperview(); $0.trailing.lessThanOrEqualTo(resumeAction.snp.leading).offset(-10) }
        resumeAction.snp.makeConstraints { $0.centerY.equalToSuperview(); $0.trailing.equalTo(resumeArrow.snp.leading).offset(-8) }
        resumeArrow.snp.makeConstraints { $0.centerY.equalToSuperview(); $0.trailing.equalToSuperview().inset(16) }
        resumeCard.snp.makeConstraints { $0.height.equalTo(72) }
        stack.addArrangedSubview(resumeCard)

        let themeCard = UIView(); themeCard.backgroundColor = AppTheme.current.surface; themeCard.round(19); themeCard.snp.makeConstraints { $0.height.equalTo(76) }
        let themeTitle = UILabel.make("外观模式", size: 15, weight: .bold, color: AppTheme.current.foreground), themeHint = UILabel.make("选择你喜欢的页面背景", size: 10, color: AppTheme.current.secondaryText)
        segmented.selectedSegmentIndex = dark ? 1 : 0; segmented.selectedSegmentTintColor = .white; segmented.backgroundColor = dark ? UIColor.white.withAlphaComponent(0.12) : UIColor.black.withAlphaComponent(0.06)
        segmented.setTitleTextAttributes([.foregroundColor: dark ? UIColor.white : UIColor.nhBlack, .font: UIFont.systemFont(ofSize: 12, weight: .medium)], for: .normal); segmented.setTitleTextAttributes([.foregroundColor: UIColor.nhBlack, .font: UIFont.systemFont(ofSize: 12, weight: .semibold)], for: .selected); segmented.addTarget(self, action: #selector(themeChanged), for: .valueChanged)
        [themeTitle,themeHint,segmented].forEach(themeCard.addSubview); themeTitle.snp.makeConstraints { $0.leading.top.equalToSuperview().inset(16) }; themeHint.snp.makeConstraints { $0.leading.equalTo(themeTitle); $0.top.equalTo(themeTitle.snp.bottom).offset(4) }; segmented.snp.makeConstraints { $0.trailing.equalToSuperview().inset(12); $0.centerY.equalToSuperview(); $0.width.equalTo(132) }; stack.addArrangedSubview(themeCard)

        let menu = UIStackView(); menu.axis = .vertical; menu.backgroundColor = AppTheme.current.surface; menu.round(19)
        [("bookmark","我的收藏"),("doc.text","用户协议"),("hand.raised","隐私政策"),("bubble.left","反馈"),("info.circle","关于我们")].enumerated().forEach { index,item in
            let row = menuRow(icon: item.0, title: item.1)
            row.tag = index
            row.isUserInteractionEnabled = true
            row.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openMenuItem(_:))))
            menu.addArrangedSubview(row)
            row.snp.makeConstraints { $0.height.equalTo(54) }
        }
        stack.addArrangedSubview(menu)
    }

    private func menuRow(icon: String, title: String) -> UIView { let row = UIStackView(); row.alignment = .center; row.spacing = 10; row.isLayoutMarginsRelativeArrangement = true; row.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16); let image = UIImageView(image: UIImage(systemName: icon)); image.tintColor = AppTheme.current.foreground; let label = UILabel.make(title, size: 14, weight: .semibold, color: AppTheme.current.foreground); let arrow = UIImageView(image: UIImage(systemName: "chevron.right")); arrow.tintColor = .secondaryLabel; row.addArrangedSubview(image); row.addArrangedSubview(label); row.addArrangedSubview(UIView()); row.addArrangedSubview(arrow); return row }
    @objc private func openEditor() { navigationController?.pushViewController(ProfileEditViewController(), animated: true) }
    @objc private func themeChanged() { AppTheme.current = segmented.selectedSegmentIndex == 0 ? .light : .dark }
    @objc private func openMenuItem(_ gesture: UITapGestureRecognizer) {
        guard let index = gesture.view?.tag else { return }
        if index == 0 {
            let favorites = FavoritesViewController(); favorites.hidesBottomBarWhenPushed = true
            navigationController?.pushViewController(favorites, animated: true)
            return
        }
        guard index <= 3, let url = URL(string: "https://www.baidu.com") else { return }
        let titles = ["用户协议", "隐私政策", "反馈"]
        navigationController?.pushViewController(WebContentViewController(pageTitle: titles[index - 1], url: url), animated: true)
    }
    @objc private func selectResume() {
        let types = [UTType.pdf, UTType(filenameExtension: "doc"), UTType(filenameExtension: "docx")].compactMap { $0 }
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = false
        present(picker, animated: true)
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        do {
            try AppStore.shared.saveResume(from: url)
            let alert = UIAlertController(title: "简历已添加", message: url.lastPathComponent, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "完成", style: .default))
            present(alert, animated: true)
        } catch {
            let alert = UIAlertController(title: "添加失败", message: "无法读取该文件，请重新选择。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            present(alert, animated: true)
        }
    }
}

final class WebContentViewController: UIViewController, WKNavigationDelegate {
    private let pageTitle: String
    private let url: URL
    private let webView = WKWebView(frame: .zero)
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private var progressObservation: NSKeyValueObservation?

    init(pageTitle: String, url: URL) {
        self.pageTitle = pageTitle
        self.url = url
        super.init(nibName: nil, bundle: nil)
        hidesBottomBarWhenPushed = true
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        let header = UIView(); header.backgroundColor = .white; view.addSubview(header)
        let back = UIButton.symbol("chevron.left", tint: .nhBlack); back.backgroundColor = UIColor.black.withAlphaComponent(0.06); back.round(20); back.addTarget(self, action: #selector(close), for: .touchUpInside)
        let title = UILabel.make(pageTitle, size: 17, weight: .bold, color: .nhBlack); title.textAlignment = .center
        header.addSubview(back); header.addSubview(title); header.addSubview(progressView)
        header.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview(); $0.bottom.equalTo(view.safeAreaLayoutGuide.snp.top).offset(58) }
        back.snp.makeConstraints { $0.leading.equalToSuperview().inset(18); $0.bottom.equalToSuperview().inset(8); $0.size.equalTo(40) }
        title.snp.makeConstraints { $0.centerX.equalToSuperview(); $0.centerY.equalTo(back) }
        progressView.progressTintColor = .nhPurple; progressView.trackTintColor = .clear
        progressView.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview(); $0.height.equalTo(2) }

        webView.navigationDelegate = self
        view.addSubview(webView)
        webView.snp.makeConstraints { $0.top.equalTo(header.snp.bottom); $0.leading.trailing.bottom.equalToSuperview() }
        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            self?.progressView.setProgress(Float(webView.estimatedProgress), animated: true)
            self?.progressView.isHidden = webView.estimatedProgress >= 1
        }
        webView.load(URLRequest(url: url))
    }

    @objc private func close() { navigationController?.popViewController(animated: true) }
}

final class ProfileEditViewController: ThemedViewController, PHPickerViewControllerDelegate {
    private let initialValues: [(String, String)]
    private var textFields: [UITextField] = []
    private let avatarView = UIImageView()
    private let avatarInitials = UILabel.make(size: 18, weight: .bold, color: .nhBlack)

    init() { let p = AppStore.shared.profile; initialValues = [("姓名",p.name),("当前城市",p.city),("期望岗位",p.targetRole),("期望薪资",p.salary),("工作经验",p.experience),("技能标签（用逗号分隔）",p.skills.joined(separator: "、"))]; super.init(nibName: nil, bundle: nil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let scroll = UIScrollView(); scroll.keyboardDismissMode = .interactive; view.addSubview(scroll)
        let content = UIStackView(); content.axis = .vertical; content.spacing = 14; scroll.addSubview(content)
        scroll.snp.makeConstraints { $0.edges.equalToSuperview() }; content.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 16, left: 20, bottom: 32, right: 20)); $0.width.equalToSuperview().offset(-40) }
        let header = UIStackView(); header.alignment = .center
        let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground); back.backgroundColor = AppTheme.current.surface; back.round(20); back.addTarget(self, action: #selector(close), for: .touchUpInside); back.snp.makeConstraints { $0.size.equalTo(40) }
        let title = UILabel.make("编辑求职档案", size: 22, weight: .bold, color: AppTheme.current.foreground); header.addArrangedSubview(back); header.addArrangedSubview(title); header.setCustomSpacing(14, after: back); header.addArrangedSubview(UIView()); content.addArrangedSubview(header)
        content.addArrangedSubview(UILabel.make("完善资料后，首页与求职卡片会同步更新", size: 12, color: AppTheme.current.secondaryText))

        let avatarCard = UIControl(); avatarCard.backgroundColor = AppTheme.current.surface; avatarCard.round(18); avatarCard.accessibilityLabel = AppStore.shared.avatarImage == nil ? "上传头像" : "更换头像"; avatarCard.addTarget(self, action: #selector(selectAvatar), for: .touchUpInside); avatarCard.snp.makeConstraints { $0.height.equalTo(92) }
        avatarView.backgroundColor = .nhPurple; avatarView.contentMode = .scaleAspectFill; avatarView.round(31); avatarView.isUserInteractionEnabled = false
        avatarInitials.text = AppStore.shared.profile.initials; avatarInitials.textAlignment = .center; avatarView.addSubview(avatarInitials)
        if let image = AppStore.shared.avatarImage { avatarView.image = image; avatarInitials.isHidden = true }
        let avatarTitle = UILabel.make(AppStore.shared.avatarImage == nil ? "上传头像" : "更换头像", size: 15, weight: .bold, color: AppTheme.current.foreground)
        let avatarHint = UILabel.make("从相册选择一张照片", size: 10, color: AppTheme.current.secondaryText)
        let avatarText = UIStackView(arrangedSubviews: [avatarTitle, avatarHint]); avatarText.axis = .vertical; avatarText.spacing = 4; avatarText.isUserInteractionEnabled = false
        let camera = UIImageView(image: UIImage(systemName: "camera.fill")); camera.tintColor = .nhBlack; camera.backgroundColor = .nhPurple; camera.contentMode = .center; camera.round(18); camera.isUserInteractionEnabled = false
        let arrow = UIImageView(image: UIImage(systemName: "chevron.right")); arrow.tintColor = .secondaryLabel; arrow.isUserInteractionEnabled = false
        [avatarView, avatarText, camera, arrow].forEach(avatarCard.addSubview)
        avatarView.snp.makeConstraints { $0.leading.equalToSuperview().inset(15); $0.centerY.equalToSuperview(); $0.size.equalTo(62) }
        avatarInitials.snp.makeConstraints { $0.edges.equalToSuperview() }
        avatarText.snp.makeConstraints { $0.leading.equalTo(avatarView.snp.trailing).offset(13); $0.centerY.equalToSuperview(); $0.trailing.lessThanOrEqualTo(camera.snp.leading).offset(-10) }
        camera.snp.makeConstraints { $0.centerY.equalToSuperview(); $0.trailing.equalTo(arrow.snp.leading).offset(-10); $0.size.equalTo(36) }
        arrow.snp.makeConstraints { $0.centerY.equalToSuperview(); $0.trailing.equalToSuperview().inset(15) }
        content.addArrangedSubview(avatarCard)

        for item in initialValues {
            let box = UIView(); box.backgroundColor = AppTheme.current.surface; box.round(16); box.snp.makeConstraints { $0.height.equalTo(72) }
            let label = UILabel.make(item.0, size: 10, weight: .medium, color: AppTheme.current.secondaryText)
            let field = UITextField(); field.text = item.1; field.textColor = AppTheme.current.foreground; field.font = .systemFont(ofSize: 16, weight: .semibold); field.returnKeyType = .next; field.clearButtonMode = .whileEditing
            box.addSubview(label); box.addSubview(field); label.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(14) }; field.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview().inset(14); $0.top.equalTo(label.snp.bottom).offset(4) }; content.addArrangedSubview(box); textFields.append(field)
        }
        let save = UIButton(type: .system); save.setTitle("保存资料", for: .normal); save.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold); save.backgroundColor = .nhPurple; save.setTitleColor(.nhBlack, for: .normal); save.round(16); save.addTarget(self, action: #selector(saveProfile), for: .touchUpInside); save.snp.makeConstraints { $0.height.equalTo(54) }; content.addArrangedSubview(save)
    }

    @objc private func selectAvatar() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else { return }
        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage else { return }
            DispatchQueue.main.async {
                do {
                    try AppStore.shared.saveAvatar(image)
                    self?.avatarView.image = image
                    self?.avatarInitials.isHidden = true
                } catch {
                    let alert = UIAlertController(title: "头像保存失败", message: "无法保存这张照片，请重新选择。", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "知道了", style: .default))
                    self?.present(alert, animated: true)
                }
            }
        }
    }

    @objc private func saveProfile() {
        let values = textFields.map { ($0.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
        guard values.count == 6, values.dropLast().allSatisfy({ !$0.isEmpty }) else { let alert = UIAlertController(title: "请完善资料", message: "姓名、城市、岗位、薪资和经验不能为空。", preferredStyle: .alert); alert.addAction(UIAlertAction(title: "知道了", style: .default)); present(alert, animated: true); return }
        let skillValues = values[5].components(separatedBy: CharacterSet(charactersIn: "、,，")).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        AppStore.shared.profile = UserProfile(name: values[0], city: values[1], targetRole: values[2], salary: values[3], experience: values[4], skills: skillValues.isEmpty ? ["待补充"] : skillValues)
        navigationController?.popViewController(animated: true)
    }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}
