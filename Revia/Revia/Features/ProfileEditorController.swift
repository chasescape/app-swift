import UIKit
import PhotosUI
import SnapKit

func profileAvatar(data: Data?, size: CGFloat, adapter a: UIAdapter, action: @escaping () -> Void) -> ActionButton {
    let button = ActionButton(action: action)
    button.backgroundColor = UIColor(hex: 0xE9E0FF)
    button.layer.cornerRadius = a.s(size / 2)
    button.clipsToBounds = true
    button.snp.makeConstraints { $0.size.equalTo(a.s(size)) }
    updateProfileAvatar(button, data: data, adapter: a)
    return button
}

private func updateProfileAvatar(_ button: ActionButton, data: Data?, adapter a: UIAdapter) {
    button.subviews.filter { $0.tag == 804 }.forEach { $0.removeFromSuperview() }
    if let data = data, let image = UIImage(data: data) {
        button.setImage(nil, for: .normal)
        let preview = UIImageView(image: image)
        preview.tag = 804; preview.contentMode = .scaleAspectFill; preview.clipsToBounds = true
        preview.isUserInteractionEnabled = false; preview.isAccessibilityElement = false
        button.addSubview(preview)
        preview.snp.makeConstraints { $0.edges.equalToSuperview() }
    } else {
        button.setImage(UIImage(systemName: "person"), for: .normal)
        button.tintColor = Palette.pressed
        button.setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: button.layer.cornerRadius * 0.9), forImageIn: .normal)
    }
}

final class ProfileEditorController: WholesalePage, PHPickerViewControllerDelegate, UITextFieldDelegate {
    private let nickname = UITextField()
    private var avatarData: Data?
    private var avatarButton: ActionButton?
    private var isLoadingPhoto = false
    private let footer = UIView()
    override var bottomInset: CGFloat { 24 }

    override func viewDidLoad() {
        title = "个人资料"
        avatarData = store.state.avatarData
        super.viewDidLoad()
        let a = adapter
        footer.backgroundColor = .white; view.addSubview(footer)
        footer.snp.makeConstraints { $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top) }
        let save = primary("保存", a) { [weak self] in self?.save() }
        footer.addSubview(save)
        save.snp.makeConstraints { $0.edges.equalToSuperview().inset(UIEdgeInsets(top: a.h(12), left: a.w(20), bottom: a.h(12), right: a.w(20))) }
        scroll.snp.remakeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(footer.snp.top) }
    }
    override func render() {
        guard content.arrangedSubviews.isEmpty else { return }
        super.render(); let a = adapter
        let avatar = profileAvatar(data: avatarData, size: 76, adapter: a) { [weak self] in self?.pickPhoto() }
        avatar.accessibilityLabel = "更换头像"
        avatarButton = avatar
        let change = textAction("更换头像", a, color: Palette.pressed) { [weak self] in self?.pickPhoto() }
        let heading = column([avatar, change], spacing: a.h(5)); heading.alignment = .center
        nickname.text = store.state.nickname
        nickname.font = a.font(15); nickname.textColor = Palette.ink
        nickname.borderStyle = .none
        nickname.backgroundColor = UIColor(hex: 0xF6F4FA)
        nickname.layer.cornerRadius = a.s(14)
        nickname.clearButtonMode = .whileEditing
        nickname.adjustsFontForContentSizeCategory = true
        let inset = UIView(frame: CGRect(x: 0, y: 0, width: a.w(16), height: 1))
        nickname.leftView = inset; nickname.leftViewMode = .always
        nickname.accessibilityLabel = "昵称"
        nickname.attributedPlaceholder = NSAttributedString(string: "给自己起个昵称", attributes: [.foregroundColor: Palette.tertiary])
        nickname.returnKeyType = .done; nickname.delegate = self
        nickname.snp.makeConstraints { $0.height.greaterThanOrEqualTo(max(52, a.h(54))) }
        add(heading, column([label("昵称", 13, a, weight: .medium, color: Palette.secondary), nickname], spacing: a.h(10)))
    }
    private func pickPhoto() {
        guard !isLoadingPhoto else { return }
        view.endEditing(true)
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider else { return }
        guard provider.canLoadObject(ofClass: UIImage.self) else { toast("请选择有效图片"); return }
        isLoadingPhoto = true
        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoadingPhoto = false
                guard let image = object as? UIImage, image.size.width > 0, image.size.height > 0 else { self.toast("图片读取失败，请重试"); return }
                let format = UIGraphicsImageRendererFormat(); format.scale = 1; format.opaque = true
                let portrait = UIGraphicsImageRenderer(size: CGSize(width: 512, height: 512), format: format).image { context in
                    UIColor.white.setFill(); context.fill(CGRect(x: 0, y: 0, width: 512, height: 512))
                    let scale = max(512 / image.size.width, 512 / image.size.height)
                    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
                    image.draw(in: CGRect(x: (512 - size.width) / 2, y: (512 - size.height) / 2, width: size.width, height: size.height))
                }
                guard let data = portrait.jpegData(compressionQuality: 0.82) else { self.toast("图片处理失败，请重试"); return }
                self.avatarData = data
                if let button = self.avatarButton { updateProfileAvatar(button, data: data, adapter: self.adapter) }
            }
        }
    }
    private func save() {
        guard !isLoadingPhoto else { toast("正在读取头像，请稍候"); return }
        let value = (nickname.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard (2...20).contains(value.count) else { toast("昵称请输入2至20个字"); return }
        store.update { $0.nickname = value; $0.avatarData = avatarData }
        if let error = store.persistenceError { toast(error); return }
        view.endEditing(true); dismiss(animated: true)
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { view.endEditing(true); return true }
    override func storeDidChange() {}
}
