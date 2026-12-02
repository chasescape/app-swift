import AVFoundation
import SnapKit
import UIKit

final class MeasurementViewController: UIViewController {
    private let progress = UIProgressView(progressViewStyle: .default)
    private let statusLabel = UILabel()
    private let rateLabel = UILabel()
    private var didBindMeasurementCallbacks = false
    private var isMeasurementRunning = false

    override func viewDidLoad() {
        super.viewDidLoad()
        makeTitle("脉率估算")
        installBackground("rth_zhengti_bg.png")
        let image = UIImageView(image: UIImage(named: "rth_pulse_scan_human")); image.contentMode = .scaleAspectFit
        statusLabel.text = "请将手指完全覆盖摄像头和闪光灯"; statusLabel.textAlignment = .center; statusLabel.numberOfLines = 0; statusLabel.font = .systemFont(ofSize: 17, weight: .medium)
        rateLabel.text = "-- 次/分钟"; rateLabel.font = .systemFont(ofSize: 42, weight: .bold); rateLabel.textAlignment = .center; rateLabel.textColor = AppColor.primary
        progress.progressTintColor = AppColor.primary
        view.addSubview(statusLabel); view.addSubview(image); view.addSubview(rateLabel); view.addSubview(progress)
        statusLabel.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(36); $0.leading.trailing.equalToSuperview().inset(32) }
        image.snp.makeConstraints { $0.top.equalTo(statusLabel.snp.bottom).offset(20); $0.leading.trailing.equalToSuperview().inset(50); $0.height.equalTo(280) }
        rateLabel.snp.makeConstraints { $0.top.equalTo(image.snp.bottom).offset(20); $0.centerX.equalToSuperview() }
        progress.snp.makeConstraints { $0.top.equalTo(rateLabel.snp.bottom).offset(28); $0.leading.trailing.equalToSuperview().inset(32); $0.height.equalTo(6) }
        bindMeasurementCallbacksIfNeeded()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        requestCameraAndStartIfNeeded()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard isMovingFromParent else { return }
        stopMeasurement()
    }

    private func bindMeasurementCallbacksIfNeeded() {
        guard !didBindMeasurementCallbacks else { return }
        didBindMeasurementCallbacks = true
        PulseMeasurementService.shared.onProgress = { [weak self] ratio, rate in
            self?.progress.progress = Float(ratio)
            self?.rateLabel.text = rate > 0 ? "\(rate) 次/分钟" : "-- 次/分钟"
            self?.statusLabel.text = ratio > 0 ? "正在估算，请保持手指稳定" : "请将手指完全覆盖摄像头和闪光灯"
        }
        PulseMeasurementService.shared.onCompletion = { [weak self] estimate in
            self?.finish(estimate)
        }
    }

    /// 未授权：首次系统弹窗；已拒绝：每次进入都弹自定义引导（对齐健康扫脸 `HealthCameraPermission`）
    private func requestCameraAndStartIfNeeded() {
        HealthCameraPermission.ensureVideoAccess(from: self) { [weak self] in
            self?.startMeasurementIfNeeded()
        }
    }

    private func startMeasurementIfNeeded() {
        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else { return }
        guard !isMeasurementRunning else { return }
        isMeasurementRunning = true
        PulseMeasurementService.shared.start()
    }

    private func stopMeasurement() {
        isMeasurementRunning = false
        PulseMeasurementService.shared.stop()
    }
    private func finish(_ estimate: PulseEstimate) {
        HealthStore.shared.save(estimate)
        StartupStore.shared.completeFirstMeasurementGuide()
        navigationController?.pushViewController(PulseReportViewController(estimate: estimate), animated: true)
    }
}

final class PulseReportViewController: UIViewController {
    private let estimate: PulseEstimate
    init(estimate: PulseEstimate) { self.estimate = estimate; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { nil }
    override func viewDidLoad() {
        super.viewDidLoad(); makeTitle("估算结果"); installBackground("measure_bg.png")
        let scroll = UIScrollView(); let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 12
        view.addSubview(scroll); scroll.addSubview(stack); scroll.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }; stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(16); $0.width.equalTo(scroll).offset(-32) }
        let card = MetricCard(title: "估算脉率", value: "\(estimate.bpm)", unit: "次/分钟")
        stack.addArrangedSubview(card)
        card.snp.makeConstraints { $0.height.equalTo(104) }
        let note = UILabel(); note.text = "该数值由手机摄像头采集的 PPG 信号估算，不是医疗设备读数，也不用于诊断或治疗。若感到不适，请咨询医生。"; note.numberOfLines = 0; note.textColor = .secondaryLabel; note.font = .systemFont(ofSize: 13); stack.addArrangedSubview(note)
        let information = HealthInformationButton(title: "查看估算原理、局限与资料来源")
        information.addTarget(self, action: #selector(showInformation), for: .touchUpInside)
        stack.addArrangedSubview(information)
        information.snp.makeConstraints { $0.height.equalTo(48) }
        let allReports = PrimaryButton(title: "查看全部估算记录"); allReports.addTarget(self, action: #selector(showAllReports), for: .touchUpInside); stack.addArrangedSubview(allReports); allReports.snp.makeConstraints { $0.height.equalTo(52) }
    }

    @objc private func showInformation() {
        navigationController?.pushViewController(HealthInformationViewController(topic: .pulseEstimate), animated: true)
    }

    @objc private func showAllReports() { navigationController?.pushViewController(HealthRecordsViewController(kind: .pulse), animated: true) }
}
