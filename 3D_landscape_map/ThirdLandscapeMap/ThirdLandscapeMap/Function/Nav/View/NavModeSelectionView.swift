//
//  NavModeSelectionView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/12/26.
//

import UIKit
import SnapKit

/// 导航模式选择控件
/// 圆形设计，支持左右滑动切换模式，选项移动到中间表示选中
/// 根据Figma设计实现 (节点ID: 105-53804)
class NavModeSelectionView: UIView {
    
    // MARK: - Properties
    
    /// 当前选中的模式索引 (0=骑行, 1=驾驶, 2=步行)
    private var currentIndex: Int = 1 {
        didSet {
            updateSelection(animated: true)
            onModeSelected?(modes[currentIndex].type)
        }
    }
    
    /// 模式数据
    private var modes: [NavRouteMethodModel] = []
    
    /// 选中回调
    var onModeSelected: ((NavRouteMethod) -> Void)?
    
    // MARK: - UI Components
    
    /// 主容器视图（白色圆形背景）
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 103.5 // 207/2
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 0)
        view.layer.shadowOpacity = 0.15
        view.layer.shadowRadius = 7.65
        return view
    }()
    
    /// 装饰性椭圆背景
    private lazy var decorationEllipseView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .navRouteSel
        return imageView
    }()
    
    /// 模式项视图容器
    private lazy var modesContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 三个模式视图
    private var modeViews: [ModeItemView] = []
    
    /// 滑动手势识别器
    private lazy var panGesture: UIPanGestureRecognizer = {
        let gesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture(_:)))
        return gesture
    }()
    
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
        backgroundColor = .clear
        
        // 添加子视图
        addSubview(containerView)
        containerView.addSubview(decorationEllipseView)
        containerView.addSubview(modesContainerView)
        
        // 布局约束
        containerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(9)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(207)
        }
        
        decorationEllipseView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(-9)
            make.width.equalTo(131.55)
            make.height.equalTo(92.5)
        }
        
        modesContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func setupGestures() {
        containerView.addGestureRecognizer(panGesture)
    }
    
    // MARK: - Public Methods
    
    /// 配置模式数据
    /// - Parameter modes: 模式数组，按照 [骑行, 驾驶, 步行] 的顺序
    func configure(modes: [NavRouteMethodModel]) {
        guard modes.count == 3 else {
            print("⚠️ NavModeSelectionView: 需要提供3个模式数据")
            return
        }
        
        self.modes = modes
        
        // 清除旧的视图
        modeViews.forEach { $0.removeFromSuperview() }
        modeViews.removeAll()
        
        // 创建三个模式视图
        for (index, model) in modes.enumerated() {
            let modeView = ModeItemView()
            modeView.configure(model: model)
            modeView.tag = index
            
            // 添加点击手势
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleModeTap(_:)))
            modeView.addGestureRecognizer(tapGesture)
            
            modesContainerView.addSubview(modeView)
            modeViews.append(modeView)
        }
        
        // 初始选中中间的模式
        currentIndex = 1
        updateSelection(animated: false)
    }
    
    /// 设置选中的模式
    /// - Parameter type: 模式类型
    func setSelectedMode(_ type: NavRouteMethod) {
        let newIndex: Int
        switch type {
        case .bike:
            newIndex = 0
        case .car:
            newIndex = 1
        case .walk:
            newIndex = 2
        }
        
        if newIndex != currentIndex {
            currentIndex = newIndex
        }
    }
    
    /// 获取当前选中的模式
    func getSelectedMode() -> NavRouteMethod? {
        guard currentIndex >= 0 && currentIndex < modes.count else { return nil }
        return modes[currentIndex].type
    }
    
    // MARK: - Private Methods
    
    /// 更新选中状态和位置
    private func updateSelection(animated: Bool) {
        guard currentIndex >= 0 && currentIndex < modes.count else { return }
        guard modeViews.count == 3 else { return }
        
        // 更新约束，将选中的项移到中间，其他项分布在左右
        let duration: TimeInterval = animated ? 0.5 : 0
        
        // 计算三个位置的索引（使用循环排列）
        // 左侧位置：前一个选项
        let leftIndex = (currentIndex - 1 + modes.count) % modes.count
        // 中间位置：当前选中
        let centerIndex = currentIndex
        // 右侧位置：后一个选项
        let rightIndex = (currentIndex + 1) % modes.count
        
        for (index, modeView) in modeViews.enumerated() {
            modeView.snp.remakeConstraints { make in
                make.width.equalTo(32)
                
                if index == centerIndex {
                    // 选中项在中间
                    make.centerX.equalToSuperview()
                    make.top.equalToSuperview().offset(2)
                } else if index == leftIndex {
                    // 左侧项
                    make.leading.equalToSuperview().offset(26)
                    make.top.equalToSuperview().offset(36)
                } else if index == rightIndex {
                    // 右侧项
                    make.trailing.equalToSuperview().offset(-26)
                    make.top.equalToSuperview().offset(36)
                }
            }
            
            // 更新选中状态
            modeView.setSelected(index == centerIndex)
        }
        
        // 执行动画
        if animated {
            UIView.animate(withDuration: duration, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) { [weak self] in
                self?.modesContainerView.layoutIfNeeded()
            }
        } else {
            modesContainerView.layoutIfNeeded()
        }
    }
    
    // MARK: - Gesture Handlers
    
    @objc private func handlePanGesture(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: containerView)
        
        if gesture.state == .ended {
            // 根据滑动方向切换模式
            if translation.x > 30 {
                // 向右滑动 - 选项向右移动，显示左边的选项（索引减小）
                if currentIndex > 0 {
                    currentIndex -= 1
                }
            } else if translation.x < -30 {
                // 向左滑动 - 选项向左移动，显示右边的选项（索引增大）
                if currentIndex < modes.count - 1 {
                    currentIndex += 1
                }
            }
        }
    }
    
    @objc private func handleModeTap(_ gesture: UITapGestureRecognizer) {
        guard let modeView = gesture.view else { return }
        let tappedIndex = modeView.tag
        
        if tappedIndex != currentIndex {
            currentIndex = tappedIndex
        }
    }
}

// MARK: - ModeItemView

/// 单个模式项视图
private class ModeItemView: UIView {
    
    // MARK: - UI Components
    
    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "PingFang SC", size: 14) ?? UIFont.systemFont(ofSize: 14)
        label.textAlignment = .center
        label.textColor = UIColor(hexString: "#090D17")
        return label
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        
        addSubview(iconImageView)
        addSubview(titleLabel)
        
        iconImageView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.height.equalTo(32)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconImageView.snp.bottom).offset(2)
            make.centerX.equalToSuperview()
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    // MARK: - Public Methods
    
    func configure(model: NavRouteMethodModel) {
        iconImageView.image = UIImage(named: model.imageName)
        titleLabel.text = model.title
    }
    
    func setSelected(_ selected: Bool) {
        // 选中状态：图标和文字颜色正常
        // 非选中状态：图标和文字变淡
        let alpha: CGFloat = selected ? 1.0 : 0.6
        iconImageView.alpha = alpha
        titleLabel.alpha = alpha
    }
}
