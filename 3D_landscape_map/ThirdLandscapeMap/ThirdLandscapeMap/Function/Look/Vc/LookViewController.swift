//
//  LookViewController.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/7/26.
//

import UIKit
import SnapKit

class LookViewController: UIViewController {
    
    private lazy var backBtn: UIButton = {
        let button = UIButton()
        button.setImage(.comBlackBack, for: .normal)
        return button
    }()
    
    private lazy var searchView: LookSearchView = {
        let view = LookSearchView()
        view.onTextChanged = { [weak self] value in
            self?.search(on: value)
        }
        view.onBeginEditing = {
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*看地图*/"BUufp5F0DSm78N2bDMoPHg==".dm_decrypt())
                builder.withActivityStatus(/*点击输入*/"ILiP4U4LitUBoaFnni6EyQ==".dm_decrypt())
            }
        }
        return view
    }()
    
    private lazy var headerView: LookHeaderView = {
        let view = LookHeaderView()
        view.headerItemSelectedCallback = { [weak self] item in
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*看地图*/"BUufp5F0DSm78N2bDMoPHg==".dm_decrypt())
                builder.withActivityStatus(/*点击推荐景点*/"RBhAqGObfdw9bbCE6juGSN/zPtopaYk5qhjOsm8P7jM=".dm_decrypt())
            }
            
            guard let self = self else { return }
            if MemberManager.shared.isMember {
                self.headerItemSelectedCallback?(item)
                self.navigationController?.popViewController(animated: true)
            } else {
                MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .look)
            }
        }
        return view
    }()
    
    private lazy var searchListContainerView: UIView = {
        let view = UIView()
        view.layer.insertSublayer(searchListContainerGradientLayer, at: 0)
        view.isHidden = true
        return view
    }()
    
    private lazy var searchListContainerGradientLayer: CAGradientLayer = {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.white.withAlphaComponent(0.0).cgColor,
            UIColor.white.cgColor,
            UIColor.white.cgColor
        ]
        gradientLayer.locations = [0.0, 0.1, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        return gradientLayer
    }()
    
    private lazy var listView: LookListView = {
        let view = LookListView()
        view.loadMoreCallback = { [weak self] in
            self?.refreshData()
        }
        view.onCellTapped = { [weak self] item, index in
            
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*看地图*/"BUufp5F0DSm78N2bDMoPHg==".dm_decrypt())
                builder.withActivityStatus(/*点击推荐景点*/"RBhAqGObfdw9bbCE6juGSN/zPtopaYk5qhjOsm8P7jM=".dm_decrypt())
            }
            
            guard let self = self else { return }
            if MemberManager.shared.isMember {
                self.listItemSelectedCallback?(item)
                self.navigationController?.popViewController(animated: true)
            } else {
                MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .look)
            }
        }
        return view
    }()
    
    private lazy var searchListView: NavHistoryListView = {
        let view = NavHistoryListView()
        view.isHidden = true
        view.onCellTapped = { [weak self] item, index in
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*看地图*/"BUufp5F0DSm78N2bDMoPHg==".dm_decrypt())
                builder.withActivityStatus(/*点击匹配结果*/"8AZgELQH1Y5X7SEiJxjaSYutiTs0yEFTt8F7GOEyxf8=".dm_decrypt())
            }
            
            guard let self = self else { return }
            if MemberManager.shared.isMember {
                self.searchItemSelectedCallback?(item)
                self.navigationController?.popViewController(animated: true)
            } else {
                MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .look)
            }
        }
        return view
    }()
    
    var headerItemSelectedCallback: ((LookHeaderItemView.Item) -> Void)?
    var listItemSelectedCallback: ((LookTouritModel) -> Void)?
    var searchItemSelectedCallback: ((LocationInformationModel) -> Void)?
    
    private var lastTask: DispatchWorkItem?

    private let viewModel = LookViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initUI()
        initData()
        initEvents()
        
        AnalyticsManager.track { builder in
            builder.withActivityTitle(/*看地图*/"BUufp5F0DSm78N2bDMoPHg==".dm_decrypt())
            builder.withActivityStatus(/*搜索页展示*/"beg8VGQ03HuJXDp5htd4GA==".dm_decrypt())
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        searchListContainerGradientLayer.frame = searchListContainerView.bounds
    }

    private func initUI(){
        view.addSubview(headerView)
        view.addSubview(listView)
        view.addSubview(searchListContainerView)
        view.addSubview(backBtn)
        searchListContainerView.addSubview(searchListView)
        view.addSubview(searchView)
        
        backBtn.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(13)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(8)
            make.size.equalTo(32)
        }
        
        searchView.snp.makeConstraints { make in
            make.centerY.equalTo(backBtn)
            make.leading.equalTo(backBtn.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-20)
        }
        
        headerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        listView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(-69)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        searchListContainerView.snp.makeConstraints { make in
            make.top.equalTo(searchView.snp.top)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        searchListView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(74)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }
    
    private func initData(){
        DispatchQueue.main.asyncAfter(deadline: .now()+0.5) {
            self.refreshData(isInit: true)
        }
    }
    
    private func refreshData(isInit: Bool = false){
        Task{
            if isInit{
                await MainActor.run {
                    LoadingView.shared.show()
                }
            }
            let models = await viewModel.fetchTourist()
            await MainActor.run {
                if isInit{
                    LoadingView.shared.hide()
                }
                self.listView.setDataSource(models)
                self.listView.handleLoadMore(isHasMore: self.viewModel.isHasMore)
            }
        }
    }
    
    private func initEvents(){
        backBtn.addTarget(self, action: #selector(backBtnTapped), for: .touchUpInside)
    }
    
    private func search(on keyword: String){
        lastTask?.cancel()
        lastTask = nil
        
        let task = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            Task{
                let models = await self.viewModel.search(on: keyword)
                await MainActor.run {
                    self.searchListView.isHidden = models.isEmpty
                    self.searchListContainerView.isHidden = models.isEmpty
                    self.searchListView.setDataSource(models)
                    
                    if !models.isEmpty{
                        AnalyticsManager.track { builder in
                            builder.withActivityTitle(/*看地图*/"BUufp5F0DSm78N2bDMoPHg==".dm_decrypt())
                            builder.withActivityStatus(/*匹配出输入结果*/"JBMd2h8ONHethqmVla7PvtxrH4zqBOlmQs4myar065s=".dm_decrypt())
                        }
                    }
                }
            }
        }
        
        lastTask = task
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.7, execute: task)
    }
    
    @objc private func backBtnTapped(){
        self.searchView.resignKeyFirstResponder()
        self.navigationController?.popViewController(animated: true)
    }
}
