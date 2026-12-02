//
//  PATimerScheduler.swift
//  PACommonModule
//
//  Created by xuuuuuu on 2025/5/9.
//

import UIKit

class PATimerScheduler {
    private static var single = PATimerScheduler()
    
    public class func pa_sharedInstance() -> PATimerScheduler {
        PATimerScheduler.single
    }
    
    private let pa_clockController = PATimerController()
 
    private init() {}
 
    func pa_beginTimer(delay: TimeInterval, completion: @escaping () -> Void) {
        pa_clockController.pa_begin(delay: delay, completion: completion)
    }
 
    func pa_suspendTimer() {
        pa_clockController.pa_suspend()
    }
 
    func pa_continueTimer() {
        pa_clockController.pa_continue()
    }
 
    func pa_endTimer() {
        pa_clockController.pa_end()
    }
}

final class PATimerController {
    private var pa_clock: DispatchSourceTimer?
    private var pa_isPaused = false

    func pa_begin(delay: TimeInterval, completion: @escaping () -> Void) {
        let queue = DispatchQueue(label: PACoreConstants.bundleIdentifier)
        pa_clock?.cancel()

        pa_clock = DispatchSource.makeTimerSource(queue: queue)
        pa_clock?.schedule(deadline: .now() + delay)
        pa_clock?.setEventHandler { [weak self] in
            completion()
            self?.pa_end()
        }

        pa_isPaused = false
        pa_clock?.resume()
    }

    func pa_suspend() {
        guard !pa_isPaused, let timer = pa_clock else { return }
        timer.suspend()
        pa_isPaused = true
    }

    func pa_continue() {
        guard pa_isPaused, let timer = pa_clock else { return }
        timer.resume()
        pa_isPaused = false
    }

    func pa_end() {
        guard let timer = pa_clock else { return }
        timer.cancel()
        pa_clock = nil
        pa_isPaused = false
    }
}
