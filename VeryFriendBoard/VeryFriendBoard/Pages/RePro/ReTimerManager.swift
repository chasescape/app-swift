//
//  ReTimerManager.swift
//  Demo
//
//  Created by xmiles on 13/7/2026.
//

import Foundation
import VeryFriendlyBoardBaseSDK

class ReTimerManager {
    static let shared = ReTimerManager()
    static let timeUpdateNotification = Notification.Name(/* ReTimerManagerTimeUpdate */ "36aB/PSz2b7KdNp8jYHJMEC/t7e/+mUyvTSek9P541U=".qr_decrypt())
    
    private var timer: Timer?
    private var remainingTime: Int = 359999 // 59:59:99
    
    private init() {
        startTimer()
    }
    
    func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.remainingTime > 0 {
                self.remainingTime -= 1
                self.notifyUpdate()
            } else {
                self.timer?.invalidate()
            }
        }
    }
    
    private func notifyUpdate() {
        let minutes = remainingTime / 6000
        let seconds = (remainingTime % 6000) / 100
        let centiseconds = remainingTime % 100
        
        let userInfo: [String: Any] = [
            /* minutes */ "f8aw1TKKq591WkEHGanazA==".qr_decrypt(): minutes,
            /* seconds */ "MlFr0YB1xkQHlBDV1gNmlQ==".qr_decrypt(): seconds,
            /* centiseconds */ "391kndo1muN0FLUCnx4RZQ==".qr_decrypt(): centiseconds
        ]
        NotificationCenter.default.post(name: ReTimerManager.timeUpdateNotification, object: nil, userInfo: userInfo)
    }
    
    func getRemainingTime() -> (Int, Int, Int) {
        let minutes = remainingTime / 6000
        let seconds = (remainingTime % 6000) / 100
        let centiseconds = remainingTime % 100
        return (minutes, seconds, centiseconds)
    }
}
