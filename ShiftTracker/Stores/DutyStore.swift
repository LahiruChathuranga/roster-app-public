import Foundation
import Combine

/// Holds duty records (date -> shift id) and persists them to a JSON file
/// in the app's on-device Documents directory. No network, no accounts.
/// Only the shift's `id` is stored per date — the live ShiftType is
/// resolved through `shiftStore` each time, so editing a shift's name,
/// color, or time updates every date it's already assigned to.
final class DutyStore: ObservableObject {
    @Published private(set) var records: [String: String] = [:]

    private let shiftStore: ShiftStore

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("duty_records.json")
    }()

    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone.current
        return f
    }()

    init(shiftStore: ShiftStore) {
        self.shiftStore = shiftStore
        load()
        scheduleAllFutureReminders()
    }

    func key(for date: Date) -> String {
        Self.dateFormatter.string(from: date)
    }

    func shift(for date: Date) -> ShiftType? {
        guard let id = records[key(for: date)] else { return nil }
        return shiftStore.shift(withId: id)
    }

    func setShift(_ shift: ShiftType?, for date: Date) {
        let k = key(for: date)
        if let shift = shift {
            records[k] = shift.id
            NotificationManager.scheduleReminder(for: date, shift: shift)
        } else {
            records.removeValue(forKey: k)
            NotificationManager.cancelReminder(for: date)
        }
        save()
    }

    /// Counts of each shift id within the month containing `date`.
    func counts(forMonthOf date: Date) -> [String: Int] {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [:] }
        var result: [String: Int] = [:]
        for (keyStr, shiftId) in records {
            guard let d = Self.dateFormatter.date(from: keyStr) else { continue }
            if d >= interval.start && d < interval.end {
                result[shiftId, default: 0] += 1
            }
        }
        return result
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        guard let decoded = try? JSONDecoder().decode([String: String].self, from: data) else { return }
        records = decoded
    }

    /// Catches up reminders for shifts recorded before notifications existed
    /// (or before permission was granted).
    private func scheduleAllFutureReminders() {
        let today = Calendar.current.startOfDay(for: Date())
        for (keyStr, shiftId) in records {
            guard let date = Self.dateFormatter.date(from: keyStr), date >= today,
                  let shift = shiftStore.shift(withId: shiftId) else { continue }
            NotificationManager.scheduleReminder(for: date, shift: shift)
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(records) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
