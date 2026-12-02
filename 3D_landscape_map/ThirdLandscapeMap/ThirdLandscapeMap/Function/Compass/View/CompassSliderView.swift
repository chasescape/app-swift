//
//  CompassSliderView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import SnapKit

/// 罗盘滑块视图组件
/// 显示可调节的滑块，包含背景线、进度线和百分比显示
class CompassSliderView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 背景线条
    private lazy var backgroundLineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#090D17", alpha: 0.1)
        view.layer.cornerRadius = 3
        return view
    }()
    
    /// 进度线条
    private lazy var progressLineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#2AE9FF")
        view.layer.cornerRadius = 3
        return view
    }()
    
    /// 滑块圆形视图
    private lazy var thumbView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#2AE9FF")
        view.layer.borderColor = UIColor(hexString: "#090D17").cgColor
        view.layer.borderWidth = 5
        view.layer.cornerRadius = 8
        return view
    }()
    
    /// 百分比标签
    private lazy var percentageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(hexString: "#00D0FF")
        label.textAlignment = .center
        label.text = "60%"
        return label
    }()
    
    /// 当前值（0.0 - 1.0）
    var value: CGFloat = 0.6 {
        didSet {
            value = max(0.0, min(1.0, value))
            updateUI()
        }
    }
    
    /// 值改变回调
    var onValueChanged: ((CGFloat) -> Void)?
    
    /// 是否启用交互
    var isInteractive: Bool = true {
        didSet {
            isUserInteractionEnabled = isInteractive
        }
    }
    
    // MARK: - Private Properties
    
    private var isDragging = false
    private var sliderWidth: CGFloat = 304
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupGestures()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        sliderWidth = containerView.bounds.width
        updateUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubview(backgroundLineView)
        containerView.addSubview(progressLineView)
        containerView.addSubview(thumbView)
        containerView.addSubview(percentageLabel)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(38)
        }
        
        backgroundLineView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(8)
            make.height.equalTo(6)
        }
        
        progressLineView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.equalToSuperview().offset(8)
            make.height.equalTo(6)
            make.width.equalTo(198)
        }
        
        thumbView.snp.makeConstraints { make in
            make.centerY.equalTo(progressLineView)
            make.size.equalTo(16)
            make.centerX.equalTo(progressLineView.snp.trailing)
        }
        
        percentageLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(22)
            make.centerX.equalTo(thumbView)
            make.width.equalTo(50)
            make.height.equalTo(16)
        }
    }
    
    private func setupGestures() {
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        containerView.addGestureRecognizer(panGesture)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        containerView.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard isInteractive else { return }
        
        let location = gesture.location(in: containerView)
        let newValue = calculateValue(from: location.x)
        
        switch gesture.state {
        case .began:
            isDragging = true
        case .changed:
            value = newValue
            onValueChanged?(value)
        case .ended, .cancelled:
            isDragging = false
        default:
            break
        }
    }
    
    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard isInteractive else { return }
        
        let location = gesture.location(in: containerView)
        let newValue = calculateValue(from: location.x)
        value = newValue
        onValueChanged?(value)
    }
    
    // MARK: - Private Methods
    
    /// 根据 X 坐标计算值
    /// - Parameter x: X 坐标
    /// - Returns: 值（0.0 - 1.0）
    private func calculateValue(from x: CGFloat) -> CGFloat {
        let clampedX = max(0, min(sliderWidth, x))
        return clampedX / sliderWidth
    }
    
    /// 更新 UI
    private func updateUI() {
        guard sliderWidth > 0 else { return }
        
        let progressWidth = sliderWidth * value
        
        progressLineView.snp.updateConstraints { make in
            make.width.equalTo(progressWidth)
        }
        
        // 更新滑块位置：滑块中心应该在进度条末端
        thumbView.snp.remakeConstraints { make in
            make.centerY.equalTo(progressLineView)
            make.size.equalTo(16)
            make.centerX.equalTo(progressLineView.snp.trailing)
        }
        
        let percentage = Int(value * 100)
        percentageLabel.text = "\(percentage)%"
    }
    
    // MARK: - Public Methods
    
    /// 设置值
    /// - Parameter value: 值（0.0 - 1.0）
    /// - Parameter animated: 是否使用动画
    func setValue(_ value: CGFloat, animated: Bool = false) {
        let clampedValue = max(0.0, min(1.0, value))
        
        if animated {
            UIView.animate(withDuration: 0.2) {
                self.value = clampedValue
                self.layoutIfNeeded()
            }
        } else {
            self.value = clampedValue
        }
    }
    
    /// 设置百分比文字颜色
    /// - Parameter color: 颜色
    func setPercentageColor(_ color: UIColor) {
        percentageLabel.textColor = color
    }
    
    /// 设置进度条颜色
    /// - Parameter color: 颜色
    func setProgressColor(_ color: UIColor) {
        progressLineView.backgroundColor = color
        thumbView.backgroundColor = color
    }
}

