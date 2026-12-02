import Foundation

/// 对齐 Anura Demo 的 chunk / 中途心率节奏（本地模拟，后续可换真实 SDK 回调）
@MainActor
final class HealthMeasuringSession {
    enum Phase {
        case extracting
        case heartRateReady
        case collecting
    }

    var onHeartRate: ((Int) -> Void)?
    var onPhaseChange: ((Phase, Int) -> Void)?
    var onFinished: (() -> Void)?

    private let totalChunks = 6
    private let chunkDuration: TimeInterval = 5
    private var chunkIndex = 0
    private var chunkTimer: Timer?
    private var countdownTimer: Timer?
    private var startedAt: Date?
    private var hasHeartRate = false

    /// 拟合池模拟测量时展示的目标心率（会加小幅抖动）
    var targetHeartRate: Int = 72

    var totalDuration: TimeInterval { TimeInterval(totalChunks) * chunkDuration }

    func start() {
        stop()
        chunkIndex = 0
        hasHeartRate = false
        startedAt = .now
        emitPhase()
        chunkTimer = Timer.scheduledTimer(withTimeInterval: chunkDuration, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.advanceChunk() }
        }
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.emitPhase() }
        }
    }

    func stop() {
        chunkTimer?.invalidate()
        chunkTimer = nil
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    private func advanceChunk() {
        chunkIndex += 1
        if chunkIndex >= 2, !hasHeartRate {
            hasHeartRate = true
            onHeartRate?(jitteredHeartRate())
        } else if hasHeartRate {
            onHeartRate?(jitteredHeartRate())
        }
        if chunkIndex >= totalChunks {
            stop()
            onFinished?()
            return
        }
        emitPhase()
    }

    private func emitPhase() {
        let elapsed = Date().timeIntervalSince(startedAt ?? .now)
        let remaining = max(0, Int(ceil(totalDuration - elapsed)))
        let phase: Phase
        if !hasHeartRate {
            phase = .extracting
        } else if chunkIndex == 2 {
            phase = .heartRateReady
        } else {
            phase = .collecting
        }
        onPhaseChange?(phase, remaining)
    }

    private func jitteredHeartRate() -> Int {
        let jitter = Int.random(in: -2...2)
        return min(200, max(45, targetHeartRate + jitter))
    }
}
