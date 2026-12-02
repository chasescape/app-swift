//
//  EditNicknameViewController.swift
//  MoodKit
//

import UIKit

final class EditNicknameViewController: BaseViewController {
    var onSave: ((String) -> Void)?

    private let textField = UITextField()
    private let saveButton = PrimaryButton()

    init(current: String) {
        super.init(nibName: nil, bundle: nil)
        textField.text = current
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func setupUI() {
        title = "编辑昵称"
        textField.borderStyle = .roundedRect
        textField.placeholder = "输入昵称"
        saveButton.setTitle("保存", for: .normal)
        saveButton.addTarget(self, action: #selector(didTapSave), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [textField, saveButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        stack.pinToSafeArea(of: view, insets: UIEdgeInsets(top: 24, left: 20, bottom: 20, right: 20))
    }

    @objc private func didTapSave() {
        let name = (textField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        onSave?(name)
    }
}
