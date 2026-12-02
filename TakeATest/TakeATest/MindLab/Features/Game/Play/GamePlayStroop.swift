import UIKit
import SnapKit

extension GamePlayViewController {
    func showStroopBoard(_ config: StroopConfig) {
        timer?.invalidate()
        stroopAnswerFields.removeAll()
        recordingStatusView.isHidden = !config.recordsAudio
        if config.recordsAudio {
            recordingStatusLabel.text = "正在录音中…"
            bottomButton.isHidden = false
            bottomButton.isEnabled = true
            bottomButton.setTitle("已读完", for: .normal)
            bottomButton.configuration?.baseBackgroundColor = .black
            setScrollBottomInset(126)
            startStroopSpeechRecognition(config)
        } else {
            bottomButton.isHidden = level.level != 10
            bottomButton.isEnabled = false
            bottomButton.setTitle("确定", for: .normal)
            bottomButton.configuration?.baseBackgroundColor = UIColor.black.withAlphaComponent(0.35)
        }
        let card = WhiteCardView()
        card.layer.cornerRadius = 10

        let exercise = stroopExerciseView(config)
        let hintText: String
        if level.level == 10 {
            hintText = "记住字母M和字母O出现的次数"
        } else if level.level == 6 {
            hintText = "请快速读出成语中文字的颜色"
        } else {
            hintText = "请从左到右读出文字的颜色"
        }
        let hint = promptLabel(hintText)
        hint.textColor = .secondaryLabel
        hint.font = .systemFont(ofSize: 11, weight: .medium)
        let arranged: [UIView]
        if level.level == 10 {
            arranged = [exercise, hint]
        } else {
            let timerLabel = UILabel()
            timerLabel.font = .systemFont(ofSize: 13, weight: .medium)
            timerLabel.textColor = UIColor(hex: 0x555555)
            timerLabel.textAlignment = .center
            stroopTimerLabel = timerLabel
            let progress = UIProgressView(progressViewStyle: .default)
            progress.trackTintColor = UIColor(hex: 0xE9E9E9)
            progress.progressTintColor = .black
            progress.layer.cornerRadius = 2
            progress.clipsToBounds = true
            stroopProgressView = progress
            let progressWrapper = UIView()
            progressWrapper.addSubview(progress)
            progress.snp.makeConstraints { make in
                make.center.equalToSuperview()
                make.width.equalTo(164)
            }
            progressWrapper.snp.makeConstraints { $0.height.equalTo(4) }
            arranged = [timerLabel, progressWrapper, exercise, hint]
        }
        let stack = UIStackView(arrangedSubviews: arranged)
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 18
        exercise.snp.makeConstraints { $0.height.greaterThanOrEqualTo(230) }
        card.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(24)
            make.left.right.equalToSuperview().inset(26)
        }
        contentStack.addArrangedSubview(card)

        if level.level == 10 {
            startStroopLetterFlash()
        } else if level.level == 1 {
            startStroopRotation(values: config.items.map(\.text), secondsPerValue: 3)
        } else if level.level == 6 {
            startStroopRotation(values: ["白纸黑字", "紫气东来", "青红皂白", "黑白分明", "万紫千红"], secondsPerValue: 5)
        } else {
            startStroopCountdown(seconds: level.durationSeconds ?? 10)
        }
    }

    func stroopExerciseView(_ config: StroopConfig) -> UIView {
        let container = UIView()
        if level.level == 1 || level.level == 6 || level.level == 10 {
            let label = UILabel()
            label.textAlignment = .center
            label.font = .systemFont(ofSize: level.level == 6 ? 34 : 42, weight: .heavy)
            label.textColor = UIColor(hex: 0x18A7EF)
            stroopDisplayLabel = label
            container.addSubview(label)
            label.snp.makeConstraints { $0.center.equalToSuperview() }
        } else {
            let columns: Int
            switch level.level {
            case 2: columns = 3
            case 3, 7: columns = 3
            case 4, 8: columns = 4
            default: columns = 5
            }
            let rows = Int(ceil(Double(config.items.count) / Double(columns)))
            let grid = UIStackView()
            grid.axis = .vertical
            grid.distribution = .fillEqually
            grid.spacing = level.level >= 5 ? 6 : 12
            for rowIndex in 0..<rows {
                let row = UIStackView()
                row.axis = .horizontal
                row.distribution = .fillEqually
                row.spacing = 6
                for column in 0..<columns {
                    let index = rowIndex * columns + column
                    let label = UILabel()
                    label.textAlignment = .center
                    if config.items.indices.contains(index) {
                        let item = config.items[index]
                        label.text = item.text
                        label.textColor = UIColor(hex: UInt32(item.displayColorHex.dropFirst(), radix: 16) ?? 0x111111)
                    }
                    let size: CGFloat = columns == 5 ? 22 : (columns == 4 ? 25 : 29)
                    label.font = .systemFont(ofSize: size, weight: .heavy)
                    row.addArrangedSubview(label)
                }
                grid.addArrangedSubview(row)
            }
            container.addSubview(grid)
            grid.snp.makeConstraints { make in
                make.center.equalToSuperview()
                make.left.right.equalToSuperview()
                make.height.equalTo(min(CGFloat(rows) * 50, 220))
            }
        }
        return container
    }

    func startStroopCountdown(seconds: Int, completion: (() -> Void)? = nil) {
        timer?.invalidate()
        stroopTotalSeconds = seconds
        stroopRemainingSeconds = seconds
        updateStroopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] activeTimer in
            guard let self, case .playing = self.stage else { return }
            self.stroopRemainingSeconds -= 1
            self.updateStroopTimer()
            if self.stroopRemainingSeconds <= 0 {
                activeTimer.invalidate()
                self.timer = nil
                if let completion {
                    completion()
                } else {
                    self.finishSpeechRecognitionAndSubmit()
                }
            }
        }
    }

    func startStroopSpeechRecognition(_ config: StroopConfig) {
        stroopTranscript = ""
        stroopExpectedSpeech = expectedStroopSpeech(for: config)
        speechRecordingService.start { [weak self] transcript in
            self?.stroopTranscript = transcript
        } onError: { [weak self] error in
            guard let self else { return }
            self.recordingStatusLabel.text = "录音未开启"
            self.bottomButton.isEnabled = false
            self.bottomButton.configuration?.baseBackgroundColor = UIColor.black.withAlphaComponent(0.35)
            let alert = UIAlertController(title: "无法使用语音识别", message: error.localizedDescription, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "知道了", style: .default))
            self.present(alert, animated: true)
        }
    }

    func finishSpeechRecognitionAndSubmit() {
        guard case .stroop(let config) = level.config, config.recordsAudio else {
            submitCurrentLevel()
            return
        }
        timer?.invalidate()
        timer = nil
        bottomButton.isEnabled = false
        recordingStatusLabel.text = "正在识别…"
        speechRecordingService.finish { [weak self] transcript in
            guard let self, case .playing = self.stage else { return }
            self.stroopTranscript = transcript
            self.recordingStatusLabel.text = "识别完成"
            self.submitCurrentLevel()
        }
    }

    func expectedStroopSpeech(for config: StroopConfig) -> String {
        if level.level == 6 {
            return Array(repeating: ["红", "绿", "黄", "蓝"], count: 5).flatMap { $0 }.joined()
        }
        return config.items.map(\.correctColorName).joined()
    }

    func speechMatchesExpectedAnswer() -> Bool {
        func normalized(_ text: String) -> String {
            var value = text
            ["红", "蓝", "绿", "黄", "黑", "白", "紫"].forEach { color in
                value = value.replacingOccurrences(of: "\(color)色", with: color)
            }
            let allowed = Set("红蓝绿黄黑白紫")
            return String(value.filter { allowed.contains($0) })
        }
        let recognized = normalized(stroopTranscript)
        let expected = normalized(stroopExpectedSpeech)
        return !expected.isEmpty && recognized == expected
    }

    func updateStroopTimer() {
        stroopTimerLabel?.text = "\(max(stroopRemainingSeconds, 0))秒"
        let elapsed = stroopTotalSeconds - stroopRemainingSeconds
        stroopProgressView?.setProgress(Float(elapsed) / Float(max(stroopTotalSeconds, 1)), animated: true)
    }

    func startStroopRotation(values: [String], secondsPerValue: Int) {
        stroopRotationValues = values
        stroopRotationIndex = 0
        stroopRotationSecondsPerValue = secondsPerValue
        showCurrentStroopRotationValue()
    }

    func showCurrentStroopRotationValue() {
        guard stroopRotationValues.indices.contains(stroopRotationIndex) else {
            finishSpeechRecognitionAndSubmit()
            return
        }

        let value = stroopRotationValues[stroopRotationIndex]
        if level.level == 6 {
            let attributed = NSMutableAttributedString(string: value)
            let colors: [UIColor] = [.systemRed, .systemGreen, .systemYellow, UIColor(hex: 0x18A7EF)]
            for position in 0..<attributed.length {
                attributed.addAttribute(.foregroundColor, value: colors[position % colors.count], range: NSRange(location: position, length: 1))
            }
            stroopDisplayLabel?.attributedText = attributed
        } else {
            stroopDisplayLabel?.text = value
        }

        if level.level == 1,
           case .stroop(let config) = level.config,
           config.items.indices.contains(stroopRotationIndex) {
            let item = config.items[stroopRotationIndex]
            stroopDisplayLabel?.textColor = UIColor(hex: UInt32(item.displayColorHex.dropFirst(), radix: 16) ?? 0x111111)
        }

        startStroopCountdown(seconds: stroopRotationSecondsPerValue) { [weak self] in
            self?.advanceStroopRotation()
        }
    }

    func advanceStroopRotation() {
        timer?.invalidate()
        timer = nil
        stroopRotationIndex += 1

        if stroopRotationIndex < stroopRotationValues.count {
            showCurrentStroopRotationValue()
        } else {
            finishSpeechRecognitionAndSubmit()
        }
    }

    func startStroopLetterFlash() {
        var index = 0
        stroopDisplayLabel?.text = ""
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] activeTimer in
            guard let self, case .playing = self.stage else { return }
            guard index < self.stroopLetterSequence.count else {
                activeTimer.invalidate()
                self.timer = nil
                self.showStroopAnswerInput()
                return
            }
            self.stroopDisplayLabel?.text = String(self.stroopLetterSequence[index])
            self.stroopDisplayLabel?.textColor = index.isMultiple(of: 2) ? UIColor(hex: 0x18A7EF) : .black
            index += 1
        }
    }

    func showStroopAnswerInput() {
        bottomButton.isHidden = false
        bottomButton.isEnabled = false
        bottomButton.configuration?.baseBackgroundColor = UIColor.black.withAlphaComponent(0.35)
        replaceContent {
            let card = WhiteCardView()
            card.layer.cornerRadius = 10
            let form = UIStackView()
            form.axis = .vertical
            form.spacing = 16
            [("M一共出现", "12"), ("O一共出现", "8")].forEach { title, _ in
                let row = UIStackView()
                row.axis = .horizontal
                row.alignment = .center
                row.spacing = 10
                let label = UILabel()
                label.text = title
                label.font = .systemFont(ofSize: 17, weight: .medium)
                let field = UITextField()
                field.backgroundColor = UIColor(hex: 0xF1F1F1)
                field.layer.cornerRadius = 10
                field.textAlignment = .center
                field.font = .systemFont(ofSize: 24, weight: .bold)
                field.keyboardType = .numberPad
                field.addTarget(self, action: #selector(stroopAnswerChanged), for: .editingChanged)
                field.snp.makeConstraints { make in
                    make.width.equalTo(62)
                    make.height.equalTo(48)
                }
                let suffix = UILabel()
                suffix.text = "次"
                suffix.font = .systemFont(ofSize: 17, weight: .medium)
                row.addArrangedSubview(label)
                row.addArrangedSubview(field)
                row.addArrangedSubview(suffix)
                self.stroopAnswerFields.append(field)
                form.addArrangedSubview(row)
            }
            card.addSubview(form)
            form.snp.makeConstraints { make in
                make.center.equalToSuperview()
                make.left.right.equalToSuperview().inset(48)
            }
            card.snp.makeConstraints { $0.height.equalTo(330) }
            contentStack.addArrangedSubview(card)
        }
    }

    @objc func stroopAnswerChanged() {
        let ready = stroopAnswerFields.allSatisfy { !($0.text ?? "").isEmpty }
        bottomButton.isEnabled = ready
        bottomButton.configuration?.baseBackgroundColor = ready ? .black : UIColor.black.withAlphaComponent(0.35)
    }

}
