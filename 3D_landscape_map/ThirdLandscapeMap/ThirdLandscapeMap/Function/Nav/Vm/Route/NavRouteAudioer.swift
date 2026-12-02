//
//  NavRouteAudioer.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation
import AVFoundation

// MARK: - 协议定义

/// 导航语音播报提供者协议
/// 定义语音播报的核心功能接口，便于扩展和替换实现
protocol NavRouteAudioProvider: AnyObject {
    /// 是否正在播报
    var isSpeaking: Bool { get }
    
    /// 播报指定文本
    /// - Parameter text: 要播报的文本内容
    func speak(_ text: String)
    
    /// 暂停播报
    func pause()
    
    /// 恢复播报
    func resume()
    
    /// 停止播报
    func stop()
}

/// 导航语音播报代理
/// 用于监听播报状态变化
protocol NavRouteAudioerDelegate: AnyObject {
    /// 开始播报
    /// - Parameter text: 播报的文本内容
    func audioerDidStartSpeaking(_ text: String)
    
    /// 完成播报
    /// - Parameter text: 已播报的文本内容
    func audioerDidFinishSpeaking(_ text: String)
    
    /// 播报被暂停
    func audioerDidPause()
    
    /// 播报被恢复
    func audioerDidResume()
    
    /// 播报被停止
    func audioerDidStop()
}

// MARK: - 配置结构

/// 导航语音播报配置
/// 用于自定义语音播报参数
struct NavRouteAudioConfiguration {
    /// 语音语言代码，默认 "zh-CN"
    var language: String
    
    /// 语速，范围 0.0-1.0，默认 0.5
    var rate: Float
    
    /// 音调，范围 0.5-2.0，默认 1.0
    var pitchMultiplier: Float
    
    /// 音量，范围 0.0-1.0，默认 1.0
    var volume: Float
    
    /// 是否在播报新内容时自动停止当前播报，默认 true
    var autoStopOnNewSpeech: Bool
    
    /// 默认配置
    static let `default` = NavRouteAudioConfiguration(
        language: "zh-CN",
        rate: 0.5,
        pitchMultiplier: 1.0,
        volume: 1.0,
        autoStopOnNewSpeech: true
    )
}

// MARK: - 实现类

/// 导航语音播报器
/// 负责导航过程中的语音播报功能，支持自定义配置和状态监听
final class NavRouteAudioer: NSObject {
    
    // MARK: - 单例
    
    /// 共享实例
    static let shared = NavRouteAudioer()
    
    // MARK: - 属性
    
    /// 语音合成器
    private var synthesizer: AVSpeechSynthesizer!
    
    /// 当前配置
    private var configuration: NavRouteAudioConfiguration
    
    /// 代理
    weak var delegate: NavRouteAudioerDelegate?
    
    /// 当前播报的文本
    private var currentText: String?
    
    // MARK: - 初始化
    
    private override init() {
        self.configuration = .default
        super.init()
        setupAudioSession()
        setupSynthesizer()
    }
    
    // MARK: - 设置
    
    private func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
    }
    
    private func setupSynthesizer() {
        self.synthesizer = AVSpeechSynthesizer()
        self.synthesizer.delegate = self
    }
    
    // MARK: - 配置方法
    
    /// 更新配置
    /// - Parameter configuration: 新的配置
    /// - Returns: 自身实例，支持链式调用
    @discardableResult
    func configure(_ configuration: NavRouteAudioConfiguration) -> NavRouteAudioer {
        self.configuration = configuration
        return self
    }
    
    /// 更新语言
    /// - Parameter language: 语言代码，如 "zh-CN"
    /// - Returns: 自身实例，支持链式调用
    @discardableResult
    func setLanguage(_ language: String) -> NavRouteAudioer {
        self.configuration.language = language
        return self
    }
    
    /// 更新语速
    /// - Parameter rate: 语速，范围 0.0-1.0
    /// - Returns: 自身实例，支持链式调用
    @discardableResult
    func setRate(_ rate: Float) -> NavRouteAudioer {
        self.configuration.rate = max(0.0, min(1.0, rate))
        return self
    }
    
    /// 更新音调
    /// - Parameter pitch: 音调，范围 0.5-2.0
    /// - Returns: 自身实例，支持链式调用
    @discardableResult
    func setPitch(_ pitch: Float) -> NavRouteAudioer {
        self.configuration.pitchMultiplier = max(0.5, min(2.0, pitch))
        return self
    }
    
    /// 更新音量
    /// - Parameter volume: 音量，范围 0.0-1.0
    /// - Returns: 自身实例，支持链式调用
    @discardableResult
    func setVolume(_ volume: Float) -> NavRouteAudioer {
        self.configuration.volume = max(0.0, min(1.0, volume))
        return self
    }
    
    /// 设置是否自动停止
    /// - Parameter autoStop: 是否在播报新内容时自动停止当前播报
    /// - Returns: 自身实例，支持链式调用
    @discardableResult
    func setAutoStop(_ autoStop: Bool) -> NavRouteAudioer {
        self.configuration.autoStopOnNewSpeech = autoStop
        return self
    }
}

// MARK: - NavRouteAudioProvider

extension NavRouteAudioer: NavRouteAudioProvider {
    
    /// 是否正在播报
    var isSpeaking: Bool {
        return synthesizer.isSpeaking
    }
    
    /// 播报指定文本
    /// - Parameter text: 要播报的文本内容
    func speak(_ text: String) {
        guard !text.isEmpty else { return }
        
        // 如果配置了自动停止，且正在播报，则先停止
        if configuration.autoStopOnNewSpeech && isSpeaking {
            stop()
        }
        
        // 创建语音内容
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: configuration.language)
        utterance.rate = configuration.rate
        utterance.pitchMultiplier = configuration.pitchMultiplier
        utterance.volume = configuration.volume
        
        // 保存当前文本
        currentText = text
        
        // 开始播报
        synthesizer.speak(utterance)
    }
    
    /// 暂停播报
    func pause() {
        guard isSpeaking else { return }
        synthesizer.pauseSpeaking(at: .immediate)
    }
    
    /// 恢复播报
    func resume() {
        guard synthesizer.isPaused else { return }
        synthesizer.continueSpeaking()
    }
    
    /// 停止播报
    func stop() {
        guard isSpeaking || synthesizer.isPaused else { return }
        synthesizer.stopSpeaking(at: .immediate)
        currentText = nil
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension NavRouteAudioer: AVSpeechSynthesizerDelegate {
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        if let text = currentText {
            delegate?.audioerDidStartSpeaking(text)
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        if let text = currentText {
            delegate?.audioerDidFinishSpeaking(text)
            currentText = nil
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didPause utterance: AVSpeechUtterance) {
        delegate?.audioerDidPause()
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didContinue utterance: AVSpeechUtterance) {
        delegate?.audioerDidResume()
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        if currentText != nil {
            delegate?.audioerDidStop()
            currentText = nil
        }
    }
}
