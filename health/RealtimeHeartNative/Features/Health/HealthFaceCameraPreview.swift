import AVFoundation
import UIKit

/// 健康扫脸测量：前置摄像头预览
final class HealthFaceCameraPreview: UIView {
    private let session = AVCaptureSession()
    private var isConfigured = false

    var onAuthorizationDenied: (() -> Void)?

    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    private var videoPreviewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureIfNeeded()
            updatePortraitOrientation()
            if !session.isRunning {
                DispatchQueue.global(qos: .userInitiated).async { [weak self, session] in
                    session.startRunning()
                    DispatchQueue.main.async { self?.updatePortraitOrientation() }
                }
            }
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted {
                        self?.start()
                    } else {
                        self?.onAuthorizationDenied?()
                    }
                }
            }
        default:
            onAuthorizationDenied?()
        }
    }

    func stop() {
        guard session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async { [session] in session.stopRunning() }
    }

    private func configureIfNeeded() {
        guard !isConfigured else {
            videoPreviewLayer.session = session
            updatePortraitOrientation()
            return
        }
        session.beginConfiguration()
        session.sessionPreset = .high
        guard
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else {
            session.commitConfiguration()
            return
        }
        session.addInput(input)
        session.commitConfiguration()
        videoPreviewLayer.session = session
        videoPreviewLayer.videoGravity = .resizeAspectFill
        updatePortraitOrientation()
        isConfigured = true
    }

    private func updatePortraitOrientation() {
        guard let connection = videoPreviewLayer.connection else { return }
        // 本页 UI 固定为竖屏。不要假定所有前置摄像头的传感器都需要旋转 90°。
        if connection.isVideoOrientationSupported {
            connection.videoOrientation = .portrait
        }
    }
}
