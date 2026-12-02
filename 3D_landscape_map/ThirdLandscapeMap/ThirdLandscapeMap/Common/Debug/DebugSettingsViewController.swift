//
//  DebugSettingsViewController.swift
//  ThirdLandscapeMap
//
//  Created by Debug Team on 1/13/26.
//

import UIKit
import SnapKit

/// Debug设置页面
/// 提供各种Debug工具和设置选项
class DebugSettingsViewController: UIViewController {
    
    // MARK: - Properties
    
    private let manager = DebugSettingsManager.shared
    
    // MARK: - UI Components
    
    private lazy var navigationHeader: NavigationHeaderView = {
        let view = NavigationHeaderView()
        view.configureTitle("Debug设置")
        view.onBackButtonTapped = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        view.configureBackgroundColor(.white)
        return view
    }()
    
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped)
        table.delegate = self
        table.dataSource = self
        table.register(DebugSettingCell.self, forCellReuseIdentifier: "DebugSettingCell")
        table.register(DebugInfoCell.self, forCellReuseIdentifier: "DebugInfoCell")
        table.backgroundColor = UIColor(hexString: "#F5F5F5")
        return table
    }()
    
    // MARK: - Data Source
    
    private enum SettingSection: Int, CaseIterable {
        case deviceManagement
        case idfa
        case launchFlow
        case attribution
        case appStatus
        case membership
        case mapKey
        case navigation
        case rating
        case retention
        case tools
        
        var title: String {
            switch self {
            case .deviceManagement: return /*设备管理*/"JN5NrcMhiJ+xc5OdCZTSWQ==".dm_decrypt()
            case .idfa: return /*IDFA信息*/"cJNKKNSDgRGQu5CHbdqq3A==".dm_decrypt()
            case .launchFlow: return /*启动流程*/"hAI7UpMnqRP9dPiOmizoZw==".dm_decrypt()
            case .attribution: return /*归因信息*/"swHF+F/yXL8H6ph9AGwXpA==".dm_decrypt()
            case .appStatus: return /*App状态*/"uASrwLGI7tvqoVdJMz0/0Q==".dm_decrypt()
            case .membership: return /*会员管理*/"DU/tLbyN4zBpbLAZh6PFFQ==".dm_decrypt()
            case .mapKey: return /*地图Key*/"EG/lwKrM2+OHL6i2ZFQqeQ==".dm_decrypt()
            case .navigation: return /*导航模拟*/"S5MTmWPTHscRI3wJECQQXg==".dm_decrypt()
            case .rating: return /*好评引导*/"KQm7TY7dJiBWJ14HWpN9HA==".dm_decrypt()
            case .retention: return /*挽留页*/"V1CkEmKZpz/PdehEldMFqg==".dm_decrypt()
            case .tools: return /*工具*/"fITUvPeb9IWjJ93JuECGtw==".dm_decrypt()
            }
        }
    }
    
    struct SettingItem {
        let title: String
        let subtitle: String?
        let action: (() -> Void)?
        let showDisclosure: Bool
        let showSwitch: Bool
        let switchValue: Bool
        let switchAction: ((Bool) -> Void)?
        
        init(title: String,
             subtitle: String? = nil,
             action: (() -> Void)? = nil,
             showDisclosure: Bool = false,
             showSwitch: Bool = false,
             switchValue: Bool = false,
             switchAction: ((Bool) -> Void)? = nil) {
            self.title = title
            self.subtitle = subtitle
            self.action = action
            self.showDisclosure = showDisclosure
            self.showSwitch = showSwitch
            self.switchValue = switchValue
            self.switchAction = switchAction
        }
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .white
        
        view.addSubview(navigationHeader)
        view.addSubview(tableView)
        
        navigationHeader.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(navigationHeader.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }
    
    // MARK: - Data Methods
    
    private func items(for section: SettingSection) -> [SettingItem] {
        switch section {
        case .deviceManagement:
            return [
                SettingItem(title: /*修改设备号*/"gm+88UJhy+LKVkkjs3bCpw==".dm_decrypt(),
                           subtitle: "当前: \(manager.currentDeviceId)",
                           action: { [weak self] in self?.modifyDeviceId() },
                           showDisclosure: true),
                SettingItem(title: /*恢复原设备号*/"/wDA9WipYzPq32bZvvvfmd4T991c/1XQDTh+DW6em9s=".dm_decrypt(),
                           subtitle: "原始: \(manager.originalDeviceId)",
                           action: { [weak self] in self?.restoreDeviceId() })
            ]
            
        case .idfa:
            return [
                SettingItem(title: /*IDFA*/"UkIUUGJzdZF+a8I310qBJQ==".dm_decrypt(),
                           subtitle: manager.idfaValue),
                SettingItem(title: "IDFV",
                           subtitle: manager.idfvValue),
                SettingItem(title: /*数盟ID*/"joSUNyrZMlM2w2lWjQX48Q==".dm_decrypt(),
                           subtitle: manager.digitalUnionId)
            ]
            
        case .launchFlow:
            return [
                SettingItem(title: /*恢复首次启动流程*/"InZiL/sqN2jawyKbnuPI+GlvPwbFbcqbUP11dIK2rNw=".dm_decrypt(),
                           subtitle: "当前启动\(BaseConfig.getLaunchCount())次",
                           action: { [weak self] in self?.resetFirstLaunch() }),
            ]
            
        case .attribution:
            return [
                SettingItem(title: /*查看归因信息*/"sKIDA7aUE0eWVmBvdPZh9BFDsc9CaWyvTgShYknA1Lw=".dm_decrypt(),
                           action: { [weak self] in self?.showAttributionInfo() },
                           showDisclosure: true)
            ]
            
        case .appStatus:
            return [
                SettingItem(title: "Bundle ID",
                           subtitle: manager.bundleIdentifier),
                SettingItem(title: /*版本号*/"Xj6eQFuzJUTu0bpjnMGv/w==".dm_decrypt(),
                           subtitle: SDKEnvironment.appVersion),
                SettingItem(title: "Build号",
                           subtitle: SDKEnvironment.appBuildNumber),
                SettingItem(title: /*是否发布版本*/"uh+b7AvAG/flEjGMogqvp7Etmg545Bu2xOzix5y6F6k=".dm_decrypt(),
                           subtitle: manager.isReleaseVersion ? "是（过审模式）" : "否（开发模式）"),
                SettingItem(title: /*是否过审状态*/"j3EqJkXuxKnoz1Df0L7uL5pTuAPq4J4w+/pRwpJjuyc=".dm_decrypt(),
                           subtitle: manager.isAppInReview ? "是" : "否"),
                SettingItem(title: "中科地图配置限制次数",
                            subtitle: "\(ComMapHelper.shared.nonMemberZkLimitCount)"),
                SettingItem(title: "中科地图已经发生变化次数",
                            subtitle: "\(ComMapHelper.shared.nonMenberZkCount)")
            ]
            
        case .membership:
            if Debug.isDebug {
                return [
                    SettingItem(title: /*设置为会员*/"IggQW8ZK/NdwlBNUOZnFIA==".dm_decrypt(),
                                showSwitch: true,
                                switchValue: manager.isMember ?? MemberManager.shared.isMember,
                                switchAction: { [weak self] enabled in
                                    self?.manager.isMember = enabled
                                    NotificationCenter.default.post(name: .memberStatusChange, object: nil)
                                    self?.showToast(enabled ? /*已设置为会员*/"FQVDHGud40PAd5JnUT7RGCzgYID4SpCFaFHX9QFd1tc=".dm_decrypt() : /*已取消会员*/"nhLSnKA8NAYSqEPoqpWdqw==".dm_decrypt())
                                })
                ]
            }else{
                return []
            }
            
        case .mapKey:
            return [
                SettingItem(title: /*模拟MapKey受限*/"AyEo64/9i9Fzn+FlN/mOtSzT0Pc1wLt+66a9TIDQ+Mw=".dm_decrypt(),
                           showSwitch: true,
                           switchValue: manager.shouldSimulateMapKeyLimit,
                           switchAction: { [weak self] enabled in
                               self?.manager.shouldSimulateMapKeyLimit = enabled
                               self?.showToast(enabled ? /*已开启Key受限模拟*/"evb01fCS4in1cdJwk+s/rqegyxKC3HdSJQFO5LH7k3w=".dm_decrypt() : /*已关闭Key受限模拟*/"alpyDEM3WgDKlrZCvCwwtdLS5mn85rK24cD05IArhd4=".dm_decrypt())
                           }),
                SettingItem(title: /*当前MapKey*/"Jt357s5bCk7Sx24Cmta6hQ==".dm_decrypt(),
                           subtitle: manager.currentMapKey,
                           action: { [weak self] in self?.showMapKeyDetail() },
                           showDisclosure: true),
                SettingItem(title: /*是否服务器Key*/"PwQOnO89eJolZ1D/q20BsjaUUI2w3wLA0JsOspx5wvU=".dm_decrypt(),
                           subtitle: manager.isUsingServerMapKey ? "是" : "否（使用本地Key）")
            ]
            
        case .navigation:
            return [
                SettingItem(title: /*模拟真实导航开发*/"rlEdXdA3PJ7a2Tue++XRhsz3NOXaxkq3N25pjCQCq5M=".dm_decrypt(),
                           showSwitch: true,
                           switchValue: manager.shouldSimulateRealNavigation,
                           switchAction: { [weak self] enabled in
                               self?.manager.shouldSimulateRealNavigation = enabled
                               self?.showToast(enabled ? /*已开启导航模拟*/"7RoMlNzWe9kM2g5yWlKYFjK1krDZdcnPWgu1ydfXQmg=".dm_decrypt() : /*已关闭导航模拟*/"aLXkCb/cVbL0gGGDcHhpzkTS6mWsYPbP2mEiUqRDBKs=".dm_decrypt())
                           }),
                SettingItem(title: "模拟星图请求达到限制",
                           showSwitch: true,
                           switchValue: manager.zkLimitHadOpen ?? false,
                           switchAction: { [weak self] enabled in
                               self?.manager.zkLimitHadOpen = enabled ? enabled : nil
                               self?.showToast(enabled ? "已开启达到限制" : "关闭本地模拟")
                           })
            ]
            
        case .rating:
            return [
                SettingItem(title: /*好评引导配置*/"ns0HDgQx71Dqwi9aVwoUJpakNvMUFR3l0I4X7/l8C40=".dm_decrypt(),
                           subtitle: "已显示: \(BaseConfig.getRateGoodHaveShow() ? "是" : "否")",
                           action: { [weak self] in self?.showRatingConfig() },
                           showDisclosure: true),
                SettingItem(title: /*清除好评引导缓存*/"EGp/kE7+x0uF022e53ek82YGUKTRrspzLpjuyIIfUa8=".dm_decrypt(),
                           action: { [weak self] in self?.clearRatingCache() })
            ]
            
        case .retention:
            return [
                SettingItem(title: /*挽留页开关*/"1CJfLbQTRIoHOaI2TIyUdQ==".dm_decrypt(),
                           showSwitch: true,
                           switchValue: manager.retentionPageEnabled,
                           switchAction: { [weak self] enabled in
                               self?.manager.retentionPageEnabled = enabled
                               self?.showToast(enabled ? /*已开启挽留页*/"M69fKIJZzhNcqSuMFdK8zf41RDQ9Lp+uTYVq4jOM98E=".dm_decrypt() : /*已关闭挽留页*/"1pQwNaOP5Y8WaShRXqiUaA7YIFla8EqnzrpQBz7iqPs=".dm_decrypt())
                           })
            ]
            
        case .tools:
            return [
                SettingItem(title: /*导出所有Debug信息*/"5xCtP1OKTmba99TBX1Kh57Tnqqr++DKsQJIvbqyJav8=".dm_decrypt(),
                           action: { [weak self] in self?.exportDebugInfo() },
                           showDisclosure: true),
                SettingItem(title: /*重置所有Debug设置*/"zN8iQTPtjQlgDrp8JaGyWS4MW3xyTkvB67u5WiclMBw=".dm_decrypt(),
                           action: { [weak self] in self?.resetAllSettings() })
            ]
        }
    }
    
    // MARK: - Actions
    
    /// 修改设备号
    private func modifyDeviceId() {
        let alert = UIAlertController(title: /*修改设备号*/"gm+88UJhy+LKVkkjs3bCpw==".dm_decrypt(), message: /*输入新的设备号*/"s6ah0x1/H+vZPvSH+ERazy/aecQzHt1UrZpLwVKbMds=".dm_decrypt(), preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "请输入设备号"
            textField.text = self.manager.currentDeviceId
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
            guard let self = self else { return }
            if let deviceId = alert.textFields?.first?.text, !deviceId.isEmpty {
                self.manager.setCustomDeviceId(deviceId)
                self.tableView.reloadData()
                self.showToast("设备号已修改")
            }
        })
        
        present(alert, animated: true)
    }
    
    /// 恢复原设备号
    private func restoreDeviceId() {
        manager.restoreOriginalDeviceIdForRestart()
        showToast("已恢复原设备号，App 即将重启")
        manager.scheduleAppRestart()
    }
    
    /// 重置首次启动
    private func resetFirstLaunch() {
        let alert = UIAlertController(title: "确认操作",
                                     message: "将清除所有启动相关缓存，需要重启App生效",
                                     preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "确定", style: .destructive) { [weak self] _ in
            self?.manager.resetFirstLaunchFlow()
            self?.tableView.reloadData()
            self?.showToast("已重置，请重启App")
        })
        present(alert, animated: true)
    }
    
    /// 显示归因信息
    private func showAttributionInfo() {
        let info = manager.attributionInfo
        var message = ""
        for (key, value) in info {
            message += "\(key): \(value)\n"
        }
        
        let alert = UIAlertController(title: /*归因信息*/"swHF+F/yXL8H6ph9AGwXpA==".dm_decrypt(), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "复制", style: .default) { _ in
            UIPasteboard.general.string = message
            self.showToast("已复制")
        })
        alert.addAction(UIAlertAction(title: /*关闭*/"4oDQMNbegtUDiXHAneTuyA==".zf_decrypt(), style: .cancel))
        present(alert, animated: true)
    }
    
    /// 显示MapKey详情
    private func showMapKeyDetail() {
        let message = "完整Key:\n\(manager.currentMapKey)\n\n来源: \(manager.isUsingServerMapKey ? "服务器" : "本地配置")"
        
        let alert = UIAlertController(title: "MapKey详情", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "复制", style: .default) { _ in
            UIPasteboard.general.string = self.manager.currentMapKey
            self.showToast("已复制")
        })
        alert.addAction(UIAlertAction(title: "清除服务器Key", style: .destructive) { [weak self] _ in
            self?.manager.clearServerMapKey()
            self?.tableView.reloadData()
            self?.showToast("已清除服务器Key")
        })
        alert.addAction(UIAlertAction(title: /*关闭*/"4oDQMNbegtUDiXHAneTuyA==".zf_decrypt(), style: .cancel))
        present(alert, animated: true)
    }
    
    /// 显示好评配置
    private func showRatingConfig() {
        let config = manager.ratingGuideConfig
        var message = ""
        for (key, value) in config {
            message += "\(key): \(value)\n"
        }
        
        let alert = UIAlertController(title: /*好评引导配置*/"ns0HDgQx71Dqwi9aVwoUJpakNvMUFR3l0I4X7/l8C40=".dm_decrypt(), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: /*关闭*/"4oDQMNbegtUDiXHAneTuyA==".zf_decrypt(), style: .cancel))
        present(alert, animated: true)
    }
    
    /// 清除好评缓存
    private func clearRatingCache() {
        manager.clearRatingGuideCache()
        tableView.reloadData()
        showToast("已清除好评引导缓存")
    }
    
    /// 导出Debug信息
    private func exportDebugInfo() {
        let info = manager.exportAllDebugInfo()
        
        let alert = UIAlertController(title: "Debug信息", message: info, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "复制全部", style: .default) { _ in
            UIPasteboard.general.string = info
            self.showToast("已复制到剪贴板")
        })
        alert.addAction(UIAlertAction(title: "分享", style: .default) { _ in
            let activityVC = UIActivityViewController(activityItems: [info], applicationActivities: nil)
            self.present(activityVC, animated: true)
        })
        alert.addAction(UIAlertAction(title: /*关闭*/"4oDQMNbegtUDiXHAneTuyA==".zf_decrypt(), style: .cancel))
        present(alert, animated: true)
    }
    
    /// 重置所有设置
    private func resetAllSettings() {
        let alert = UIAlertController(title: "确认重置",
                                     message: "将重置所有Debug设置为默认值",
                                     preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "重置", style: .destructive) { [weak self] _ in
            self?.manager.resetAllSettings()
            self?.tableView.reloadData()
            self?.showToast("已重置所有设置")
        })
        present(alert, animated: true)
    }
    
    /// 显示提示
    private func showToast(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            alert.dismiss(animated: true)
        }
    }
}

// MARK: - UITableViewDataSource

extension DebugSettingsViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return SettingSection.allCases.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let settingSection = SettingSection(rawValue: section) else { return 0 }
        return items(for: settingSection).count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let settingSection = SettingSection(rawValue: indexPath.section) else {
            return UITableViewCell()
        }
        
        let items = items(for: settingSection)
        let item = items[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "DebugSettingCell", for: indexPath) as! DebugSettingCell
        cell.configure(with: item)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return SettingSection(rawValue: section)?.title
    }
}

// MARK: - UITableViewDelegate

extension DebugSettingsViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let settingSection = SettingSection(rawValue: indexPath.section) else { return }
        let items = items(for: settingSection)
        let item = items[indexPath.row]
        
        item.action?()
    }
}

// MARK: - DebugSettingCell

private class DebugSettingCell: UITableViewCell {
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textColor = UIColor(hexString: "#1F1F1F")
        return label
    }()
    
    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = UIColor(hexString: "#999999")
        label.numberOfLines = 0
        return label
    }()
    
    private lazy var switchControl: UISwitch = {
        let control = UISwitch()
        control.onTintColor = UIColor(hexString: "#2AE9FF")
        control.addTarget(self, action: #selector(switchValueChanged), for: .valueChanged)
        return control
    }()
    
    private var switchAction: ((Bool) -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(12)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.trailing.lessThanOrEqualToSuperview().offset(-16)
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
            make.bottom.equalToSuperview().offset(-12)
        }
    }
    
    func configure(with item: DebugSettingsViewController.SettingItem) {
        titleLabel.text = item.title
        subtitleLabel.text = item.subtitle
        subtitleLabel.isHidden = item.subtitle == nil
        
        if item.showSwitch {
            accessoryView = switchControl
            switchControl.isOn = item.switchValue
            switchAction = item.switchAction
            accessoryType = .none
        } else {
            accessoryView = nil
            accessoryType = item.showDisclosure ? .disclosureIndicator : .none
        }
    }
    
    @objc private func switchValueChanged() {
        switchAction?(switchControl.isOn)
    }
}

// MARK: - DebugInfoCell

private class DebugInfoCell: UITableViewCell {
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
        textLabel?.font = .systemFont(ofSize: 14)
        detailTextLabel?.font = .systemFont(ofSize: 12)
        detailTextLabel?.numberOfLines = 0
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

