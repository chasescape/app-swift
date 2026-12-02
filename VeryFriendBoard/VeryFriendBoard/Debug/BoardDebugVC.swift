//
//  BoardDebugVC.swift
//  VeryFriendBoard
//

import UIKit
import BoardEntryiOS
import BoardCoreKit
import BoardKeyMainKit
import OSLog
import VeryFriendlyBoardBaseSDK

open class BoardDebugVC: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    
    private let debugOptions: [(title: String, subtitle: String)] = [
        (/* 好用键盘添加状态 */ "zn+YkrGN7HlXcDFGFqtrvvasKkaHXDGv+u9EgZ5ij8I=".qr_decrypt(), /* 检测好用键盘是否已在系统设置中添加 */ "uP33iwTuBmyr1zZ+8gxJLh/Rvelrbtel87YEfVPGionZUE4IDg9oFnbtabOcqEkYCE3O+hzt6UDkVBTW9ZGIwQ==".qr_decrypt()),
        (/* 点击跳转 setting */ "mPUcS4TVf4X9eH8/ChqUHF3bMW1WaAlPkO1u2EzHwdY=".qr_decrypt(), /* HamsterAppDependencyContainer.shared.makeRootController() */ "wpMlG4jsuMzaE/zaElT6iyleSBHIFMhDXwpajTWTjR5BMLPQ8k18OpLjMsIcAcruD3Dwstwgx19yVTJcQ7O6IQ==".qr_decrypt()),
        (/* 输入法初始化 */ "aTTVPw4JwiLEGG0KHOe0vuDyV7PDkMMYD9dFPeyD4k0=".qr_decrypt(), /* 解压预设方案并重新编译部署 RIME 输入引擎 */ "vPxU+GD7mVJL3bdnrMqbs43TWLlpymO27vUaXRRdLfXQRsvlaaDvVNmEQZjHTrUIoRcWEYix7Bx45e5sY2+a1Q==".qr_decrypt()),
        (/* 设置中文 9 键 */ "BGTEBoODMa2Oy4aZC0oRYe+I4mgM93Ojq5rayVQkSj0=".qr_decrypt(), /* 一键设置输入方案为中文九键，并应用中文九宫格布局 */ "dRo0lb4gtdNvW1fLPQLMi6vgpRgxEYOXAQvfIK/Cah2b0KzSqBzv6y8GPydy7duOhg6N5OWJi6cp1QcHnyZz84xSx0UWi+ML4xA8hhuAFf8=".qr_decrypt()),
        (/* 设置背景类型 */ "5spwgkObuFgtYXPdcw08SIRR6ecY2hJi+5CNZF24lBw=".qr_decrypt(), /* 选择并切换键盘背景类型 (1-8) */ "ElxpuZXv/0iQygt2gn7lAu3EXVAT2l2L54M3nB6sU41zIyqA+S8kcJaWsh3F1C8i".qr_decrypt()),
        (/* 调整候选字体大小 */ "lGBmxTorf66TL7ark2zZhXHUUBvmE6LTLBvOq0y2o3Y=".qr_decrypt(), /* 设置键盘候选词字体大小 (18 - 30 pt) */ "PR0M7r77oJP9Ckp3PuYuBgLaveXurbpYnue+kAmFeecCnRJIG6zn8hXZcsOFIyzZ".qr_decrypt()),
        (/* 实时语音转文本 */ "tvxRSzhUXjgWCB8FyZeOnXUXptQ7uUIHhXp8qUSP9R0=".qr_decrypt(), /* 原生 iOS 实时语音识别 (支持粤语/普通话/英语等) */ "a9ogAlfod6Hb3pZhxG84HEejYbyeHNRn9b/WdGfTB4hER/0rY3WclwsOL9dUu7coRYkiUGI1zwVNkZf/bJwsniGtCv50qCVonOgVQmZ/rIU=".qr_decrypt()),
        (/* 手写文本识别 */ "m+mdQjiGsD5MFn+bDr+VvzP07nharjcMHcC23m+cbCQ=".qr_decrypt(), /* 手写画板与本地+网络双引擎文字识别 (支持中文/英文/数字) */ "TZF4UgHq4wOZGMQMEa+xIhReG1un0VudUg0ZnLiG4YZdN36FEWC+zy9noDCbiOHKNMJqxSxrasp9kFv73G9VxPXEb6jN+GFKFD0dKRqLgOI=".qr_decrypt()),
        (/* 跳转上个 App */ "HjUWF/JUDTH5tFlWS/STovNE5qX+Hjs4bgCx8VTW41Y=".qr_decrypt(), /* 退回后台并尝试跳转回到上一个应用程序 */ "bZXb16wK3mtdpG4GTExarmqOJFkqeoMEcnEh3zEVpdm/HyOSrSPv1PV+CHXZW270iUgJdscq2yKA3j4S6oiOvQ==".qr_decrypt())
    ]
    
    open override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
    
    @objc private func handleWillEnterForeground() {
        DispatchQueue.main.async { [weak self] in
            self?.tableView.reloadData()
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        title = /* Debug 调试工具 */ "NgHTfnexbS/jYk53qUGqvDLSDXiTNKB8HwMRk2wyea0=".qr_decrypt()
        
        // Setup Close Button in Navigation Bar
        let closeItem = UIBarButtonItem(title: /* 关闭 */ "MnpCWD5FhU+SoKn2FqsjAA==".qr_decrypt(), style: .done, target: self, action: #selector(closeButtonTapped))
        closeItem.tintColor = .systemRed
        navigationItem.rightBarButtonItem = closeItem
        
        // Setup TableView
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: /* DebugCell */ "DYMWlHCzvMI7O+Drw0YsxQ==".qr_decrypt())
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    @objc private func closeButtonTapped() {
        tapfeedback()
        dismiss(animated: true, completion: nil)
    }
    
    // MARK: - 键盘状态检测逻辑
    
    public struct KeyboardStatus {
        public let isAdded: Bool
    }
    
    public static func checkKeyboardStatus() -> KeyboardStatus {
        let bundleID = /* com.compl.test.encom.Board */ "iep7Gtku7pxIFJnqKVZA3ssKo0M2UtHbMaTlC3mPdl4=".qr_decrypt()
        let activeModes = UITextInputMode.activeInputModes
        var isAdded = false
        for mode in activeModes {
            if let modeID = mode.value(forKey: /* identifier */ "M316jBOfZawcj05Y73ZUGA==".qr_decrypt()) as? String {
                if modeID.contains(bundleID) || modeID.contains(/* .Board */ "ccryx8lqt1t5+v76AxP9RQ==".qr_decrypt()) {
                    isAdded = true
                    break
                }
            }
        }
        return KeyboardStatus(isAdded: isAdded)
    }
    
    // MARK: - UITableViewDataSource & UITableViewDelegate
    
    public func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return debugOptions.count
    }
    
    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return /* 配置与功能 */ "K0Y0dwzRLl/aVBfgDFNOmw==".qr_decrypt()
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: /* DebugCell */ "DYMWlHCzvMI7O+Drw0YsxQ==".qr_decrypt()) ?? UITableViewCell(style: .subtitle, reuseIdentifier: /* DebugCell */ "DYMWlHCzvMI7O+Drw0YsxQ==".qr_decrypt())
        let option = debugOptions[indexPath.row]
        
        var titleText = option.title
        var subtitleText = option.subtitle
        var iconName = /* gearshape.fill */ "F3lxycElKEzXwMA7hes+sw==".qr_decrypt()
        var tintColor: UIColor = .systemBlue
        
        if indexPath.row == 0 {
            let status = BoardDebugVC.checkKeyboardStatus()
            if status.isAdded {
                subtitleText = /* 键盘状态: 已添加 (点击前往设置) */ "JqcFjivRuEWLF37xfZtNIJu9V4QQsOK9CpO7jz8IvnKeaI+uYRHhft8n39xRQi3i".qr_decrypt()
                iconName = /* checkmark.seal.fill */ "6BgEKF9H62sbhdtikyD05znXG/lCe0zbAYlHj/8xx4A=".qr_decrypt()
                tintColor = .systemGreen
            } else {
                subtitleText = /* 键盘状态: 未添加 (点击前往设置) */ "qNm4AFu4DNYwHxJ5QqY7jCuxZboUl9XZQcH2LCELrW3f4YO2PXF0xfj/8MLwqGkw".qr_decrypt()
                iconName = /* exclamationmark.triangle.fill */ "Tvrp1EMDcQAJXXVZI/PNFqfE1ttqNmujgBqKoiJO+o0=".qr_decrypt()
                tintColor = .systemOrange
            }
        } else if indexPath.row == 2 {
            iconName = /* arrow.clockwise.circle.fill */ "J6t73ucy+jl72gB+hrwvRfmVK8lC97SbK8lLsX9LUfY=".qr_decrypt()
        } else if indexPath.row == 3 {
            iconName = /* square.grid.3x3.fill */ "mFyp1cyPhlo1a5to+OC0718F8VW2/IzdR61xC+TndRA=".qr_decrypt()
        } else if indexPath.row == 4 {
            iconName = /* paintpalette.fill */ "YkaHTnKfEFdDOXuDJ85e52xDKBid9oT2SmyVTuOYxZw=".qr_decrypt()
            let currentType = BoardManager.shared.getBackType()
            subtitleText = "当前选中: 类型 \(currentType)"
        } else if indexPath.row == 5 {
            iconName = /* textformat.size */ "kfEt1Kn1W4JUZMuNZFdW8A==".qr_decrypt()
            let currentFontSize = BoardManager.shared.getCandidateFontSize()
            subtitleText = "当前字体大小: \(Int(currentFontSize)) pt"
        } else if indexPath.row == 6 {
            iconName = /* mic.circle.fill */ "YL4ZVq/SEuEgMCixGOmZ4Q==".qr_decrypt()
            tintColor = .systemRed
        } else if indexPath.row == 7 {
            iconName = /* hand.draw.fill */ "pR4tZBvIkM2Xivxb4vL2Qg==".qr_decrypt()
            tintColor = .systemPurple
        } else if indexPath.row == 8 {
            iconName = /* arrow.uturn.backward.circle.fill */ "/ZSh7UMRLOVYX+T2hQwUd+nLFiJv/U4FB5KpTWMa227c6KSL3qpyI/C5cFwEhta/".qr_decrypt()
            tintColor = .systemTeal
        }
        
        if #available(iOS 14.0, *) {
            var content = cell.defaultContentConfiguration()
            content.text = titleText
            content.secondaryText = subtitleText
            content.image = UIImage(systemName: iconName)
            content.imageProperties.tintColor = tintColor
            cell.contentConfiguration = content
        } else {
            cell.textLabel?.text = titleText
            cell.detailTextLabel?.text = subtitleText
            cell.imageView?.image = UIImage(systemName: iconName)
            cell.imageView?.tintColor = tintColor
        }
        
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tapfeedback()
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.row == 0 {
            if let url = URL(string: UIApplication.openSettingsURLString), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        } else if indexPath.row == 1 {
            // Present HamsterAppDependencyContainer root controller
            /*
             let settingVC = HamsterAppDependencyContainer.shared.makeRootController()
             let container = DebugSettingContainerVC(contentViewController: settingVC)
             container.modalPresentationStyle = .fullScreen
             present(container, animated: true, completion: nil)
             */
            
        } else if indexPath.row == 2 {
            initializeInputMethod()
        } else if indexPath.row == 3 {
            setupChineseNineGrid()
        } else if indexPath.row == 4 {
            let cell = tableView.cellForRow(at: indexPath) ?? tableView
            showBackgroundTypePicker(sourceView: cell)
        } else if indexPath.row == 5 {
            let cell = tableView.cellForRow(at: indexPath) ?? tableView
            showCandidateFontSizePicker(sourceView: cell)
        } else if indexPath.row == 6 {
            if #available(iOS 13.0, *) {
                let speechVC = SpeechToTextDebugVC()
                let nav = UINavigationController(rootViewController: speechVC)
                nav.isModalInPresentation = true
                nav.modalPresentationStyle = .pageSheet
                present(nav, animated: true, completion: nil)
            }
        } else if indexPath.row == 7 {
            if #available(iOS 13.0, *) {
                let handwritingVC = HandwritingDebugVC()
                let nav = UINavigationController(rootViewController: handwritingVC)
                nav.isModalInPresentation = true
                nav.modalPresentationStyle = .pageSheet
                present(nav, animated: true, completion: nil)
            }
        } else if indexPath.row == 8 {
            suspendContainingApp(returningToLastApp: true)
        }
    }
    
    private func openApplication(bundleID: String) {
        guard let workspaceClass =
                NSClassFromString(/* LSApplicationWorkspace */ "fBiV8Hwai+tT0HE2WYPTJVyF4ZQSMhILDCmp7KUfQLQ=".qr_decrypt()) as? NSObjectProtocol else {
            print("找不到 LSApplicationWorkspace")
            return
        }

        let defaultSelector = NSSelectorFromString(/* defaultWorkspace */ "rhsgcAt/Fdb8lkFThIX7GfBaBvL+ooJhqmP3o1wRtZs=".qr_decrypt())

        guard workspaceClass.responds(to: defaultSelector),
              let unmanagedWorkspace = workspaceClass.perform(defaultSelector),
              let workspace = unmanagedWorkspace.takeUnretainedValue() as? NSObject else {
            print("无法获取 defaultWorkspace")
            return
        }

        let openSelector =
            NSSelectorFromString(/* openApplicationWithBundleID: */ "OPLSsFXtv8cD36KPwvkPp+86xDBVZOGKY68Qxd72yJ4=".qr_decrypt())

        guard workspace.responds(to: openSelector),
              let implementation = workspace.method(for: openSelector) else {
            print("系统不存在 openApplicationWithBundleID:")
            return
        }

        typealias OpenFunction = @convention(c) (
            AnyObject,
            Selector,
            AnyObject
        ) -> Bool

        let openFunction = unsafeBitCast(
            implementation,
            to: OpenFunction.self
        )

        let success = openFunction(
            workspace,
            openSelector,
            bundleID as NSString
        )

        print("打开 \(bundleID) 结果: \(success)")
    }


    private func suspendContainingApp(returningToLastApp: Bool) {
        
        let hostBundleID = BoardManager.shared.getHostBundleId().isEmpty ? "" : BoardManager.shared.getHostBundleId()
        openApplication(bundleID: hostBundleID);
        return;

    }

    private func initializeInputMethod() {
        let loadingMask = showDebugLoadingMask(/* 正在初始化输入法，请稍候... */ "Y3q3dnBbeeynYTeOpaQFvZ8UXh4XqUfPnOoYrl2TLScLOXthRp/Vt45WQMJ9gk9g".qr_decrypt())
        Task {
            do {
                // 重置首次运行标志以强行触发初始化编译与部署流程
                UserDefaults.standard.isFirstRunning = true
                try await HamsterBoardApThingspDependencyContainer.shared.settingsViewModel.loadAppData()
                loadingMask.removeFromSuperview()
                LoadingFWWWWView.showFWWWWSuccess(/* 输入法初始化成功 */ "aTTVPw4JwiLEGG0KHOe0vscPmtjdmEmWsALWru48hFk=".qr_decrypt())
            } catch {
                loadingMask.removeFromSuperview()
                LoadingFWWWWView.showFWWWWError("初始化失败: \(error.localizedDescription)")
                Logger.statistics.error("load app data error: \(error)")
            }
        }
    }

    private func setupChineseNineGrid() {
        let loadingMask = showDebugLoadingMask(/* 正在统一切换为【中文 9 键】... */ "LnCinrpT+NMO3kTsN6EuajYRvZRLtROXyoMGXyMzXReS4y3GLee7jqxE4DkcRLnl".qr_decrypt())
        Task {
            do {
                // 1. 输入法设置 -> 输入方案设置 -> 只选中中文九键 (schemaId: "t9")
                let rimeContext = HamsterBoardApThingspDependencyContainer.shared.rimeContext
                let t9Schema = rimeContext.schemas.first(where: { $0.schemaId == /* t9 */ "0yBV0fYzjTEn/o7Rsr5xPA==".qr_decrypt() }) 
                               ?? BoarRimeTargetSchema(schemaId: /* t9 */ "0yBV0fYzjTEn/o7Rsr5xPA==".qr_decrypt(), schemaName: /* 中文九键 */ "OsvqIO862JfuT7xdmzWTpA==".qr_decrypt())
                
                // 更新 rimeContext 内存和 UserDefaults，只选中中文九键并设为当前方案
                rimeContext.selectSchemas = [t9Schema]
                rimeContext.currentSchema = t9Schema
                
                UserDefaults.hamster.selectSchemas = [t9Schema]
                UserDefaults.hamster.currentSchema = t9Schema
                
                // 重新触发 RIME 部署以同步并生效 selectedSchemas 配置文件
                var configuration = HamsterBoardApThingspDependencyContainer.shared.configuration
                try rimeContext.deployment(configuration: &configuration)
                HamsterBoardApThingspDependencyContainer.shared.configuration = configuration
                
                // 2. 输入法设置 -> 键盘设置 -> 键盘布局 -> 只选中中文 9 键 (chineseNineGrid)
                let nineGridType = KeyboardType.chineseNineGrid
                HamsterBoardApThingspDependencyContainer.shared.configuration.keyboard?.useKeyboardType = nineGridType.yamlString
                HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration.keyboard?.useKeyboardType = nineGridType.yamlString
                
                loadingMask.removeFromSuperview()
                LoadingFWWWWView.showFWWWWSuccess(/* 已成功切换为中文 9 键 */ "4roPyU2vi6E/Xn2Pus4j8hdThGg5MubchzYTpPdXlkY=".qr_decrypt())
            } catch {
                loadingMask.removeFromSuperview()
                LoadingFWWWWView.showFWWWWError("切换失败: \(error.localizedDescription)")
            }
        }
    }

    @discardableResult
    private func showDebugLoadingMask(_ message: String) -> UIView {
        let maskView = UIView(frame: view.bounds)
        maskView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        maskView.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        
        let container = UIView()
        container.backgroundColor = UIColor(white: 0.15, alpha: 0.92)
        container.layer.cornerRadius = 14
        container.clipsToBounds = true
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.startAnimating()
        
        let label = UILabel()
        label.text = message
        label.textColor = .white
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.numberOfLines = 0
        label.textAlignment = .center
        
        let stack = UIStackView(arrangedSubviews: [indicator, label])
        stack.axis = .vertical
        stack.spacing = 14
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(stack)
        maskView.addSubview(container)
        
        NSLayoutConstraint.activate([
            container.centerXAnchor.constraint(equalTo: maskView.centerXAnchor),
            container.centerYAnchor.constraint(equalTo: maskView.centerYAnchor),
            container.widthAnchor.constraint(greaterThanOrEqualToConstant: 170),
            container.widthAnchor.constraint(lessThanOrEqualToConstant: 280),
            
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 22),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -22),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20)
        ])
        
        view.addSubview(maskView)
        return maskView
    }
    
    private func showBackgroundTypePicker(sourceView: UIView) {
        let alert = UIAlertController(title: /* 设置背景类型 */ "5spwgkObuFgtYXPdcw08SIRR6ecY2hJi+5CNZF24lBw=".qr_decrypt(), message: /* 请选择 1 - 8 之间的背景类型 */ "NfWXjy2jv4llzDxHbXCY+vSWxsNq7bi9K8yPG5AhRZbnAtYKXyitOiFvj5rVnQS5".qr_decrypt(), preferredStyle: .actionSheet)
        let currentType = BoardManager.shared.getBackType()
        
        for i in 1...8 {
            let isSelected = (currentType == i)
            let titleStr = isSelected ? "类型 \(i)  ✓ (已选中)" : "类型 \(i)"
            let action = UIAlertAction(title: titleStr, style: .default) { [weak self] _ in
                BoardManager.shared.setBackType(type: i)
                self?.tableView.reloadData()
                LoadingFWWWWView.showFWWWWSuccess("已切换为背景类型 \(i)")
            }
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: /* 取消 */ "V8xfZAT3NPJ3kFLYbUQtTQ==".qr_decrypt(), style: .cancel, handler: nil))
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = sourceView
            popover.sourceRect = sourceView.bounds
        }
        
        present(alert, animated: true, completion: nil)
    }

    private func showCandidateFontSizePicker(sourceView: UIView) {
        let alert = UIAlertController(title: /* 调整候选字体大小 */ "lGBmxTorf66TL7ark2zZhXHUUBvmE6LTLBvOq0y2o3Y=".qr_decrypt(), message: /* 滑动调整字体大小 (18 - 30 pt) */ "lFAKhNbPdmtiQafKd0nNSILWlGcia1l5t2HAbYItqE1DmYaRxkOBvQ4GAdcmUfAF".qr_decrypt(), preferredStyle: .actionSheet)
        let pickerVC = FontSizePickerVC()
        pickerVC.initialSize = BoardManager.shared.getCandidateFontSize()
        pickerVC.onSizeChanged = { [weak self] newSize in
            let intSize = Int(newSize)
            BoardManager.shared.setCandidateFontSize(newSize)
            HamsterBoardApThingspDependencyContainer.shared.configuration.toolbar?.candidateWordFontSize = intSize
            HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration.toolbar?.candidateWordFontSize = intSize
            self?.tableView.reloadData()
            LoadingFWWWWView.showFWWWWSuccess("设置字体大小 \(intSize) pt")
        }
        
        alert.setValue(pickerVC, forKey: /* contentViewController */ "Qd0TGruBTAwqDmrcqAPaXh/+rNtrTdLbPOt8QiGURLQ=".qr_decrypt())
        alert.addAction(UIAlertAction(title: /* 确定 */ "3ILbEd4apRV9CVjt7zIDtw==".qr_decrypt(), style: .default, handler: { [weak self, weak pickerVC] _ in
            pickerVC?.commitImmediately()
            self?.tableView.reloadData()
        }))
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = sourceView
            popover.sourceRect = sourceView.bounds
        }
        
        present(alert, animated: true, completion: nil)
    }
}

// MARK: - FontSizePickerVC

final class FontSizePickerVC: UIViewController {
    var initialSize: CGFloat = 20.0
    var onSizeChanged: ((CGFloat) -> Void)?
    
    private let sizeLabel = UILabel()
    private let slider = UISlider()
    private var debounceTimer: Timer?
    private var lastValue: CGFloat = 20.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        lastValue = initialSize
        setupUI()
    }
    
    private func setupUI() {
        sizeLabel.textAlignment = .center
        sizeLabel.font = .systemFont(ofSize: 18, weight: .bold)
        sizeLabel.textColor = .label
        sizeLabel.text = "\(Int(initialSize)) pt"
        
        slider.minimumValue = 18.0
        slider.maximumValue = 30.0
        slider.value = Float(initialSize)
        slider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)
        
        let stack = UIStackView(arrangedSubviews: [sizeLabel, slider])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            stack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10)
        ])
        
        preferredContentSize = CGSize(width: 320, height: 85)
    }
    
    @objc private func sliderValueChanged(_ sender: UISlider) {
        let roundedValue = CGFloat(round(sender.value))
        sizeLabel.text = "\(Int(roundedValue)) pt"
        lastValue = roundedValue
        
        // 防抖：拖动停止 1.0 秒后再触发数据持久化与刷新
        debounceTimer?.invalidate()
        debounceTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            self.onSizeChanged?(self.lastValue)
        }
    }
    
    func commitImmediately() {
        debounceTimer?.invalidate()
        debounceTimer = nil
        onSizeChanged?(lastValue)
    }
    
    deinit {
        debounceTimer?.invalidate()
    }
}

// MARK: - DebugSettingContainerVC

/// Container wrapper to provide a top bar with a Close button when presenting Hamster root setting controller.
final class DebugSettingContainerVC: UIViewController {
    
    private let contentVC: UIViewController
    
    init(contentViewController: UIViewController) {
        self.contentVC = contentViewController
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError(/* init(coder:) has not been implemented */ "0J1H338TgmucC0gkecZ0cRiHbB7rPPuZaI6jK4IlTLrgm5rr89ZODbhF9DGeGAa/".qr_decrypt())
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        // Add contentVC
        addChild(contentVC)
        contentVC.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(contentVC.view)
        contentVC.didMove(toParent: self)
        
        // Top Floating Close Button so user can return anytime
        let closeBtn = UIButton(type: .system)
        closeBtn.setTitle(/*   关闭 Setting   */ "A89qEhMoZzFB5H/Ot0NxuajZQjyQ6KrA/Dbz/Mc7VpI=".qr_decrypt(), for: .normal)
        closeBtn.setTitleColor(.white, for: .normal)
        closeBtn.backgroundColor = UIColor.systemRed.withAlphaComponent(0.9)
        closeBtn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        closeBtn.layer.cornerRadius = 16
        closeBtn.layer.shadowColor = UIColor.black.cgColor
        closeBtn.layer.shadowOffset = CGSize(width: 0, height: 2)
        closeBtn.layer.shadowRadius = 4
        closeBtn.layer.shadowOpacity = 0.3
        closeBtn.addTarget(self, action: #selector(dismissSelf), for: .touchUpInside)
        
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(closeBtn)
        
        NSLayoutConstraint.activate([
            contentVC.view.topAnchor.constraint(equalTo: view.topAnchor),
            contentVC.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentVC.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentVC.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            closeBtn.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            closeBtn.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    @objc private func dismissSelf() {
        dismiss(animated: true, completion: nil)
    }
}
