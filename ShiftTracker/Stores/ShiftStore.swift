import Foundation
import Combine

/// Holds the list of shift types — the 6 seeded defaults plus anything she
/// adds herself — and persists them to a JSON file in the app's on-device
/// Documents directory. No network, no accounts.
final class ShiftStore: ObservableObject {
    @Published private(set) var shifts: [ShiftType] = []

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("shift_types.json")
    }()

    init() {
        load()
    }

    func shift(withId id: String) -> ShiftType? {
        shifts.first { $0.id == id }
    }

    @discardableResult
    func addShift(code: String, name: String, startTime: String?, endTime: String?) -> ShiftType {
        let newShift = ShiftType(
            id: UUID().uuidString,
            code: code,
            name: name,
            colorHex: nextAutoColorHex(),
            icon: nil,
            startTime: startTime,
            endTime: endTime,
            isCustom: true
        )
        shifts.append(newShift)
        save()
        return newShift
    }

    func updateShift(_ shift: ShiftType) {
        guard let index = shifts.firstIndex(where: { $0.id == shift.id }) else { return }
        shifts[index] = shift
        save()
    }

    func deleteShift(_ shift: ShiftType) {
        shifts.removeAll { $0.id == shift.id }
        save()
    }

    private func nextAutoColorHex() -> String {
        let usedHexes = Set(shifts.map { $0.colorHex.uppercased() })
        if let unused = Theme.shiftPalette.first(where: { !usedHexes.contains($0.uppercased()) }) {
            return unused
        }
        let palette = Theme.shiftPalette
        return palette[shifts.count % palette.count]
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([ShiftType].self, from: data) else {
            shifts = ShiftType.defaults
            save()
            return
        }
        shifts = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(shifts) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
