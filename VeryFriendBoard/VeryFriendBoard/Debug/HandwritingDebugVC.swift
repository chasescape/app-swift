//
//  HandwritingDebugVC.swift
//  VeryFriendBoard
//

import UIKit

@available(iOS 13.0, *)
open class HandwritingDebugVC: UIViewController {
    
    // MARK: - Properties
    private let manager = HandwritingRecognitionManager.shared
    private var autoRecognizeTimer: Timer?
    
    private var currentEngineMode: RecognitionEngineMode = .dualEngine
    private var currentLangMode: RecognitionLanguageMode = .auto
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Control Card 1: Engine & Mode
    private let controlCardView = UIView()
    private let engineSegment = UISegmentedControl(items: RecognitionEngineMode.allCases.map { $0.rawValue })
    private let langSegment = UISegmentedControl(items: RecognitionLanguageMode.allCases.map { $0.rawValue })
    
    // Canvas Section
    private let canvasHeaderView = UIView()
    private let canvasTitleLabel = UILabel()
    private let canvasView = HandwritingCanvasView()
    
    // Canvas Action Bar
    private let canvasActionBarView = UIView()
    private let undoButton = UIButton(type: .system)
    private let clearCanvasButton = UIButton(type: .system)
    private let gridToggleSwitch = UISwitch()
    private let gridLabel = UILabel()
    
    // Main Recognize Button & Auto Switch
    private let recognizeSectionView = UIView()
    private let recognizeButton = UIButton(type: .system)
    private let autoRecognizeSwitch = UISwitch()
    private let autoRecognizeLabel = UILabel()
    
    // Result Card
    private let resultCardView = UIView()
    private let resultTitleLabel = UILabel()
    private let resultTextView = UITextView()
    private let placeholderLabel = UILabel()
    
    // Candidates Chips
    private let candidatesScrollView = UIScrollView()
    private let candidatesStackView = UIStackView()
    
    // Network Details Info Card
    private let networkCardView = UIView()
    private let networkDetailsLabel = UILabel()
    
    // Actions below result
    private let copyResultButton = UIButton(type: .system)
    private let clearResultButton = UIButton(type: .system)
    
    // MARK: - Lifecycle
    open override func viewDidLoad() {
        super.viewDidLoad()
        if #available(iOS 13.0, *) {
            isModalInPresentation = true
        }
        setupUI()
        setupCanvasCallbacks()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        title = "手写文本识别调试 (本地+网络)"
        view.backgroundColor = .systemGroupedBackground
        
        let closeItem = UIBarButtonItem(title: "关闭", style: .done, target: self, action: #selector(closeTapped))
        closeItem.tintColor = .systemRed
        navigationItem.rightBarButtonItem = closeItem
        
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
        
        scrollView.delaysContentTouches = false
        scrollView.canCancelContentTouches = false
        
        setupControlSection()
        setupCanvasSection()
        setupRecognizeButtonSection()
        setupResultSection()
        setupNetworkDetailsSection()
        
        scrollView.panGestureRecognizer.require(toFail: canvasView.drawingPanGesture)
    }
    
    private func setupControlSection() {
        controlCardView.backgroundColor = .secondarySystemGroupedBackground
        controlCardView.layer.cornerRadius = 12
        controlCardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(controlCardView)
        
        engineSegment.selectedSegmentIndex = 2 // Dual Engine
        engineSegment.addTarget(self, action: #selector(engineChanged), for: .valueChanged)
        engineSegment.translatesAutoresizingMaskIntoConstraints = false
        controlCardView.addSubview(engineSegment)
        
        langSegment.selectedSegmentIndex = 0 // Auto
        langSegment.addTarget(self, action: #selector(langChanged), for: .valueChanged)
        langSegment.translatesAutoresizingMaskIntoConstraints = false
        controlCardView.addSubview(langSegment)
        
        NSLayoutConstraint.activate([
            controlCardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            controlCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            controlCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            engineSegment.topAnchor.constraint(equalTo: controlCardView.topAnchor, constant: 12),
            engineSegment.leadingAnchor.constraint(equalTo: controlCardView.leadingAnchor, constant: 12),
            engineSegment.trailingAnchor.constraint(equalTo: controlCardView.trailingAnchor, constant: -12),
            
            langSegment.topAnchor.constraint(equalTo: engineSegment.bottomAnchor, constant: 10),
            langSegment.leadingAnchor.constraint(equalTo: controlCardView.leadingAnchor, constant: 12),
            langSegment.trailingAnchor.constraint(equalTo: controlCardView.trailingAnchor, constant: -12),
            langSegment.bottomAnchor.constraint(equalTo: controlCardView.bottomAnchor, constant: -12)
        ])
    }
    
    private func setupCanvasSection() {
        canvasTitleLabel.text = "手写书写区域 (请在此处手写文字/字母/数字):"
        canvasTitleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        canvasTitleLabel.textColor = .secondaryLabel
        canvasTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(canvasTitleLabel)
        
        canvasView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(canvasView)
        
        canvasActionBarView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(canvasActionBarView)
        
        undoButton.setTitle(" 撤销笔画", for: .normal)
        undoButton.setImage(UIImage(systemName: "arrow.uturn.backward"), for: .normal)
        undoButton.tintColor = .systemOrange
        undoButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        undoButton.addTarget(self, action: #selector(undoStrokeTapped), for: .touchUpInside)
        undoButton.translatesAutoresizingMaskIntoConstraints = false
        canvasActionBarView.addSubview(undoButton)
        
        clearCanvasButton.setTitle(" 清空画布", for: .normal)
        clearCanvasButton.setImage(UIImage(systemName: "trash"), for: .normal)
        clearCanvasButton.tintColor = .systemRed
        clearCanvasButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        clearCanvasButton.addTarget(self, action: #selector(clearCanvasTapped), for: .touchUpInside)
        clearCanvasButton.translatesAutoresizingMaskIntoConstraints = false
        canvasActionBarView.addSubview(clearCanvasButton)
        
        gridLabel.text = "米字格指南"
        gridLabel.font = .systemFont(ofSize: 13)
        gridLabel.textColor = .secondaryLabel
        gridLabel.translatesAutoresizingMaskIntoConstraints = false
        canvasActionBarView.addSubview(gridLabel)
        
        gridToggleSwitch.isOn = true
        gridToggleSwitch.translatesAutoresizingMaskIntoConstraints = false
        gridToggleSwitch.addTarget(self, action: #selector(gridToggleChanged), for: .valueChanged)
        canvasActionBarView.addSubview(gridToggleSwitch)
        
        NSLayoutConstraint.activate([
            canvasTitleLabel.topAnchor.constraint(equalTo: controlCardView.bottomAnchor, constant: 16),
            canvasTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            canvasTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            canvasView.topAnchor.constraint(equalTo: canvasTitleLabel.bottomAnchor, constant: 8),
            canvasView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            canvasView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            canvasView.heightAnchor.constraint(equalToConstant: 240),
            
            canvasActionBarView.topAnchor.constraint(equalTo: canvasView.bottomAnchor, constant: 8),
            canvasActionBarView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            canvasActionBarView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            canvasActionBarView.heightAnchor.constraint(equalToConstant: 36),
            
            undoButton.leadingAnchor.constraint(equalTo: canvasActionBarView.leadingAnchor),
            undoButton.centerYAnchor.constraint(equalTo: canvasActionBarView.centerYAnchor),
            
            clearCanvasButton.leadingAnchor.constraint(equalTo: undoButton.trailingAnchor, constant: 16),
            clearCanvasButton.centerYAnchor.constraint(equalTo: canvasActionBarView.centerYAnchor),
            
            gridToggleSwitch.trailingAnchor.constraint(equalTo: canvasActionBarView.trailingAnchor),
            gridToggleSwitch.centerYAnchor.constraint(equalTo: canvasActionBarView.centerYAnchor),
            
            gridLabel.trailingAnchor.constraint(equalTo: gridToggleSwitch.leadingAnchor, constant: -6),
            gridLabel.centerYAnchor.constraint(equalTo: canvasActionBarView.centerYAnchor)
        ])
    }
    
    private func setupRecognizeButtonSection() {
        recognizeSectionView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(recognizeSectionView)
        
        recognizeButton.setTitle(" 开始手写识别 ", for: .normal)
        recognizeButton.setImage(UIImage(systemName: "sparkles"), for: .normal)
        recognizeButton.backgroundColor = .systemBlue
        recognizeButton.tintColor = .white
        recognizeButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        recognizeButton.layer.cornerRadius = 24
        recognizeButton.addTarget(self, action: #selector(startRecognitionTapped), for: .touchUpInside)
        recognizeButton.translatesAutoresizingMaskIntoConstraints = false
        recognizeSectionView.addSubview(recognizeButton)
        
        autoRecognizeLabel.text = "边写边识别"
        autoRecognizeLabel.font = .systemFont(ofSize: 14, weight: .medium)
        autoRecognizeLabel.textColor = .secondaryLabel
        autoRecognizeLabel.translatesAutoresizingMaskIntoConstraints = false
        recognizeSectionView.addSubview(autoRecognizeLabel)
        
        autoRecognizeSwitch.isOn = true
        autoRecognizeSwitch.translatesAutoresizingMaskIntoConstraints = false
        recognizeSectionView.addSubview(autoRecognizeSwitch)
        
        NSLayoutConstraint.activate([
            recognizeSectionView.topAnchor.constraint(equalTo: canvasActionBarView.bottomAnchor, constant: 16),
            recognizeSectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            recognizeSectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            recognizeSectionView.heightAnchor.constraint(equalToConstant: 48),
            
            recognizeButton.leadingAnchor.constraint(equalTo: recognizeSectionView.leadingAnchor),
            recognizeButton.topAnchor.constraint(equalTo: recognizeSectionView.topAnchor),
            recognizeButton.bottomAnchor.constraint(equalTo: recognizeSectionView.bottomAnchor),
            recognizeButton.widthAnchor.constraint(equalToConstant: 180),
            
            autoRecognizeSwitch.trailingAnchor.constraint(equalTo: recognizeSectionView.trailingAnchor),
            autoRecognizeSwitch.centerYAnchor.constraint(equalTo: recognizeSectionView.centerYAnchor),
            
            autoRecognizeLabel.trailingAnchor.constraint(equalTo: autoRecognizeSwitch.leadingAnchor, constant: -8),
            autoRecognizeLabel.centerYAnchor.constraint(equalTo: recognizeSectionView.centerYAnchor)
        ])
    }
    
    private func setupResultSection() {
        resultCardView.backgroundColor = .secondarySystemGroupedBackground
        resultCardView.layer.cornerRadius = 12
        resultCardView.layer.masksToBounds = true
        resultCardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(resultCardView)
        
        resultTitleLabel.text = "识别结果 (Text Recognition Result):"
        resultTitleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        resultTitleLabel.textColor = .systemBlue
        resultTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        resultCardView.addSubview(resultTitleLabel)
        
        resultTextView.font = .systemFont(ofSize: 18, weight: .bold)
        resultTextView.textColor = .label
        resultTextView.backgroundColor = .clear
        resultTextView.isEditable = false
        resultTextView.translatesAutoresizingMaskIntoConstraints = false
        resultCardView.addSubview(resultTextView)
        
        placeholderLabel.text = "书写后将自动呈现识别文字..."
        placeholderLabel.font = .systemFont(ofSize: 15)
        placeholderLabel.textColor = .tertiaryLabel
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        resultCardView.addSubview(placeholderLabel)
        
        candidatesScrollView.showsHorizontalScrollIndicator = false
        candidatesScrollView.translatesAutoresizingMaskIntoConstraints = false
        resultCardView.addSubview(candidatesScrollView)
        
        candidatesStackView.axis = .horizontal
        candidatesStackView.spacing = 8
        candidatesStackView.translatesAutoresizingMaskIntoConstraints = false
        candidatesScrollView.addSubview(candidatesStackView)
        
        copyResultButton.setTitle(" 复制文本", for: .normal)
        copyResultButton.setImage(UIImage(systemName: "doc.on.doc"), for: .normal)
        copyResultButton.tintColor = .systemBlue
        copyResultButton.addTarget(self, action: #selector(copyResultTapped), for: .touchUpInside)
        copyResultButton.translatesAutoresizingMaskIntoConstraints = false
        resultCardView.addSubview(copyResultButton)
        
        clearResultButton.setTitle(" 清空", for: .normal)
        clearResultButton.setImage(UIImage(systemName: "trash"), for: .normal)
        clearResultButton.tintColor = .systemRed
        clearResultButton.addTarget(self, action: #selector(clearResultTapped), for: .touchUpInside)
        clearResultButton.translatesAutoresizingMaskIntoConstraints = false
        resultCardView.addSubview(clearResultButton)
        
        NSLayoutConstraint.activate([
            resultCardView.topAnchor.constraint(equalTo: recognizeSectionView.bottomAnchor, constant: 16),
            resultCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            resultCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            resultTitleLabel.topAnchor.constraint(equalTo: resultCardView.topAnchor, constant: 12),
            resultTitleLabel.leadingAnchor.constraint(equalTo: resultCardView.leadingAnchor, constant: 12),
            resultTitleLabel.trailingAnchor.constraint(equalTo: resultCardView.trailingAnchor, constant: -12),
            
            resultTextView.topAnchor.constraint(equalTo: resultTitleLabel.bottomAnchor, constant: 6),
            resultTextView.leadingAnchor.constraint(equalTo: resultCardView.leadingAnchor, constant: 12),
            resultTextView.trailingAnchor.constraint(equalTo: resultCardView.trailingAnchor, constant: -12),
            resultTextView.heightAnchor.constraint(equalToConstant: 70),
            
            placeholderLabel.topAnchor.constraint(equalTo: resultTextView.topAnchor, constant: 8),
            placeholderLabel.leadingAnchor.constraint(equalTo: resultTextView.leadingAnchor, constant: 4),
            
            candidatesScrollView.topAnchor.constraint(equalTo: resultTextView.bottomAnchor, constant: 4),
            candidatesScrollView.leadingAnchor.constraint(equalTo: resultCardView.leadingAnchor, constant: 12),
            candidatesScrollView.trailingAnchor.constraint(equalTo: resultCardView.trailingAnchor, constant: -12),
            candidatesScrollView.heightAnchor.constraint(equalToConstant: 32),
            
            candidatesStackView.topAnchor.constraint(equalTo: candidatesScrollView.topAnchor),
            candidatesStackView.bottomAnchor.constraint(equalTo: candidatesScrollView.bottomAnchor),
            candidatesStackView.leadingAnchor.constraint(equalTo: candidatesScrollView.leadingAnchor),
            candidatesStackView.trailingAnchor.constraint(equalTo: candidatesScrollView.trailingAnchor),
            candidatesStackView.heightAnchor.constraint(equalTo: candidatesScrollView.heightAnchor),
            
            copyResultButton.topAnchor.constraint(equalTo: candidatesScrollView.bottomAnchor, constant: 8),
            copyResultButton.leadingAnchor.constraint(equalTo: resultCardView.leadingAnchor, constant: 12),
            copyResultButton.bottomAnchor.constraint(equalTo: resultCardView.bottomAnchor, constant: -12),
            
            clearResultButton.topAnchor.constraint(equalTo: candidatesScrollView.bottomAnchor, constant: 8),
            clearResultButton.trailingAnchor.constraint(equalTo: resultCardView.trailingAnchor, constant: -12),
            clearResultButton.bottomAnchor.constraint(equalTo: resultCardView.bottomAnchor, constant: -12)
        ])
    }
    
    private func setupNetworkDetailsSection() {
        networkCardView.backgroundColor = .secondarySystemGroupedBackground
        networkCardView.layer.cornerRadius = 12
        networkCardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(networkCardView)
        
        networkDetailsLabel.text = "引擎状态: 准备就绪"
        networkDetailsLabel.font = .systemFont(ofSize: 13)
        networkDetailsLabel.textColor = .secondaryLabel
        networkDetailsLabel.numberOfLines = 0
        networkDetailsLabel.translatesAutoresizingMaskIntoConstraints = false
        networkCardView.addSubview(networkDetailsLabel)
        
        NSLayoutConstraint.activate([
            networkCardView.topAnchor.constraint(equalTo: resultCardView.bottomAnchor, constant: 16),
            networkCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            networkCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            networkCardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
            
            networkDetailsLabel.topAnchor.constraint(equalTo: networkCardView.topAnchor, constant: 12),
            networkDetailsLabel.leadingAnchor.constraint(equalTo: networkCardView.leadingAnchor, constant: 12),
            networkDetailsLabel.trailingAnchor.constraint(equalTo: networkCardView.trailingAnchor, constant: -12),
            networkDetailsLabel.bottomAnchor.constraint(equalTo: networkCardView.bottomAnchor, constant: -12)
        ])
    }
    
    // MARK: - Handlers & Callbacks
    private func setupCanvasCallbacks() {
        canvasView.onStrokeEnded = { [weak self] in
            guard let self = self else { return }
            if self.autoRecognizeSwitch.isOn {
                self.autoRecognizeTimer?.invalidate()
                self.autoRecognizeTimer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: false, block: { [weak self] _ in
                    self?.performHandwritingRecognition()
                })
            }
        }
    }
    
    @objc private func closeTapped() {
        tapfeedback()
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func engineChanged() {
        currentEngineMode = RecognitionEngineMode.allCases[engineSegment.selectedSegmentIndex]
    }
    
    @objc private func langChanged() {
        currentLangMode = RecognitionLanguageMode.allCases[langSegment.selectedSegmentIndex]
    }
    
    @objc private func undoStrokeTapped() {
        canvasView.undo()
    }
    
    @objc private func clearCanvasTapped() {
        canvasView.clear()
        resultTextView.text = ""
        placeholderLabel.isHidden = false
        candidatesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        networkDetailsLabel.text = "引擎状态: 画布已清空"
    }
    
    @objc private func gridToggleChanged() {
        canvasView.showGridGuide = gridToggleSwitch.isOn
    }
    
    @objc private func startRecognitionTapped() {
        performHandwritingRecognition()
    }
    
    private func performHandwritingRecognition() {
        guard !canvasView.isEmpty else {
            resultTextView.text = ""
            placeholderLabel.isHidden = false
            networkDetailsLabel.text = "提示: 请先在上方画布中进行手写书写"
            return
        }
        
        guard let image = canvasView.exportImage() else { return }
        
        networkDetailsLabel.text = "正在识别中 (分析矢量笔画图像)..."
        
        manager.recognizeHandwriting(
            image: image,
            inkStrokes: canvasView.inkStrokes,
            engineMode: currentEngineMode,
            langMode: currentLangMode
        ) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let handwritingResult):
                self.renderResult(handwritingResult)
            case .failure(let error):
                self.networkDetailsLabel.text = "识别发生错误: \(error.localizedDescription)"
            }
        }
    }
    
    private func renderResult(_ result: HandwritingResult) {
        resultTextView.text = result.primaryText
        placeholderLabel.isHidden = !result.primaryText.isEmpty
        
        renderCandidates(result.candidates)
        
        var detailsText = """
        [引擎]: \(result.engineSource)
        [耗时]: \(String(format: "%.1f", result.recognitionTimeMs)) ms
        [置信度]: \(Int(result.confidence * 100))%
        """
        if let netDetails = result.networkDetails {
            detailsText += "\n\(netDetails)"
        }
        networkDetailsLabel.text = detailsText
    }
    
    private func renderCandidates(_ candidates: [String]) {
        candidatesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for cand in candidates {
            let chip = UIButton(type: .system)
            chip.setTitle(" \(cand) ", for: .normal)
            chip.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
            chip.backgroundColor = .systemGray5
            chip.setTitleColor(.label, for: .normal)
            chip.layer.cornerRadius = 12
            chip.contentEdgeInsets = UIEdgeInsets(top: 4, left: 10, bottom: 4, right: 10)
            chip.addAction(UIAction(handler: { [weak self] _ in
                self?.resultTextView.text = cand
                self?.placeholderLabel.isHidden = true
            }), for: .touchUpInside)
            candidatesStackView.addArrangedSubview(chip)
        }
    }
    
    @objc private func copyResultTapped() {
        guard let text = resultTextView.text, !text.isEmpty else { return }
        UIPasteboard.general.string = text
        let alert = UIAlertController(title: nil, message: "识别结果已复制到剪贴板", preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            alert.dismiss(animated: true)
        }
    }
    
    @objc private func clearResultTapped() {
        resultTextView.text = ""
        placeholderLabel.isHidden = false
        candidatesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }
}
