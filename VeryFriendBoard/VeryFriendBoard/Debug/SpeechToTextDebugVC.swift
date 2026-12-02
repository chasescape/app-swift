//
//  SpeechToTextDebugVC.swift
//  VeryFriendBoard
//

import UIKit
import Speech
import AVFoundation
import BoardKeyMainKit

@available(iOS 13.0, *)
open class SpeechToTextDebugVC: UIViewController {
    
    // MARK: - Properties
    private let speechManager = SpeechToTextManager.shared
    private var allLocales: [LocaleInfo] = []
    private var selectedLocaleInfo: LocaleInfo?
    
    private var isRecording: Bool = false {
        didSet {
            updateRecordButtonUI()
        }
    }
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Status Header
    private let statusCardView = UIView()
    private let statusLabel = UILabel()
    private let soundLevelProgress = UIProgressView(progressViewStyle: .bar)
    
    // Language Selector Bar
    private let langTitleLabel = UILabel()
    private let langScrollView = UIScrollView()
    private let langStackView = UIStackView()
    
    // Transcription Card
    private let textCardView = UIView()
    private let textView = UITextView()
    private let placeholderLabel = UILabel()
    
    // Action Buttons below text
    private let textActionsStackView = UIStackView()
    private let copyButton = UIButton(type: .system)
    private let clearButton = UIButton(type: .system)
    
    // Options
    private let optionsCardView = UIView()
    private let onDeviceSwitch = UISwitch()
    private let autoPunctuationSwitch = UISwitch()
    
    // Record Control
    private let recordButtonView = UIView()
    private let recordButton = UIButton(type: .system)
    private let recordHintLabel = UILabel()
    
    // MARK: - Lifecycle
    open override func viewDidLoad() {
        super.viewDidLoad()
        if #available(iOS 13.0, *) {
            isModalInPresentation = true
        }
        setupUI()
        loadLocales()
        setupSpeechCallbacks()
    }
    
    open override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if speechManager.isListening {
            speechManager.stopListening()
        }
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        title = "原生 iOS 语音转文本调试"
        view.backgroundColor = .systemGroupedBackground
        
        let closeItem = UIBarButtonItem(title: "关闭", style: .done, target: self, action: #selector(closeTapped))
        closeItem.tintColor = .systemRed
        navigationItem.rightBarButtonItem = closeItem
        
        // ScrollView setup
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        setupLanguageSection()
        setupStatusCardSection()
        setupTextCardSection()
        setupOptionsSection()
        setupRecordButtonSection()
    }
    
    private func setupLanguageSection() {
        langTitleLabel.text = "选择识别语言 (已支持粤语/普通话等)"
        langTitleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        langTitleLabel.textColor = .secondaryLabel
        langTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(langTitleLabel)
        
        langScrollView.showsHorizontalScrollIndicator = false
        langScrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(langScrollView)
        
        langStackView.axis = .horizontal
        langStackView.spacing = 8
        langStackView.alignment = .center
        langStackView.translatesAutoresizingMaskIntoConstraints = false
        langScrollView.addSubview(langStackView)
        
        NSLayoutConstraint.activate([
            langTitleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            langTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            langTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            langScrollView.topAnchor.constraint(equalTo: langTitleLabel.bottomAnchor, constant: 8),
            langScrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            langScrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            langScrollView.heightAnchor.constraint(equalToConstant: 40),
            
            langStackView.topAnchor.constraint(equalTo: langScrollView.topAnchor),
            langStackView.bottomAnchor.constraint(equalTo: langScrollView.bottomAnchor),
            langStackView.leadingAnchor.constraint(equalTo: langScrollView.leadingAnchor, constant: 16),
            langStackView.trailingAnchor.constraint(equalTo: langScrollView.trailingAnchor, constant: -16),
            langStackView.heightAnchor.constraint(equalTo: langScrollView.heightAnchor)
        ])
    }
    
    private func setupStatusCardSection() {
        statusCardView.backgroundColor = .secondarySystemGroupedBackground
        statusCardView.layer.cornerRadius = 12
        statusCardView.layer.masksToBounds = true
        statusCardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(statusCardView)
        
        statusLabel.text = "状态: 未开始"
        statusLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        statusLabel.textColor = .systemBlue
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusCardView.addSubview(statusLabel)
        
        soundLevelProgress.progressTintColor = .systemGreen
        soundLevelProgress.trackTintColor = .systemGray5
        soundLevelProgress.layer.cornerRadius = 3
        soundLevelProgress.clipsToBounds = true
        soundLevelProgress.translatesAutoresizingMaskIntoConstraints = false
        statusCardView.addSubview(soundLevelProgress)
        
        NSLayoutConstraint.activate([
            statusCardView.topAnchor.constraint(equalTo: langScrollView.bottomAnchor, constant: 16),
            statusCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            statusCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            statusLabel.topAnchor.constraint(equalTo: statusCardView.topAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: statusCardView.leadingAnchor, constant: 12),
            statusLabel.trailingAnchor.constraint(equalTo: statusCardView.trailingAnchor, constant: -12),
            
            soundLevelProgress.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 8),
            soundLevelProgress.leadingAnchor.constraint(equalTo: statusCardView.leadingAnchor, constant: 12),
            soundLevelProgress.trailingAnchor.constraint(equalTo: statusCardView.trailingAnchor, constant: -12),
            soundLevelProgress.heightAnchor.constraint(equalToConstant: 6),
            soundLevelProgress.bottomAnchor.constraint(equalTo: statusCardView.bottomAnchor, constant: -12)
        ])
    }
    
    private func setupTextCardSection() {
        textCardView.backgroundColor = .secondarySystemGroupedBackground
        textCardView.layer.cornerRadius = 12
        textCardView.layer.masksToBounds = true
        textCardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(textCardView)
        
        textView.font = .systemFont(ofSize: 16)
        textView.textColor = .label
        textView.backgroundColor = .clear
        textView.isEditable = false
        textView.translatesAutoresizingMaskIntoConstraints = false
        textCardView.addSubview(textView)
        
        placeholderLabel.text = "点击下方按钮开始说话，识别结果将显示在这里..."
        placeholderLabel.font = .systemFont(ofSize: 15)
        placeholderLabel.textColor = .tertiaryLabel
        placeholderLabel.numberOfLines = 0
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        textCardView.addSubview(placeholderLabel)
        
        textActionsStackView.axis = .horizontal
        textActionsStackView.spacing = 12
        textActionsStackView.distribution = .fillEqually
        textActionsStackView.translatesAutoresizingMaskIntoConstraints = false
        textCardView.addSubview(textActionsStackView)
        
        copyButton.setTitle("复制文本", for: .normal)
        copyButton.setImage(UIImage(systemName: "doc.on.doc"), for: .normal)
        copyButton.tintColor = .systemBlue
        copyButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        copyButton.addTarget(self, action: #selector(copyTextTapped), for: .touchUpInside)
        
        clearButton.setTitle("清空结果", for: .normal)
        clearButton.setImage(UIImage(systemName: "trash"), for: .normal)
        clearButton.tintColor = .systemRed
        clearButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        clearButton.addTarget(self, action: #selector(clearTextTapped), for: .touchUpInside)
        
        textActionsStackView.addArrangedSubview(copyButton)
        textActionsStackView.addArrangedSubview(clearButton)
        
        NSLayoutConstraint.activate([
            textCardView.topAnchor.constraint(equalTo: statusCardView.bottomAnchor, constant: 16),
            textCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            textCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            textView.topAnchor.constraint(equalTo: textCardView.topAnchor, constant: 12),
            textView.leadingAnchor.constraint(equalTo: textCardView.leadingAnchor, constant: 12),
            textView.trailingAnchor.constraint(equalTo: textCardView.trailingAnchor, constant: -12),
            textView.heightAnchor.constraint(equalToConstant: 180),
            
            placeholderLabel.topAnchor.constraint(equalTo: textView.topAnchor, constant: 8),
            placeholderLabel.leadingAnchor.constraint(equalTo: textView.leadingAnchor, constant: 5),
            placeholderLabel.trailingAnchor.constraint(equalTo: textView.trailingAnchor, constant: -5),
            
            textActionsStackView.topAnchor.constraint(equalTo: textView.bottomAnchor, constant: 8),
            textActionsStackView.leadingAnchor.constraint(equalTo: textCardView.leadingAnchor, constant: 12),
            textActionsStackView.trailingAnchor.constraint(equalTo: textCardView.trailingAnchor, constant: -12),
            textActionsStackView.bottomAnchor.constraint(equalTo: textCardView.bottomAnchor, constant: -12),
            textActionsStackView.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    private func setupOptionsSection() {
        optionsCardView.backgroundColor = .secondarySystemGroupedBackground
        optionsCardView.layer.cornerRadius = 12
        optionsCardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(optionsCardView)
        
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        optionsCardView.addSubview(stack)
        
        // Row 1: On Device
        let row1 = UIView()
        let label1 = UILabel()
        label1.text = "离线语音识别 (On-Device)"
        label1.font = .systemFont(ofSize: 15, weight: .regular)
        label1.translatesAutoresizingMaskIntoConstraints = false
        onDeviceSwitch.isOn = false
        onDeviceSwitch.translatesAutoresizingMaskIntoConstraints = false
        row1.addSubview(label1)
        row1.addSubview(onDeviceSwitch)
        
        NSLayoutConstraint.activate([
            label1.leadingAnchor.constraint(equalTo: row1.leadingAnchor),
            label1.centerYAnchor.constraint(equalTo: row1.centerYAnchor),
            onDeviceSwitch.trailingAnchor.constraint(equalTo: row1.trailingAnchor),
            onDeviceSwitch.centerYAnchor.constraint(equalTo: row1.centerYAnchor),
            row1.heightAnchor.constraint(equalToConstant: 36)
        ])
        
        // Row 2: Auto Punctuation
        let row2 = UIView()
        let label2 = UILabel()
        label2.text = "自动添加标点符号 (iOS 16+)"
        label2.font = .systemFont(ofSize: 15, weight: .regular)
        label2.translatesAutoresizingMaskIntoConstraints = false
        autoPunctuationSwitch.isOn = true
        autoPunctuationSwitch.translatesAutoresizingMaskIntoConstraints = false
        row2.addSubview(label2)
        row2.addSubview(autoPunctuationSwitch)
        
        NSLayoutConstraint.activate([
            label2.leadingAnchor.constraint(equalTo: row2.leadingAnchor),
            label2.centerYAnchor.constraint(equalTo: row2.centerYAnchor),
            autoPunctuationSwitch.trailingAnchor.constraint(equalTo: row2.trailingAnchor),
            autoPunctuationSwitch.centerYAnchor.constraint(equalTo: row2.centerYAnchor),
            row2.heightAnchor.constraint(equalToConstant: 36)
        ])
        
        stack.addArrangedSubview(row1)
        stack.addArrangedSubview(row2)
        
        NSLayoutConstraint.activate([
            optionsCardView.topAnchor.constraint(equalTo: textCardView.bottomAnchor, constant: 16),
            optionsCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            optionsCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            stack.topAnchor.constraint(equalTo: optionsCardView.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: optionsCardView.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: optionsCardView.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: optionsCardView.bottomAnchor, constant: -12)
        ])
    }
    
    private func setupRecordButtonSection() {
        recordButtonView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(recordButtonView)
        
        recordButton.backgroundColor = .systemBlue
        recordButton.tintColor = .white
        recordButton.layer.cornerRadius = 35
        recordButton.setImage(UIImage(systemName: "mic.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 28, weight: .bold)), for: .normal)
        recordButton.translatesAutoresizingMaskIntoConstraints = false
        recordButton.addTarget(self, action: #selector(recordButtonTapped), for: .touchUpInside)
        recordButtonView.addSubview(recordButton)
        
        recordHintLabel.text = "点击开始语音转文字"
        recordHintLabel.font = .systemFont(ofSize: 14, weight: .medium)
        recordHintLabel.textColor = .secondaryLabel
        recordHintLabel.textAlignment = .center
        recordHintLabel.translatesAutoresizingMaskIntoConstraints = false
        recordButtonView.addSubview(recordHintLabel)
        
        NSLayoutConstraint.activate([
            recordButtonView.topAnchor.constraint(equalTo: optionsCardView.bottomAnchor, constant: 24),
            recordButtonView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            recordButtonView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            recordButtonView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
            
            recordButton.centerXAnchor.constraint(equalTo: recordButtonView.centerXAnchor),
            recordButton.topAnchor.constraint(equalTo: recordButtonView.topAnchor),
            recordButton.widthAnchor.constraint(equalToConstant: 70),
            recordButton.heightAnchor.constraint(equalToConstant: 70),
            
            recordHintLabel.topAnchor.constraint(equalTo: recordButton.bottomAnchor, constant: 12),
            recordHintLabel.centerXAnchor.constraint(equalTo: recordButtonView.centerXAnchor),
            recordHintLabel.bottomAnchor.constraint(equalTo: recordButtonView.bottomAnchor)
        ])
    }
    
    // MARK: - Data Loading & Callbacks
    private func loadLocales() {
        allLocales = speechManager.getSupportedLocales()
        
        // Find default or Cantonese/Mandarin
        if let cantonese = allLocales.first(where: { $0.isCantonese }) {
            selectedLocaleInfo = cantonese
        } else if let mandarin = allLocales.first(where: { $0.identifier.hasPrefix("zh") }) {
            selectedLocaleInfo = mandarin
        } else {
            selectedLocaleInfo = allLocales.first
        }
        
        renderLanguageChips()
    }
    
    private func renderLanguageChips() {
        langStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // Key featured languages: Shanghainese (wuu-CN), Cantonese (zh-HK), Sichuanese (zh-CN-sichuan), Mandarin (zh-CN), Taiwan (zh-TW), US English (en-US)
        let keyIdentifiers = ["wuu-CN", "zh-HK", "zh-CN-sichuan", "zh-CN", "zh-TW", "en-US"]
        
        for identifier in keyIdentifiers {
            if let info = allLocales.first(where: { $0.identifier == identifier || $0.identifier.replacingOccurrences(of: "_", with: "-") == identifier }) {
                let button = createChipButton(for: info)
                langStackView.addArrangedSubview(button)
            }
        }
        
        // Add "More languages..." button
        let moreButton = UIButton(type: .system)
        moreButton.setTitle(" 更多语言 ▾ ", for: .normal)
        moreButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        moreButton.backgroundColor = .systemGray5
        moreButton.setTitleColor(.label, for: .normal)
        moreButton.layer.cornerRadius = 14
        moreButton.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        moreButton.addTarget(self, action: #selector(showFullLocalePicker), for: .touchUpInside)
        langStackView.addArrangedSubview(moreButton)
    }
    
    private func createChipButton(for info: LocaleInfo) -> UIButton {
        let button = UIButton(type: .system)
        let title: String
        if info.identifier.hasPrefix("wuu") {
            title = "上海话 (wuu-CN)"
        } else if info.isCantonese {
            title = "粤语 (zh-HK)"
        } else if info.identifier == "zh-CN-sichuan" {
            title = "四川话 (zh-CN)"
        } else if info.identifier == "zh-CN" {
            title = "普通话"
        } else if info.identifier == "zh-TW" {
            title = "繁体"
        } else {
            title = info.displayName
        }
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        button.layer.cornerRadius = 14
        button.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        
        let isSelected = selectedLocaleInfo?.identifier == info.identifier
        if isSelected {
            button.backgroundColor = .systemBlue
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = .systemGray5
            button.setTitleColor(.label, for: .normal)
        }
        
        button.addAction(UIAction(handler: { [weak self] _ in
            self?.selectLocale(info)
        }), for: .touchUpInside)
        
        return button
    }
    
    private func selectLocale(_ info: LocaleInfo) {
        if isRecording {
            stopRecording()
        }
        selectedLocaleInfo = info
        renderLanguageChips()
        statusLabel.text = "当前语言: \(info.displayName)"
        statusLabel.textColor = .systemBlue
    }
    
    private func setupSpeechCallbacks() {
        speechManager.onStatusChanged = { [weak self] status in
            guard let self = self else { return }
            switch status {
            case .listening:
                self.statusLabel.text = "状态: 正在监听录音中..."
                self.statusLabel.textColor = .systemGreen
            case .notListening, .done:
                if self.isRecording {
                    self.isRecording = false
                }
                self.statusLabel.text = "状态: 监听结束"
                self.statusLabel.textColor = .systemGray
            case .available:
                self.statusLabel.text = "状态: 语音识别就绪"
                self.statusLabel.textColor = .systemBlue
            case .unavailable:
                self.statusLabel.text = "状态: 语音识别不可用"
                self.statusLabel.textColor = .systemRed
            case .doneNoResult:
                self.statusLabel.text = "状态: 未检测到声音"
                self.statusLabel.textColor = .systemOrange
            }
        }
        
        speechManager.onResult = { [weak self] (text, isFinal) in
            guard let self = self else { return }
            self.textView.text = text
            self.placeholderLabel.isHidden = !text.isEmpty
            
            if isFinal {
                self.statusLabel.text = "状态: 最终识别结果完成"
                self.statusLabel.textColor = .systemGreen
            }
        }
        
        speechManager.onError = { [weak self] err in
            guard let self = self else { return }
            self.statusLabel.text = "错误: \(err)"
            self.statusLabel.textColor = .systemRed
            self.isRecording = false
        }
        
        speechManager.onSoundLevelChanged = { [weak self] db in
            guard let self = self else { return }
            // Normal db is around -60 to 0
            let normalized = max(0, min(1, (db + 60) / 60))
            self.soundLevelProgress.setProgress(normalized, animated: true)
        }
    }
    
    // MARK: - Actions
    @objc private func closeTapped() {
        tapfeedback()
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func recordButtonTapped() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        speechManager.requestPermissions { [weak self] granted in
            guard let self = self else { return }
            if !granted {
                self.showPermissionAlert()
                return
            }
            
            let localeId = self.selectedLocaleInfo?.identifier ?? "zh-HK"
            let onDevice = self.onDeviceSwitch.isOn
            let autoPunc = self.autoPunctuationSwitch.isOn
            
            self.speechManager.startListening(
                localeIdentifier: localeId,
                onDevice: onDevice,
                autoPunctuation: autoPunc
            ) { success, errorMsg in
                if success {
                    self.isRecording = true
                } else if let errorMsg = errorMsg {
                    self.statusLabel.text = "启动失败: \(errorMsg)"
                    self.statusLabel.textColor = .systemRed
                    self.isRecording = false
                }
            }
        }
    }
    
    private func stopRecording() {
        speechManager.stopListening()
        isRecording = false
    }
    
    private func updateRecordButtonUI() {
        if isRecording {
            recordButton.backgroundColor = .systemRed
            recordButton.setImage(UIImage(systemName: "square.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 26, weight: .bold)), for: .normal)
            recordHintLabel.text = "正在录音，点击停止"
            recordHintLabel.textColor = .systemRed
        } else {
            recordButton.backgroundColor = .systemBlue
            recordButton.setImage(UIImage(systemName: "mic.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 28, weight: .bold)), for: .normal)
            recordHintLabel.text = "点击开始语音转文字"
            recordHintLabel.textColor = .secondaryLabel
            soundLevelProgress.setProgress(0, animated: false)
        }
    }
    
    @objc private func copyTextTapped() {
        guard let text = textView.text, !text.isEmpty else { return }
        UIPasteboard.general.string = text
        
        let alert = UIAlertController(title: nil, message: "已复制到剪贴板", preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            alert.dismiss(animated: true)
        }
    }
    
    @objc private func clearTextTapped() {
        textView.text = ""
        placeholderLabel.isHidden = false
    }
    
    @objc private func showFullLocalePicker() {
        let alert = UIAlertController(title: "选择识别语言", message: "iOS 支持的所有系统语言", preferredStyle: .actionSheet)
        
        for info in allLocales.prefix(15) {
            alert.addAction(UIAlertAction(title: info.displayName, style: .default, handler: { [weak self] _ in
                self?.selectLocale(info)
            }))
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = langScrollView
            popover.sourceRect = langScrollView.bounds
        }
        
        present(alert, animated: true)
    }
    
    private func showPermissionAlert() {
        let alert = UIAlertController(
            title: "需要权限",
            message: "请在系统设置中开启麦克风和语音识别权限",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "前往设置", style: .default, handler: { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        }))
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(alert, animated: true)
    }
}
