//
//  PABuryReporter.swift
//  PACommonModule
//
//  Created by xuuuuuu on 2025/5/9.
//

import UIKit

protocol PAEventReporting {
    func pa_reportEvent(parameters: [String: Any])
    func pa_reportCommonBehavior(parameters: [String: Any])
}

final class PAEventReporter: PAEventReporting {
    func pa_reportEvent(parameters: [String: Any]) {
        PANetworkClient().pa_sendRequest(PACommonGateway.newUploadSAEvent, params: parameters) { _ in
        } failure: { _, _ in
        }
    }

    func pa_reportCommonBehavior(parameters: [String: Any]) {
        PANetworkClient().pa_sendRequest(PACommonGateway.uploadCommonBehavior, params: parameters) { _ in
        } failure: { _, _ in
        }
    }
}

final class PAEventPayloadBuilder {
    private let pa_parameterSource: any PAAnalyticsParameterProviding

    init(
        parameterProvider: any PAAnalyticsParameterProviding = PAAnalyticsParameterProvider()
    ) {
        pa_parameterSource = parameterProvider
    }

    func pa_appLaunchPayload(isFromBackground: Bool) -> [String: Any] {
        let commonParameters = pa_parameterSource.pa_baseParameters()
        var innerParameters: [String: Any] = ["$resume_from_background": isFromBackground]
        commonParameters.forEach { key, value in
            innerParameters[key] = value
        }
        return ["data": [
            "eventName": "$AppStart",
            "params": innerParameters
        ]]
    }

    func pa_intervalPayload() -> [String: Any] {
        ["data": [
            "eventName": "sdk_heartbeat",
            "params": pa_parameterSource.pa_baseParameters()
        ]]
    }

    func pa_foregroundEventPayload() -> [String: Any] {
        ["data": [
            "eventName": "sdk_heartbeat_qiantai",
            "params": pa_parameterSource.pa_baseParameters()
        ]]
    }

    func pa_behaviorPayload(code: Int) -> [String: Any] {
        ["data": ["code": code, "value": "1"]]
    }
}

class PABuryReporter: NSObject {
    
    static var eventUploadHeartbeatCount:Int = 0
    
    private static var single = PABuryReporter()

    private static let pa_payloadBuilder = PAEventPayloadBuilder()
    private static let pa_eventReporter: any PAEventReporting = PAEventReporter()
    
    public class func pa_sharedInstance() -> PABuryReporter {
        PABuryReporter.single
    }
    
    lazy var timeWillResignActive:Int = {
        return Date().pa_currentTime
    }()
    lazy var timeDidBecomeActive:Int = {
        return Date().pa_currentTime
    }()
    
    private var heartbreatUploadTimer:PARepeatingTimer?
    
    static func pa_register(){
        
        //启动埋点(保证调用该方法前已经完成网络授权)
        pa_reportAppLaunch(isFromBackground: false)
        
        pa_scheduleAppReporting()
        
        NotificationCenter.default.addObserver(PABuryReporter.pa_sharedInstance(), selector: #selector(pa_enterBackground(_:)), name: UIApplication.didEnterBackgroundNotification, object: nil)
        
        NotificationCenter.default.addObserver(PABuryReporter.pa_sharedInstance(), selector: #selector(pa_enterForeground(_:)), name: UIApplication.willEnterForegroundNotification, object: nil)
    }
    
    static func pa_enterForeground(){
        
        guard let heartbeatTime = PARuntimeContext.default().pa_heartbeatInterval else { return }
        if heartbeatTime == 0 {
            return
        }
        
        //针对首日
        if PAUserDefaultsStore.pa_firstVisitDate == nil || PAUserDefaultsStore.pa_firstVisitDate == Date.pa_formattedDate() {
            //下次进来重置
            if heartbeatTime == PAUserDefaultsStore.pa_reportInterval {
                PAUserDefaultsStore.pa_reportInterval = 0
            }
            
            
            if (heartbeatTime - PAUserDefaultsStore.pa_reportInterval) > 0 {
                
                PABuryReporter.pa_sharedInstance().heartbreatUploadTimer = PARepeatingTimer(interval: 1,handler: {
                    
                    var uploadTimingSecond = PAUserDefaultsStore.pa_reportInterval
                    uploadTimingSecond += 1
                    PAUserDefaultsStore.pa_reportInterval = uploadTimingSecond
                    
                    let remainingSecond = heartbeatTime - uploadTimingSecond
                    
                    debugPrint("=========\(remainingSecond)")
                    
                    if remainingSecond <= 0 {
                        //停止定时器
                        PABuryReporter.pa_sharedInstance().heartbreatUploadTimer?.pa_end()
                        
                        pa_reportForegroundHeartbeat()
                        
                    }
                    
                })
                PABuryReporter.pa_sharedInstance().heartbreatUploadTimer?.pa_begin()
            }
        }
        
    }
    
    @objc func pa_enterBackground(_ notification : NotificationCenter) {
        
        PABuryReporter.pa_sharedInstance().timeWillResignActive = Date().pa_currentTime
        
        PATimerScheduler.pa_sharedInstance().pa_suspendTimer()
        
        PABuryReporter.pa_sharedInstance().heartbreatUploadTimer?.pa_suspend()
        
        
    }
    @objc func pa_enterForeground(_ notification : NotificationCenter) {
        
        PABuryReporter.pa_sharedInstance().timeDidBecomeActive = Date().pa_currentTime
        
        PATimerScheduler.pa_sharedInstance().pa_continueTimer()
        
        //从后台回到前台（后台时间超过30s） 事件上报
        if PABuryReporter.pa_sharedInstance().timeDidBecomeActive - PABuryReporter.pa_sharedInstance().timeWillResignActive >= 30 {
            PABuryReporter.pa_reportAppLaunch(isFromBackground: true)
        }
        
        PABuryReporter.pa_sharedInstance().heartbreatUploadTimer?.pa_continue()
    }
    
    ///定时上报事件
    static func pa_scheduleAppReporting(){
        
        eventUploadHeartbeatCount += 1
        
        let delaySecond = eventUploadHeartbeatCount > 1 ? (60 * 25) : (60 * 5)
        PATimerScheduler.pa_sharedInstance().pa_beginTimer(delay:TimeInterval(delaySecond)) {
        
            //上报
            PABuryReporter.pa_reportTiming()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {//添加延时是为了解决下一个定时器不会回调问题
                self.pa_scheduleAppReporting()
            }
            
        }
    }
    
    //app 启动 isFromBackground 是否从后台回前台
    static func pa_reportAppLaunch(isFromBackground:Bool = false) {
        let parameters = pa_payloadBuilder.pa_appLaunchPayload(isFromBackground: isFromBackground)
        pa_eventReporter.pa_reportEvent(parameters: parameters)
    }
    
    //sdk_heartbeat
    static func pa_reportTiming() {
        let parameters = pa_payloadBuilder.pa_intervalPayload()
        pa_eventReporter.pa_reportEvent(parameters: parameters)
    }
    
    static func pa_reportForegroundHeartbeat() {
        
        pa_reportForegroundEvent()
        
        guard let code = Int("11614") else {
            return
        }
        
        if !PARuntimeContext.default().pa_customCodeList.contains("\(code)") {
            return
        }
        
        
        let parameters = pa_payloadBuilder.pa_behaviorPayload(code: code)
        pa_eventReporter.pa_reportCommonBehavior(parameters: parameters)
    }
    
    /// 埋点上报
    static func pa_reportForegroundEvent(){
        let parameters = pa_payloadBuilder.pa_foregroundEventPayload()
        pa_eventReporter.pa_reportEvent(parameters: parameters)
    }
    
}
