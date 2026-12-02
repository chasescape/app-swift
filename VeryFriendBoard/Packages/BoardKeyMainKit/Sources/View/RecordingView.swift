//
//  RecordingView.swift
//  HamsterKeyboardKit
//
//  Created by morse on 2026/05/26.
//

import UIKit
import SnapKit
import BoardUIKit
import BoardCoreKit
import AVFoundation
import Speech

public enum RecordingPermissionState {
  case fullAccessDenied
  case speechAuthDenied
  case micAuthDenied
  case normal

  public var tipMessage: String {
    switch self {
    case .fullAccessDenied:
      return "请在系统设置 -> 键盘中开启「允许完全访问」权限以使用语音功能"
    case .speechAuthDenied:
      return "请在系统设置中开启「语音识别」权限以使用语音功能"
    case .micAuthDenied:
      return "请在系统设置中开启「麦克风」权限以使用语音功能"
    case .normal:
      return ""
    }
  }
}

public class RecordingView: BoardNibOpenedLessView {
  private let keyboardContext: KeyboardContext
  private let openURL: (URL) -> Void
  private let speechBridge = SpeechToTextAppBridge.shared
  
  // 1: 准备录音, 2: 录音中, 3: 录音结束
  private var currentState: Int = 1 {
    didSet {
      updateStateUI()
    }
  }
  
  private var isRecording: Bool = false {
    didSet {
      if isRecording {
        currentState = 2
      }
    }
  }

  private var currentLocaleIdentifier: String = "zh-CN"
  private var recognizedText: String = ""
  private var waveformTimer: Timer?
  
  // UI 容器
  private let idleStateView = UIView()
  private let recordingStateView = UIView()
  private let finishedStateView = UIView()
  
  // Recording UI 控件引用
  private let progressLabel = UILabel()
  private let finishedTextLabel = UILabel()
  private let subLabel = UILabel()
  private var waveformBars: [UIView] = []
  
  public init(keyboardContext: KeyboardContext, openURL: @escaping (URL) -> Void) {
    self.keyboardContext = keyboardContext
    self.openURL = openURL
    super.init(frame: .zero)
    setupSubview()
    setupKeyboardBridgeCallbacks()
    if speechBridge.isRecordingActive {
      self.isRecording = true
      self.currentState = 2
    } else {
      self.isRecording = false
      self.currentState = 1
    }
    updateStateUI(animated: false)
    
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleLanguageChanged(_:)),
      name: NSNotification.Name("RecordingViewLanguageChangedNotification"),
      object: nil
    )
    
    checkPermissionStatusOnDisplay()
  }

  public override func didMoveToWindow() {
    super.didMoveToWindow()
    if window != nil {
      if speechBridge.isRecordingActive {
        self.isRecording = true
        self.currentState = 2
        updateStateUI(animated: false)
      } else if currentState != 3 {
        self.isRecording = false
        self.currentState = 1
        updateStateUI(animated: false)
      }
      checkPermissionStatusOnDisplay()
    }
  }
  
  deinit {
    NotificationCenter.default.removeObserver(self)
    stopWaveformAnimation()
    // 跨进程跳转主应用录音时，键盘 View 会被 iOS 系统释放销毁。
    // 此时主应用正要启动/进行录音 (isRecordingActive == true)，绝不能发送 stop 指令！
    if !speechBridge.isRecordingActive {
      stopRecording()
    }
  }
  
  @objc private func handleLanguageChanged(_ notification: Notification) {
    if let localeId = notification.object as? String {
      self.currentLocaleIdentifier = localeId
      print("【RecordingView】切换识别语言为: \(localeId)")
      if isRecording {
        stopRecording()
        startRecording()
      }
    }
  }
  
  private func updateStateUI(animated: Bool = true) {
    let updates = {
      self.idleStateView.isHidden = self.currentState != 1
      self.recordingStateView.isHidden = self.currentState != 2
      self.finishedStateView.isHidden = self.currentState != 3
    }
    
    if animated {
      UIView.transition(with: self, duration: 0.25, options: .transitionCrossDissolve, animations: updates, completion: nil)
    } else {
      updates()
    }
    
    if currentState == 2 {
      startWaveformAnimation()
    } else {
      stopWaveformAnimation()
    }

    if currentState == 3 {
      finishedTextLabel.text = recognizedText.isEmpty ? "未检测到文本" : recognizedText
    }
  }
  
  private func startWaveformAnimation() {
    stopWaveformAnimation()
    waveformTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
      guard let self = self, self.currentState == 2 else { return }
      let randomFactor = CGFloat.random(in: 4...28)
      for (index, bar) in self.waveformBars.enumerated() {
        let baseFactor = sin(Double(index) / Double(self.waveformBars.count) * .pi)
        let dynamicHeight = randomFactor * CGFloat(baseFactor) + 4
        bar.snp.updateConstraints { make in
          make.height.equalTo(max(4, dynamicHeight))
        }
      }
      UIView.animate(withDuration: 0.08) {
        self.layoutIfNeeded()
      }
    }
  }
  
  private func stopWaveformAnimation() {
    waveformTimer?.invalidate()
    waveformTimer = nil
  }
  
  // MARK: - 主项目与键盘 AppGroup & Darwin 通知桥接
  private func setupKeyboardBridgeCallbacks() {
    speechBridge.onTextUpdatedInKeyboard = { [weak self] text in
      guard let self = self else { return }
      print("【RecordingView】键盘收到主项目实时转写文本: \(text)")
      DispatchQueue.main.async {
        if !text.isEmpty {
          self.progressLabel.text = text
          self.recognizedText = text
        }
      }
    }
    
    speechBridge.onStatusChangedInKeyboard = { [weak self] status in
      guard let self = self else { return }
      print("【RecordingView】键盘收到主项目状态变更: \(status)")
      if status.hasPrefix("error:") {
        DispatchQueue.main.async {
          let message = String(status.dropFirst("error:".count))
          self.showPermissionTip(message)
          self.isRecording = false
          self.currentState = 1
        }
      } else if status == SpeechToTextAppBridge.launchingStatus ||
                  status == SpeechToTextAppBridge.listeningStatus {
        DispatchQueue.main.async {
          if self.speechBridge.isRecordingActive || self.isRecording {
            self.isRecording = true
            self.currentState = 2
          }
        }
      } else if status == SpeechToTextAppBridge.stoppedStatus {
        DispatchQueue.main.async {
          self.isRecording = false
          if self.currentState == 2 {
            self.currentState = 1
          }
        }
      }
    }

    speechBridge.setupKeyboardBridge()
  }

  private func currentPermissionState() -> RecordingPermissionState {
    if !keyboardContext.hasFullAccess {
      return .fullAccessDenied
    }
    let (speechAuth, micAuth) = SpeechToTextManager.shared.checkPermissions()
    if speechAuth == .denied || speechAuth == .restricted {
      return .speechAuthDenied
    }
    if micAuth == .denied {
      return .micAuthDenied
    }
    return .normal
  }

  private func checkPermissionStatusOnDisplay() {
    let permState = currentPermissionState()
    if permState != .normal {
      showPermissionTip(permState.tipMessage)
    }
  }

  private func openSettingsPage() {
    SpeechToTextAppBridge.shared.openAppSettings(openURL: openURL)
  }

  @objc private func handleSubLabelTap() {
    let state = currentPermissionState()
    if state != .normal {
      showPermissionTip(state.tipMessage)
      openSettingsPage()
    }
  }

  @objc private func handleToastTap() {
    openSettingsPage()
  }
 
    // MARK: - 点击准备开始录音
  private func startRecording() {
    let permState = currentPermissionState()
    if permState != .normal {
      showPermissionTip(permState.tipMessage)
      openSettingsPage()
      return
    }

    recognizedText = ""
    isRecording = true
    progressLabel.text = /* 识别中 */ "8ryD76JHX4mv4fcooMVWeA==".qr_decrypt()
    currentState = 2

    // 每次点击都生成新请求并通过 Deep Link 打开主应用。主应用启动麦克风后会
    // 自动回到当前输入 App，并在后台完成真实语音识别。
    speechBridge.sendStartToMainApp(
      localeIdentifier: currentLocaleIdentifier,
      openURL: openURL
    )
  }

  private func stopRecording() {
    speechBridge.sendStopToMainApp()
    isRecording = false
  }
  
  private func showPermissionTip(_ message: String) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      
      self.subLabel.text = message
      self.subLabel.textColor = .systemRed
      
      let toastView = UIView()
      toastView.backgroundColor = UIColor(white: 0.15, alpha: 0.92)
      toastView.layer.cornerRadius = 10
      toastView.clipsToBounds = true
      toastView.alpha = 0
      toastView.isUserInteractionEnabled = true
      
      let toastTap = UITapGestureRecognizer(target: self, action: #selector(self.handleToastTap))
      toastView.addGestureRecognizer(toastTap)
      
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
      
      self.addSubview(toastView)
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
  
  private func setupSubview() {
    backgroundColor = .clear
    
    setupIdleView()
    setupRecordingView()
    setupFinishedView()
    
    idleStateView.isHidden = false
    recordingStateView.isHidden = true
    finishedStateView.isHidden = true
    
    [idleStateView, recordingStateView, finishedStateView].forEach { view in
      addSubview(view)
      view.snp.makeConstraints { make in
        make.edges.equalToSuperview()
      }
    }
    
    snp.makeConstraints { make in
      make.height.equalTo(216).priority(.high)
    }
  }
  
  // MARK: - State 1: 准备录音 (无底部按钮，垂直居中)
  private func setupIdleView() {
    let isDark = keyboardContext.colorScheme == .dark
    
    let contentStack = UIStackView()
    contentStack.axis = .vertical
    contentStack.spacing = 10
    contentStack.alignment = .center
    
    let micButton = UIButton(type: .custom)
    micButton.layer.cornerRadius = 30
    micButton.backgroundColor = UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1)
    micButton.layer.shadowColor = UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 0.35).cgColor
    micButton.layer.shadowOffset = CGSize(width: 0, height: 4)
    micButton.layer.shadowRadius = 8
    micButton.layer.shadowOpacity = 0.8
    
    let micImage = UIImage(systemName: /* mic.fill */ "x2IRJkRp6INELva2vb/OFg==".qr_decrypt())
    micButton.setImage(micImage, for: .normal)
    micButton.tintColor = .white
    micButton.imageView?.contentMode = .scaleAspectFit
    
    micButton.snp.makeConstraints { make in
      make.width.height.equalTo(60)
    }
    
    micButton.addAction(UIAction(handler: { [weak self] _ in
      self?.startRecording()
    }), for: .touchUpInside)
    
    let micLongPress = UILongPressGestureRecognizer(target: self, action: #selector(handleMicLongPress(_:)))
    micButton.addGestureRecognizer(micLongPress)
    micButton.isUserInteractionEnabled = true
    
    let titleLabel = UILabel()
    titleLabel.text = /* 长按或点击说话 */ "FJnmwODbderkJDfinh29BO3J1mptHsmfPBt9tmUoKHk=".qr_decrypt()
    titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
    titleLabel.textColor = isDark ? .white : .darkGray
    titleLabel.textAlignment = .center
    
    let permState = currentPermissionState()
    if permState != .normal {
      subLabel.text = permState.tipMessage
      subLabel.textColor = .systemRed
    } else {
      subLabel.text = /* 点击右上角应用图标以设置默认语言 */ "1BVu2ZFtBb+qmOfH+peETVyPLf27k8JhS8v/ihx2UHZ7PlX5Z10AzJSS4SKqxtaSdwvML+kdRqQkFJ1xGeP5pw==".qr_decrypt()
      subLabel.textColor = isDark ? .lightGray : .gray
    }
    subLabel.font = .systemFont(ofSize: 12)
    subLabel.textAlignment = .center
    subLabel.numberOfLines = 0
    subLabel.isUserInteractionEnabled = true
    let subLabelTap = UITapGestureRecognizer(target: self, action: #selector(handleSubLabelTap))
    subLabel.addGestureRecognizer(subLabelTap)
    
    contentStack.addArrangedSubview(micButton)
    contentStack.addArrangedSubview(titleLabel)
    contentStack.addArrangedSubview(subLabel)
    
    contentStack.setCustomSpacing(14, after: micButton)
    contentStack.setCustomSpacing(6, after: titleLabel)
    
    idleStateView.addSubview(contentStack)
    contentStack.snp.makeConstraints { make in
      make.center.equalToSuperview()
      make.width.equalToSuperview().multipliedBy(0.9)
    }
  }
  
  // MARK: - State 2: 录音中 (主项目跨进程实时传输文本)
  private func setupRecordingView() {
    let isDark = keyboardContext.colorScheme == .dark
    
    let contentStack = UIStackView()
    contentStack.axis = .vertical
    contentStack.spacing = 12
    contentStack.alignment = .center
    
    let waveformContainer = UIStackView()
    waveformContainer.axis = .horizontal
    waveformContainer.spacing = 2.5
    waveformContainer.alignment = .center
    
    waveformBars.removeAll()
    for _ in 0..<35 {
      let bar = UIView()
      bar.backgroundColor = UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 0.65)
      bar.layer.cornerRadius = 1.25
      waveformContainer.addArrangedSubview(bar)
      bar.snp.makeConstraints { make in
        make.width.equalTo(2.5)
        make.height.equalTo(6)
      }
      waveformBars.append(bar)
    }
    
    waveformContainer.snp.makeConstraints { make in
      make.height.equalTo(36)
    }
    
    progressLabel.text = /* 识别中 */ "8ryD76JHX4mv4fcooMVWeA==".qr_decrypt()
    progressLabel.font = .systemFont(ofSize: 15, weight: .semibold)
    progressLabel.textColor = isDark ? .white : .darkGray
    progressLabel.textAlignment = .center
    progressLabel.numberOfLines = 2
    
    let stopButton = UIButton(type: .custom)
    stopButton.setTitle(/* 说完了 */ "GcZt7Y6qtIW3XwlIRwIuxQ==".qr_decrypt(), for: .normal)
    stopButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
    stopButton.layer.cornerRadius = 20
    stopButton.backgroundColor = UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1)
    stopButton.setTitleColor(.white, for: .normal)
    
    stopButton.snp.makeConstraints { make in
      make.width.equalTo(130)
      make.height.equalTo(40)
    }
    
    stopButton.addAction(UIAction(handler: { [weak self] _ in
      guard let self = self else { return }
      self.stopRecording()
      self.isRecording = false
      self.currentState = 3
    }), for: .touchUpInside)
    
    contentStack.addArrangedSubview(waveformContainer)
    contentStack.addArrangedSubview(progressLabel)
    contentStack.addArrangedSubview(stopButton)
    
    contentStack.setCustomSpacing(10, after: waveformContainer)
    contentStack.setCustomSpacing(14, after: progressLabel)
    
    recordingStateView.addSubview(contentStack)
    contentStack.snp.makeConstraints { make in
      make.center.equalToSuperview()
      make.width.equalToSuperview().multipliedBy(0.9)
    }
  }
  
  // MARK: - State 3: 录音结束 (仅此状态显示底部 5 键功能行，允许发送)
  private func setupFinishedView() {
    let isDark = keyboardContext.colorScheme == .dark
    
    finishedTextLabel.font = .systemFont(ofSize: 15, weight: .medium)
    finishedTextLabel.textColor = isDark ? .white : .darkText
    finishedTextLabel.textAlignment = .center
    finishedTextLabel.numberOfLines = 3
    finishedStateView.addSubview(finishedTextLabel)
    finishedTextLabel.snp.makeConstraints { make in
      make.centerX.equalToSuperview()
      make.centerY.equalToSuperview().offset(-30)
      make.width.equalToSuperview().multipliedBy(0.9)
    }
    
    let bottomRow = UIStackView()
    bottomRow.axis = .horizontal
    bottomRow.spacing = 8
    bottomRow.distribution = .fillProportionally
    finishedStateView.addSubview(bottomRow)
    bottomRow.snp.makeConstraints { make in
      make.centerX.equalToSuperview()
      make.width.equalToSuperview().multipliedBy(0.94)
      make.height.equalTo(42)
      make.bottom.equalToSuperview().offset(-12).priority(.high)
    }
    
    func createButton(title: String, isPrimary: Bool = false, action: @escaping () -> Void) -> UIButton {
      let button = UIButton(type: .custom)
      button.setTitle(title, for: .normal)
      button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
      button.layer.cornerRadius = 6
      
      let buttonBg = isPrimary 
        ? UIColor(red: 92/255, green: 124/255, blue: 246/255, alpha: 1) 
        : (isDark ? UIColor(white: 0.28, alpha: 1.0) : UIColor(red: 215/255, green: 218/255, blue: 224/255, alpha: 1))
        
      button.backgroundColor = buttonBg
      button.setTitleColor(isPrimary ? .white : (isDark ? .white : .darkGray), for: .normal)
      
      button.addAction(UIAction(handler: { [weak button] _ in
        UIView.animate(withDuration: 0.05, animations: {
          button?.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        }) { _ in
          UIView.animate(withDuration: 0.05) {
            button?.transform = .identity
          }
        }
        action()
      }), for: .touchUpInside)
      
      return button
    }
    
    let symbolsBtn = createButton(title: /* 符号 */ "IeUUciKA907clcxEnFKpDg==".qr_decrypt()) { [weak self] in
      self?.keyboardContext.textDocumentProxy.insertText(/* ？ */ "8xJfQNRfZ02uOA7XhdBBAw==".qr_decrypt())
    }
    
    let commaBtn = createButton(title: /* ； */ "ty0v8Z8jJMvcjq6uTjWM9A==".qr_decrypt()) { [weak self] in
      self?.keyboardContext.textDocumentProxy.insertText(/* ； */ "ty0v8Z8jJMvcjq6uTjWM9A==".qr_decrypt())
    }
    
    let spaceBtn = createButton(title: "") { [weak self] in
      self?.keyboardContext.textDocumentProxy.insertText(/*   */ "WnRtS1PHdLuQ+eCSiMzhcQ==".qr_decrypt())
    }
    
    let backBtn = createButton(title: /* ⌫ */ "lb/mRTSiFeinmF7Tp0bZTQ==".qr_decrypt()) { [weak self] in
      self?.keyboardContext.textDocumentProxy.deleteBackward()
    }
    
    let sendBtn = createButton(title: /* 发送 */ "Yc4+BJRIVvHI5Ntr738j7A==".qr_decrypt(), isPrimary: true) { [weak self] in
      guard let self = self else { return }
      print("【RecordingView】点击发送按钮，上屏文本并关闭录音切回主键盘")
      let textToSend = self.recognizedText
      if !textToSend.isEmpty {
        self.keyboardContext.textDocumentProxy.insertText(textToSend)
      }
      self.keyboardContext.textDocumentProxy.insertText("\n")
      self.stopRecording()
      self.currentState = 1
      self.recognizedText = ""
      self.keyboardContext.setKeyboardType(self.keyboardContext.selectKeyboard)
    }
    
    bottomRow.addArrangedSubview(symbolsBtn)
    bottomRow.addArrangedSubview(commaBtn)
    bottomRow.addArrangedSubview(spaceBtn)
    bottomRow.addArrangedSubview(backBtn)
    bottomRow.addArrangedSubview(sendBtn)
    
    symbolsBtn.snp.makeConstraints { make in make.width.equalTo(commaBtn.snp.width) }
    backBtn.snp.makeConstraints { make in make.width.equalTo(commaBtn.snp.width) }
    sendBtn.snp.makeConstraints { make in make.width.equalTo(commaBtn.snp.width) }
    spaceBtn.snp.makeConstraints { make in make.width.equalTo(commaBtn.snp.width).multipliedBy(1.8) }
  }
  
  @objc private func handleMicLongPress(_ gesture: UILongPressGestureRecognizer) {
    if gesture.state == .began {
      startRecording()
    }
  }
}
