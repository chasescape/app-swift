//
//  CompassInfoView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/6/26.
//

import UIKit
import SnapKit
import VisualEffectView

/// 罗盘信息数据模型
struct CompassInfoModel {
    /// 方向名称（如：西南）
    let directionName: String
    /// 方向角度（如：195）
    let directionAngle: Int
    /// 经度标签（如：东经）
    let longitudeLabel: String
    /// 经度值（如：116°24'55）
    let longitudeValue: String
    /// 纬度标签（如：北纬）
    let latitudeLabel: String
    /// 纬度值（如：40°26'22）
    let latitudeValue: String
    
    init(
        directionName: String = "西南",
        directionAngle: Int = 195,
        longitudeLabel: String = "东经",
        longitudeValue: String = "116°24'55",
        latitudeLabel: String = "北纬",
        latitudeValue: String = "40°26'22"
    ) {
        self.directionName = directionName
        self.directionAngle = directionAngle
        self.longitudeLabel = longitudeLabel
        self.longitudeValue = longitudeValue
        self.latitudeLabel = latitudeLabel
        self.latitudeValue = latitudeValue
    }
}

/// 罗盘信息视图组件
/// 显示方向、角度和经纬度信息
class CompassInfoView: UIView {
    
    // MARK: - Properties
    
    /// 容器视图
    private lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 0)
        view.layer.shadowOpacity = 0.15
        view.layer.shadowRadius = 7.65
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
        layer.borderColor = UIColor.white.cgColor
        layer.borderWidth = 1
        return layer
    }()
    
    /// 方向容器
    private lazy var directionContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 方向名称标签（如：西南）
    private lazy var directionNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 32, weight: .medium)
        label.textColor = UIColor(hexString: "#0A1122")
        label.textAlignment = .left
        return label
    }()
    
    /// 角度容器
    private lazy var angleContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 角度数值标签（如：195）
    private lazy var angleValueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 36, weight: .medium)
        label.textColor = UIColor(hexString: "#0A1122")
        label.textAlignment = .right
        return label
    }()
    
    /// 角度单位标签（°）
    private lazy var angleUnitLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 36, weight: .medium)
        label.textColor = UIColor(hexString: "#0A1122")
        label.text = "°"
        label.textAlignment = .center
        return label
    }()
    
    /// 经纬度容器
    private lazy var coordinateContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(hexString: "#D9D9D9")
        return view
    }()
    
    /// 经度信息视图
    private lazy var longitudeView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 经度信息视图
    private lazy var longitudeContentView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 标签（如：东经、北纬）
    private lazy var longitudeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = UIColor(hexString: "#1F2324", alpha: 0.6)
        label.textAlignment = .center
        return label
    }()
    
    /// 数值（如：116°24'55）
    private lazy var longitudeValueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.textColor = UIColor(hexString: "#1F2324")
        label.textAlignment = .center
        return label
    }()
    
    private lazy var longitudeVipTag: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = .compassVip
        return imageView
    }()
    
    /// 纬度信息视图
    private lazy var latitudeView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 纬度信息视图
    private lazy var latitudeContentView: UIView = {
        let view = UIView()
        return view
    }()
    
    /// 标签（如：东经、北纬）
    private lazy var latitudeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = UIColor(hexString: "#1F2324", alpha: 0.6)
        label.textAlignment = .center
        return label
    }()
    
    /// 数值（如：116°24'55）
    private lazy var latitudeValueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.textColor = UIColor(hexString: "#1F2324")
        label.textAlignment = .center
        return label
    }()
    
    private lazy var latitudeVipTag: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = .compassVip
        return imageView
    }()
    
    private(set) lazy var vipButton: CompassUnlockButton = {
        let button = CompassUnlockButton()
        return button
    }()
    
    private lazy var visualEffectView: VisualEffectView = {
        let view = VisualEffectView()
        view.colorTint = UIColor.white
        view.colorTintAlpha = 0.5
        view.blurRadius = 10
        view.scale = 1.0
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.borderWidth = 1
        return view
    }()
    
    private lazy var authoVisualEeffectView: VisualEffectView = {
        let view = VisualEffectView()
        view.colorTint = UIColor.white
        view.colorTintAlpha = 0.5
        view.blurRadius = 10
        view.scale = 1.0
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.borderWidth = 1
        return view
    }()
    
    private lazy var authView: PositionNotAuthorisedView = {
        let authView = PositionNotAuthorisedView()
        authView.didTapSettingsHandle = {
            //跳转到设置位置开启页
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
        return authView
    }()
    
    var isVip = false{
        didSet{
            updateUIWhenSubChange()
        }
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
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
        containerView.addSubview(directionContainerView)
        containerView.addSubview(coordinateContainerView)
        containerView.addSubview(vipButton)
        
        directionContainerView.addSubview(directionNameLabel)
        directionContainerView.addSubview(angleContainerView)
        
        angleContainerView.addSubview(angleValueLabel)
        angleContainerView.addSubview(angleUnitLabel)
        
        coordinateContainerView.addSubview(longitudeView)
        coordinateContainerView.addSubview(latitudeView)
        
        longitudeView.addSubview(longitudeContentView)
        longitudeContentView.addSubview(longitudeLabel)
        longitudeContentView.addSubview(longitudeValueLabel)
        longitudeContentView.addSubview(longitudeVipTag)
        
        latitudeView.addSubview(latitudeContentView)
        latitudeContentView.addSubview(latitudeLabel)
        latitudeContentView.addSubview(latitudeValueLabel)
        latitudeContentView.addSubview(latitudeVipTag)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        directionContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.centerX.equalToSuperview()
        }
        
        directionNameLabel.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview()
        }
        
        angleContainerView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(directionNameLabel.snp.trailing).offset(3.5)
            make.trailing.equalToSuperview()
        }
        
        angleValueLabel.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview()
        }
        
        angleUnitLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(2)
            make.leading.equalTo(angleValueLabel.snp.trailing).offset(2)
            make.trailing.equalToSuperview()
        }
        
        coordinateContainerView.snp.makeConstraints { make in
            make.top.equalTo(directionContainerView.snp.bottom).offset(28)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(self.safeAreaLayoutGuide.snp.bottom).offset(-33)
        }
        
        longitudeView.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview()
            make.trailing.equalTo(latitudeView.snp.leading).offset(-10)
            make.width.equalTo(latitudeView)
        }
        
        latitudeView.snp.makeConstraints { make in
            make.top.bottom.trailing.equalToSuperview()
            make.width.equalTo(longitudeView)
        }
        
        longitudeContentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        latitudeContentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        longitudeLabel.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview()
        }
        
        longitudeValueLabel.snp.makeConstraints { make in
            make.leading.equalTo(longitudeLabel.snp.trailing).offset(4)
            make.centerY.equalToSuperview()
        }
        
        longitudeVipTag.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(-10)
            make.leading.equalTo(longitudeValueLabel.snp.trailing).offset(2)
            make.trailing.equalToSuperview()
        }
        
        latitudeLabel.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview()
        }
        
        latitudeValueLabel.snp.makeConstraints { make in
            make.leading.equalTo(latitudeLabel.snp.trailing).offset(4)
            make.centerY.equalToSuperview()
        }
        
        latitudeVipTag.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(-10)
            make.leading.equalTo(latitudeValueLabel.snp.trailing).offset(2)
            make.trailing.equalToSuperview()
        }
        
        updateUIWhenSubChange()
    }
    
    private func updateUIWhenSubChange(){
        let isVip = self.isVip
        self.vipButton.isHidden = isVip
        self.latitudeVipTag.isHidden = isVip
        self.longitudeVipTag.isHidden = isVip
        if isVip{
            self.vipButton.snp.removeConstraints()
            self.coordinateContainerView.snp.remakeConstraints { make in
                make.top.equalTo(directionContainerView.snp.bottom).offset(28)
                make.leading.trailing.equalToSuperview()
                make.bottom.equalTo(self.safeAreaLayoutGuide.snp.bottom).offset(-33)
            }
        }else{
            self.coordinateContainerView.snp.remakeConstraints { make in
                make.top.equalTo(directionContainerView.snp.bottom).offset(28)
                make.leading.trailing.equalToSuperview()
            }
            
            self.vipButton.snp.remakeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(16)
                make.top.equalTo(self.coordinateContainerView.snp.bottom).offset(36)
                make.bottom.equalTo(self.safeAreaLayoutGuide.snp.bottom).offset(-4)
            }
        }
    }
    
    func hideSomeNoMenber(){
        directionNameLabel.isHidden = true
        longitudeLabel.isHidden = true
        latitudeLabel.isHidden = true
        longitudeVipTag.isHidden = true
        latitudeVipTag.isHidden = true
    }
    
    func showSomeNoMenber(){
        directionNameLabel.isHidden = false
        longitudeLabel.isHidden = false
        latitudeLabel.isHidden = false
        longitudeVipTag.isHidden = false
        latitudeVipTag.isHidden = false
    }
    
    func addVipMask(){
        gradientLayer.isHidden = true
        containerView.backgroundColor = .clear
        containerView.insertSubview(visualEffectView, at: 0)
        angleContainerView.isHidden = true
        longitudeValueLabel.isHidden = true
        latitudeValueLabel.isHidden = true
        
        self.visualEffectView.isHidden = false
        self.visualEffectView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    func addAuthoView() {
        containerView.addSubview(authoVisualEeffectView)
        containerView.addSubview(authView)
        authoVisualEeffectView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        authView.snp.remakeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(94)
            make.centerY.equalToSuperview()
        }
        
        authoVisualEeffectView.isHidden = false
        authView.isHidden = false
    }
    
    func hiddeAuthoView(){
        authoVisualEeffectView.isHidden = true
        authView.isHidden = true
    }
    
    // MARK: - Public Methods
    
    /// 配置信息数据
    /// - Parameter model: 信息数据模型
    func configure(with model: CompassInfoModel) {
        directionNameLabel.text = model.directionName
        angleValueLabel.text = "\(model.directionAngle)"
        longitudeValueLabel.text = model.longitudeValue
        longitudeLabel.text = model.longitudeLabel
        latitudeValueLabel.text = model.latitudeValue
        latitudeLabel.text = model.latitudeLabel
    }
    
    /// 更新方向信息
    /// - Parameters:
    ///   - name: 方向名称
    ///   - angle: 角度值
    func updateDirection(name: String, angle: Int) {
        directionNameLabel.text = name
        angleValueLabel.text = "\(angle)"
    }
    
    /// 更新经纬度信息
    /// - Parameters:
    ///   - longitudeLabel: 经度标签
    ///   - longitudeValue: 经度值
    ///   - latitudeLabel: 纬度标签
    ///   - latitudeValue: 纬度值
    func updateCoordinates(
        longitudeLabel: String,
        longitudeValue: String,
        latitudeLabel: String,
        latitudeValue: String
    ) {
        self.longitudeValueLabel.text = longitudeValue
        self.longitudeLabel.text = longitudeLabel
        self.latitudeValueLabel.text = latitudeValue
        self.latitudeLabel.text = latitudeLabel
    }
}

