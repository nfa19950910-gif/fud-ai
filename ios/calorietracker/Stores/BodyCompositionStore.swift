import Foundation
import SwiftUI

/// Local-only store for muscle-mass history. Mirrors BodyFatStore /
/// BodyMeasurementStore but trimmer:
///   - no HealthKit sync (a scale's muscle mass is not HealthKit's lean
///     body mass, so readings are never written to or imported from Health)
///   - nothing is pushed back to UserProfile — muscle mass is a tracked
///     trend, not a profile field, so no formula reads it (yet)
@Observable
class BodyCompositionStore {
    private(set) var entries: [BodyCompositionEntry] = []

    private let storageKey = "bodyCompositionEntries"

    init() {
        loadEntries()
    }

    var latestEntry: BodyCompositionEntry? {
        entries.sorted { $0.date > $1.date }.first
    }

    /// Day-granular like BodyFatStore.entries(in:), so today's readings chart.
    func entries(in range: ClosedRange<Date>) -> [BodyCompositionEntry] {
        entries
            .filter { range.containsDay(of: $0.date) }
            .sorted { $0.date < $1.date }
    }

    func addEntry(_ entry: BodyCompositionEntry) {
        entries.append(entry)
        saveEntries()
    }

    func deleteEntry(_ entry: BodyCompositionEntry) {
        let id = entry.id
        entries.removeAll { $0.id == id }
        saveEntries()
    }

    func reloadFromDefaults() {
        loadEntries()
    }

    func replaceAllEntries(_ newEntries: [BodyCompositionEntry]) {
        entries = newEntries
        saveEntries()
    }

    private func saveEntries() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadEntries() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([BodyCompositionEntry].self, from: data)
        else { return }
        entries = decoded
    }
}
