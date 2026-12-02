import UIKit
import SnapKit
import Kingfisher

extension GamePlayViewController {
    func showPathMemory(_ config: PathMemoryConfig) {
        pathMemoryOptionButtons.removeAll()
        bottomButton.isHidden = true
        setScrollBottomInset(16)
        guard let firstImageURL = config.mediaImageURLs.first else { return }

        let normalizedAnswerType = config.answerType?.lowercased() ?? ""
        let hasOptions = !config.options.isEmpty
        let hasTextInput = !hasOptions && (
            normalizedAnswerType.contains("input")
                || normalizedAnswerType.contains("text")
                || normalizedAnswerType.contains("number")
                || normalizedAnswerType.contains("digit")
                || normalizedAnswerType.contains("numeric")
        )
        let requiresAnswer = hasOptions || hasTextInput
        let defersQuestionUntilLastImage = config.mediaImageURLs.count > 1
        var deferredQuestionViews: [UIView] = []

        let card = WhiteCardView()
        let timeLabel = UILabel()
        let defaultSeconds = max(0.1, config.displaySeconds ?? 3)
        timeLabel.text = defaultSeconds < 2
            ? String(format: "%.1f秒", defaultSeconds)
            : "\(Int(ceil(defaultSeconds)))秒"
        timeLabel.font = UIFont(name: "PingFangSC-Regular", size: 13) ?? .systemFont(ofSize: 13)
        timeLabel.textColor = UIColor(hex: 0x555555)
        timeLabel.textAlignment = .center
        let progress = UIProgressView(progressViewStyle: .default)
        progress.progressTintColor = .black
        progress.trackTintColor = UIColor(hex: 0xE7E7E7)
        progress.progress = 1
        let memoryContentView = UIImageView()
        memoryContentView.contentMode = .scaleAspectFit
        memoryContentView.clipsToBounds = true
        memoryContentView.kf.setImage(with: firstImageURL)
        [timeLabel, progress, memoryContentView].forEach { card.addSubview($0) }
        card.snp.makeConstraints { $0.height.equalTo(297) }
        timeLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(29)
            make.left.right.equalToSuperview().inset(16)
        }
        progress.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(57)
            make.centerX.equalToSuperview()
            make.width.equalTo(180)
            make.height.equalTo(6)
        }
        memoryContentView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(69)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(218)
        }
        contentStack.addArrangedSubview(card)
        let previewQuestion = promptLabel(config.question)
        previewQuestion.font = UIFont(name: "PingFangSC-Semibold", size: 18)
            ?? .systemFont(ofSize: 18, weight: .semibold)
        previewQuestion.textAlignment = .left
        previewQuestion.isHidden = defersQuestionUntilLastImage
        contentStack.addArrangedSubview(previewQuestion)
        contentStack.setCustomSpacing(12, after: previewQuestion)
        deferredQuestionViews.append(previewQuestion)

        if hasOptions {
            for (index, option) in config.options.enumerated() {
                let button = UIButton(type: .custom)
                let optionLetter = String(Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")[index % 26])
                configurePathMemoryOption(
                    on: button,
                    letter: optionLetter,
                    text: option.text ?? option.id
                )
                button.backgroundColor = .white
                button.layer.cornerRadius = 16
                button.layer.cornerCurve = .continuous
                button.isHidden = defersQuestionUntilLastImage
                button.snp.makeConstraints { $0.height.equalTo(56) }
                button.addAction(UIAction { [weak self] _ in
                    guard let self else { return }
                    if config.supportsMultipleSelection {
                        if self.pathMemorySelectedIds.contains(option.id) {
                            self.pathMemorySelectedIds.remove(option.id)
                        } else if self.pathMemorySelectedIds.count < config.requiredSelectionCount {
                            self.pathMemorySelectedIds.insert(option.id)
                        }
                        self.selectedChoiceId = self.pathMemorySelectedIds.sorted().joined(separator: "|")
                    } else {
                        self.pathMemorySelectedIds = [option.id]
                        self.selectedChoiceId = option.id
                    }
                    self.pathMemoryOptionButtons.enumerated().forEach { optionIndex, optionButton in
                        guard config.options.indices.contains(optionIndex) else { return }
                        let selected = self.pathMemorySelectedIds.contains(config.options[optionIndex].id)
                        optionButton.backgroundColor = selected ? UIColor(hex: 0x16B8FF) : .white
                        self.setPathMemoryOptionSelected(optionButton, isSelected: selected)
                        optionButton.accessibilityTraits = selected ? [.button, .selected] : .button
                    }
                    self.pathMemorySelectionHintLabel?.isHidden = true
                    self.setPathMemorySubmitEnabled(!self.pathMemorySelectedIds.isEmpty)
                }, for: .touchUpInside)
                pathMemoryOptionButtons.append(button)
                contentStack.addArrangedSubview(button)
                contentStack.setCustomSpacing(12, after: button)
                deferredQuestionViews.append(button)
            }
            if config.supportsMultipleSelection {
                let hint = UILabel()
                hint.font = .systemFont(ofSize: 13)
                hint.textColor = UIColor(hex: 0xC74832)
                hint.textAlignment = .center
                hint.isHidden = true
                contentStack.addArrangedSubview(hint)
                deferredQuestionViews.append(hint)
                pathMemorySelectionHintLabel = hint
            }
            addPathMemorySubmitButton(allowsEmptyAnswer: !viewModel.isLastStageInCurrentLevel)
            if let submitButton = pathMemorySubmitButton {
                submitButton.isHidden = defersQuestionUntilLastImage
                deferredQuestionViews.append(submitButton)
            }
        } else if hasTextInput {
            let answerField = UITextField()
            answerField.placeholder = "请输入..."
            answerField.keyboardType = normalizedAnswerType.contains("number")
                || normalizedAnswerType.contains("digit")
                || normalizedAnswerType.contains("numeric")
                ? .numberPad
                : .default
            answerField.returnKeyType = .done
            answerField.font = UIFont(name: "PingFangSC-Regular", size: 15) ?? .systemFont(ofSize: 15)
            answerField.textColor = UIColor(hex: 0x151515)
            answerField.backgroundColor = .white
            answerField.layer.cornerRadius = 8
            answerField.isHidden = defersQuestionUntilLastImage
            answerField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
            answerField.leftViewMode = .always
            answerField.addTarget(self, action: #selector(pathMemoryAnswerChanged(_:)), for: .editingChanged)
            answerField.snp.makeConstraints { $0.height.equalTo(48) }
            contentStack.addArrangedSubview(answerField)
            deferredQuestionViews.append(answerField)
            addPathMemorySubmitButton(allowsEmptyAnswer: !viewModel.isLastStageInCurrentLevel)
            if let submitButton = pathMemorySubmitButton {
                submitButton.isHidden = defersQuestionUntilLastImage
                deferredQuestionViews.append(submitButton)
            }
        }

        countdownTimer?.invalidate()
        let tickInterval = 1.0 / 30.0
        let itemDurations = config.mediaImageURLs.indices.map { index in
            config.mediaDurations.indices.contains(index)
                ? max(0.1, config.mediaDurations[index])
                : defaultSeconds
        }
        let totalSeconds = itemDurations.reduce(0, +)
        var elapsedSeconds = 0.0
        var displayedImageIndex = 0
        var hasRevealedQuestion = !defersQuestionUntilLastImage
        countdownTimer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { [weak self] activeTimer in
            guard let self, case .playing = self.stage else { return }
            elapsedSeconds = min(totalSeconds, elapsedSeconds + tickInterval)
            var activeItemSeconds = defaultSeconds
            var itemElapsed = elapsedSeconds.truncatingRemainder(dividingBy: defaultSeconds)
            if !itemDurations.isEmpty {
                var elapsedBeforeItem = 0.0
                var activeIndex = 0
                for (index, duration) in itemDurations.enumerated() {
                    if elapsedSeconds < elapsedBeforeItem + duration || index == itemDurations.count - 1 {
                        activeIndex = index
                        activeItemSeconds = duration
                        itemElapsed = max(0, elapsedSeconds - elapsedBeforeItem)
                        break
                    }
                    elapsedBeforeItem += duration
                }
                if activeIndex != displayedImageIndex,
                   config.mediaImageURLs.indices.contains(activeIndex) {
                    displayedImageIndex = activeIndex
                    memoryContentView.kf.setImage(with: config.mediaImageURLs[activeIndex])
                }
                if activeIndex == config.mediaImageURLs.count - 1, !hasRevealedQuestion {
                    hasRevealedQuestion = true
                    deferredQuestionViews.forEach { $0.isHidden = false }
                    self.view.layoutIfNeeded()
                }
            }
            let itemRemaining = max(0, activeItemSeconds - itemElapsed)
            timeLabel.text = activeItemSeconds < 2
                ? String(format: "%.1f秒", itemRemaining)
                : "\(Int(ceil(itemRemaining)))秒"
            progress.setProgress(Float(itemRemaining / activeItemSeconds), animated: false)
            guard elapsedSeconds >= totalSeconds else { return }
            activeTimer.invalidate()
            self.countdownTimer = nil
            if hasOptions || hasTextInput {
                // 作答环节为限时提交：选择题未选、文本题未输入，或答案错误，
                // 都会在倒计时结束时进入错误结果。
                self.submitCurrentLevel()
            } else if !requiresAnswer {
                let elapsed = Date().timeIntervalSince(self.levelStartDate ?? Date())
                self.viewModel.submit(levelResult: GameLevelResult(
                    levelId: self.level.levelId,
                    score: 100,
                    correctCount: 0,
                    wrongCount: 0,
                    elapsedSeconds: elapsed,
                    payload: ["autoAdvanced": "true"]
                ))
            }
        }
    }

    @objc func pathMemoryAnswerChanged(_ sender: UITextField) {
        selectedChoiceId = sender.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasAnswer = !(selectedChoiceId ?? "").isEmpty
        setPathMemorySubmitEnabled(hasAnswer)
    }

    func addPathMemorySubmitButton(allowsEmptyAnswer: Bool = false) {
        let button = UIButton(type: .system)
        var config = bottomButton.configuration ?? .filled()
        config.title = "确定"
        config.baseForegroundColor = .white
        config.baseBackgroundColor = allowsEmptyAnswer ? .black : UIColor.black.withAlphaComponent(0.35)
        button.configuration = config
        button.isEnabled = allowsEmptyAnswer
        button.addTarget(self, action: #selector(didTapBottomButton), for: .touchUpInside)
        button.snp.makeConstraints { $0.height.equalTo(54) }
        contentStack.addArrangedSubview(button)
        contentStack.setCustomSpacing(16, after: button)
        pathMemorySubmitButton = button
    }

    func setPathMemorySubmitEnabled(_ enabled: Bool) {
        pathMemorySubmitButton?.isEnabled = enabled
        pathMemorySubmitButton?.configuration?.baseBackgroundColor = enabled
            ? .black
            : UIColor.black.withAlphaComponent(0.35)
    }

    func showPathMemorySelectionHint(remaining: Int) {
        pathMemorySelectionHintLabel?.text = "还需要选择\(remaining)项"
        pathMemorySelectionHintLabel?.isHidden = false
    }

    @objc func dismissAnswerKeyboard() {
        view.endEditing(true)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var touchedView: UIView? = touch.view
        while let currentView = touchedView {
            if currentView is UIControl { return false }
            touchedView = currentView.superview
        }
        return true
    }

    func configurePathMemoryOption(on button: UIButton, letter: String, text: String) {
        let letterLabel = UILabel()
        letterLabel.tag = 101
        letterLabel.text = letter
        letterLabel.font = .systemFont(ofSize: 18, weight: .black)
        letterLabel.textColor = UIColor(hex: 0x151515)

        let divider = UIView()
        divider.backgroundColor = UIColor.black.withAlphaComponent(0.1)
        let pixelWidth = 1 / max(view.traitCollection.displayScale, 1)
        divider.snp.makeConstraints { make in
            make.width.equalTo(pixelWidth)
            make.height.equalTo(20)
        }

        let optionLabel = UILabel()
        optionLabel.tag = 102
        optionLabel.text = text
        optionLabel.font = UIFont(name: "PingFangSC-Regular", size: 15) ?? .systemFont(ofSize: 15)
        optionLabel.textColor = UIColor(hex: 0x151515)

        let row = UIStackView(arrangedSubviews: [letterLabel, divider, optionLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        row.isUserInteractionEnabled = false
        button.addSubview(row)
        row.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.right.lessThanOrEqualToSuperview().inset(16)
        }
    }

    func setPathMemoryOptionSelected(_ button: UIButton, isSelected: Bool) {
        let color = isSelected ? UIColor.white : UIColor(hex: 0x151515)
        (button.viewWithTag(101) as? UILabel)?.textColor = color
        (button.viewWithTag(102) as? UILabel)?.textColor = color
    }

}
