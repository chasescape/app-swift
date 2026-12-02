//
//  NavInputView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import UIKit
import SnapKit

/// 导航输入区组件
/// 根据Figma设计实现，包含出发地和目的地输入
class NavInputView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        return view
    }()
    
    /// 出发地容器
    private lazy var originContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.05)
        view.layer.cornerRadius = 16
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        return view
    }()
    
    /// 出发地圆圈图标
    private lazy var originCircleView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.borderWidth = 3
        view.layer.borderColor = UIColor(hexString: "#00D0FF").cgColor
        view.layer.cornerRadius = 5
        return view
    }()
    
    /// 出发地文本输入框
    lazy var originTextField: UITextField = {
        let textField = UITextField()
        textField.font = UIFont(name: "PingFang SC", size: 16) ?? .systemFont(ofSize: 16, weight: .regular)
        textField.textColor = UIColor(hexString: "#090D17")
        textField.placeholder = "输入出发地"
        textField.returnKeyType = .next
        textField.clearButtonMode = .never
        // 设置placeholder颜色
        textField.attributedPlaceholder = NSAttributedString(
            string: "输入出发地",
            attributes: [.foregroundColor: UIColor(hexString: "#090D17", alpha: 0.6)]
        )
        return textField
    }()
    
    /// 分隔线
    private lazy var dividerLine: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#090D17", alpha: 0.1)
        return view
    }()
    
    /// 目的地容器
    private lazy var destinationContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.05)
        view.layer.cornerRadius = 16
        view.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        return view
    }()
    
    /// 目的地圆圈图标
    private lazy var destinationCircleView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.borderWidth = 3
        view.layer.borderColor = UIColor(hexString: "#F33A3A").cgColor
        view.layer.cornerRadius = 5
        return view
    }()
    
    /// 目的地文本输入框
    lazy var destinationTextField: UITextField = {
        let textField = UITextField()
        textField.font = UIFont(name: "PingFang SC", size: 16) ?? .systemFont(ofSize: 16, weight: .regular)
        textField.textColor = UIColor(hexString: "#090D17")
        textField.placeholder = "输入目的地"
        textField.returnKeyType = .done
        textField.clearButtonMode = .never
        // 设置placeholder颜色
        textField.attributedPlaceholder = NSAttributedString(
            string: "输入目的地",
            attributes: [.foregroundColor: UIColor(hexString: "#090D17", alpha: 0.6)]
        )
        return textField
    }()
    
    /// 虚线分隔线
    private lazy var dashedLine: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 虚线Layer
    private lazy var dashedLineLayer: CAShapeLayer = {
        let layer = CAShapeLayer()
        layer.strokeColor = UIColor(hexString: "#090D17", alpha: 0.1).cgColor
        layer.lineWidth = 1
        layer.lineDashPattern = [2, 2]
        layer.fillColor = UIColor.clear.cgColor
        return layer
    }()
    
    /// 交换按钮
    private lazy var swapButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(.navSwap, for: .normal)
        return button
    }()
    
    private lazy var lineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.05)
        return view
    }()
    
    /// 出发地文本变化回调
    var onOriginTextChanged: ((String) -> Void)?
    
    /// 目的地文本变化回调
    var onDestinationTextChanged: ((String) -> Void)?
    
    /// 出发地开始编辑回调
    var onOriginBeginEditing: (() -> Void)?
    
    /// 目的地开始编辑回调
    var onDestinationBeginEditing: (() -> Void)?
    
    /// 交换按钮点击回调
    var onSwapTapped: (() -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateDashedLine()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .white
        
        addSubview(containerView)
        containerView.addSubview(originContainerView)
        originContainerView.addSubview(originCircleView)
        originContainerView.addSubview(originTextField)
        dashedLine.layer.addSublayer(dashedLineLayer)
        containerView.addSubview(destinationContainerView)
        destinationContainerView.addSubview(destinationCircleView)
        destinationContainerView.addSubview(destinationTextField)
        containerView.addSubview(swapButton)
        containerView.addSubview(dashedLine)
        containerView.addSubview(lineView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(96)
        }
        
        originContainerView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
            make.trailing.equalTo(swapButton.snp.leading).offset(-8)
            make.height.equalTo(48)
        }
        
        originCircleView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(10)
        }
        
        originTextField.snp.makeConstraints { make in
            make.leading.equalTo(originCircleView.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(22)
        }
        
        dashedLine.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(17)
            make.top.equalTo(originContainerView.snp.bottom).offset(-14)
            make.width.equalTo(1)
            make.height.equalTo(28)
        }
        
        destinationContainerView.snp.makeConstraints { make in
            make.top.equalTo(originContainerView.snp.bottom)
            make.leading.bottom.equalToSuperview()
            make.trailing.equalTo(swapButton.snp.leading).offset(-8)
            make.height.equalTo(48)
        }
        
        destinationCircleView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(10)
        }
        
        destinationTextField.snp.makeConstraints { make in
            make.leading.equalTo(destinationCircleView.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(22)
        }
        
        swapButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-20)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(16)
        }
        
        lineView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(26)
            make.height.equalTo(1)
            make.centerY.equalToSuperview()
            make.trailing.equalTo(swapButton.snp.leading).offset(-12)
        }
    }
    
    private func setupActions() {
        originTextField.delegate = self
        originTextField.addTarget(self, action: #selector(originTextChanged), for: .editingChanged)
        
        destinationTextField.delegate = self
        destinationTextField.addTarget(self, action: #selector(destinationTextChanged), for: .editingChanged)
        
        swapButton.addTarget(self, action: #selector(swapTapped), for: .touchUpInside)
    }
    
    private func updateDashedLine() {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: 0, y: 28))
        dashedLineLayer.path = path.cgPath
    }
    
    // MARK: - Actions
    
    @objc private func originTextChanged() {
        onOriginTextChanged?(originTextField.text ?? "")
    }
    
    @objc private func destinationTextChanged() {
        onDestinationTextChanged?(destinationTextField.text ?? "")
    }
    
    @objc private func swapTapped() {
        // 交换文本内容
        let originText = originTextField.text
        let destinationText = destinationTextField.text
        originTextField.text = destinationText
        destinationTextField.text = originText
        onSwapTapped?()
    }
    
    // MARK: - Public Methods
    
    /// 设置出发地文本
    func setOriginText(_ text: String?) {
        originTextField.text = text
    }
    
    /// 设置目的地文本
    func setDestinationText(_ text: String?) {
        destinationTextField.text = text
    }
    
    /// 获取出发地文本
    func getOriginText() -> String? {
        return originTextField.text
    }
    
    /// 获取目的地文本
    func getDestinationText() -> String? {
        return destinationTextField.text
    }
    
    /// 设置出发地位置信息
    func setOriginLocation(_ location: LocationInformationModel?) {
        if let location = location {
            setOriginText(location.name ?? location.address)
        } else {
            setOriginText(nil)
        }
    }
    
    /// 设置目的地位置信息
    func setDestinationLocation(_ location: LocationInformationModel?) {
        if let location = location {
            setDestinationText(location.name ?? location.address)
        } else {
            setDestinationText(nil)
        }
    }
    
    /// 设置交换按钮图标
    func setSwapButtonIcon(_ image: UIImage?) {
        swapButton.setImage(image, for: .normal)
    }
}

// MARK: - UITextFieldDelegate

extension NavInputView: UITextFieldDelegate {
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == originTextField {
            onOriginBeginEditing?()
        } else if textField == destinationTextField {
            onDestinationBeginEditing?()
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == originTextField {
            // 出发地输入框按回车，跳转到目的地输入框
            destinationTextField.becomeFirstResponder()
        } else if textField == destinationTextField {
            // 目的地输入框按回车，收起键盘
            textField.resignFirstResponder()
        }
        return true
    }
}

