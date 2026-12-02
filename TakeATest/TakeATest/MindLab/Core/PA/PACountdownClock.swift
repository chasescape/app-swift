//
//  PACountdownClock.swift
//  GeoMapExplorer
//
//  Created by xuuuuuu on 2025/7/29.
//

import Foundation

class PACountdownClock {
    private var timer: Timer?
    private var totalSeconds: Int
    private var remainingSeconds: Int
    private var tickHandler: ((Int) -> Void)?
    private var completionHandler: (() -> Void)?
    
    var pa_isActive: Bool {
        timer != nil
    }
    
    init(pa_durationSeconds: Int) {
        self.totalSeconds = max(0, pa_durationSeconds)
        self.remainingSeconds = self.totalSeconds
    }
    
    /// 开始倒计时
    /// - Parameters:
    ///   - tick: 每秒回调，返回剩余秒数
    ///   - completion: 结束回调
    func pa_begin(tick: ((Int) -> Void)? = nil, completion: (() -> Void)? = nil) {
        pa_cancel()
        remainingSeconds = totalSeconds
        tickHandler = tick
        completionHandler = completion
        tickHandler?(remainingSeconds)
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.remainingSeconds -= 1
            if self.remainingSeconds > 0 {
                self.tickHandler?(self.remainingSeconds)
            } else {
                self.tickHandler?(0)
                self.completionHandler?()
                self.pa_cancel()
            }
        }
    }
    
    /// 停止定时器
    func pa_cancel() {
        timer?.invalidate()
        timer = nil
    }
    
    deinit {
        pa_cancel()
    }
}

class PARepeatingTimer {
    private var pa_clock: Timer?
    private var pa_period: TimeInterval
    private var pa_repeats: Bool
    private var pa_action: (() -> Void)?
    private(set) var pa_isActive = false

    init(interval: TimeInterval, repeats: Bool = true, handler: (() -> Void)? = nil) {
        pa_period = interval
        pa_repeats = repeats
        pa_action = handler
    }

    func pa_begin() {
        guard !pa_isActive else { return }
        pa_clock = Timer.scheduledTimer(withTimeInterval: pa_period, repeats: pa_repeats) { [weak self] _ in
            self?.pa_action?()
        }
        pa_isActive = true
    }

    func pa_suspend() {
        guard pa_isActive else { return }
        pa_clock?.invalidate()
        pa_clock = nil
        pa_isActive = false
    }

    func pa_continue() {
        pa_begin()
    }

    func pa_end() {
        pa_suspend()
    }

    func pa_trigger() {
        pa_action?()
    }

    deinit {
        pa_clock?.invalidate()
    }
}
