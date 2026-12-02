//
//  NavSearchViewController.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 12/31/25.
//

import UIKit
import SnapKit

class NavSearchViewController: UIViewController {
    
    private lazy var navigationView: NavigationHeaderView = {
        let view = NavigationHeaderView()
        view.titleLabel.text = /*导航*/"X15oe3hgylwVl6g//6BShw==".dm_decrypt()
        view.onBackButtonTapped = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        return view
    }()
    
    private lazy var navInputView: NavInputView = {
        let view = NavInputView()
        
        view.onOriginBeginEditing = { [weak self] in
            self?.searchViewModel.isOrigin = true
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*导航*/"X15oe3hgylwVl6g//6BShw==".dm_decrypt())
                builder.withActivityTitle(/*点击输入地址*/"i69ydt6frkepupkRI/beaTmX6wM9fs2q7dZVD/CF6n8=".dm_decrypt())
            }
        }
        
        view.onOriginTextChanged = { [weak self] value in
            self?.searchPOI(keyword: value)
        }
        
        view.onDestinationBeginEditing = { [weak self] in
            self?.searchViewModel.isOrigin = false
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*导航*/"X15oe3hgylwVl6g//6BShw==".dm_decrypt())
                builder.withActivityTitle(/*点击输入地址*/"i69ydt6frkepupkRI/beaTmX6wM9fs2q7dZVD/CF6n8=".dm_decrypt())
            }
        }
        
        view.onDestinationTextChanged = { [weak self] value in
            self?.searchPOI(keyword: value)
        }
        
        view.onSwapTapped = { [weak self] in
            let origin = self?.searchViewModel.origin
            self?.searchViewModel.origin = self?.searchViewModel.destination
            self?.searchViewModel.destination = origin
            self?.navInputView.setOriginText(self?.searchViewModel.origin?.name)
            self?.navInputView.setDestinationText(self?.searchViewModel.destination?.name)
        }
        
        return view
    }()
    
    private lazy var historyHeaderView: NavHistoryHeaderView = {
        let view = NavHistoryHeaderView()
        view.onClearTapped = { [weak self] in
            guard let self = self else { return }
            let alertView = AlertView.show(
                in: self.view,
                title: "确定要删除历史记录吗",
                message: "删除后记录无法恢复",
                cancelTitle: "取消",
                confirmTitle: "确定"
            )

            alertView.onConfirmTapped = { [weak self] in
                guard let self = self else { return }
                self.historyHeaderView.clearButtonContainer.isHidden = true
                self.searchViewModel.deleteAllSearchHistory()
                self.emptyView.isHidden = false
                self.historyListView.isHidden = true
                self.historyListView.setDataSource([])
            }
        }
        return view
    }()
    
    private lazy var emptyView: NavSearchEmptyView = {
        let view = NavSearchEmptyView()
        return view
    }()
    
    private lazy var historyListView: NavHistoryListView = {
        let view = NavHistoryListView()
        view.isHidden = true
        
        view.onCellTapped = { [weak self] item, index in
            self?.handleSelectedSearchItem(item)
        }
        
        return view
    }()
    
    private lazy var searchListView: NavHistoryListView = {
        let view = NavHistoryListView()
        view.isHidden = true
        view.backgroundColor = .white
        
        view.onCellTapped = { [weak self] item, index in
            self?.searchViewModel.addSearchHistory(item)
            self?.refreshHistory()
            self?.handleSelectedSearchItem(item)
            
            self?.searchListView.clearData()
            self?.searchListView.isHidden = true
            
            AnalyticsManager.track { builder in
                builder.withActivityTitle(/*导航*/"X15oe3hgylwVl6g//6BShw==".dm_decrypt())
                builder.withActivityTitle(/*点击匹配结果*/"8AZgELQH1Y5X7SEiJxjaSYutiTs0yEFTt8F7GOEyxf8=".dm_decrypt())
            }
        }
        
        return view
    }()
    
    let searchViewModel = NavSearchViewModel()
    
    init(location: LocationInformationModel) {
        super.init(nibName: nil, bundle: nil)
        searchViewModel.location = location
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initUI()
        initData()
#if DEBUG
        let tap = UITapGestureRecognizer(target: self, action: #selector(showDebugPanel))
        tap.numberOfTouchesRequired = 4
        tap.numberOfTapsRequired = 1
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
#endif
    }
    
#if DEBUG
    @objc private func showDebugPanel() {
        guard !(presentedViewController is DebugPanelViewController) else { return }
        let vc = DebugPanelViewController()
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = false
        }
        present(vc, animated: true)
    }
#endif
    
    private func initUI(){
        view.backgroundColor = .white
        view.addSubview(navigationView)
        view.addSubview(navInputView)
        view.addSubview(historyHeaderView)
        view.addSubview(emptyView)
        view.addSubview(historyListView)
        view.addSubview(searchListView)
        
        navigationView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
        }
        
        navInputView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.top.equalTo(navigationView.snp.bottom).offset(12)
        }
        
        historyHeaderView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.top.equalTo(navInputView.snp.bottom).offset(24)
        }
        
        emptyView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        
        historyListView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
            make.top.equalTo(historyHeaderView.snp.bottom).offset(24)
        }
        
        searchListView.snp.makeConstraints { make in
            make.top.equalTo(navInputView.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
    }
    
    private func initData(){
        searchViewModel.origin = searchViewModel.location
        navInputView.setOriginText(searchViewModel.origin?.name)
        refreshHistory()
        
        NotificationCenter.default.addObserver(forName: UIApplication.keyboardDidHideNotification, object: nil, queue: .main) { [weak self] _ in
            self?.searchViewModel.isOrigin = false
        }
    }
    
    private func refreshHistory(){
        Task{
            let items = await self.searchViewModel.fetchHistoryItems()
            await MainActor.run {
                self.emptyView.isHidden = !items.isEmpty
                self.historyListView.isHidden = items.isEmpty
                self.historyListView.setDataSource(items)
                self.historyHeaderView.clearButtonContainer.isHidden = items.isEmpty
            }
        }
    }
    
    private func searchPOI(keyword: String){
        if keyword.isEmpty{
            self.searchListView.clearData()
            self.searchListView.isHidden = true
        }
        self.searchViewModel.searchPOI(keyword: keyword) {[weak self] result in
            if case .success(let models) = result {
                DispatchQueue.main.async {
                    self?.searchListView.setDataSource(models)
                    self?.searchListView.isHidden = models.isEmpty
                    
                    if !models.isEmpty{
                        AnalyticsManager.track { builder in
                            builder.withActivityTitle(/*导航*/"X15oe3hgylwVl6g//6BShw==".dm_decrypt())
                            builder.withActivityTitle(/*匹配出输入结果*/"JBMd2h8ONHethqmVla7PvtxrH4zqBOlmQs4myar065s=".dm_decrypt())
                        }
                    }
                }
            }
        }
    }
    
    private func handleSelectedSearchItem(_ item: LocationInformationModel){
        guard MemberManager.shared.isMember else {
            MemberManager.shared.internalPresentMemberPage(from: self, showFromType: .search)
            return
        }
        
        if self.searchViewModel.isOrigin{
            self.searchViewModel.origin = item
        }else {
            self.searchViewModel.destination = item
        }
        self.navInputView.setOriginText(self.searchViewModel.origin?.name)
        self.navInputView.setDestinationText(self.searchViewModel.destination?.name)
        guard let origin = searchViewModel.origin, let destination = searchViewModel.destination else {
            return
        }
        guard let orName = origin.name, !orName.isEmpty,
              let deName = destination.name, !deName.isEmpty else {
            return
        }
        self.searchListView.isHidden = true
        self.searchListView.setDataSource([])
        let vc = NavRouteViewController(origin: origin, destination: destination)
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
