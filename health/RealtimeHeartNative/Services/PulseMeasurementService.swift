import Combine
import Foundation
import TimeRateBaseSDK

@MainActor
final class PulseMeasurementService {
    static let shared = PulseMeasurementService()
    private var cancellables = Set<AnyCancellable>()
    var onProgress: ((Double, Int) -> Void)?
    var onCompletion: ((PulseEstimate) -> Void)?

    private init() {
        PusillanimityKindheartednessSmarm.ruffleGateFamilydiaspididaeAnobiidae.$bangPluckGenusdrosophilaPlaymate
            .receive(on: DispatchQueue.main)
            .sink { [weak self] progress in
                self?.onProgress?(progress, PusillanimityKindheartednessSmarm.ruffleGateFamilydiaspididaeAnobiidae.mobMethanBug)
            }
            .store(in: &cancellables)
        PusillanimityKindheartednessSmarm.ruffleGateFamilydiaspididaeAnobiidae.haulawayEndangermentReasonableness = { [weak self] _ in
            let payload = PusillanimityKindheartednessSmarm.ruffleGateFamilydiaspididaeAnobiidae.erodeSlotCountersignature ?? [:]
            PusillanimityKindheartednessSmarm.ruffleGateFamilydiaspididaeAnobiidae.passonMoraliseBushadministration()
            let values = payload["finallData"] as? [String: Any] ?? [:]
            let bpm: Int
            if let value = values["averageBPM"] as? NSNumber {
                bpm = value.intValue
            } else {
                bpm = Int((values["averageBPM"] as? String) ?? "") ?? 0
            }
            let estimate = PulseEstimate(bpm: bpm, measuredAt: .now)
            DispatchQueue.main.async { self?.onCompletion?(estimate) }
        }
    }

    func start() { PusillanimityKindheartednessSmarm.ruffleGateFamilydiaspididaeAnobiidae.rideInclineRetinolTeatowel() }
    func stop() { PusillanimityKindheartednessSmarm.ruffleGateFamilydiaspididaeAnobiidae.passonMoraliseBushadministration() }
}
