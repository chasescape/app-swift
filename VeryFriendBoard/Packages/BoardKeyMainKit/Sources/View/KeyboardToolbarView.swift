//
//  KeyboardToolbarView.swift
//
//
//  Created by morse on 2023/8/19.
//

import Combine
import BoardNetWork
import BoardCoreKit
import BoardUIKit
import UIKit
import SnapKit
import AVFoundation

/**
 键盘工具栏
 
 用于显示：
 1. 候选文字，包含横向部分文字显示及下拉显示全部文字
 2. 常用功能视图
 */
class KeyboardToolbarView: BoardNibOpenedLessView, AVSpeechSynthesizerDelegate {
    private struct RecordingLanguageOption {
        let title: String
        let localeId: String
    }

    private let appearance: KeyboardAppearance
    private let actionHandler: KeyboardActionHandler
    private let keyboardContext: KeyboardContext
    private var rimeContext: RimeContext
    private var style: CandidateBarStyle
    private var userInterfaceStyle: UIUserInterfaceStyle
    private var oldBounds: CGRect = .zero
    private var subscriptions = Set<AnyCancellable>()
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var activeSpeechUtterance: AVSpeechUtterance?
    private weak var recordingLanguageButton: UIButton?
    private weak var rightButtonsStackView: UIStackView?
    private weak var speakButton: UIButton?
    
    /// 常用功能项: 好用键盘App
    lazy var iconButton: UIButton = {
        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage(systemName: /* r.circle */ "3Qba2NJFXgru9T8OCJaMxQ==".qr_decrypt()), for: .normal)
        button.setPreferredSymbolConfiguration(.init(font: .systemFont(ofSize: 18), scale: .default), forImageIn: .normal)
        button.tintColor = style.toolbarButtonFrontColor
        button.backgroundColor = style.toolbarButtonBackgroundColor
        button.addTarget(self, action: #selector(openHamsterAppTouchDownAction), for: .touchDown)
        button.addTarget(self, action: #selector(openHamsterAppTouchUpAction), for: .touchUpInside)
        button.addTarget(self, action: #selector(touchCancel), for: .touchCancel)
        button.addTarget(self, action: #selector(touchCancel), for: .touchUpOutside)
        
        return button
    }()
    
    /// 解散键盘 Button
    lazy var dismissKeyboardButton: UIButton = {
        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage(systemName: /* chevron.down.circle */ "+GDk0vUoDV4zQj7RUAKygiPmI3/osMnLrAmSdCIZevM=".qr_decrypt()), for: .normal)
        button.setPreferredSymbolConfiguration(.init(font: .systemFont(ofSize: 18), scale: .default), forImageIn: .normal)
        button.tintColor = style.toolbarButtonFrontColor
        button.backgroundColor = style.toolbarButtonBackgroundColor
        button.addTarget(self, action: #selector(dismissKeyboardTouchDownAction), for: .touchDown)
        button.addTarget(self, action: #selector(dismissKeyboardTouchUpAction), for: .touchUpInside)
        button.addTarget(self, action: #selector(touchCancel), for: .touchCancel)
        button.addTarget(self, action: #selector(touchCancel), for: .touchUpOutside)
        return button
    }()
    
    // TODO: 常用功能栏
    lazy var commonFunctionBar: UIView = {
        let view = UIView(frame: .zero)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    /// 候选文字视图
    lazy var candidateBarView: CandidateBarView = {
        let view = CandidateBarView(
            style: style,
            actionHandler: actionHandler,
            keyboardContext: keyboardContext,
            rimeContext: rimeContext
        )
        return view
    }()
    
    /// 中文九键专属设置栏
    lazy var nineGridSettingsBar: UIView = {
        let bar = UIView(frame: .zero)
        bar.translatesAutoresizingMaskIntoConstraints = false
        bar.isHidden = true
        
        // 1. 左侧 Hamster 品牌圆形渐变 Logo 容器
        let logoContainer = UIImageView()
//        logoContainer.layer.cornerRadius = 18
//        logoContainer.layer.masksToBounds = true
        
        logoContainer.image = UIImage(named: /* robo */ "4q6mqK8JAP3rLdIEyi+jwA==".qr_decrypt(), in: .hamsterKeyboard, compatibleWith: nil)
        
        

        
        bar.addSubview(logoContainer)
        logoContainer.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(36)
        }
        
        // 点击 logo 切换至录音快捷面板
        logoContainer.isUserInteractionEnabled = true
        let logoTap = BlockTapGesture { [weak self] in
            guard let self = self else { return }
            if !self.keyboardContext.hasFullAccess {
                self.showPermissionTip("请在系统设置 -> 键盘中开启「允许完全访问」权限以使用语音功能")
                return
            }
            SpeechToTextAppBridge.shared.sendStopToMainApp()
            self.keyboardContext.setKeyboardType(.custom(named: /* audioRecording */ "ZLlWtcxsizSucSGOVgtEnA==".qr_decrypt()))
        }
        logoContainer.addGestureRecognizer(logoTap)
        
        // 2. 右侧按钮组
        let buttonConfigs: [(String, KeyboardAction)] = [
            (/* keyboard */ "rbabe9j+6+SgSHuHrIUGYA==".qr_decrypt(), .keyboardType(.custom(named: /* keyboardSelection */ "3yEGxWAJ/Qa9meaHCvipSD0JIlBxsQxkmTxKczVntKM=".qr_decrypt()))),
            (/* speaker.wave.2 */ "PMe4UaRXGWc//iXNgjITNw==".qr_decrypt(), .custom(named: /* toggleSound */ "iNhcYHPMvbXUary8nG947A==".qr_decrypt())),
            (/* ellipsis.bubble */ "4SWUNGb1+0viP1rbE0Ig5Q==".qr_decrypt(), .custom(named: /* toggleMessagePanel */ "WZkd/JCSNQTTlVUZM82O6OfIL6Z9t8jCK7wKHrDrCz8=".qr_decrypt()))
        ]
        
        var buttons: [UIButton] = []
        for (iconName, action) in buttonConfigs {
            let button = UIButton(type: .custom)
            button.layer.cornerRadius = 18
            
            // 阴影与基础样式
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOffset = CGSize(width: 0, height: 1)
            button.layer.shadowRadius = 1.5
            button.layer.shadowOpacity = 0.12
            
            let config = UIImage.SymbolConfiguration(font: .systemFont(ofSize: 16, weight: .medium))
            button.setImage(UIImage(systemName: iconName, withConfiguration: config), for: .normal)
            
            button.keyboardAction = action
            button.addTarget(self, action: #selector(clickButton(button:)), for: .touchUpInside)
            
            if case .custom(let name) = action, name == "toggleSound" {
                self.speakButton = button
            }
            
            buttons.append(button)
        }
        
        let stackView = UIStackView(arrangedSubviews: buttons)
        stackView.axis = .horizontal
        stackView.spacing = 12
        stackView.distribution = .fillEqually
        self.rightButtonsStackView = stackView
        
        bar.addSubview(stackView)
        
        let isBroadcastEnabled = BoardManager.shared.isInputBroadcastEnabled()
        speakButton?.isHidden = !isBroadcastEnabled
        let visibleCount = buttons.filter { !$0.isHidden }.count
        
        stackView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.height.equalTo(36)
            make.width.equalTo(CGFloat(visibleCount * 36 + max(0, visibleCount - 1) * 12))
        }
        
        return bar
    }()

    /// 根据 BoardManager 中「输入播报」配置只控制朗读按钮的显示/隐藏与布局收缩
    func updateSpeakButtonVisibility() {
        guard let speakButton = speakButton, let stackView = rightButtonsStackView else { return }
        let isEnabled = BoardManager.shared.isInputBroadcastEnabled()
        speakButton.isHidden = !isEnabled
        
        let visibleCount = stackView.arrangedSubviews.filter { !$0.isHidden }.count
        stackView.snp.updateConstraints { make in
            make.width.equalTo(CGFloat(visibleCount * 36 + max(0, visibleCount - 1) * 12))
        }
    }
    @objc func clickButton(button: UIButton) {
        print("clickButton: \(String(describing: button.keyboardAction))")
        if let action = button.keyboardAction {
            // 实现缩放的视觉动效
            UIView.animate(withDuration: 0.1, animations: {
                button.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    button.transform = .identity
                }
            }
            
            // 拦截系统录音请求 (dictation)
            if action == .dictation {
      
                var responder: UIResponder? = self
                while let nextResponder = responder?.next {
                    if let controller = nextResponder as? UIInputViewController {
                        let selector = sel_registerName(/* dictationButtonTapped: */ "yso1wETdviNuiNZNI37VreghbeH3eld5sxupa2AdeZg=".qr_decrypt())
                        if controller.responds(to: selector) {
                            controller.perform(selector, with: nil as AnyObject?)
                            return
                        }
                    }
                    responder = nextResponder
                }
            }
            
            // 拦截朗读请求 (toggleSound)
            if case .custom(let name) = action, name == "toggleSound" {
                if !keyboardContext.hasFullAccess {
                    showPermissionTip("请在系统设置 -> 键盘中开启「允许完全访问」权限以使用朗读功能")
                    return
                }
                self.speakInputBoxText()
                return
            }
            
            // 拦截消息面板展开请求 (toggleMessagePanel)
            if case .custom(let name) = action, name == "toggleMessagePanel" {
                
                if !keyboardContext.hasFullAccess {
                    showPermissionTip("请在系统设置 -> 键盘中开启「允许完全访问」权限以使用消息功能")
                    return
                }
                self.toggleMessagePanel(show: true)
                return
            }
            
            // 执行真实的 RIME/KeyboardKit 输入动作
            self.actionHandler.handle(.release, on: action)
        }
    }
    
    /// 弹出未开启完全访问权限提示
    private func showPermissionTip(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let toastView = UIView()
            toastView.backgroundColor = UIColor(white: 0.15, alpha: 0.92)
            toastView.layer.cornerRadius = 10
            toastView.clipsToBounds = true
            toastView.alpha = 0
            
            let label = UILabel()
            label.text = message
            label.textColor = .white
            label.font = .systemFont(ofSize: 13, weight: .medium)
            label.textAlignment = .center
            label.numberOfLines = 0
            
            toastView.addSubview(label)
            label.snp.makeConstraints { make in
                make.edges.equalToSuperview().inset(UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16))
            }
            
            let parentView: UIView = self.window ?? self.superview ?? self
            parentView.addSubview(toastView)
            toastView.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.centerY.equalToSuperview().offset(-10)
                make.width.lessThanOrEqualToSuperview().multipliedBy(0.88)
            }
            
            UIView.animate(withDuration: 0.2, animations: {
                toastView.alpha = 1.0
            }) { _ in
                UIView.animate(withDuration: 0.3, delay: 2.5, options: [], animations: {
                    toastView.alpha = 0.0
                }) { _ in
                    toastView.removeFromSuperview()
                }
            }
        }
    }
    
    /// 朗读当前输入框内文字/选中文本
    private func speakInputBoxText() {
        if activeSpeechUtterance != nil || speechSynthesizer.isSpeaking {
            activeSpeechUtterance = nil
            speechSynthesizer.stopSpeaking(at: .immediate)
            updateSpeakButtonAppearance()
            return
        }
        
        let selectedText = keyboardContext.textDocumentProxy.selectedText ?? ""
        let beforeText = keyboardContext.textDocumentProxy.documentContextBeforeInput ?? ""
        let afterText = keyboardContext.textDocumentProxy.documentContextAfterInput ?? ""
        
        var textToSpeak = selectedText
        if textToSpeak.isEmpty {
            textToSpeak = beforeText + afterText
        }
        
        textToSpeak = textToSpeak.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if textToSpeak.isEmpty {
            textToSpeak = /* 请输入文字后再试 */ "iMxY/dxowTZTjmHSmw6ExHxpueNpu0JHXWDHd/YSO98=".qr_decrypt()
        }
        
        let utterance = AVSpeechUtterance(string: textToSpeak)
        
        // 检测文字中是否包含中文字符，自动设置合适的声音语言
        let containsChinese = textToSpeak.range(of: /* \\p{Han} */ "Syqr4QAx11eAB3aZ9sw0Sw==".qr_decrypt(), options: .regularExpression) != nil
        utterance.voice = AVSpeechSynthesisVoice(language: containsChinese ? /* zh-CN */ "M/mNhJx95qfnwHvzC9mq1w==".qr_decrypt() : /* en-US */ "lQt4Zo8GYMIprpqsEsyF2Q==".qr_decrypt())
        utterance.rate = 0.5
        utterance.volume = 1.0
        
        // 激活音频会话以播放声音 (极其稳定)
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set audio session: \(error.localizedDescription)")
        }
        
        activeSpeechUtterance = utterance
        updateSpeakButtonAppearance()
        speechSynthesizer.speak(utterance)
    }

    private func updateSpeakButtonAppearance() {
        guard let button = speakButton else { return }
        let isSpeaking = activeSpeechUtterance != nil
        let config = UIImage.SymbolConfiguration(font: .systemFont(ofSize: 16, weight: .medium))
        button.setImage(UIImage(systemName: isSpeaking ? "stop.fill" : "speaker.wave.2", withConfiguration: config), for: .normal)
        button.isSelected = isSpeaking
        button.backgroundColor = isSpeaking ? UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1) : style.toolbarButtonBackgroundColor
        button.tintColor = isSpeaking ? .white : style.toolbarButtonFrontColor
        button.accessibilityLabel = isSpeaking ? "停止播报" : "朗读输入文字"
        button.accessibilityValue = isSpeaking ? "正在播报" : "未播报"
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        finishSpeech(utterance)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        finishSpeech(utterance)
    }

    private func finishSpeech(_ utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.activeSpeechUtterance === utterance else { return }
            self.activeSpeechUtterance = nil
            self.updateSpeakButtonAppearance()
        }
    }
    
    /// 键盘选择专属导航栏
    lazy var keyboardSelectionToolbar: UIView = {
        let bar = UIView(frame: .zero)
        bar.translatesAutoresizingMaskIntoConstraints = false
        bar.isHidden = true
        
        // 左侧返回按钮
        let backButton = UIButton(type: .custom)
        let config = UIImage.SymbolConfiguration(font: .systemFont(ofSize: 17, weight: .semibold))
        backButton.setImage(UIImage(systemName: /* chevron.left */ "ipVuMSM4A2g8pooRuQb5vg==".qr_decrypt(), withConfiguration: config), for: .normal)
        
        // 阴影与基础样式配置
        backButton.layer.cornerRadius = 18
        backButton.layer.shadowColor = UIColor.black.cgColor
        backButton.layer.shadowOffset = CGSize(width: 0, height: 1)
        backButton.layer.shadowRadius = 1.5
        backButton.layer.shadowOpacity = 0.12
        
        backButton.addAction(UIAction(handler: { [weak self] _ in
            UIView.animate(withDuration: 0.1, animations: {
                backButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    backButton.transform = .identity
                }
            }
            // Leaving the recording keyboard is an explicit cancellation. Do not rely on
            // RecordingView.deinit, because iOS also destroys that view during the app bounce.
            SpeechToTextAppBridge.shared.sendStopToMainApp()
            // 返回上个键盘类型
            if let previous = self?.keyboardContext.returnKeyboardType() {
                self?.keyboardContext.setKeyboardType(previous)
            }
        }), for: .touchUpInside)
        
        
        
        bar.addSubview(backButton)
        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(36)
        }
        
        // 中间标题
        let titleLabel = UILabel()
        titleLabel.text = /* 键盘 */ "xTE07gKgdMqkFnDpqIohlw==".qr_decrypt()
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = .darkGray
        titleLabel.textAlignment = .center
        bar.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        return bar
    }()
    
    /// 消息选择专属导航栏
    lazy var messageSelectionToolbar: UIView = {
        let bar = UIView(frame: .zero)
        bar.translatesAutoresizingMaskIntoConstraints = false
        bar.isHidden = true
        
        // 左侧返回按钮
        let backButton = UIButton(type: .custom)
        let config = UIImage.SymbolConfiguration(font: .systemFont(ofSize: 17, weight: .semibold))
        backButton.setImage(UIImage(systemName: /* chevron.left */ "ipVuMSM4A2g8pooRuQb5vg==".qr_decrypt(), withConfiguration: config), for: .normal)
        
        backButton.layer.cornerRadius = 18
        backButton.backgroundColor = .white
        backButton.tintColor = .darkGray
        backButton.layer.shadowColor = UIColor.black.cgColor
        backButton.layer.shadowOffset = CGSize(width: 0, height: 1)
        backButton.layer.shadowRadius = 1.5
        backButton.layer.shadowOpacity = 0.12
        
        backButton.addAction(UIAction(handler: { [weak self] _ in
            UIView.animate(withDuration: 0.1, animations: {
                backButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    backButton.transform = .identity
                }
            }
            // 关闭 Message 面板，恢复普通 Toolbar
            self?.toggleMessagePanel(show: false)
        }), for: .touchUpInside)
        
        bar.addSubview(backButton)
        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(36)
        }
        
        // 中间/右侧的“智能回复”与“替我表达”选项卡
        let segmentedContainer = UIView()
        segmentedContainer.backgroundColor = .white
        segmentedContainer.layer.cornerRadius = 18
        segmentedContainer.layer.shadowColor = UIColor.black.cgColor
        segmentedContainer.layer.shadowOffset = CGSize(width: 0, height: 1)
        segmentedContainer.layer.shadowRadius = 1.5
        segmentedContainer.layer.shadowOpacity = 0.12
        
        let smartReplyBtn = UIButton(type: .custom)
        smartReplyBtn.setTitle(/* 智能回复 */ "m/eSIU9Lwal/Y83pv7LT6A==".qr_decrypt(), for: .normal)
        smartReplyBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        smartReplyBtn.layer.cornerRadius = 15
        
        let expressForMeBtn = UIButton(type: .custom)
        expressForMeBtn.setTitle(/* 替我表达 */ "2HZbya5uDqmHg9eJ6nCS1A==".qr_decrypt(), for: .normal)
        expressForMeBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        expressForMeBtn.layer.cornerRadius = 15
        
        // 设置选中状态 (默认 智能回复 选中)
        let isDark = self.keyboardContext.colorScheme == .dark
        let activeBg: UIColor = UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1)
        let inactiveTextColor = isDark ? UIColor(white: 0.7, alpha: 1.0) : UIColor(white: 0.35, alpha: 1.0)
        
        smartReplyBtn.backgroundColor = activeBg
        smartReplyBtn.setTitleColor(.white, for: .normal)
        
        expressForMeBtn.backgroundColor = .clear
        expressForMeBtn.setTitleColor(inactiveTextColor, for: .normal)
        
        smartReplyBtn.addAction(UIAction(handler: { [weak self, weak smartReplyBtn, weak expressForMeBtn] _ in
            smartReplyBtn?.backgroundColor = activeBg
            smartReplyBtn?.setTitleColor(.white, for: .normal)
            smartReplyBtn?.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
            
            expressForMeBtn?.backgroundColor = .clear
            expressForMeBtn?.setTitleColor(inactiveTextColor, for: .normal)
            expressForMeBtn?.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
            
            NotificationCenter.default.post(name: NSNotification.Name(/* MessageViewModeChanged */ "Rp+zGeuL43Oe52BVEzMtdn0Yp8dKM//ToiM7/WPZ22s=".qr_decrypt()), object: /* smartReply */ "G9SLAqjFEtHZd9D+iAnfnA==".qr_decrypt())
        }), for: .touchUpInside)
        
        expressForMeBtn.addAction(UIAction(handler: { [weak self, weak smartReplyBtn, weak expressForMeBtn] _ in
            expressForMeBtn?.backgroundColor = activeBg
            expressForMeBtn?.setTitleColor(.white, for: .normal)
            expressForMeBtn?.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
            
            smartReplyBtn?.backgroundColor = .clear
            smartReplyBtn?.setTitleColor(inactiveTextColor, for: .normal)
            smartReplyBtn?.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
            
            NotificationCenter.default.post(name: NSNotification.Name(/* MessageViewModeChanged */ "Rp+zGeuL43Oe52BVEzMtdn0Yp8dKM//ToiM7/WPZ22s=".qr_decrypt()), object: /* expressForMe */ "RjYIcW2hINPYN5Zqm9GyZg==".qr_decrypt())
            
            // 点击 expressForMeBtn 替我表达 按钮时调用 BoardNetWork 网络请求接口
            DrIdiotlightMullet().deflateOutfaceInterlocutor(
                PressphotographerKetembillatree.messageTc,
                putinNumerateParenchyma: .post,
                shackAwakenCulvert: nil
            ) { response in
                print("[expressForMeBtn] BoardNetWork 请求 preposeFillOmnidirectionalradiorange 成功: \(response)")
            } blockJawboneMorphology: { code, msg in
                print("[expressForMeBtn] BoardNetWork 请求 preposeFillOmnidirectionalradiorange 失败: code=\(String(describing: code)), msg=\(msg)")
            }
        }), for: .touchUpInside)
        
        segmentedContainer.addSubview(smartReplyBtn)
        segmentedContainer.addSubview(expressForMeBtn)
        
        smartReplyBtn.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(3)
            make.top.equalToSuperview().offset(3)
            make.bottom.equalToSuperview().offset(-3)
            make.width.equalTo(88)
        }
        
        expressForMeBtn.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-3)
            make.top.equalToSuperview().offset(3)
            make.bottom.equalToSuperview().offset(-3)
            make.width.equalTo(88)
            make.leading.equalTo(smartReplyBtn.snp.trailing).offset(2)
        }
        
        bar.addSubview(segmentedContainer)
        segmentedContainer.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview()
            make.height.equalTo(36)
        }
        
        return bar
    }()
    
    /// 录音选择专属导航栏
    lazy var recordingToolbar: UIView = {
        let bar = HitTestExpandedView(frame: .zero)
        bar.translatesAutoresizingMaskIntoConstraints = false
        bar.isHidden = true
        
        // 左侧返回按钮
        let backButton = UIButton(type: .custom)
        let config = UIImage.SymbolConfiguration(font: .systemFont(ofSize: 17, weight: .semibold))
        backButton.setImage(UIImage(systemName: /* chevron.left */ "ipVuMSM4A2g8pooRuQb5vg==".qr_decrypt(), withConfiguration: config), for: .normal)
        
        backButton.layer.cornerRadius = 18
        backButton.layer.shadowColor = UIColor.black.cgColor
        backButton.layer.shadowOffset = CGSize(width: 0, height: 1)
        backButton.layer.shadowRadius = 1.5
        backButton.layer.shadowOpacity = 0.12
        
        backButton.addAction(UIAction(handler: { [weak self] _ in
            UIView.animate(withDuration: 0.1, animations: {
                backButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    backButton.transform = .identity
                }
            }
            // 返回上个键盘类型
            if let previous = self?.keyboardContext.returnKeyboardType() {
                self?.keyboardContext.setKeyboardType(previous)
            }
        }), for: .touchUpInside)
        
        bar.addSubview(backButton)
        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(36)
        }
        
        // 右侧语言下拉选项卡按钮
        let isDark = self.keyboardContext.colorScheme == .dark
        let langButton = UIButton(type: .custom)
        // langButton.setTitle(/* 普通话 ▾ */ "REEQ4KFjqDS0k+JSjHWzfg==".qr_decrypt(), for: .normal)
        langButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        langButton.setTitleColor(isDark ? .white : .darkGray, for: .normal)
        langButton.backgroundColor = isDark ? UIColor(white: 0.28, alpha: 1.0) : UIColor(red: 240/255, green: 242/255, blue: 248/255, alpha: 1)
        langButton.layer.cornerRadius = 14
        self.recordingLanguageButton = langButton
        refreshRecordingLanguageButtonTitle()
        
        bar.addSubview(langButton)
        langButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.equalTo(80)
            make.height.equalTo(28)
        }
        
        // 下拉语言选择框容器 (Popover)
        let dropdownMenu = UIView()
        dropdownMenu.backgroundColor = isDark ? UIColor(white: 0.2, alpha: 1.0) : .white
        dropdownMenu.layer.cornerRadius = 8
        dropdownMenu.layer.borderColor = isDark ? UIColor(white: 0.3, alpha: 1.0).cgColor : UIColor(red: 220/255, green: 224/255, blue: 235/255, alpha: 1).cgColor
        dropdownMenu.layer.borderWidth = 1
        dropdownMenu.isHidden = true
        
        // 阴影
        dropdownMenu.layer.shadowColor = UIColor.black.cgColor
        dropdownMenu.layer.shadowOffset = CGSize(width: 0, height: 2)
        dropdownMenu.layer.shadowRadius = 4
        dropdownMenu.layer.shadowOpacity = 0.15
        
        let menuStack = UIStackView()
        menuStack.axis = .vertical
        menuStack.spacing = 0
        menuStack.alignment = .fill
        dropdownMenu.addSubview(menuStack)
        menuStack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(4)
        }
        
        func createMenuRow(option: RecordingLanguageOption) -> UIButton {
            let btn = UIButton(type: .system)
            btn.setTitle(option.title, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
            btn.setTitleColor(isDark ? .white : .darkGray, for: .normal)
            btn.contentHorizontalAlignment = .center
            
            btn.addAction(UIAction(handler: { [weak langButton, weak dropdownMenu] _ in
                langButton?.setTitle("\(option.title) ▾", for: .normal)
                dropdownMenu?.isHidden = true
                BoardManager.shared.setVoiceDefaultLanguageId(option.localeId)
                NotificationCenter.default.post(
                    name: NSNotification.Name("RecordingViewLanguageChangedNotification"),
                    object: option.localeId
                )
            }), for: .touchUpInside)
            
            btn.snp.makeConstraints { make in
                make.height.equalTo(30)
            }
            return btn
        }

        for option in recordingLanguageOptions {
            menuStack.addArrangedSubview(createMenuRow(option: option))
        }
        
        bar.addSubview(dropdownMenu)
        bar.dropdownMenu = dropdownMenu
        dropdownMenu.snp.makeConstraints { make in
            make.top.equalTo(langButton.snp.bottom).offset(4)
            make.trailing.equalTo(langButton.snp.trailing)
            make.width.equalTo(90)
            make.height.equalTo(128)
        }
        
        // 点击切换菜单显隐
        langButton.addAction(UIAction(handler: { [weak self, weak dropdownMenu] _ in
            if let menu = dropdownMenu {
                menu.isHidden = !menu.isHidden
                if !menu.isHidden, let self = self {
                    self.superview?.bringSubviewToFront(self)
                }
            }
        }), for: .touchUpInside)
        
        return bar
    }()

    private var recordingLanguageOptions: [RecordingLanguageOption] {
        [
            RecordingLanguageOption(title: /* 普通话 */ "1N8cg9zhTx0s6di18l82gQ==".qr_decrypt(), localeId: "zh-CN"),
            RecordingLanguageOption(title: /* 上海话 */ "Oh31Biilu0iKGQngSQ1YKg==".qr_decrypt(), localeId: "wuu-CN"),
            RecordingLanguageOption(title: /* 四川话 */ "DVhfUVeRKI7/7n4XTmT+ZQ==".qr_decrypt(), localeId: "zh-CN-sichuan"),
            RecordingLanguageOption(title: "粤语", localeId: "zh-HK")
        ]
    }

    private func recordingLanguageTitle(for localeId: String) -> String {
        recordingLanguageOptions.first(where: { $0.localeId == localeId })?.title
        ?? /* 普通话 */ "1N8cg9zhTx0s6di18l82gQ==".qr_decrypt()
    }

    private func refreshRecordingLanguageButtonTitle() {
        let selectedLanguageId = BoardManager.shared.getVoiceDefaultLanguageId()
        let selectedLanguageTitle = recordingLanguageTitle(for: selectedLanguageId)
        recordingLanguageButton?.setTitle("\(selectedLanguageTitle) ▾", for: .normal)
    }
    
    public func toggleMessagePanel(show: Bool) {
        keyboardContext.isMessagePanelVisible = show
        updateToolbarVisibility()
        
        NotificationCenter.default.post(
            name: NSNotification.Name(/* ToggleMessagePanelNotification */ "PF5EoWR3zZzRxy5NZfYprHU91diAHwX1QaHHFTuxabM=".qr_decrypt()),
            object: show
        )
    }
    
    init(appearance: KeyboardAppearance, actionHandler: KeyboardActionHandler, keyboardContext: KeyboardContext, rimeContext: RimeContext) {
        self.appearance = appearance
        self.actionHandler = actionHandler
        self.keyboardContext = keyboardContext
        self.rimeContext = rimeContext
        // KeyboardToolbarView 为 candidateBarStyle 样式根节点, 这里生成一次，减少计算次数
        self.style = appearance.candidateBarStyle
        self.userInterfaceStyle = keyboardContext.colorScheme
        
        super.init(frame: .zero)
        speechSynthesizer.delegate = self
        
        setupSubview()
        
        //【qgy】
        let kcView = UIView()
        kcView.backgroundColor = .clear
        kcView.isUserInteractionEnabled = false // 禁用交互，使触摸事件能穿透至下方的按钮
        addSubview(kcView)
        kcView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        
        combine()
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if !recordingToolbar.isHidden, let expandedView = recordingToolbar as? HitTestExpandedView, let menu = expandedView.dropdownMenu, !menu.isHidden {
            let menuPoint = convert(point, to: menu)
            if menu.point(inside: menuPoint, with: event) {
                return menu.hitTest(menuPoint, with: event)
            }
        }
        return super.hitTest(point, with: event)
    }

    func setupSubview() {
        constructViewHierarchy()
        activateViewConstraints()
        setupAppearance()
        updateToolbarVisibility()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        if userInterfaceStyle != keyboardContext.colorScheme {
            userInterfaceStyle = keyboardContext.colorScheme
            setupAppearance()
            candidateBarView.setStyle(self.style)
        }
    }
    
    override func constructViewHierarchy() {
        addSubview(commonFunctionBar)
        if keyboardContext.displayAppIconButton {
            commonFunctionBar.addSubview(iconButton)
        }
        if keyboardContext.displayKeyboardDismissButton {
            commonFunctionBar.addSubview(dismissKeyboardButton)
        }
        
        // 添加中文九键专属设置栏
        addSubview(nineGridSettingsBar)
        
        // 添加键盘选择专属导航栏
        addSubview(keyboardSelectionToolbar)
        
        // 添加消息选择专属导航栏
        addSubview(messageSelectionToolbar)
        
        // 添加录音选择专属导航栏
        addSubview(recordingToolbar)
    }
    
    override func activateViewConstraints() {
        var constraints: [NSLayoutConstraint] = [
            commonFunctionBar.topAnchor.constraint(equalTo: topAnchor),
            commonFunctionBar.bottomAnchor.constraint(equalTo: bottomAnchor),
            commonFunctionBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            commonFunctionBar.trailingAnchor.constraint(equalTo: trailingAnchor),
        ]
        
        if keyboardContext.displayAppIconButton {
            constraints.append(contentsOf: [
                iconButton.leadingAnchor.constraint(equalTo: commonFunctionBar.leadingAnchor),
                iconButton.heightAnchor.constraint(equalTo: iconButton.widthAnchor),
                iconButton.topAnchor.constraint(lessThanOrEqualTo: commonFunctionBar.topAnchor),
                commonFunctionBar.bottomAnchor.constraint(greaterThanOrEqualTo: iconButton.bottomAnchor),
                iconButton.centerYAnchor.constraint(equalTo: commonFunctionBar.centerYAnchor),
            ])
        }
        
        if keyboardContext.displayKeyboardDismissButton {
            constraints.append(contentsOf: [
                dismissKeyboardButton.heightAnchor.constraint(equalTo: dismissKeyboardButton.widthAnchor),
                dismissKeyboardButton.trailingAnchor.constraint(equalTo: commonFunctionBar.trailingAnchor),
                dismissKeyboardButton.topAnchor.constraint(lessThanOrEqualTo: commonFunctionBar.topAnchor),
                commonFunctionBar.bottomAnchor.constraint(greaterThanOrEqualTo: dismissKeyboardButton.bottomAnchor),
                dismissKeyboardButton.centerYAnchor.constraint(equalTo: commonFunctionBar.centerYAnchor),
            ])
        }
        
        NSLayoutConstraint.activate(constraints)
        
        // 使用 SnapKit 激活中文九键专属设置栏约束
        nineGridSettingsBar.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 使用 SnapKit 激活键盘选择专属导航栏约束
        keyboardSelectionToolbar.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 使用 SnapKit 激活消息选择专属导航栏约束
        messageSelectionToolbar.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 使用 SnapKit 激活录音选择专属导航栏约束
        recordingToolbar.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    override func setupAppearance() {
        self.backgroundColor = .clear
        self.style = appearance.candidateBarStyle
        if keyboardContext.displayAppIconButton {
            iconButton.tintColor = style.toolbarButtonFrontColor
        }
        if keyboardContext.displayKeyboardDismissButton {
            dismissKeyboardButton.tintColor = style.toolbarButtonFrontColor
        }
        
        // 动态调整中文九键专属设置栏下按钮的样式与配色，实现全局皮肤自适应
        if let stack = nineGridSettingsBar.subviews.compactMap({ $0 as? UIStackView }).first {
            for case let button as UIButton in stack.arrangedSubviews {
                button.backgroundColor = style.toolbarButtonBackgroundColor
                button.tintColor = style.toolbarButtonFrontColor
            }
        }
        updateSpeakButtonAppearance()
        
        // 动态调整键盘选择专属导航栏样式，以实现暗色模式及皮肤自适应
        keyboardSelectionToolbar.subviews.compactMap { $0 as? UILabel }.forEach { label in
            label.textColor = style.toolbarButtonFrontColor
        }
        if let backBtn = keyboardSelectionToolbar.subviews.compactMap({ $0 as? UIButton }).first {
            backBtn.backgroundColor = style.toolbarButtonBackgroundColor
            backBtn.tintColor = style.toolbarButtonFrontColor
        }
        
        // 动态调整消息选择专属导航栏样式，以实现暗色模式及皮肤自适应
        let isDark = keyboardContext.colorScheme == .dark
        let cardBgColor: UIColor = isDark ? UIColor(white: 0.28, alpha: 1.0) : .white
        let frontColor: UIColor = isDark ? .white : .darkGray
        
        if let backBtn = messageSelectionToolbar.subviews.compactMap({ $0 as? UIButton }).first {
            backBtn.backgroundColor = cardBgColor
            backBtn.tintColor = frontColor
        }
        if let segmentedContainer = messageSelectionToolbar.subviews.first(where: { $0.layer.cornerRadius == 18 || $0.layer.cornerRadius == 16 }) {
            segmentedContainer.backgroundColor = cardBgColor
            let inactiveColor = isDark ? UIColor(white: 0.7, alpha: 1.0) : UIColor(white: 0.35, alpha: 1.0)
            for case let button as UIButton in segmentedContainer.subviews {
                if button.backgroundColor != .clear {
                    button.backgroundColor = UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1)
                } else {
                    button.setTitleColor(inactiveColor, for: .normal)
                }
            }
        }
        
        // 动态调整录音选择专属导航栏样式，以实现暗色模式及皮肤自适应
        if let backBtn = recordingToolbar.subviews.compactMap({ $0 as? UIButton }).first {
            backBtn.backgroundColor = style.toolbarButtonBackgroundColor
            backBtn.tintColor = style.toolbarButtonFrontColor
        }
        if let langBtn = recordingToolbar.subviews.compactMap({ $0 as? UIButton }).first(where: { $0.titleLabel?.text?.contains(/* ▾ */ "hACis0x7ddWZSCrOaiX1Ow==".qr_decrypt()) == true }) {
            let isDark = keyboardContext.colorScheme == .dark
            langBtn.backgroundColor = style.toolbarButtonBackgroundColor
            langBtn.setTitleColor(isDark ? .white : .darkGray, for: .normal)
        }
        if let dropdownMenu = recordingToolbar.subviews.first(where: { $0.layer.shadowRadius == 4 }) {
            let isDark = keyboardContext.colorScheme == .dark
            dropdownMenu.backgroundColor = isDark ? UIColor(white: 0.2, alpha: 1.0) : .white
            dropdownMenu.layer.borderColor = isDark ? UIColor(white: 0.3, alpha: 1.0).cgColor : UIColor(red: 220/255, green: 224/255, blue: 235/255, alpha: 1).cgColor
            if let menuStack = dropdownMenu.subviews.compactMap({ $0 as? UIStackView }).first {
                for case let btn as UIButton in menuStack.arrangedSubviews {
                    btn.setTitleColor(isDark ? .white : .darkGray, for: .normal)
                }
            }
        }
    }
    
    /// 统一调度并刷新当前导航栏的显示状态，支持首屏即时加载与动态切换
    func updateToolbarVisibility() {
        let isEmpty = rimeContext.userInputKey.isEmpty
        let currentType = keyboardContext.keyboardType
        
        var isSelection = false
        var isMessage = false
        var isAudioRecording = false
        if case .custom(let name, _) = currentType {
            if name == /* keyboardSelection */ "3yEGxWAJ/Qa9meaHCvipSD0JIlBxsQxkmTxKczVntKM=".qr_decrypt() {
                isSelection = true
            } else if name == /* messageSelection */ "7GCl4coEbGq8K0ZghNYUINyK9BeqaqmkqII1V4LaB4s=".qr_decrypt() {
                isMessage = true
            } else if name == /* audioRecording */ "ZLlWtcxsizSucSGOVgtEnA==".qr_decrypt() {
                isAudioRecording = true
            }
        }
        
        let shouldShowSettingsBar = currentType.isChinese || currentType.isAlphabetic
        
        if isSelection {
            commonFunctionBar.isHidden = true
            nineGridSettingsBar.isHidden = true
            keyboardSelectionToolbar.isHidden = false
            messageSelectionToolbar.isHidden = true
            recordingToolbar.isHidden = true
            candidateBarView.isHidden = true
        } else if isMessage {
            commonFunctionBar.isHidden = true
            nineGridSettingsBar.isHidden = true
            keyboardSelectionToolbar.isHidden = true
            messageSelectionToolbar.isHidden = false
            recordingToolbar.isHidden = true
            candidateBarView.isHidden = true
        } else if isAudioRecording {
            refreshRecordingLanguageButtonTitle()
            commonFunctionBar.isHidden = true
            nineGridSettingsBar.isHidden = true
            keyboardSelectionToolbar.isHidden = true
            messageSelectionToolbar.isHidden = true
            recordingToolbar.isHidden = false
            candidateBarView.isHidden = true
            self.superview?.bringSubviewToFront(self)
        } else if shouldShowSettingsBar {
            updateSpeakButtonVisibility()
            commonFunctionBar.isHidden = true
            nineGridSettingsBar.isHidden = !isEmpty
            keyboardSelectionToolbar.isHidden = true
            messageSelectionToolbar.isHidden = true
            recordingToolbar.isHidden = true
            candidateBarView.isHidden = isEmpty
        } else {
            commonFunctionBar.isHidden = !isEmpty
            nineGridSettingsBar.isHidden = true
            keyboardSelectionToolbar.isHidden = true
            messageSelectionToolbar.isHidden = true
            recordingToolbar.isHidden = true
            candidateBarView.isHidden = isEmpty
        }
    }
    
    func combine() {
        rimeContext.userInputKeyPublished
            .receive(on: DispatchQueue.main)
            .sink { [weak self] userInputKey in
                guard let self = self else { return }
                self.updateToolbarVisibility()
                
                if self.candidateBarView.superview == nil {
                    candidateBarView.setStyle(self.style)
                    addSubview(candidateBarView)
                    candidateBarView.fillContainerSuperview()
                }
                
                // 检测是否启用内嵌编码
                guard !keyboardContext.enableEmbeddedInputMode else { return }
                if self.keyboardContext.keyboardType.isChineseNineGrid {
                    // Debug
                    // self.phoneticArea.text = inputKeys + " | " + self.rimeContext.t9UserInputKey
                    candidateBarView.phoneticLabel.text = self.rimeContext.t9UserInputKey
                } else {
                    candidateBarView.phoneticLabel.text = userInputKey
                }
            }
            .store(in: &subscriptions)
        
        // 监听键盘类型切换事件，确保从其他键盘切到中文九键时能即时响应空输入状态的切换
        keyboardContext.keyboardTypePublished
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.updateToolbarVisibility()
            }
            .store(in: &subscriptions)
    }
    
    @objc func dismissKeyboardTouchDownAction() {
        dismissKeyboardButton.backgroundColor = style.toolbarButtonPressedBackgroundColor
    }
    
    @objc func dismissKeyboardTouchUpAction() {
        dismissKeyboardButton.backgroundColor = style.toolbarButtonBackgroundColor
        actionHandler.handle(.release, on: .dismissKeyboard)
    }
    
    @objc func openHamsterAppTouchDownAction() {
        iconButton.backgroundColor = style.toolbarButtonPressedBackgroundColor
    }
    
    @objc func openHamsterAppTouchUpAction() {
        iconButton.backgroundColor = style.toolbarButtonPressedBackgroundColor
        actionHandler.handle(.release, on: .url(URL(string: /* goodBoard://dev.board.app.Goods/main */ "HSfPSDVd1Nx9rxQjh15MT4JF+Kt+pwYT9w6BjqF1WSIQ9fFLgtDS48kArt2TmqEd".qr_decrypt()), id: /* openHamster */ "lSmMNpXAGrcqcBKIWPLz9A==".qr_decrypt()))
    }
    
    @objc func touchCancel() {
        dismissKeyboardButton.backgroundColor = style.toolbarButtonBackgroundColor
        iconButton.backgroundColor = style.toolbarButtonBackgroundColor
    }
}

// MARK: - Associated Object Extension
import ObjectiveC
private var keyboardActionKey: UInt8 = 0
extension UIButton {
    var keyboardAction: KeyboardAction? {
        get {
            objc_getAssociatedObject(self, &keyboardActionKey) as? KeyboardAction
        }
        set {
            objc_setAssociatedObject(self, &keyboardActionKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}

// MARK: - HitTestExpandedView
class HitTestExpandedView: UIView {
    weak var dropdownMenu: UIView?

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let menu = dropdownMenu, !menu.isHidden {
            let menuPoint = convert(point, to: menu)
            if menu.point(inside: menuPoint, with: event) {
                return menu.hitTest(menuPoint, with: event)
            }
        }
        return super.hitTest(point, with: event)
    }
}
