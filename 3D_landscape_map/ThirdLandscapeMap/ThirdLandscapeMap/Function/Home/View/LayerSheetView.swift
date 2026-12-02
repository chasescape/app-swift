//
//  LayerSheetView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import SnapKit

/// 图层选项数据模型
struct LayerOption {
    enum LayerType: String{
        case zhongke
        case gaode_satellite
        case gaode_normal
        
        var isGd: Bool{
            return self == .gaode_satellite || self == .gaode_normal
        }
    }
    
    let type: LayerType
    
    /// 选项名称
    let name: String
    /// 图标名称（占位符，后续开发者提供）
    let iconName: String?
    /// 是否选中
    var isSelected: Bool
    
    init(type: LayerType, name: String, iconName: String? = nil, isSelected: Bool = false) {
        self.type = type
        self.name = name
        self.iconName = iconName
        self.isSelected = isSelected
    }
}

/// 图层选项卡片视图
class LayerOptionCardView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 8
        view.clipsToBounds = true
        return view
    }()
    
    /// 图标视图
    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 4
        imageView.layer.borderWidth = 2
        imageView.layer.borderColor = UIColor.clear.cgColor
        imageView.backgroundColor = UIColor(hexString: "#D9D9D9")
        imageView.clipsToBounds = true
        return imageView
    }()
    
    /// 名称标签
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = UIColor(hexString: "#090D17")
        label.textAlignment = .center
        return label
    }()
    
    /// 选项数据
    var option: LayerOption? {
        didSet {
            updateUI()
        }
    }
    
    /// 选中回调
    var onTapped: ((LayerOption) -> Void)?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupGestures()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(iconImageView)
        containerView.addSubview(nameLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        iconImageView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(72)
        }
        
        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(iconImageView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-8)
        }
    }
    
    private func setupGestures() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func handleTap() {
        guard let option = option else { return }
        onTapped?(option)
    }
    
    // MARK: - Private Methods
    
    private func updateUI() {
        guard let option = option else { return }
        
        nameLabel.text = option.name
        
        // 更新选中状态
        if option.isSelected {
            nameLabel.textColor = UIColor(hexString: "#00D0FF")
            nameLabel.font = .systemFont(ofSize: 16, weight: .medium)
            iconImageView.layer.borderColor = UIColor(hexString: "#00D0FF").cgColor
        } else {
            nameLabel.textColor = UIColor(hexString: "#090D17")
            nameLabel.font = .systemFont(ofSize: 16, weight: .regular)
            iconImageView.layer.borderColor = UIColor.clear.cgColor
        }
        
        // 更新图标（占位符）
        if let iconName = option.iconName {
            iconImageView.image = UIImage(named: iconName)
        } else {
            // 使用占位符颜色
            iconImageView.backgroundColor = UIColor(hexString: "#D9D9D9")
        }
    }
    
    // MARK: - Public Methods
    
    /// 设置选中状态
    /// - Parameter selected: 是否选中
    func setSelected(_ selected: Bool) {
        option?.isSelected = selected
        updateUI()
    }
}

/// 图层切换弹窗视图
class LayerSheetView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 24
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.clipsToBounds = true
        view.layer.insertSublayer(gradientLayer, at: 0)
        return view
    }()
    
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor(hexString: "#EAFDFF").cgColor,
                        UIColor(hexString: "#FFFFFF").cgColor]
        layer.startPoint = CGPoint(x: 0.5, y: 0.0)
        layer.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.cornerRadius = 16
        return layer
    }()
    
    /// 关闭按钮
    private lazy var closeButton: UIButton = {
        let button = UIButton()
        button.setImage(.homeLayerClose, for: .normal)
        button.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        return button
    }()
    
    /// 标题标签
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "切换图源"
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(hexString: "#090D17")
        label.textAlignment = .center
        return label
    }()
    
    /// 选项容器视图
    private lazy var optionsContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 选项卡片数组
    private var optionCardViews: [LayerOptionCardView] = []
    
    /// 选项数据数组
    var options: [LayerOption] = [] {
        didSet {
            updateOptions()
        }
    }
    
    /// 当前选中的选项ID
    var selectedOptionType: LayerOption.LayerType? {
        didSet {
            updateSelection()
        }
    }
    
    /// 选项选中回调
    var onOptionSelected: ((LayerSheetView, LayerOption) -> Void)?
    
    /// 关闭回调
    var onClose: ((LayerOption.LayerType?) -> Void)?
    
    /// 背景遮罩视图
    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        view.alpha = 0
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        view.addGestureRecognizer(tapGesture)
        
        return view
    }()
    
    /// 下拉手势识别器
    private var panGestureRecognizer: UIPanGestureRecognizer?
    
    /// 初始拖拽位置
    private var initialPanY: CGFloat = 0
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupPanGesture()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        if superview != nil {
            // 添加到父视图时，初始位置在底部
            transform = CGAffineTransform(translationX: 0, y: bounds.height)
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // 先添加背景遮罩（如果需要的话，由父视图管理）
        addSubview(containerView)
        containerView.addSubview(closeButton)
        containerView.addSubview(titleLabel)
        containerView.addSubview(optionsContainerView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        closeButton.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.trailing.equalToSuperview().offset(-12)
            make.size.equalTo(24)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.centerX.equalToSuperview()
        }
        
        optionsContainerView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview().inset(12)
            make.bottom.equalTo(self.safeAreaLayoutGuide.snp.bottom).offset(-2)
            make.height.greaterThanOrEqualTo(100)
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
    }
    
    // MARK: - Setup Gesture
    
    private func setupPanGesture() {
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        containerView.addGestureRecognizer(panGesture)
        self.panGestureRecognizer = panGesture
    }
    
    // MARK: - Actions
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func backgroundTapped() {
        dismiss(animated: true)
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let superview = superview else { return }
        
        let translation = gesture.translation(in: superview)
        let velocity = gesture.velocity(in: superview)
        
        switch gesture.state {
        case .began:
            initialPanY = transform.ty
            
        case .changed:
            // 只允许向下拖拽
            let newY = max(0, translation.y)
            transform = CGAffineTransform(translationX: 0, y: newY)
            
            // 根据拖拽距离调整背景透明度（如果背景视图存在）
            if let bgView = superview.subviews.first(where: { $0 != self && $0.backgroundColor == UIColor.black.withAlphaComponent(0.3) }) {
                let progress = min(1.0, newY / superview.bounds.height)
                bgView.alpha = 1.0 - progress * 0.5
            }
            
        case .ended, .cancelled:
            // 如果拖拽超过阈值或速度足够快，则关闭
            let threshold: CGFloat = 100
            let shouldDismiss = translation.y > threshold || velocity.y > 500
            
            if shouldDismiss {
                dismiss(animated: true)
            } else {
                // 回弹到原位置
                UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseOut]) {
                    self.transform = .identity
                    if let bgView = superview.subviews.first(where: { $0 != self && $0.backgroundColor == UIColor.black.withAlphaComponent(0.3) }) {
                        bgView.alpha = 1.0
                    }
                }
            }
            
        default:
            break
        }
    }
    
    // MARK: - Private Methods
    
    private func updateOptions() {
        // 清除旧的卡片
        optionCardViews.forEach { $0.removeFromSuperview() }
        optionCardViews.removeAll()
        
        // 创建新的卡片
        for option in options {
            let cardView = LayerOptionCardView()
            cardView.option = option
            cardView.onTapped = { [weak self] selectedOption in
                self?.handleOptionSelected(selectedOption)
            }
            optionCardViews.append(cardView)
            optionsContainerView.addSubview(cardView)
        }
        
        // 布局卡片
        if !optionCardViews.isEmpty {
            let cardWidth = (UIScreen.main.bounds.width - 24 - 16) / 3 // 减去左右边距和间距
            let spacing: CGFloat = 8
            
            for (index, cardView) in optionCardViews.enumerated() {
                cardView.snp.makeConstraints { make in
                    make.top.bottom.equalToSuperview()
                    make.width.equalTo(cardWidth)
                    
                    if index == 0 {
                        make.leading.equalToSuperview()
                    } else {
                        make.leading.equalTo(optionCardViews[index - 1].snp.trailing).offset(spacing)
                    }
                    
                    if index == optionCardViews.count - 1 {
                        make.trailing.equalToSuperview()
                    }
                }
            }
        }
        
        // 更新选中状态
        updateSelection()
    }
    
    private func updateSelection() {
        guard let selectedType = selectedOptionType else { return }
        
        for cardView in optionCardViews {
            if cardView.option?.type == selectedType {
                cardView.setSelected(true)
            } else {
                cardView.setSelected(false)
            }
        }
    }
    
    private func handleOptionSelected(_ option: LayerOption) {
        selectedOptionType = option.type
        onOptionSelected?(self, option)
    }
    
    // MARK: - Public Methods
    
    /// 显示弹窗
    /// - Parameters:
    ///   - in: 父视图
    ///   - animated: 是否使用动画
    func show(in parentView: UIView, animated: Bool = true) {
        // 创建背景遮罩
        let bgView = UIView()
        bgView.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        bgView.alpha = 0
        bgView.frame = parentView.bounds
        bgView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        bgView.addGestureRecognizer(tapGesture)
        
        // 设置弹窗约束
        parentView.addSubview(bgView)
        parentView.addSubview(self)
        
        self.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.greaterThanOrEqualTo(200) // 最小高度
        }
        
        // 设置初始位置
        layoutIfNeeded()
        transform = CGAffineTransform(translationX: 0, y: bounds.height)
        
        if animated {
            UIView.animate(withDuration: 0.15, delay: 0, options: [.curveEaseOut]) {
                bgView.alpha = 1.0
                self.transform = .identity
            }
        } else {
            bgView.alpha = 1.0
            transform = .identity
        }
    }
    
    /// 隐藏弹窗
    /// - Parameter animated: 是否使用动画
    func dismiss(animated: Bool = true) {
        guard let superview = superview else { return }
        
        // 找到背景遮罩视图
        let bgView = superview.subviews.first { view in
            view != self && view.backgroundColor == UIColor.black.withAlphaComponent(0.3)
        }
        
        if animated {
            UIView.animate(withDuration: 0.15, delay: 0, options: [.curveEaseIn]) {
                bgView?.alpha = 0.0
                self.transform = CGAffineTransform(translationX: 0, y: self.bounds.height)
            } completion: { _ in
                bgView?.removeFromSuperview()
                self.removeFromSuperview()
                self.onClose?(self.selectedOptionType)
            }
        } else {
            bgView?.removeFromSuperview()
            removeFromSuperview()
            onClose?(self.selectedOptionType)
        }
    }
}

