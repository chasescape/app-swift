//
//  MeasureViewController.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2025/12/30.
//

import UIKit
import SnapKit
import AMapNaviKit

class MeasureViewController: UIViewController {
    
    let width = UIScreen.main.bounds.width
    
    private lazy var functionModel: [MeasureCellModel] = [
        MeasureCellModel(title: "退出", icon: "measure_back"),
        MeasureCellModel(title: "清空", icon: "measure_removeAll"),
        MeasureCellModel(title: "回退", icon: "measure_remove"),
        MeasureCellModel(title: "复位", icon: "measure_redo"),
        MeasureCellModel(title: "全屏", icon: "measure_big"),
    ]
    
    private lazy var measureMapView = MeasureMapView()
    
    private lazy var gradientLayerCellBG: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor(hexString: "#EAFDFF").cgColor,
                        UIColor(hexString: "#FFFFFF").cgColor]
        layer.startPoint = CGPoint(x: 0.5, y: 0.0)
        layer.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.cornerRadius = 16
        return layer
    }()
    
    private lazy var gradientLayerOutFull: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor(hexString: "#EAFDFF").cgColor,
                        UIColor(hexString: "#FFFFFF").cgColor]
        layer.startPoint = CGPoint(x: 0.5, y: 0.0)
        layer.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.cornerRadius = 16
        return layer
    }()
    
    private lazy var gradientContainerView: UIView = {
        let v = UIView()
        v.layer.cornerRadius = 16
        v.clipsToBounds = true
        v.layer.insertSublayer(gradientLayerCellBG, at: 0)
        return v
    }()
    

    
    private lazy var measureFunctionCollectionView: UICollectionView = {
        let itemWidth = (UIScreen.main.bounds.width - 32) / 5
        let flowLayout = UICollectionViewFlowLayout() //配置流式布局
        flowLayout.itemSize = CGSize(width: itemWidth, height: 72)//单元格大小
        flowLayout.minimumInteritemSpacing = 0 // 列间距
        flowLayout.minimumLineSpacing = 0 // 行间距
        flowLayout.scrollDirection = .horizontal
        
        //创建collection
        var collectionView = UICollectionView(frame: .zero, collectionViewLayout: flowLayout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.layer.cornerRadius = 16
        collectionView.clipsToBounds = true
        collectionView.register(MeasureFunctionCollectionViewCell.self, forCellWithReuseIdentifier: "MeasureFunctionCollectionViewCell")
        return collectionView
    }()
    
    private lazy var tip: UIVisualEffectView = {
        // 1. 创建模糊效果
        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        
        //初始化
        let tip = UIVisualEffectView(effect: blurEffect)
        //tip.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.4)
        tip.layer.cornerRadius = 8
        tip.clipsToBounds = true
        return tip
    }()
    
    private lazy var tipLabel: UILabel = {
        let tl = UILabel()
        tl.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        tl.textColor = .white
        tl.text = "点击地图进行测量"
        return tl
    }()
    
    private lazy var informationBG: UIImageView = {
        let ibg = UIImageView()
        ibg.image = UIImage(named: "measure_information_bg")
        ibg.contentMode = .scaleAspectFill
        ibg.layer.cornerRadius = 16
        ibg.clipsToBounds = true
        return ibg
    }()
    
    private lazy var informationlowBG: UIView = {
        let ibg = UIView()
        ibg.backgroundColor = .white
        ibg.layer.cornerRadius = 16
        ibg.clipsToBounds = true
        return ibg
    }()
    
    private lazy var distanceIcon: UIImageView = {
        let di = UIImageView()
        di.image = UIImage(named: "measure_information_distance")
        return di
    }()
    
    private lazy var areaIcon: UIImageView = {
        let ai = UIImageView()
        ai.image = UIImage(named: "measure_information_area")
        return ai
    }()
    
    private lazy var distanceLabel: UILabel = {
        let dl = UILabel()
        dl.textColor = UIColor(red: 0.122, green: 0.137, blue: 0.141, alpha: 1)
        dl.font = UIFont(name: "PingFangSC-Medium", size: 24)
        dl.textAlignment = .center
        return dl
    }()
    
    private lazy var areaLabel: UILabel = {
        let al = UILabel()
        al.textColor = UIColor(red: 0.122, green: 0.137, blue: 0.141, alpha: 1)
        al.font = UIFont(name: "PingFangSC-Medium", size: 24)
        al.textAlignment = .center
        return al
    }()
    
    private lazy var distanceView: UIView = {
        let dv = UIView()
        dv.backgroundColor = .clear
        return dv
    }()
    
    private lazy var areaView: UIView = {
        let av = UIView()
        av.backgroundColor = .clear
        return av
    }()
    
    private lazy var smallView: UIView = {
        let small = UIView()
        small.backgroundColor = .clear
        small.isHidden = true
        small.layer.cornerRadius = 16
        small.clipsToBounds = true
        small.layer.addSublayer(gradientLayerOutFull)
        return small
    }()
    
    private lazy var smallIcon: UIImageView = {
        let small = UIImageView()
        small.image = UIImage(named: "measure_small")
        small.contentMode = .scaleAspectFit
        //small.isHidden = true
        return small
    }()
    
    private lazy var smallLabel: UILabel = {
        let small = UILabel()
        small.text = "退出全屏"
        small.font = UIFont(name: "PingFangSC-Regular", size: 14)
        small.textColor = UIColor(red: 0.035, green: 0.051, blue: 0.09, alpha: 1)
        small.textAlignment = .center
        //small.isHidden = true
        return small
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        setupAction()
        
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*测亩*/"RavBo+//cJKJMCdfGp2pAw==".dm_decrypt())
            builder.withActivityStatus(/*测亩页展示*/"WwaSDcLGC6H8wOYW5b2SYg==".dm_decrypt())
        }
        // Do any additional setup after loading the view.
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayerCellBG.frame = gradientContainerView.bounds
        gradientLayerOutFull.frame = gradientContainerView.bounds
    }
    
    func setupUI() {
        view.backgroundColor = .white
        view.addSubview(measureMapView)
        view.addSubview(gradientContainerView)
        gradientContainerView.addSubview(measureFunctionCollectionView)
        view.addSubview(informationlowBG)
        view.addSubview(informationBG)
        view.addSubview(smallView)
        
        view.addSubview(tip)
        tip.contentView.addSubview(tipLabel)
        
        informationBG.isUserInteractionEnabled = true
        
        // 添加左半边容器和右半边容器
        informationBG.addSubview(distanceView)
        informationBG.addSubview(areaView)
        
        // 把图标和文字分别装进自己的容器
        distanceView.addSubview(distanceIcon)
        distanceView.addSubview(distanceLabel)
        areaView.addSubview(areaIcon)
        areaView.addSubview(areaLabel)
        
        smallView.addSubview(smallIcon)
        smallView.addSubview(smallLabel)
        
        // 1. 地图全屏
        measureMapView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        gradientContainerView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(72)
        }
        
        // 2. 顶部功能条
        measureFunctionCollectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        tip.snp.makeConstraints{ make in
            make.top.equalTo(measureFunctionCollectionView.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
            make.height.equalTo(32)
            make.width.equalTo(144)
        }
        
        tipLabel.snp.makeConstraints{ make in
            make.centerX.centerY.equalToSuperview()
        }
        
        // 3. 底部信息大背景
        informationBG.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(100)
            make.bottom.equalToSuperview()
        }
        
        // 3. 底部信息大背景
        informationlowBG.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.bottom).inset(100)
            make.bottom.equalToSuperview()
        }
        
        // 4. 左侧距离容器（占一半宽度）
        distanceView.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.5)
        }
        
        // 5. 右侧面积容器（占一半宽度）
        areaView.snp.makeConstraints { make in
            make.trailing.top.bottom.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.5)
        }
        
        // --- 距离内部的控件约束 ---
        distanceIcon.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(20)
            make.width.equalTo(95)
            make.height.equalTo(18)
        }
        
        distanceLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(distanceIcon.snp.bottom).offset(10)
        }
        
        // --- 面积内部的控件约束 ---
        areaIcon.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(20)
            make.width.equalTo(111)
            make.height.equalTo(18)
        }
        
        areaLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(areaIcon.snp.bottom).offset(10)
        }
        
        smallView.snp.makeConstraints{ make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(8)
            make.trailing.equalToSuperview().inset(16)
            make.height.equalTo(72)
            make.width.equalTo(68)
        }
        
        smallIcon.snp.makeConstraints{ make in
            make.centerX.equalToSuperview()
            make.size.equalTo(24)
            make.top.equalToSuperview().offset(12.35)
        }
        
        smallLabel.snp.makeConstraints{ make in
            make.top.equalTo(smallIcon.snp.bottom).offset(6)
            make.centerX.equalToSuperview()
        }

        // 默认值
        distanceLabel.text = "0"
        areaLabel.text = "0"
        
        
    }
    
    
    func bindViewModel() {
        measureMapView.onMeasurementUpdate = { [weak self] measurement in
            self?.refreshMeasurementLabels(data: measurement)
        }
    }
    
    func refreshMeasurementLabels(data: PolygonMeasurement) {
        
        let perimeterInKm = data.perimeter / 1000.0
        distanceLabel.text = perimeterInKm.measureDisplayString()
        areaLabel.text = data.area.measureDisplayString()
        
    }
    
    func setupAction() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(exitFullAction))
        
        smallView.addGestureRecognizer(tap)
        
        smallView.isUserInteractionEnabled = true
    }
    
    @objc func exitFullAction() {
        setFull(isFull: false)
    }
    
    //切换全屏状态
    func setFull(isFull: Bool) {
        //使用动画时过度更自然
        UIView.animate(withDuration: 0.3) {
            //非全屏内容
            self.measureFunctionCollectionView.alpha = isFull ? 0 : 1
            self.informationBG.alpha = isFull ? 0 : 1
            self.informationlowBG.alpha = isFull ? 0 : 1
            self.gradientContainerView.alpha = isFull ? 0 : 1
            //全屏内容
            self.smallView.alpha = isFull ? 1 : 0
            self.smallView.isHidden = false //动画开始前确保不被hidden拦截
        } completion: { _ in
            //全屏内容
            self.informationBG.isHidden = isFull
            self.informationlowBG.isHidden = isFull
            self.measureFunctionCollectionView.isHidden = isFull
            //非全屏内容
            self.smallView.isHidden = !isFull
        }
    }
    
    
    
    
}

extension MeasureViewController:  UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return functionModel.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MeasureFunctionCollectionViewCell", for: indexPath) as! MeasureFunctionCollectionViewCell
        let model = functionModel[indexPath.item]
        cell.configuration(model: model)
        return cell
    }
    
    
}

extension MeasureViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        switch indexPath.item {
        case 0: //退出
            self.navigationController?.popViewController(animated: true)
        case 1: //清空
            measureMapView.removeAllAnnotation()
        case 2: //回退
            measureMapView.removeSingleMeasureAnnotation()
        case 3: //复位
            measureMapView.redoSingleAnnotation()
        case 4: //全屏
            setFull(isFull: true)
        default: break
        }
    
    }
}


extension Double {
    func measureDisplayString(decimalPlaces: Int = 1) -> String {
        if self == 0 {
            return "0"
        }
        return String(format: "%.\(decimalPlaces)f", self)
    }
}
