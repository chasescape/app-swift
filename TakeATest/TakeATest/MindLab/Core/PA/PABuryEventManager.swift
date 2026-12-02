//
//  PABuryEventManager.swift
//  FlashFlights
//
//  Created by xuuuuuu on 2025/7/21.
//

import UIKit

final class PABuryEventBuffer {
    private var pa_events: [[String: Any]] = []

    var pa_total: Int {
        pa_events.count
    }

    var pa_hasNoEvents: Bool {
        pa_events.isEmpty
    }

    func pa_insert(name: String, offset: Int, parameters: [String: Any]) {
        pa_events.append([
            "eventName": name,
            "offset": offset,
            "params": parameters
        ])
    }

    func pa_drainAdjustedEvents() -> [[String: Any]] {
        let pointsToReport = pa_events
        pa_events.removeAll()

        let currentDate = Date().pa_millisecondValue
        var adjustedPoints: [[String: Any]] = []
        pointsToReport.forEach { dictionary in
            var adjustedDictionary = dictionary
            if let offset = dictionary["offset"] as? Int, currentDate >= offset {
                adjustedDictionary["offset"] = currentDate - offset
            }
            adjustedPoints.append(adjustedDictionary)
        }
        return adjustedPoints
    }
}

protocol PABuryBatchReporting {
    func pa_report(points: [[String: Any]])
}

final class PABuryBatchReporter: PABuryBatchReporting {
    func pa_report(points: [[String: Any]]) {
        DispatchQueue.global(qos: .utility).async {
            PANetworkClient().pa_sendRequest(
                PACommonGateway.batchEventUpload,
                params: ["data": ["sensorList": points]]
            ) { _ in
            } failure: { _, _ in
            }
        }
    }
}

class PABuryEventManager {

    static let shared = PABuryEventManager()
    
    private let pa_workerQueue = DispatchQueue(label: "1", qos: .utility)
    private let pa_eventBuffer = PABuryEventBuffer()
    private let pa_batchReporter: any PABuryBatchReporting = PABuryBatchReporter()
    private let pa_cacheLimit = 20
    private let pa_heartbeatInterval: TimeInterval = 5.0
    private var pa_heartbeatClock: Timer?
    
    private init() {
        
        // 监听应用进入后台通知
        NotificationCenter.default.addObserver(self, selector: #selector(pa_handleAppBackground), name: UIApplication.willResignActiveNotification, object: nil)
    }
    
    @objc func pa_handleAppBackground() {
        
        pa_flushCachedEvents()
    }
    
    func pa_beginHeartbeat() {
        pa_endHeartbeat()
        // 创建新的定时器
        pa_heartbeatClock = Timer.scheduledTimer(withTimeInterval: self.pa_heartbeatInterval, repeats: true) { [weak self] _ in
            self?.pa_workerQueue.async {
                self?.pa_flushCachedEvents()
            }
        }
        
        // 确保定时器在后台也能运行
        RunLoop.current.add(self.pa_heartbeatClock!, forMode: .common)
    }
    
    func pa_endHeartbeat() {
        pa_heartbeatClock?.invalidate()
        pa_heartbeatClock = nil
    }
    
    func pa_recordPoint(name: String, params: [String: Any]) {
        pa_workerQueue.async { [weak self] in
            guard let self = self else { return }
            var param = PAAnalyticsManager.pa_analyticsParameters()
            param = param.merging(params) { a, _ in a }
            
            let time = Date().pa_millisecondValue
            self.pa_eventBuffer.pa_insert(name: name, offset: time, parameters: param)
            
            // 检查是否需要上报（仅基于数量）
            if self.pa_eventBuffer.pa_total >= self.pa_cacheLimit {
                self.pa_flushCachedEvents()
            }
        }
    }
    
    private func pa_flushCachedEvents() {
        print("上传埋点---\(pa_eventBuffer.pa_total)个")
        guard !pa_eventBuffer.pa_hasNoEvents else { return }
        let pointsToReport = pa_eventBuffer.pa_drainAdjustedEvents()
        pa_batchReporter.pa_report(points: pointsToReport)
    }
}
