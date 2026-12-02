import AnuraCore
import AVFoundation
import UIKit

/// 与 Sample `StartViewController` 一致：全屏 present 官方 `AnuraMeasurementViewController`
@MainActor
public final class HealthAnuraMeasurementCoordinator {
    public typealias ControllerFactory = (
        MeasurementConfiguration,
        MeasurementUIConfiguration,
        FaceTrackerProtocol
    ) -> AnuraMeasurementViewController

    public static let shared = HealthAnuraMeasurementCoordinator()

    private let api = DeepAffexMiniAPIClient(network: WebService())
    private lazy var measurementDelegate = HealthAnuraMeasurementDelegate(api: api)
    private lazy var simulatedMeasurementDelegate = HealthAnuraSimulatedMeasurementDelegate()
    /// 拟合池：走 Anura UI，但不创建 DeepAffex measurement
    public var isSimulatedMeasurement = false
    public var simulatedHeartRateProvider: (() -> Int)?
    private weak var host: HealthAnuraMeasuringHost?
    private weak var presenter: UIViewController?
    private var anuraController: AnuraMeasurementViewController?
    private var controllerFactory: ControllerFactory?
    private var isStartupInFlight = false

    /// 最近一次测量最后一 chunk 的 DeepAffex 指标（供赛博拟合基准）
    public var latestMeasurementValues: [String: Double] = [:]
    /// 最近一次真测的 DeepAffex `measurementID`（中台 reportRecord 必填）
    public nonisolated var latestDeepAffexMeasurementID: String? {
        get { DeepAffexMeasurementIDStore.current }
        set { DeepAffexMeasurementIDStore.set(newValue) }
    }

    private init() {}

    /// 从任意 VC 全屏弹出 Demo 同款测量页（`MeasurementUIConfiguration.defaultConfiguration` 不改动）
    /// - Parameter makeController: 传入时用宿主提供的 `AnuraMeasurementViewController` 子类，否则用官方原版
    public func presentDemoMeasurement(
        from presenter: UIViewController,
        host: HealthAnuraMeasuringHost,
        licenseKey: String,
        studyID: String,
        apiHostname: String,
        makeController: ControllerFactory? = nil
    ) {
        self.presenter = presenter
        self.host = host
        controllerFactory = makeController
        measurementDelegate.host = host
        simulatedMeasurementDelegate.host = host

        if anuraController != nil {
            return
        }
        guard !isStartupInFlight else { return }
        isStartupInFlight = true

        DeepAffexAppConfig.licenseKey = licenseKey
        DeepAffexAppConfig.studyID = studyID
        DeepAffexAppConfig.apiHostname = apiHostname

        api.beginStartupFlow { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                self.isStartupInFlight = false
                guard self.presenter === presenter else { return }

                switch result {
                case .success(let sdkConfig):
                    self.requestCameraAndPresent(sdkConfig: sdkConfig, from: presenter)
                case .failure:
                    host.anuraStartupFailed()
                }
            }
        }
    }

    public func dismissPresentedMeasurement(animated: Bool = true, completion: (() -> Void)? = nil) {
        isStartupInFlight = false
        guard let controller = anuraController else {
            completion?()
            return
        }
        controller.dismiss(animated: animated) { [weak self] in
            self?.anuraController = nil
            self?.isSimulatedMeasurement = false
            self?.simulatedHeartRateProvider = nil
            completion?()
        }
    }

    /// 测量页关掉后由后续页面（如分析页）继续接收结果回调
    public func transferHost(to host: HealthAnuraMeasuringHost) {
        self.host = host
        measurementDelegate.host = host
    }

    /// 兼容旧壳：自研 UI 嵌入路径已停用，统一走 dismiss
    public func detach() {
        dismissPresentedMeasurement(animated: false)
        measurementDelegate.host = nil
        simulatedMeasurementDelegate.host = nil
        isSimulatedMeasurement = false
        simulatedHeartRateProvider = nil
        host = nil
        presenter = nil
        controllerFactory = nil
    }

    // MARK: - DeepAffex measurement ID（非 MainActor，供网络/WebSocket 回调写入）

    private enum DeepAffexMeasurementIDStore {
        private static let lock = NSLock()
        private static var stored: String?

        static var current: String? {
            lock.lock()
            defer { lock.unlock() }
            return stored
        }

        static func set(_ id: String?) {
            lock.lock()
            stored = id
            lock.unlock()
        }
    }

    /// 供 `HealthAnuraMeasurementDelegate` 在网络 / WebSocket 线程写入，避免触碰 MainActor。
    nonisolated public static func setLatestDeepAffexMeasurementID(_ id: String?) {
        DeepAffexMeasurementIDStore.set(id)
    }

    private func requestCameraAndPresent(sdkConfig: Data, from presenter: UIViewController) {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            Task { @MainActor in
                guard granted else {
                    self.host?.anuraStartupFailed()
                    return
                }
                guard self.anuraController == nil, self.presenter === presenter else { return }

                let measurementConfig = MeasurementConfiguration.defaultConfiguration
                measurementConfig.studyFile = sdkConfig

                let uiConfig = MeasurementUIConfiguration.defaultConfiguration

                let faceTracker = MediaPipeFaceTracker(quality: .high)
                let controller = self.controllerFactory?(measurementConfig, uiConfig, faceTracker)
                    ?? AnuraMeasurementViewController(
                        measurementConfiguration: measurementConfig,
                        uiConfiguration: uiConfig,
                        faceTracker: faceTracker
                    )
                if self.isSimulatedMeasurement {
                    self.simulatedMeasurementDelegate.heartRateProvider = self.simulatedHeartRateProvider ?? { 72 }
                    controller.delegate = self.simulatedMeasurementDelegate
                } else {
                    controller.delegate = self.measurementDelegate
                }
                controller.modalPresentationStyle = .fullScreen

                self.anuraController = controller
                presenter.present(controller, animated: true)
            }
        }
    }
}
