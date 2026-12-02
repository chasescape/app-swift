//
//  SpeechToTextManager.swift
//  BoardKeyMainKit
//

import Foundation
import Speech
import AVFoundation
import os.log

public enum SpeechToTextStatus: String {
    case listening = "listening"
    case notListening = "notListening"
    case unavailable = "unavailable"
    case available = "available"
    case done = "done"
    case doneNoResult = "doneNoResult"
}

public struct LocaleInfo: Identifiable, Hashable {
    public var id: String { identifier }
    public let identifier: String
    public let displayName: String
    public let isCantonese: Bool
    
    public init(identifier: String, displayName: String, isCantonese: Bool = false) {
        self.identifier = identifier
        self.displayName = displayName
        self.isCantonese = isCantonese
    }
}

public struct SpeechRecognitionWords: Codable {
    public let recognizedWords: String
    public let recognizedPhrases: [String]?
    public let confidence: Decimal
}

public struct SpeechRecognitionResult: Codable {
    public let alternates: [SpeechRecognitionWords]
    public let resultType: Int // 0: partial, 2: finalResult
}

// MARK: - SpeechResultAggregator
private class SpeechResultAggregator {
    private var speechTranscriptions: [SFTranscription]
    private var previousTranscriptions: [[SFTranscription]]
    private let isFinal: Bool
    private let interimFinal: Bool
    
    init() {
        speechTranscriptions = []
        previousTranscriptions = []
        isFinal = false
        interimFinal = false
    }
    
    init(withTranscriptions: [SFTranscription], final: Bool, maybeFinal: Bool) {
        speechTranscriptions = []
        speechTranscriptions.append(contentsOf: withTranscriptions)
        previousTranscriptions = []
        isFinal = final
        interimFinal = maybeFinal
    }
    
    init(withTranscriptions: [SFTranscription], existingTranscriptions: [[SFTranscription]], final: Bool, maybeFinal: Bool) {
        speechTranscriptions = []
        speechTranscriptions.append(contentsOf: withTranscriptions)
        previousTranscriptions = []
        previousTranscriptions.append(contentsOf: existingTranscriptions)
        isFinal = final
        interimFinal = maybeFinal
    }
    
    public func addResult(_ newResult: [SFTranscription], isFinal: Bool, maybeFinal: Bool) -> SpeechResultAggregator {
        if isEmpty {
            return SpeechResultAggregator(withTranscriptions: newResult, final: isFinal, maybeFinal: interimFinal)
        }
        if !maybeFinal && interimFinal {
            previousTranscriptions.append(speechTranscriptions)
        }
        return SpeechResultAggregator(withTranscriptions: newResult, existingTranscriptions: previousTranscriptions, final: isFinal, maybeFinal: maybeFinal)
    }
    
    public var isEmpty: Bool {
        return speechTranscriptions.isEmpty
    }
    
    public var hasPreviousTranscriptions: Bool {
        return !previousTranscriptions.isEmpty
    }
    
    public var results: SpeechRecognitionResult {
        var speechWords: [SpeechRecognitionWords] = []
        if hasPreviousTranscriptions {
            var lowestConfidence: Decimal = 1.0
            var aggregatePhrase = ""
            var recognizedPhrases: [String] = []
            for previousTranscription in previousTranscriptions {
                if let transcription = previousTranscription.first {
                    recognizedPhrases.append(transcription.formattedString)
                    lowestConfidence = min(lowestConfidence, confidenceIn(transcription))
                    if aggregatePhrase.count > 0 && aggregatePhrase.last != " " {
                        aggregatePhrase += " "
                    }
                    aggregatePhrase += transcription.formattedString
                }
            }
            if let transcription = speechTranscriptions.first {
                recognizedPhrases.append(transcription.formattedString)
                lowestConfidence = min(lowestConfidence, confidenceIn(transcription))
                if aggregatePhrase.count > 0 && aggregatePhrase.last != " " {
                    aggregatePhrase += " "
                }
                aggregatePhrase += transcription.formattedString
            }
            speechWords.append(SpeechRecognitionWords(recognizedWords: aggregatePhrase, recognizedPhrases: recognizedPhrases, confidence: lowestConfidence))
        }
        for transcription in speechTranscriptions {
            let words = SpeechRecognitionWords(
                recognizedWords: transcription.formattedString,
                recognizedPhrases: nil,
                confidence: confidenceIn(transcription)
            )
            speechWords.append(words)
        }
        return SpeechRecognitionResult(alternates: speechWords, resultType: isFinal ? 2 : 0)
    }
    
    private func confidenceIn(_ transcription: SFTranscription) -> Decimal {
        guard transcription.segments.count > 0 else { return 0 }
        var totalConfidence: Float = 0.0
        for segment in transcription.segments {
            totalConfidence += segment.confidence
        }
        let avgConfidence: Float = totalConfidence / Float(transcription.segments.count)
        let confidence: Float = (avgConfidence * 1000).rounded() / 1000
        return Decimal(string: String(describing: confidence)) ?? 0
    }
}

// MARK: - SpeechToTextManager
@available(iOS 13.0, *)
public final class SpeechToTextManager: NSObject {
    public static let shared = SpeechToTextManager()
    
    public var onStatusChanged: ((SpeechToTextStatus) -> Void)?
    public var onResult: ((_ text: String, _ isFinal: Bool) -> Void)?
    public var onError: ((_ errorMessage: String) -> Void)?
    public var onSoundLevelChanged: ((_ decibels: Float) -> Void)?
    
    public private(set) var isListening: Bool = false
    public private(set) var currentLocale: Locale = Locale.current
    
    private var recognizer: SFSpeechRecognizer?
    private var audioEngine: AVAudioEngine?
    private var inputNode: AVAudioInputNode?
    private var currentRequest: SFSpeechAudioBufferRecognitionRequest?
    private var currentTask: SFSpeechRecognitionTask?
    
    private var rememberedAudioCategory: AVAudioSession.Category?
    private var rememberedAudioCategoryOptions: AVAudioSession.CategoryOptions?
    private let audioSession = AVAudioSession.sharedInstance()
    private var aggregateResults = SpeechResultAggregator()
    private let busForNodeTap = 0
    private let speechBufferSize: AVAudioFrameCount = 1024
    
    private override init() {
        super.init()
    }
    
    // MARK: - Permissions
    public func checkPermissions() -> (speechAuth: SFSpeechRecognizerAuthorizationStatus, micAuth: AVAudioSession.RecordPermission) {
        return (SFSpeechRecognizer.authorizationStatus(), audioSession.recordPermission)
    }
    
    /**
     请求语音功能所需的权限（依次检查/请求 2 种授权状态）：
     1. 语音识别权限 (`SFSpeechRecognizer.requestAuthorization`)
     2. 麦克风录音权限 (`AVAudioSession.sharedInstance().requestRecordPermission`)
     
     - Parameter completion: 权限请求回调，仅当两种权限均授权成功时返回 true，否则返回 false
     */
    public func requestPermissions(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { speechStatus in
            guard speechStatus == .authorized else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            self.audioSession.requestRecordPermission { micGranted in
                DispatchQueue.main.async {
                    completion(micGranted)
                }
            }
        }
    }
    
    // MARK: - Locales
    public func getSupportedLocales() -> [LocaleInfo] {
        let locales = SFSpeechRecognizer.supportedLocales()
        var list: [LocaleInfo] = []
        
        let currentId = Locale.current.identifier
        
        // Add dedicated Sichuanese entry mapped to zh-CN engine
        list.append(LocaleInfo(identifier: "zh-CN-sichuan", displayName: "四川话 / 西南官话 (zh-CN)"))
        
        for locale in locales {
            let identifier = locale.identifier
            let isCantonese = identifier.contains("HK") || identifier.lowercased().contains("yue") || identifier == "zh-HK" || identifier == "zh_HK"
            let isShanghainese = identifier.lowercased().contains("wuu") || identifier == "wuu-CN" || identifier == "wuu_CN"
            var name = Locale.current.localizedString(forIdentifier: identifier) ?? identifier
            if isShanghainese {
                name = "上海话 / 吴语 (\(identifier))"
            } else if isCantonese {
                name += " (粤语/广东话)"
            } else if identifier == "zh-CN" || identifier == "zh_CN" {
                name = "普通话 / 简体中文 (\(identifier))"
            } else if identifier == "zh-TW" || identifier == "zh_TW" {
                name += " (国语/繁体)"
            }
            list.append(LocaleInfo(identifier: identifier, displayName: name, isCantonese: isCantonese))
        }
        
        // Sort: Shanghainese, Cantonese, Sichuanese, Mandarin & Current locale first
        list.sort { l1, l2 in
            if l1.identifier == currentId { return true }
            if l2.identifier == currentId { return false }
            if l1.identifier == "wuu-CN" && l2.identifier != "wuu-CN" { return true }
            if l2.identifier == "wuu-CN" && l1.identifier != "wuu-CN" { return false }
            if l1.isCantonese && !l2.isCantonese { return true }
            if !l1.isCantonese && l2.isCantonese { return false }
            if l1.identifier == "zh-CN-sichuan" && l2.identifier != "zh-CN-sichuan" { return true }
            if l2.identifier == "zh-CN-sichuan" && l1.identifier != "zh-CN-sichuan" { return false }
            if l1.identifier.hasPrefix("zh") && !l2.identifier.hasPrefix("zh") { return true }
            if !l1.identifier.hasPrefix("zh") && l2.identifier.hasPrefix("zh") { return false }
            return l1.displayName < l2.displayName
        }
        return list
    }
    
    public func supportsOnDeviceRecognition(for localeIdentifier: String? = nil) -> Bool {
        let rawLoc = localeIdentifier ?? currentLocale.identifier
        let realLoc = rawLoc == "zh-CN-sichuan" ? "zh-CN" : rawLoc
        let loc = Locale(identifier: realLoc)
        guard let tempRecognizer = SFSpeechRecognizer(locale: loc) else { return false }
        return tempRecognizer.supportsOnDeviceRecognition
    }
    
    // MARK: - Start Listening
    public func startListening(
        localeIdentifier: String? = nil,
        onDevice: Bool = false,
        autoPunctuation: Bool = true,
        completion: @escaping (Bool, String?) -> Void
    ) {
        // Apple does not expose microphone input to custom keyboard extensions,
        // even when RequestsOpenAccess is enabled. Avoid starting AVAudioEngine
        // in an environment where it can only fail with an opaque AVFAudio error.
        guard Bundle.main.bundleURL.pathExtension.lowercased() != "appex" else {
            completion(false, "iOS 不允许第三方键盘扩展访问麦克风，请在主 App 中完成语音输入")
            return
        }

        if isListening {
            completion(false, "Speech recognizer is already running")
            return
        }
        
        let targetIdentifier = localeIdentifier ?? Locale.current.identifier
        let realIdentifier = (targetIdentifier == "zh-CN-sichuan") ? "zh-CN" : targetIdentifier
        currentLocale = Locale(identifier: realIdentifier)
        recognizer = SFSpeechRecognizer(locale: currentLocale)
        
        guard let recognizer = recognizer, recognizer.isAvailable else {
            completion(false, "Speech recognizer unavailable for locale: \(targetIdentifier)")
            return
        }
        
        recognizer.delegate = self
        
        if onDevice && !recognizer.supportsOnDeviceRecognition {
            completion(false, "On-device recognition is not supported for locale: \(targetIdentifier)")
            return
        }
        
        do {
            rememberedAudioCategory = audioSession.category
            rememberedAudioCategoryOptions = audioSession.categoryOptions
            
            do {
                try audioSession.setCategory(.record, mode: .measurement, options: [.allowBluetooth])
            } catch {
                try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
            }
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            
            if #available(iOS 13.0, *) {
                try? audioSession.setAllowHapticsAndSystemSoundsDuringRecording(true)
            }
        } catch {
            completion(false, "Audio session configuration failed: \(error.localizedDescription)")
            return
        }
        
        audioEngine = AVAudioEngine()
        guard let engine = audioEngine else {
            completion(false, "Could not create AVAudioEngine")
            return
        }
        inputNode = engine.inputNode
        guard let inputNode = inputNode else {
            completion(false, "No audio input node available")
            return
        }
        
        currentRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let request = currentRequest else {
            completion(false, "Failed to create recognition request")
            return
        }
        
        request.shouldReportPartialResults = true
        if onDevice {
            request.requiresOnDeviceRecognition = true
        }
        request.taskHint = .dictation
        
        if targetIdentifier == "zh-CN-sichuan" {
            request.contextualStrings = ["四川话", "成都话", "重庆话", "巴适", "要得", "雄起", "搞快点", "安逸", "耍子", "晓得", "抓子", "摆冷门"]
        }
        
        if #available(iOS 16.0, *) {
            request.addsPunctuation = autoPunctuation
        }
        
        aggregateResults = SpeechResultAggregator()
        currentTask = recognizer.recognitionTask(with: request, delegate: self)
        
        let recordingFormat = inputNode.outputFormat(forBus: busForNodeTap)
        guard recordingFormat.sampleRate > 0 && recordingFormat.channelCount > 0 else {
            stopCurrentListen()
            completion(false, "Audio engine start failed: Invalid audio input format")
            return
        }
        
        inputNode.installTap(onBus: busForNodeTap, bufferSize: speechBufferSize, format: recordingFormat) { [weak self] (buffer, when) in
            self?.currentRequest?.append(buffer)
            self?.updateSoundLevel(buffer: buffer)
        }
        
        do {
            engine.prepare()
            try engine.start()
            isListening = true
            notifyStatus(.listening)
            completion(true, nil)
        } catch {
            stopCurrentListen()
            completion(false, "Audio engine start failed: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Stop / Cancel Listening
    public func stopListening() {
        guard isListening else { return }
        currentTask?.finish()
        stopCurrentListen()
    }
    
    public func cancelListening() {
        guard isListening else { return }
        currentTask?.cancel()
        stopCurrentListen()
    }
    
    private func stopCurrentListen() {
        currentRequest?.endAudio()
        
        if let engine = audioEngine {
            if engine.isRunning {
                engine.stop()
            }
            inputNode?.removeTap(onBus: busForNodeTap)
            engine.reset()
        }
        
        do {
            if let cat = rememberedAudioCategory, let opts = rememberedAudioCategoryOptions {
                try audioSession.setCategory(cat, options: opts)
            }
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            os_log("Failed to restore audio session", type: .error)
        }
        
        isListening = false
        notifyStatus(.done)
        
        currentRequest = nil
        currentTask = nil
        audioEngine = nil
        inputNode = nil
    }
    
    private func updateSoundLevel(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }
        let channelDataValue = channelData.pointee
        let frameLength = Float(buffer.frameLength)
        guard frameLength > 0 else { return }
        
        let strideVal = buffer.stride
        var sum: Float = 0
        for i in stride(from: 0, to: Int(buffer.frameLength), by: strideVal) {
            let sample = channelDataValue[i]
            sum += sample * sample
        }
        let rms = sqrt(sum / frameLength)
        let avgPower = 20 * log10(max(rms, 0.00001))
        
        DispatchQueue.main.async { [weak self] in
            self?.onSoundLevelChanged?(avgPower)
        }
    }
    
    private func notifyStatus(_ status: SpeechToTextStatus) {
        DispatchQueue.main.async { [weak self] in
            self?.onStatusChanged?(status)
        }
    }
    
    private func handleResult(_ transcriptions: [SFTranscription], isFinal: Bool, maybeFinal: Bool) {
        aggregateResults = aggregateResults.addResult(transcriptions, isFinal: isFinal, maybeFinal: maybeFinal)
        let res = aggregateResults.results
        let recognizedText = res.alternates.first?.recognizedWords ?? ""
        
        DispatchQueue.main.async { [weak self] in
            self?.onResult?(recognizedText, isFinal)
        }
    }
}

// MARK: - SFSpeechRecognizerDelegate
@available(iOS 13.0, *)
extension SpeechToTextManager: SFSpeechRecognizerDelegate {
    public func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        notifyStatus(available ? .available : .unavailable)
    }
}

// MARK: - SFSpeechRecognitionTaskDelegate
@available(iOS 13.0, *)
extension SpeechToTextManager: SFSpeechRecognitionTaskDelegate {
    public func speechRecognitionTaskFinishedReadingAudio(_ task: SFSpeechRecognitionTask) {
        notifyStatus(.notListening)
    }
    
    public func speechRecognitionTaskWasCancelled(_ task: SFSpeechRecognitionTask) {
        notifyStatus(.notListening)
    }
    
    public func speechRecognitionTask(_ task: SFSpeechRecognitionTask, didFinishSuccessfully successfully: Bool) {
        if !successfully {
            notifyStatus(.doneNoResult)
            if let err = task.error {
                DispatchQueue.main.async { [weak self] in
                    self?.onError?(err.localizedDescription)
                }
            }
        }
        if isListening {
            stopCurrentListen()
        }
    }
    
    public func speechRecognitionTask(_ task: SFSpeechRecognitionTask, didHypothesizeTranscription transcription: SFTranscription) {
        handleResult([transcription], isFinal: false, maybeFinal: false)
    }
    
    public func speechRecognitionTask(_ task: SFSpeechRecognitionTask, didFinishRecognition recognitionResult: SFSpeechRecognitionResult) {
        var pseudoFinal = false
        if #available(iOS 14.0, *) {
            pseudoFinal = recognitionResult.speechRecognitionMetadata != nil
        }
        handleResult(recognitionResult.transcriptions, isFinal: recognitionResult.isFinal, maybeFinal: pseudoFinal)
    }
}
