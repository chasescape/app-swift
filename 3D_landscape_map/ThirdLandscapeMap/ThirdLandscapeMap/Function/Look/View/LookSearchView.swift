//
//  LookSearchView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import SnapKit

/// 看地图搜索组件
/// 根据 Figma 设计实现，包含输入框和搜索按钮
class LookSearchView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 24
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor(hexString: "#090D17").cgColor
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 0)
        view.layer.shadowOpacity = 0.15
        view.layer.shadowRadius = 7.65
        view.layer.insertSublayer(gradientLayer, at: 0)
        return view
    }()
    
    /// 渐变背景层
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(hexString: "#EAFDFF").cgColor,
            UIColor(hexString: "#FFFFFF").cgColor
        ]
        layer.startPoint = CGPoint(x: 0.5, y: 0.0)
        layer.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.cornerRadius = 24
        return layer
    }()
    
    /// 文本输入框
    lazy var textField: UITextField = {
        let textField = UITextField()
        textField.font = .systemFont(ofSize: 16, weight: .regular)
        textField.textColor = UIColor(hexString: "#090D17")
        textField.placeholder = "输入想看的地方"
        textField.returnKeyType = .search
        textField.clearButtonMode = .whileEditing
        textField.delegate = self
        textField.tintColor = UIColor(hexString: "#00D0FF")
        
        // 设置 placeholder 颜色
        textField.attributedPlaceholder = NSAttributedString(
            string: "输入想看的地方",
            attributes: [.foregroundColor: UIColor(hexString: "#090D17", alpha: 0.4)]
        )
        
        return textField
    }()
    
    /// 搜索按钮
    private lazy var searchButton: UIButton = {
        let button = UIButton()
        button.backgroundColor = UIColor(hexString: "#2AE9FF")
        button.layer.cornerRadius = 20
        button.clipsToBounds = true
        
        // 设置搜索图标（占位符，后续开发者提供）
        let iconImageView = UIImageView()
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.image = .lookSearch
        button.addSubview(iconImageView)
        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(20)
        }
        
        button.addTarget(self, action: #selector(searchButtonTapped), for: .touchUpInside)
        return button
    }()
    
    /// 文本改变回调
    var onTextChanged: ((String) -> Void)?
    
    /// 搜索按钮点击回调
    var onSearchTapped: ((String) -> Void)?
    
    /// 开始编辑回调
    var onBeginEditing: (() -> Void)?
    
    /// 结束编辑回调
    var onEndEditing: (() -> Void)?
    
    /// 返回键点击回调
    var onReturnKeyTapped: ((String) -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupNotifications()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(textField)
        containerView.addSubview(searchButton)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(48)
        }
        
        textField.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.trailing.equalTo(searchButton.snp.leading).offset(-4)
        }
        
        searchButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-6)
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: 60, height: 36))
        }
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(textFieldTextDidChange),
            name: UITextField.textDidChangeNotification,
            object: textField
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Actions
    
    @objc private func searchButtonTapped() {
        let text = textField.text ?? ""
        onSearchTapped?(text)
    }
    
    @objc private func textFieldTextDidChange() {
        let text = textField.text ?? ""
        onTextChanged?(text)
    }
    
    // MARK: - Public Methods
    
    /// 设置搜索文本
    /// - Parameter text: 文本内容
    func setText(_ text: String?) {
        textField.text = text
    }
    
    /// 获取搜索文本
    /// - Returns: 文本内容
    func getText() -> String? {
        return textField.text
    }
    
    /// 设置占位符文本
    /// - Parameter placeholder: 占位符文本
    func setPlaceholder(_ placeholder: String) {
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor(hexString: "#090D17", alpha: 0.4)]
        )
    }
    
    /// 设置搜索按钮图标
    /// - Parameter image: 图标图片
    func setSearchButtonIcon(_ image: UIImage?) {
        if let imageView = searchButton.subviews.first as? UIImageView {
            imageView.image = image
        }
    }
    
    /// 成为第一响应者（弹出键盘）
    func becomeKeyFirstResponder() {
        textField.becomeFirstResponder()
    }
    
    /// 取消第一响应者（收起键盘）
    func resignKeyFirstResponder() {
        textField.resignFirstResponder()
    }
    
    /// 清空文本
    func clearText() {
        textField.text = nil
        onTextChanged?("")
    }
}

// MARK: - UITextFieldDelegate

extension LookSearchView: UITextFieldDelegate {
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        onBeginEditing?()
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        onEndEditing?()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        let text = textField.text ?? ""
        onReturnKeyTapped?(text)
        onSearchTapped?(text)
        textField.resignFirstResponder()
        return true
    }
}

