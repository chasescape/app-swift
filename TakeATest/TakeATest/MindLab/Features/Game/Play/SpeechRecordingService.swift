import AVFoundation
import Speech

final class SpeechRecordingService {
    enum ServiceError: LocalizedError {
        case permissionDenied
        case recognizerUnavailable
        case recordingFailed

        var errorDescription: String? {
            switch self {
            case .permissionDenied: return "请在系统设置中允许麦克风和语音识别权限"
            case .recognizerUnavailable: return "当前无法使用语音识别，请稍后重试"
            case .recordingFailed: return "录音启动失败，请重试"
            }
        }
    }

    private let audioEngine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var finishCompletion: ((String) -> Void)?
    private var tapInstalled = false
    private(set) var transcript = ""
    private(set) var isRecording = false

    func start(onTranscript: @escaping (String) -> Void, onError: @escaping (Error) -> Void) {
        requestPermissions { [weak self] granted in
            guard let self else { return }
            guard granted else {
                DispatchQueue.main.async { onError(ServiceError.permissionDenied) }
                return
            }
            DispatchQueue.main.async {
                do {
                    try self.startEngine(onTranscript: onTranscript, onError: onError)
                } catch {
                    onError(error)
                }
            }
        }
    }

    func finish(completion: @escaping (String) -> Void) {
        guard isRecording else {
            completion(transcript)
            return
        }
        isRecording = false
        finishCompletion = completion
        audioEngine.stop()
        removeInputTapIfNeeded()
        request?.endAudio()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.completeIfNeeded()
        }
    }

    func pause() {
        guard isRecording, audioEngine.isRunning else { return }
        audioEngine.pause()
    }

    func resume() {
        guard isRecording, !audioEngine.isRunning else { return }
        try? audioEngine.start()
    }

    func stopImmediately() {
        isRecording = false
        if audioEngine.isRunning { audioEngine.stop() }
        removeInputTapIfNeeded()
        recognitionTask?.cancel()
        recognitionTask = nil
        request = nil
        finishCompletion = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func requestPermissions(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { speechStatus in
            guard speechStatus == .authorized else {
                completion(false)
                return
            }
            if #available(iOS 17.0, *) {
                AVAudioApplication.requestRecordPermission { microphoneGranted in
                    completion(microphoneGranted)
                }
            } else {
                AVAudioSession.sharedInstance().requestRecordPermission { microphoneGranted in
                    completion(microphoneGranted)
                }
            }
        }
    }

    private func startEngine(onTranscript: @escaping (String) -> Void, onError: @escaping (Error) -> Void) throws {
        guard recognizer?.isAvailable == true else { throw ServiceError.recognizerUnavailable }
        stopImmediately()
        transcript = ""

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        if #available(iOS 16.0, *) {
            request.addsPunctuation = false
        }
        self.request = request

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        guard format.sampleRate > 0 else { throw ServiceError.recordingFailed }
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }
        tapInstalled = true

        recognitionTask = recognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result {
                self.transcript = result.bestTranscription.formattedString
                DispatchQueue.main.async { onTranscript(self.transcript) }
                if result.isFinal { DispatchQueue.main.async { self.completeIfNeeded() } }
            }
            if let error, self.isRecording {
                self.isRecording = false
                DispatchQueue.main.async { onError(error) }
            }
        }

        audioEngine.prepare()
        try audioEngine.start()
        isRecording = true
    }

    private func completeIfNeeded() {
        guard let completion = finishCompletion else { return }
        finishCompletion = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        request = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        completion(transcript)
    }

    private func removeInputTapIfNeeded() {
        guard tapInstalled else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        tapInstalled = false
    }
}
