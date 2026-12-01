import Foundation

/// Single muscle-mass reading at a point in time. Mirrors BodyFatEntry —
/// stored in BodyCompositionStore, persisted to UserDefaults as a JSON array,
/// never touches HealthKit: the muscle mass a smart scale reports is not the
/// same quantity as HealthKit's lean body mass, so the two are deliberately
/// not synced or converted into each other.
struct BodyCompositionEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    /// Muscle mass in kilograms, exactly as reported by the user's scale.
    /// Display converts to pounds when the app is in imperial mode, mirroring
    /// how WeightEntry stores kg regardless of the display unit.
    var muscleMassKg: Double

    init(id: UUID = UUID(), date: Date = .now, muscleMassKg: Double) {
        self.id = id
        self.date = date
        self.muscleMassKg = muscleMassKg
    }
}
