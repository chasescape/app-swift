//
//  LookHeaderView.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import UIKit
import SnapKit

class LookHeaderView: UIView {
    
    private lazy var containerView: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var bgImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .lookMap
        return imageView
    }()
    
    private lazy var gradientView: GradientView = {
        let view = GradientView()
        view.setVerticalGradient()
        view.colors = [
            UIColor(hexString: "#A9EBF4"),
            UIColor(hexString: "#A9EBF4", alpha: 0.8),
            UIColor(hexString: "#A9EBF4", alpha: 0)
        ]
        return view
    }()
    
    private lazy var qinglingView: LookHeaderItemQinLingView = {
        let view = LookHeaderItemQinLingView()
        view.onTap = { [weak self] item in
            self?.headerItemSelectedCallback?(item)
        }
        return view
    }()

    private lazy var qixiaView: LookHeaderItemQiXiaView = {
        let view = LookHeaderItemQiXiaView()
        view.onTap = { [weak self] item in
            self?.headerItemSelectedCallback?(item)
        }
        return view
    }()
    
    private lazy var mulanView: LookHeaderItemMuLanView = {
        let view = LookHeaderItemMuLanView()
        view.onTap = { [weak self] item in
            self?.headerItemSelectedCallback?(item)
        }
        return view
    }()
    
    private lazy var yueluView: LookHeaderItemYuluShanView = {
        let view = LookHeaderItemYuluShanView()
        view.onTap = { [weak self] item in
            self?.headerItemSelectedCallback?(item)
        }
        return view
    }()
    
    private lazy var fanyangView: LookHeaderItemPanyanghuView = {
        let view = LookHeaderItemPanyanghuView()
        view.onTap = { [weak self] item in
            self?.headerItemSelectedCallback?(item)
        }
        return view
    }()
    
    var headerItemSelectedCallback: ((LookHeaderItemView.Item) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func initUI(){
        addSubview(containerView)
        containerView.addSubview(bgImageView)
        containerView.addSubview(gradientView)
        containerView.addSubview(qinglingView)
        containerView.addSubview(qixiaView)
        containerView.addSubview(mulanView)
        containerView.addSubview(yueluView)
        containerView.addSubview(fanyangView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(containerView.snp.width).dividedBy(375.0/314.0)
        }
        
        bgImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        gradientView.snp.makeConstraints { make in
            make.leading.top.trailing.equalToSuperview()
            make.height.equalTo(81)
        }
        
        qinglingView.snp.makeConstraints { make in
            make.leading.equalTo(10)
            make.top.equalTo(self.safeAreaLayoutGuide.snp.top).offset(48)
        }
        
        qixiaView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-21)
            make.top.equalTo(self.safeAreaLayoutGuide.snp.top).offset(55)
        }
        
        mulanView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(15)
        }
        
        yueluView.snp.makeConstraints { make in
            make.top.equalTo(mulanView.snp.bottom).offset(2)
            make.trailing.equalTo(mulanView.snp.centerX)
        }
        
        fanyangView.snp.makeConstraints { make in
            make.top.equalTo(mulanView.snp.bottom).offset(-10)
            make.leading.equalTo(yueluView.snp.trailing).offset(9)
        }
    }
}

class LookHeaderItemView: UIView{
    
    struct Item{
        let cityName: String
        let title: String
        let longitude: Double
        let latitude: Double
        let height: Double
        let jsonStr: String
    }
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.isUserInteractionEnabled = true
        let tapGes = UITapGestureRecognizer(target: self, action: #selector(tapAction))
        view.addGestureRecognizer(tapGes)
        return view
    }()
    
    lazy var cityLoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .lookLoRed
        return imageView
    }()
    
    lazy var loImageView: UIImageView = {
        let imageView = UIImageView()
        return imageView
    }()
    
    lazy var cityLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .semibold)
        label.textColor = UIColor(hexString: "#0B111D")
        return label
    }()
    
    var onTap: ((Item) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func initUI(){
        addSubview(containerView)
        containerView.addSubview(cityLoImageView)
        containerView.addSubview(loImageView)
        containerView.addSubview(cityLabel)
        addConstraints()
    }
    
    func addConstraints(){
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    @objc private func tapAction(){
        onTap?(getItem())
    }
    
    func getItem() -> LookHeaderItemView.Item {
        let dict: [String: Any] = [
            /*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt(): 114.40222006357351,
            /*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt(): 31.098178869021265,
            /*height*/"19kuEVqc27MU1e4FkL2FWA==".zf_decrypt(): 2395.1109933435287,
            "heading": 6.17819539574859,
            "pitch": -1.056387080477308,
            "roll": 6.282562011029045,
            "headingDegrees": 353.9845211835516,
            "pitchDegrees": -60.52652124349658,
            "rollDegrees": 359.9642877611872,
            "viewMode": "3D",
            "terrainEnabled": true
        ]
        return LookHeaderItemView.Item(cityName: "武汉", title: "木兰山", longitude: 114.4167, latitude: 31.1167, height: 2395, jsonStr: dict.sdk_jsonString())
    }
}

class LookHeaderItemQinLingView: LookHeaderItemView{
    
    override func addConstraints() {
        super.addConstraints()
        
        cityLabel.text = "西安"
        loImageView.image = .lookQinling
        
        cityLabel.snp.remakeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalToSuperview().offset(30)
        }
        
        cityLoImageView.snp.remakeConstraints { make in
            make.top.equalTo(cityLabel.snp.bottom).offset(2)
            make.centerX.equalTo(cityLabel)
        }
        
        loImageView.snp.remakeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(cityLoImageView.snp.bottom).offset(1)
        }
    }
    
    override func getItem() -> LookHeaderItemView.Item {
        let dict: [String: Any] = [
            /*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt(): 108.7893700824143,
            /*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt(): 34.055472321714184,
            /*height*/"19kuEVqc27MU1e4FkL2FWA==".zf_decrypt(): 2406.4513560047,
            "heading": 6.178195878002721,
            "pitch": -0.5327841271895446,
            "roll": 6.28256136520439,
            "headingDegrees": 353.98454881467796,
            "pitchDegrees": -30.526281879522156,
            "rollDegrees": 359.9642507581602,
            "viewMode": "3D",
            "terrainEnabled": true
        ]
        return LookHeaderItemView.Item(cityName: "西安", title: "秦岭终南山", longitude: 108.6333, latitude: 33.9833, height: 2406, jsonStr: dict.sdk_jsonString())
    }
}

class LookHeaderItemQiXiaView: LookHeaderItemView{
    
    override func addConstraints() {
        super.addConstraints()
        
        cityLabel.text = "南京"
        loImageView.image = .lookXiashan
        
        cityLabel.snp.remakeConstraints { make in
            make.bottom.equalToSuperview()
            make.leading.equalToSuperview().offset(28)
        }
        
        cityLoImageView.snp.remakeConstraints { make in
            make.bottom.equalTo(cityLabel.snp.top).offset(-2)
            make.centerX.equalTo(cityLabel)
        }
        
        loImageView.snp.remakeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.bottom.equalTo(cityLoImageView.snp.top).offset(5)
        }
    }
    
    override func getItem() -> LookHeaderItemView.Item {
        let dict: [String: Any] = [
            /*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt(): 118.96806842821489,
            /*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt(): 32.132734837846876,
            /*height*/"19kuEVqc27MU1e4FkL2FWA==".zf_decrypt(): 597.9883201212954,
            "heading": 6.178195514303384,
            "pitch": -0.27098878407158145,
            "roll": 6.282561939891312,
            "headingDegrees": 353.98452797624094,
            "pitchDegrees": -15.526513622683606,
            "rollDegrees": 359.96428368529536,
            "viewMode": "3D",
            "terrainEnabled": true
        ]
        return LookHeaderItemView.Item(cityName: "南京", title: "栖霞山", longitude: 118.9667, latitude: 32.1500, height: 597, jsonStr: dict.sdk_jsonString())
    }
}

class LookHeaderItemMuLanView: LookHeaderItemView{
    
    override func addConstraints() {
        super.addConstraints()
        
        cityLabel.text = "武汉"
        loImageView.image = .lookMulanshan
        
        loImageView.snp.remakeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
        }
        
        cityLabel.snp.remakeConstraints { make in
            make.top.equalTo(loImageView.snp.bottom)
            make.bottom.equalToSuperview()
            make.leading.equalToSuperview().offset(24)
        }
        
        cityLoImageView.snp.remakeConstraints { make in
            make.centerY.equalTo(cityLabel).offset(-2)
            make.leading.equalTo(cityLabel.snp.trailing)
        }
    }
    
    override func getItem() -> LookHeaderItemView.Item {
        let dict: [String: Any] = [
            /*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt(): 114.40222006357351,
            /*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt(): 31.098178869021265,
            /*height*/"19kuEVqc27MU1e4FkL2FWA==".zf_decrypt(): 2395.1109933435287,
            "heading": 6.17819539574859,
            "pitch": -1.056387080477308,
            "roll": 6.282562011029045,
            "headingDegrees": 353.9845211835516,
            "pitchDegrees": -60.52652124349658,
            "rollDegrees": 359.9642877611872,
            "viewMode": "3D",
            "terrainEnabled": true
        ]
        return LookHeaderItemView.Item(cityName: "武汉", title: "木兰山", longitude: 114.4167, latitude: 31.1167, height: 2395, jsonStr: dict.sdk_jsonString())
    }
}

class LookHeaderItemYuluShanView: LookHeaderItemView{
    
    override func addConstraints() {
        super.addConstraints()
        
        cityLabel.text = "长沙"
        loImageView.image = .lookMulanshan
        
        loImageView.snp.remakeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
        }
        
        cityLabel.snp.remakeConstraints { make in
            make.top.equalTo(loImageView.snp.bottom)
            make.bottom.equalToSuperview()
            make.leading.equalToSuperview().offset(37)
        }
        
        cityLoImageView.snp.remakeConstraints { make in
            make.leading.equalTo(cityLabel.snp.trailing).offset(2)
            make.centerY.equalTo(cityLabel)
        }
    }
    
    override func getItem() -> LookHeaderItemView.Item {
        let dict: [String: Any] = [
            /*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt(): 112.93338948076219,
            /*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt(): 28.42944100391303,
            /*height*/"19kuEVqc27MU1e4FkL2FWA==".zf_decrypt(): 76775.08078346237,
            "heading": 6.178197211501493,
            "pitch": -0.7945709636034075,
            "roll": 6.282559485798305,
            "headingDegrees": 353.9846252185296,
            "pitchDegrees": -45.5255627381182,
            "rollDegrees": 359.9641430761235,
            "viewMode": "3D",
            "terrainEnabled": true
        ]
        return LookHeaderItemView.Item(cityName: "长沙", title: "岳麓山", longitude: 112.9333, latitude: 28.1850, height: 76775, jsonStr: dict.sdk_jsonString())
    }
}

class LookHeaderItemPanyanghuView: LookHeaderItemView{
    
    override func addConstraints() {
        super.addConstraints()
        
        cityLabel.text = "南昌"
        loImageView.image = .lookPoyanghu
        
        loImageView.snp.remakeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
        }
        
        cityLoImageView.snp.remakeConstraints { make in
            make.top.equalTo(loImageView.snp.bottom)
            make.centerX.equalTo(cityLabel)
        }
        
        cityLabel.snp.remakeConstraints { make in
            make.top.equalTo(cityLoImageView.snp.bottom)
            make.bottom.equalToSuperview()
            make.leading.equalToSuperview().offset(32)
        }
    }
    
    override func getItem() -> LookHeaderItemView.Item {
        let dict: [String: Any] = [
            /*longitude*/"ms4FzCITJwV3IUkjJzjJ3w==".zf_decrypt(): 116.22094375742599,
            /*latitude*/"6ngmyeUc/tsV6XOVD27tMQ==".zf_decrypt(): 29.017492356144896,
            /*height*/"19kuEVqc27MU1e4FkL2FWA==".zf_decrypt(): 4792.4375430895125,
            "heading": 6.178195400780464,
            "pitch": -0.7945886921651075,
            "roll": 6.282562106294296,
            "headingDegrees": 353.98452147185674,
            "pitchDegrees": -45.526578509880444,
            "rollDegrees": 359.96429321948403,
            "viewMode": "3D",
            "terrainEnabled": true
        ]
        return LookHeaderItemView.Item(cityName: "南昌", title: "鄱阳湖", longitude: 116.2333, latitude: 29.0500, height: 4792, jsonStr: dict.sdk_jsonString())
    }
}
