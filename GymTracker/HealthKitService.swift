// MARK: - HealthKitService
// NOTE: To use HealthKit you must:
//   1. Add the "HealthKit" capability in Xcode (target → Signing & Capabilities → + HealthKit)
//   2. Add NSHealthShareUsageDescription and NSHealthUpdateUsageDescription to Info.plist
// Without those, HealthStore.isHealthDataAvailable() returns false on a real device (or simulator).

import HealthKit
import Foundation

class HealthKitService {
    static let shared = HealthKitService()
    private let store = HKHealthStore()

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard isAvailable else { completion(false); return }
        let write: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKQuantityType(.bodyMass)
        ]
        let read: Set<HKObjectType> = []
        store.requestAuthorization(toShare: write, read: read) { ok, _ in
            DispatchQueue.main.async { completion(ok) }
        }
    }

    func saveWorkout(duracion: TimeInterval, volumen: Double, fecha: Date, completion: ((Bool) -> Void)? = nil) {
        guard isAvailable else { return }
        let end = fecha.addingTimeInterval(duracion)
        let builder = HKWorkoutBuilder(
            healthStore: store,
            configuration: HKWorkoutConfiguration(),
            device: .local()
        )
        builder.beginCollection(withStart: fecha) { _, _ in
            builder.endCollection(withEnd: end) { _, _ in
                builder.finishWorkout { _, _ in
                    DispatchQueue.main.async { completion?(true) }
                }
            }
        }
    }

    func savePeso(_ kg: Double, fecha: Date = Date(), completion: ((Bool) -> Void)? = nil) {
        guard isAvailable else { return }
        let type = HKQuantityType(.bodyMass)
        let quantity = HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: kg)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: fecha, end: fecha)
        store.save(sample) { ok, _ in DispatchQueue.main.async { completion?(ok) } }
    }
}
