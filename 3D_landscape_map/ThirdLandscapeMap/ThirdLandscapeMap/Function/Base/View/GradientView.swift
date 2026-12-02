//
//  GradientView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import UIKit

/// 渐变视图组件
/// 封装了 CAGradientLayer，方便设置渐变色
class GradientView: UIView {
    
    // MARK: - Properties
    
    /// 渐变层
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        return layer
    }()
    
    /// 渐变颜色数组
    var colors: [UIColor] = [] {
        didSet {
            updateGradientColors()
        }
    }
    
    /// 渐变起始点（0.0 - 1.0）
    var startPoint: CGPoint = CGPoint(x: 0.5, y: 0.0) {
        didSet {
            gradientLayer.startPoint = startPoint
        }
    }
    
    /// 渐变结束点（0.0 - 1.0）
    var endPoint: CGPoint = CGPoint(x: 0.5, y: 1.0) {
        didSet {
            gradientLayer.endPoint = endPoint
        }
    }
    
    /// 圆角半径
    var cornerRadius: CGFloat = 0 {
        didSet {
            gradientLayer.cornerRadius = cornerRadius
            layer.cornerRadius = cornerRadius
        }
    }
    
    /// 是否裁剪到圆角
    override var clipsToBounds: Bool {
        get {
            return super.clipsToBounds
        }
        set {
            super.clipsToBounds = newValue
        }
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGradientLayer()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
    
    // MARK: - Setup
    
    private func setupGradientLayer() {
        layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func updateGradientColors() {
        gradientLayer.colors = colors.map { $0.cgColor }
    }
    
    // MARK: - Public Methods
    
    /// 设置渐变色（使用 UIColor 数组）
    /// - Parameter colors: 颜色数组
    func setColors(_ colors: [UIColor]) {
        self.colors = colors
    }
    
    /// 设置渐变色（使用十六进制字符串数组）
    /// - Parameter hexStrings: 十六进制颜色字符串数组
    func setColors(hexStrings: [String]) {
        self.colors = hexStrings.map { UIColor(hexString: $0) }
    }
    
    /// 设置渐变色（使用十六进制字符串数组和透明度）
    /// - Parameters:
    ///   - hexStrings: 十六进制颜色字符串数组
    ///   - alpha: 透明度（0.0 - 1.0）
    func setColors(hexStrings: [String], alpha: CGFloat) {
        self.colors = hexStrings.map { UIColor(hexString: $0, alpha: alpha) }
    }
    
    /// 设置渐变方向
    /// - Parameters:
    ///   - startPoint: 起始点
    ///   - endPoint: 结束点
    func setGradientDirection(startPoint: CGPoint, endPoint: CGPoint) {
        self.startPoint = startPoint
        self.endPoint = endPoint
    }
    
    /// 设置水平渐变（从左到右）
    func setHorizontalGradient() {
        startPoint = CGPoint(x: 0.0, y: 0.5)
        endPoint = CGPoint(x: 1.0, y: 0.5)
    }
    
    /// 设置垂直渐变（从上到下）
    func setVerticalGradient() {
        startPoint = CGPoint(x: 0.5, y: 0.0)
        endPoint = CGPoint(x: 0.5, y: 1.0)
    }
    
    /// 设置对角线渐变（从左上到右下）
    func setDiagonalGradient() {
        startPoint = CGPoint(x: 0.0, y: 0.0)
        endPoint = CGPoint(x: 1.0, y: 1.0)
    }
    
    /// 设置反向对角线渐变（从右上到左下）
    func setReverseDiagonalGradient() {
        startPoint = CGPoint(x: 1.0, y: 0.0)
        endPoint = CGPoint(x: 0.0, y: 1.0)
    }
}

