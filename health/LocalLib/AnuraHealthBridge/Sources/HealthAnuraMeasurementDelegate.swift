import AnuraCore
import Foundation
import UIKit

public protocol HealthAnuraMeasuringHost: AnyObject {
    func anuraDidUpdateHeartRate(_ bpm: Int)
    /// SDK 光线质量 1~5（对应自带星星数）
    func anuraDidUpdateLighting(_ quality: Int)
    /// 人脸已对准并进入校准 / 就绪 / 测量阶段
    func anuraDidUpdateFaceLock(_ locked: Bool)
    /// SDK 人脸/光线约束警告（已转中文），约每秒最多一次
    func anuraDidGetConstraintsWarning(_ message: String)
    func anuraDidStartMeasuring(duration: TimeInterval)
    /// 采集结束、数据已全部提交，服务器结果还在路上
    func anuraDidFinishCapturing()
    func anuraDidCompleteMeasurement()
    func anuraDidFail(_ message: String)
    func anuraStartupFailed()
}

/// 与 Sample `MeasurementDelegate` 对齐（网络 + WebSocket；结果交给宿主，不弹 Demo 结果页）
@objcMembers
final class HealthAnuraMeasurementDelegate: NSObject, AnuraMeasurementDelegate {
    private let api: DeepAffexMiniAPIProtocol
    private var resultsSubscriber: MeasurementResultsSubscriber!
    weak var host: HealthAnuraMeasuringHost?
    weak var measurementController: AnuraMeasurementViewController?
    /// 采集结束后测量页会被关掉，解码结果仍要用到 controller，等结果期间强持有
    private var awaitingResultsController: AnuraMeasurementViewController?

    private var measurementID = ""
    private var lastHandledResultChunk = -1
    private var measurementQueue: OperationQueue?
    private var timeoutTimer: Timer?

    init(api: DeepAffexMiniAPIProtocol) {
        self.api = api
        super.init()
    }

    func anuraMeasurementControllerDidLoad(_ controller: AnuraMeasurementViewController) {
        resultsSubscriber = MeasurementResultsSubscriber(token: api.token)
        resultsSubscriber.delegate = self
        measurementController = controller
        lastLoggedLighting = -1
        lastLoggedWarning = ""
        lastForwardedWarningAt = .distantPast
        lastFaceLocked = nil
    }

    func anuraMeasurementControllerIsReadyToMeasure(_ controller: AnuraMeasurementViewController) {
        controller.setMeasurementProperties(properties: [:])
        controller.startMeasurementCountdown()
    }

    func anuraMeasurementControllerDidStartMeasuring(_ controller: AnuraMeasurementViewController) {
        print("[Anura] didStartMeasuring chunks=\(controller.measurementConfiguration.numChunks)")
        let duration = controller.measurementConfiguration.measurementDuration
        createNewMeasurement()
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidStartMeasuring(duration: duration)
        }
    }

    func anuraMeasurementControllerDidFinishMeasuring(_ controller: AnuraMeasurementViewController) {
        print("[Anura] didFinishMeasuring")
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.awaitingResultsController = controller
            self.timeoutTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: false) { [weak self] _ in
                controller.cancelMeasurement(reason: .network)
                self?.resetMeasurementID()
                self?.host?.anuraDidFail("网络异常，请检查网络后重试")
            }
            self.host?.anuraDidFinishCapturing()
        }
    }

    func anuraMeasurementControllerDidGetPayload(_ controller: AnuraMeasurementViewController, _ payload: MeasurementPayload) {
        print("[Anura] payload chunk \(payload.chunkOrder + 1)/\(payload.numberOfChunks) queued=\(measurementQueue != nil)")
        measurementQueue?.addOperation { [weak self] in
            guard let self else { return }
            self.measurementQueue?.isSuspended = true
            let action: MeasurementDataRequest.Action
            if payload.chunkOrder == 0 {
                action = .firstProcess
            } else if payload.chunkOrder == payload.numberOfChunks - 1 {
                action = .lastProcess
            } else {
                action = .chunkProcess
            }
            let request = MeasurementDataRequest(action: action, payload: payload.payload)
            self.api.addData(measurementID: self.measurementID, data: request) { (result: NetworkResult<ID>) in
                switch result {
                case .success:
                    print("[Anura] addData ok chunk \(payload.chunkOrder + 1)")
                    self.measurementQueue?.isSuspended = false
                case .failure(let error):
                    print("[Anura] addData failed chunk \(payload.chunkOrder + 1): \(error)")
                    controller.cancelMeasurement(reason: .unknown)
                    DispatchQueue.main.async {
                        self.host?.anuraDidFail("上传测量数据失败")
                    }
                }
            }
        }
    }

    private var lastLoggedLighting = -1
    private var lastLoggedWarning = ""
    private var lastForwardedWarningAt = Date.distantPast
    private var lastFaceLocked: Bool?

    func anuraMeasurementControllerDidUpdate(_ controller: AnuraMeasurementViewController, info: MeasurementPipelineInfo) {
        let locked = [.calibrating, .readyToMeasure, .measuring].contains(info.state)
        if locked != lastFaceLocked {
            lastFaceLocked = locked
            print("[Anura] faceLock=\(locked) state=\(info.state)")
            DispatchQueue.main.async { [weak self] in
                self?.host?.anuraDidUpdateFaceLock(locked)
            }
        }

        let quality = info.currentLightingQuality
        guard quality != lastLoggedLighting else { return }
        lastLoggedLighting = quality
        print("[Anura] lighting current=\(quality) overall=\(info.overallLightingQuality) state=\(info.state)")
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidUpdateLighting(quality)
        }
    }

    func anuraMeasurementControllerDidGetConstraintsWarning(_ controller: AnuraMeasurementViewController, status: FaceConstraintsStatus) {
        let identifier = status.identifier
        let isNewWarning = identifier != lastLoggedWarning
        if isNewWarning {
            lastLoggedWarning = identifier
            print("[Anura] constraintsWarning \(identifier)")
        }
        let now = Date()
        guard isNewWarning || now.timeIntervalSince(lastForwardedWarningAt) >= 1,
              let message = Self.friendlyMessage(for: identifier) else { return }
        lastForwardedWarningAt = now
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidGetConstraintsWarning(message)
        }
    }

    func anuraMeasurementControllerDidCancelMeasurement(_ controller: AnuraMeasurementViewController, status: FaceConstraintsStatus) {
        print("[Anura] didCancelMeasurement \(status.identifier)")
        resetMeasurementID()
        let message = Self.friendlyMessage(for: status.identifier) ?? "测量已中断，请重试"
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidFail(message)
        }
    }

    private static func friendlyMessage(for identifier: String) -> String? {
        AnuraConstraintMessages.friendlyMessage(for: identifier)
    }
}

enum AnuraConstraintMessages {
    static func friendlyMessage(for identifier: String) -> String? {
        switch identifier.lowercased() {
        case let id where id.contains("facemissing"), let id where id.contains("faceofftarget"):
            return "未检测到人脸，请保持面部在取景框内"
        case let id where id.contains("facedirection"):
            return "请正对手机屏幕"
        case let id where id.contains("facetoofar"):
            return "距离太远，请靠近一些"
        case let id where id.contains("facetooclose"):
            return "距离太近，请稍微远一些"
        case let id where id.contains("facemovement"), let id where id.contains("cameramovement"):
            return "请保持头部和手机稳定"
        case let id where id.contains("exposure"):
            return "正在调整画面亮度，请保持不动"
        case let id where id.contains("darkness"), let id where id.contains("lighting"):
            return "环境光线太暗，请到明亮处"
        case let id where id.contains("brightness"), let id where id.contains("backlight"):
            return "光线过强或逆光，请调整位置"
        case let id where id.contains("snr"):
            return "信号质量不足，请保持静止"
        case let id where id.contains("network"), let id where id.contains("server"):
            return "网络异常，请检查网络后重试"
        default:
            return nil
        }
    }
}

extension HealthAnuraMeasurementDelegate {
    func anuraMeasurementControllerDidAppear(_ controller: AnuraMeasurementViewController) {}
    func anuraMeasurementControllerDidDisappear(_ controller: AnuraMeasurementViewController) {}
    func anuraMeasurementControllerDidStartCamera(_ controller: AnuraMeasurementViewController) {}
    func anuraMeasurementControllerDidStopCamera(_ controller: AnuraMeasurementViewController) {}

    private func createNewMeasurement() {
        HealthAnuraMeasurementCoordinator.setLatestDeepAffexMeasurementID(nil)
        resetMeasurementID()
        measurementQueue = OperationQueue()
        measurementQueue?.maxConcurrentOperationCount = 1
        measurementQueue?.isSuspended = true
        resultsSubscriber.connect()
        api.createMeasurement(studyID: DeepAffexAppConfig.studyID, resolution: 0, partnerID: nil) { (result: NetworkResult<ID>) in
            defer { self.measurementQueue?.isSuspended = false }
            switch result {
            case .success(let id):
                print("[Anura] createMeasurement ok \(id.id)")
                self.measurementID = id.id
                HealthAnuraMeasurementCoordinator.setLatestDeepAffexMeasurementID(id.id)
                self.resultsSubscriber.subscribeToResults(measurementID: id.id)
            case .failure:
                self.measurementController?.cancelMeasurement(reason: .fail)
                DispatchQueue.main.async {
                    self.host?.anuraDidFail("创建测量失败")
                }
            }
        }
    }

    private func resetMeasurementID() {
        measurementID = ""
        lastHandledResultChunk = -1
        measurementQueue?.cancelAllOperations()
        resultsSubscriber?.cancelResultsSubscription()
        timeoutTimer?.invalidate()
        awaitingResultsController = nil
    }
}

extension HealthAnuraMeasurementDelegate: MeasurementResultsSubscriberDelegate {
    func didGetResults(_ subscriber: MeasurementResultsSubscriber, data: Data) {
        guard let controller = measurementController,
              let results = controller.decodeMeasurementResult(data: data) else {
            if data.count > 2 {
                print("[Anura] results: decode failed (\(data.count) bytes)")
            }
            return
        }
        guard results.measurementID == measurementID else {
            // 测量结束后服务器仍可能重推最后一块，ID 已清空属正常
            guard !measurementID.isEmpty else { return }
            print("[Anura] results: measurementID mismatch \(results.measurementID) vs \(measurementID)")
            return
        }

        // 订阅重连时服务器会重发同一 chunk 的结果
        guard results.chunkOrder > lastHandledResultChunk else { return }
        lastHandledResultChunk = results.chunkOrder

        print("[Anura] results chunk=\(results.chunkOrder) heartRate=\(results.heartRate) snr=\(results.snr) keys=\(results.allResults.keys.sorted())")

        if controller.shouldCancelMeasurement(snr: results.snr, chunkOrder: results.chunkOrder) {
            print("[Anura] results: cancelled by SNR")
            controller.cancelMeasurement(reason: .snr)
            return
        }

        var heartRate = results.heartRate
        if heartRate.isNaN || heartRate <= 0 {
            heartRate = results.result(for: "HR_BPM")
        }
        let bpm = (heartRate.isNaN || heartRate <= 0) ? nil : Int(heartRate.rounded())
        let isLast = results.chunkOrder == controller.measurementConfiguration.numChunks - 1
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if let bpm {
                controller.setHeartRate(heartRate)
                print("[Anura] forward heartRate=\(bpm) host=\(self.host != nil)")
                self.host?.anuraDidUpdateHeartRate(bpm)
            }
            if isLast {
                HealthAnuraMeasurementCoordinator.shared.latestMeasurementValues = results.allResultsValues
                let deepAffexID = results.measurementID
                if !deepAffexID.isEmpty {
                    HealthAnuraMeasurementCoordinator.setLatestDeepAffexMeasurementID(deepAffexID)
                }
                self.resetMeasurementID()
                self.host?.anuraDidCompleteMeasurement()
            }
        }
    }

    func didGetError(_ subscriber: MeasurementResultsSubscriber, error: Error?) {
        print("[Anura] websocket error: \(String(describing: error))")
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidFail(error?.localizedDescription ?? "结果订阅失败")
        }
    }

    func didConnect(_ subscriber: MeasurementResultsSubscriber) {
        print("[Anura] websocket connected")
    }

    func didDisconnect(_ subscriber: MeasurementResultsSubscriber) {
        print("[Anura] websocket disconnected")
    }
}

/// 拟合池模拟：沿用 Anura 相机 / 人脸 / UI 状态机，不上传 DeepAffex 测量数据
@objcMembers
final class HealthAnuraSimulatedMeasurementDelegate: NSObject, AnuraMeasurementDelegate {
    weak var host: HealthAnuraMeasuringHost?
    weak var measurementController: AnuraMeasurementViewController?
    var heartRateProvider: () -> Int = { 72 }

    private var heartRateTimer: Timer?
    private var lastLoggedLighting = -1
    private var lastLoggedWarning = ""
    private var lastForwardedWarningAt = Date.distantPast
    private var lastFaceLocked: Bool?

    func anuraMeasurementControllerDidLoad(_ controller: AnuraMeasurementViewController) {
        measurementController = controller
        lastLoggedLighting = -1
        lastLoggedWarning = ""
        lastFaceLocked = nil
    }

    func anuraMeasurementControllerIsReadyToMeasure(_ controller: AnuraMeasurementViewController) {
        controller.setMeasurementProperties(properties: [:])
        controller.startMeasurementCountdown()
    }

    func anuraMeasurementControllerDidStartMeasuring(_ controller: AnuraMeasurementViewController) {
        print("[Anura] simulated didStartMeasuring (no createMeasurement / no upload)")
        let duration = controller.measurementConfiguration.measurementDuration
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidStartMeasuring(duration: duration)
        }
        startSimulatedHeartRate(on: controller)
    }

    func anuraMeasurementControllerDidFinishMeasuring(_ controller: AnuraMeasurementViewController) {
        print("[Anura] simulated didFinishMeasuring")
        stopSimulatedHeartRate()
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidCompleteMeasurement()
        }
    }

    func anuraMeasurementControllerDidGetPayload(_ controller: AnuraMeasurementViewController, _ payload: MeasurementPayload) {
        print("[Anura] simulated drop payload chunk \(payload.chunkOrder + 1)/\(payload.numberOfChunks)")
    }

    func anuraMeasurementControllerDidUpdate(_ controller: AnuraMeasurementViewController, info: MeasurementPipelineInfo) {
        let locked = [.calibrating, .readyToMeasure, .measuring].contains(info.state)
        if locked != lastFaceLocked {
            lastFaceLocked = locked
            print("[Anura] faceLock=\(locked) state=\(info.state)")
            DispatchQueue.main.async { [weak self] in
                self?.host?.anuraDidUpdateFaceLock(locked)
            }
        }

        let quality = info.currentLightingQuality
        guard quality != lastLoggedLighting else { return }
        lastLoggedLighting = quality
        print("[Anura] lighting current=\(quality) overall=\(info.overallLightingQuality) state=\(info.state)")
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidUpdateLighting(quality)
        }
    }

    func anuraMeasurementControllerDidGetConstraintsWarning(_ controller: AnuraMeasurementViewController, status: FaceConstraintsStatus) {
        let identifier = status.identifier
        let isNewWarning = identifier != lastLoggedWarning
        if isNewWarning {
            lastLoggedWarning = identifier
            print("[Anura] constraintsWarning \(identifier)")
        }
        let now = Date()
        guard isNewWarning || now.timeIntervalSince(lastForwardedWarningAt) >= 1,
              let message = AnuraConstraintMessages.friendlyMessage(for: identifier) else { return }
        lastForwardedWarningAt = now
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidGetConstraintsWarning(message)
        }
    }

    func anuraMeasurementControllerDidCancelMeasurement(_ controller: AnuraMeasurementViewController, status: FaceConstraintsStatus) {
        print("[Anura] simulated didCancelMeasurement \(status.identifier)")
        stopSimulatedHeartRate()
        let message = AnuraConstraintMessages.friendlyMessage(for: status.identifier) ?? "测量已中断，请重试"
        DispatchQueue.main.async { [weak self] in
            self?.host?.anuraDidFail(message)
        }
    }

    func anuraMeasurementControllerDidAppear(_ controller: AnuraMeasurementViewController) {}
    func anuraMeasurementControllerDidDisappear(_ controller: AnuraMeasurementViewController) {}
    func anuraMeasurementControllerDidStartCamera(_ controller: AnuraMeasurementViewController) {}
    func anuraMeasurementControllerDidStopCamera(_ controller: AnuraMeasurementViewController) {}

    private func startSimulatedHeartRate(on controller: AnuraMeasurementViewController) {
        heartRateTimer?.invalidate()
        heartRateTimer = Timer.scheduledTimer(withTimeInterval: 1.2, repeats: true) { [weak self, weak controller] _ in
            guard let self, let controller else { return }
            let base = self.heartRateProvider()
            let bpm = max(50, base + Int.random(in: -2...2))
            controller.setHeartRate(Double(bpm))
            self.host?.anuraDidUpdateHeartRate(bpm)
        }
    }

    private func stopSimulatedHeartRate() {
        heartRateTimer?.invalidate()
        heartRateTimer = nil
    }
}
