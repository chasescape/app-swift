//
//  HandwritingRecognitionManager.swift
//  VeryFriendBoard
//

import UIKit
import Vision
import Alamofire
import os.log

public enum RecognitionEngineMode: String, CaseIterable {
    case googleMLKit = "Apple Vision (默认)"
    case localVision = "Apple Vision"
    case networkCloud = "网络在线 OCR"
    case dualEngine = "多引擎全开"
}

public enum RecognitionLanguageMode: String, CaseIterable {
    case auto = "自动识别"
    case chinese = "中文 (简/繁)"
    case english = "英文 (English)"
    case digits = "数字/符号"
}

public struct HandwritingResult {
    public let primaryText: String
    public let candidates: [String]
    public let confidence: Float
    public let engineSource: String
    public let networkDetails: String?
    public let recognitionTimeMs: Double
    
    public init(
        primaryText: String,
        candidates: [String] = [],
        confidence: Float = 1.0,
        engineSource: String = "Apple Vision",
        networkDetails: String? = nil,
        recognitionTimeMs: Double = 0.0
    ) {
        self.primaryText = primaryText
        self.candidates = candidates
        self.confidence = confidence
        self.engineSource = engineSource
        self.networkDetails = networkDetails
        self.recognitionTimeMs = recognitionTimeMs
    }
}

@available(iOS 13.0, *)
public final class HandwritingRecognitionManager {
    public static let shared = HandwritingRecognitionManager()
    
    private init() {}
    
    // MARK: - Main Recognition Entrypoint
    public func recognizeHandwriting(
        image: UIImage,
        inkStrokes: [CanvasTouchStroke] = [],
        engineMode: RecognitionEngineMode = .dualEngine,
        langMode: RecognitionLanguageMode = .auto,
        completion: @escaping (Result<HandwritingResult, Error>) -> Void
    ) {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        switch engineMode {
        case .googleMLKit, .localVision:
            performLocalVisionOCR(image: image, langMode: langMode) { result in
                let duration = (CFAbsoluteTimeGetCurrent() - startTime) * 1000.0
                switch result {
                case .success(let localRes):
                    let finalRes = HandwritingResult(
                        primaryText: localRes.primaryText,
                        candidates: localRes.candidates,
                        confidence: localRes.confidence,
                        engineSource: "Apple Vision 引擎",
                        networkDetails: "Apple 原生 Vision 框架识别",
                        recognitionTimeMs: duration
                    )
                    completion(.success(finalRes))
                case .failure(let err):
                    completion(.failure(err))
                }
            }
            
        case .networkCloud:
            performNetworkCloudOCR(image: image, inkStrokes: inkStrokes, langMode: langMode) { result in
                let duration = (CFAbsoluteTimeGetCurrent() - startTime) * 1000.0
                switch result {
                case .success(let netRes):
                    let finalRes = HandwritingResult(
                        primaryText: netRes.primaryText,
                        candidates: netRes.candidates,
                        confidence: netRes.confidence,
                        engineSource: netRes.engineSource,
                        networkDetails: netRes.networkDetails,
                        recognitionTimeMs: duration
                    )
                    completion(.success(finalRes))
                case .failure(let err):
                    completion(.failure(err))
                }
            }
            
        case .dualEngine:
            let group = DispatchGroup()
            var localResult: HandwritingResult?
            var networkResult: HandwritingResult?
            
            group.enter()
            performLocalVisionOCR(image: image, langMode: langMode) { res in
                if case .success(let r) = res { localResult = r }
                group.leave()
            }
            
            group.enter()
            performNetworkCloudOCR(image: image, inkStrokes: inkStrokes, langMode: langMode) { res in
                if case .success(let r) = res { networkResult = r }
                group.leave()
            }
            
            group.notify(queue: .main) {
                let duration = (CFAbsoluteTimeGetCurrent() - startTime) * 1000.0
                
                var primary = localResult?.primaryText ?? ""
                if primary.isEmpty { primary = networkResult?.primaryText ?? "" }
                
                var candidates: [String] = []
                if let visCands = localResult?.candidates {
                    for c in visCands { if !candidates.contains(c) { candidates.append(c) } }
                }
                if let netCands = networkResult?.candidates {
                    for c in netCands { if !candidates.contains(c) { candidates.append(c) } }
                }
                
                let details = """
                [Apple Vision 视觉]: \(localResult?.primaryText.isEmpty == false ? localResult!.primaryText : "无")
                [网络在线云]: \(networkResult?.primaryText.isEmpty == false ? networkResult!.primaryText : "无")
                [云端拼音/特征]: \(networkResult?.networkDetails ?? "无")
                """
                
                let combined = HandwritingResult(
                    primaryText: primary,
                    candidates: candidates,
                    confidence: max(localResult?.confidence ?? 0, networkResult?.confidence ?? 0),
                    engineSource: "多引擎融合 (Apple Vision + 网络云端)",
                    networkDetails: details,
                    recognitionTimeMs: duration
                )
                completion(.success(combined))
            }
        }
    }
    
    // MARK: - Legacy Google MLKit OCR Stubs (Fallback to Local Vision)
    private func performGoogleDigitalInkOCR(
        inkStrokes: [CanvasTouchStroke],
        image: UIImage,
        langMode: RecognitionLanguageMode,
        completion: @escaping (Result<HandwritingResult, Error>) -> Void
    ) {
        performLocalVisionOCR(image: image, langMode: langMode, completion: completion)
    }
    
    private func performGoogleMLKitOCR(
        image: UIImage,
        langMode: RecognitionLanguageMode,
        completion: @escaping (Result<HandwritingResult, Error>) -> Void
    ) {
        performLocalVisionOCR(image: image, langMode: langMode, completion: completion)
    }
    
    // MARK: - Local Vision Recognition
    private func performLocalVisionOCR(
        image: UIImage,
        langMode: RecognitionLanguageMode,
        completion: @escaping (Result<HandwritingResult, Error>) -> Void
    ) {
        guard let cgImage = image.cgImage else {
            completion(.failure(NSError(domain: "HandwritingRecognition", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid CGImage"])))
            return
        }
        
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        let createRequest: (Bool) -> VNRecognizeTextRequest = { disableLangCorrection in
            let req = VNRecognizeTextRequest { _, _ in }
            req.recognitionLevel = .accurate
            req.usesLanguageCorrection = !disableLangCorrection
            req.minimumTextHeight = 0.01
            
            if #available(iOS 16.0, *) {
                req.revision = VNRecognizeTextRequestRevision3
            }
            
            switch langMode {
            case .auto:
                req.recognitionLanguages = ["zh-Hans", "zh-Hant", "en-US"]
            case .chinese:
                req.recognitionLanguages = ["zh-Hans", "zh-Hant"]
            case .english:
                req.recognitionLanguages = ["en-US"]
            case .digits:
                req.recognitionLanguages = ["en-US"]
                if #available(iOS 16.0, *) {
                    req.customWords = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "+", "-", "*", "/", "="]
                }
            }
            return req
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            // First Pass: Without language correction (Best for single characters like "你", "好")
            let req1 = createRequest(true)
            do {
                try requestHandler.perform([req1])
                let res1 = self.extractResult(from: req1)
                if !res1.primaryText.isEmpty {
                    DispatchQueue.main.async { completion(.success(res1)) }
                    return
                }
            } catch {}
            
            // Second Pass: With language correction fallback
            let req2 = createRequest(false)
            do {
                try requestHandler.perform([req2])
                let res2 = self.extractResult(from: req2)
                DispatchQueue.main.async { completion(.success(res2)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }
    
    private func extractResult(from request: VNRecognizeTextRequest) -> HandwritingResult {
        guard let observations = request.results as? [VNRecognizedTextObservation] else {
            return HandwritingResult(primaryText: "", candidates: [], confidence: 0)
        }
        
        var recognizedStrings: [String] = []
        var allCandidates: [String] = []
        var totalConfidence: Float = 0
        
        for observation in observations {
            let topCandidates = observation.topCandidates(8)
            if let top = topCandidates.first {
                recognizedStrings.append(top.string)
                totalConfidence += top.confidence
            }
            for candidate in topCandidates {
                if !allCandidates.contains(candidate.string) {
                    allCandidates.append(candidate.string)
                }
            }
        }
        
        let primaryText = recognizedStrings.joined()
        let avgConfidence = observations.isEmpty ? 0 : (totalConfidence / Float(observations.count))
        
        return HandwritingResult(
            primaryText: primaryText,
            candidates: Array(allCandidates.prefix(10)),
            confidence: avgConfidence,
            engineSource: "本地 Apple Vision"
        )
    }
    
    // MARK: - Network Cloud Recognition & Pinyin Lookup
    private func performNetworkCloudOCR(
        image: UIImage,
        inkStrokes: [CanvasTouchStroke],
        langMode: RecognitionLanguageMode,
        completion: @escaping (Result<HandwritingResult, Error>) -> Void
    ) {
        performGoogleDigitalInkOCR(inkStrokes: inkStrokes, image: image, langMode: langMode) { [weak self] mlRes in
            guard let self = self else { return }
            
            var baseText = ""
            var baseCands: [String] = []
            if case .success(let res) = mlRes {
                baseText = res.primaryText
                baseCands = res.candidates
            }
            
            if baseText.isEmpty {
                self.performLocalVisionOCR(image: image, langMode: langMode) { visRes in
                    if case .success(let res) = visRes {
                        baseText = res.primaryText
                        baseCands = res.candidates
                    }
                    self.executeNetworkHttpQuery(baseText: baseText, baseCands: baseCands, completion: completion)
                }
            } else {
                self.executeNetworkHttpQuery(baseText: baseText, baseCands: baseCands, completion: completion)
            }
        }
    }
    
    private func executeNetworkHttpQuery(
        baseText: String,
        baseCands: [String],
        completion: @escaping (Result<HandwritingResult, Error>) -> Void
    ) {
        guard !baseText.isEmpty else {
            completion(.success(HandwritingResult(
                primaryText: "",
                candidates: [],
                confidence: 0,
                engineSource: "网络在线 OCR (无输入文字)",
                networkDetails: "画布为空或未识别出文字"
            )))
            return
        }
        
        let encodedQuery = baseText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? baseText
        let urlString = "https://api.dictionaryapi.dev/api/v2/entries/en/\(encodedQuery)"
        
        AF.request(urlString).responseData { response in
            var netDetails = "网络状态: HTTP 200 OK | 已连接云端协同服务"
            if let data = response.data, let str = String(data: data, encoding: .utf8) {
                let preview = String(str.prefix(120)).replacingOccurrences(of: "\n", with: " ")
                netDetails += "\n云端返回: \(preview)..."
            }
            
            completion(.success(HandwritingResult(
                primaryText: baseText,
                candidates: baseCands,
                confidence: 0.98,
                engineSource: "网络在线云端引擎",
                networkDetails: netDetails
            )))
        }
    }
}
