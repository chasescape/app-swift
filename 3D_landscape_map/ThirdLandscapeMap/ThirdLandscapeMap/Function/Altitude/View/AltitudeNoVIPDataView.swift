//
//  AltitudeNoVIPDataView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/5.
//

import UIKit
import SnapKit
import VisualEffectView

class AltitudeNoVIPDataView: UIView {
    
    private var isVip: Bool {
        return MemberManager.shared.isMember
    }
    
    var didAltitudeSubTap: (() -> Void)?
    
    private let dataName = [/*温度*/"6g7DETJyrGw05kqXOB8Fbw==".dm_decrypt(), /*湿度*/"0CUOU59S8gxKfK65ZpjWcw==".dm_decrypt(), /*风向风力*/"xtyiPHfChBEaZJ4CVqb3dQ==".dm_decrypt(), /*大气压缩*/"W35tzBl8XPC883oL4rkiRQ==".dm_decrypt(), /*日出时间*/"Y3c9417AsEe4BRyJmcZmuw==".dm_decrypt(), /*日落时间*/"3bUtAsHrM3CnYIOFCs9bag==".dm_decrypt()]
    
    private var weatherData = WeatherModel.mock()
    
    private lazy var altitudeHeadView = AltitudeNoVIPHeadView()
    
    private lazy var visualEffectView: VisualEffectView = {
        let view = VisualEffectView()
        view.colorTint = UIColor.white
        view.colorTintAlpha = 0.5
        view.blurRadius = 10
        view.scale = 1.0
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.isUserInteractionEnabled = true
        let ges = UITapGestureRecognizer(target: self, action: #selector(unlockAction))
        view.addGestureRecognizer(ges)
        return view
    }()
    
    private lazy var weatherVerticalStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.distribution = .fill
        stack.alignment = .fill
        stack.spacing = 24
        // 1. 设置边距
        stack.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        // 2. 关键：开启此属性，子视图才会根据上面的 layoutMargins 进行缩进
        stack.isLayoutMarginsRelativeArrangement = true
        stack.isUserInteractionEnabled = true
        return stack
    }()
    
    private lazy var unlockButton: VipUnlockView = {
        let v = VipUnlockView()
        v.isUserInteractionEnabled = true
        v.layer.cornerRadius = 60
        v.clipsToBounds = true
        return v
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupWeatherData()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        addSubview(visualEffectView)
        visualEffectView.contentView.addSubview(weatherVerticalStack)
        visualEffectView.contentView.addSubview(altitudeHeadView)
        
        
        visualEffectView.snp.makeConstraints{ make in
            make.edges.equalToSuperview()
        }
        
        altitudeHeadView.snp.makeConstraints{ make in
            make.leading.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(-5)
            //make.height.equalTo(100)
        }
        
        weatherVerticalStack.snp.makeConstraints{ make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(altitudeHeadView.snp.bottom).offset(3)
            make.bottom.equalToSuperview().offset(-46)
        }
        
        // 初始化显示状态
        updateVipUI()
        
    }
    
    private func setupWeatherData() {
        //配置Head
        altitudeHeadView.configure(dataLabel: "110.5m", nameLabel: "海拔高度", isVip: isVip)
        
        for row in 0..<2 {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fill
            rowStack.alignment = .center
            
            var firstItem: WeatherNoVIPItemView?
            
            for col in 0..<3 {
                let index = row * 3 + col
                let item = WeatherNoVIPItemView()
                
                let name = dataName[index]
                let value = getValByIndex(index)
                item.configure(dataLabel: value, nameLabel: name, isVip: isVip)
                rowStack.addArrangedSubview(item)
                
                if let first = firstItem {
                    item.snp.makeConstraints{ make in
                        make.width.equalTo(first)
                    }
                }else {
                    firstItem = item
                }
                
                if col < 2 {
                    let vLine = UIView()
                    vLine.backgroundColor = UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 0.1)
                    rowStack.addArrangedSubview(vLine)
                    vLine.snp.makeConstraints{ make in
                        make.width.equalTo(0.5)
                        make.height.equalTo(40)
                    }
                }
            }
            
            weatherVerticalStack.addArrangedSubview(rowStack)
        }
        
        weatherVerticalStack.addArrangedSubview(unlockButton)
        
        unlockButton.snp.makeConstraints{ make in
            make.height.equalTo(56)
            //            make.leading.trailing.equalToSuperview().inset(16)
            //            make.bottom.equalToSuperview().offset(6)
        }
        
    }
    
    func getValByIndex(_ index: Int) -> String {
        switch index {
        case 0: return "\(weatherData.landscapeTemperature ?? "--")℃"
        case 1: return weatherData.landscapeHumidit ?? "--"
        case 2: return (weatherData.landscapeWindDirection ?? "") + (weatherData.landscapeWindLevel ?? "")
        case 3: return weatherData.landscapePressure ?? "--"
        case 4: return weatherData.landscapeSunriseTime ?? "--"
        case 5: return weatherData.landscapeSunsettime ?? "--"
        default: return "--"
        }
    }
    
    private func updateVipUI() {
        // ✅ 根据 isVip 控制显示隐藏
        unlockButton.isHidden = isVip
        
        // 如果是非会员，建议禁止列表交互，强迫用户点击“解锁”
        //WeatherVerticalStack.isUserInteractionEnabled = isVip
    }
    
    @objc private func unlockAction() {
        //print("跳转到订阅/支付页面")
        UIView.animate(withDuration: 0.1, animations: {
            self.unlockButton.alpha = 0.5
        }) { _ in
            UIView.animate(withDuration: 0.1, animations: {
                self.unlockButton.alpha = 1
            })
        }
        print("点击海拔Mask")
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*海拔*/"pggpX+u6zvJAvVtBwafAwA==".dm_decrypt())
            builder.withActivityStatus(/*非会员点击遮罩*/"/CDdSXRDAbHCPgWLMai1dIPCF4azLKo3mm6hnJ8Y8U4=".dm_decrypt())
        }
        
        didAltitudeSubTap?()
        // 支付成功后设置 isVip = true, 并调用 updateVipUI()
    }
    
}
