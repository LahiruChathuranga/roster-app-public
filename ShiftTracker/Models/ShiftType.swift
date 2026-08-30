import SwiftUI

/// A duty type — either one of the six seeded defaults or one she's added
/// herself via Manage Shifts. Persisted by ShiftStore; DutyStore only ever
/// stores a shift's `id` per date, so editing a shift here updates every
/// date it's already assigned to.
struct ShiftType: Identifiable, Codable, Equatable, Hashable {
    /// Stable and immutable once created. Defaults reuse the old AM/PM/FD/
    /// ND/SD/OFF codes so existing persisted data keeps decoding correctly
    /// even though the display `code` has changed.
    var id: String
    /// Short text shown on calendar tiles and chips — e.g. "M", "TRN".
    var code: String
    /// Full name — e.g. "Morning Shift", "Training".
    var name: String
    var colorHex: String
    /// SF Symbol name. Custom shifts leave this nil and fall back to a
    /// code monogram wherever an icon would normally appear.
    var icon: String?
    /// "HH:mm" 24h, optional.
    var startTime: String?
    var endTime: String?
    /// False for the 6 seeded defaults — they can be renamed but not deleted.
    var isCustom: Bool

    var color: Color { Color(hex: colorHex) }

    /// e.g. "7:00 AM – 3:00 PM", or nil if either time is unset.
    var timeRangeText: String? {
        guard let startTime, let endTime,
              let start = Self.timeFormatter.date(from: startTime),
              let end = Self.timeFormatter.date(from: endTime) else { return nil }
        let display = DateFormatter()
        display.timeStyle = .short
        return "\(display.string(from: start)) – \(display.string(from: end))"
    }

    /// Length of one occurrence of this shift, in minutes. Handles shifts
    /// that cross midnight (e.g. 22:00–06:00). Nil if hours aren't set.
    var durationMinutes: Int? {
        guard let startTime, let endTime,
              let start = Self.timeFormatter.date(from: startTime),
              let end = Self.timeFormatter.date(from: endTime) else { return nil }
        let calendar = Calendar.current
        let startParts = calendar.dateComponents([.hour, .minute], from: start)
        let endParts = calendar.dateComponents([.hour, .minute], from: end)
        let startMinutes = (startParts.hour ?? 0) * 60 + (startParts.minute ?? 0)
        var endMinutes = (endParts.hour ?? 0) * 60 + (endParts.minute ?? 0)
        if endMinutes <= startMinutes { endMinutes += 24 * 60 }
        return endMinutes - startMinutes
    }

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }()

    static let defaults: [ShiftType] = [
        ShiftType(id: "AM", code: "M", name: "Morning Shift", colorHex: "FFA69E", icon: "sunrise.fill", startTime: nil, endTime: nil, isCustom: false),
        ShiftType(id: "PM", code: "E", name: "Evening Shift", colorHex: "B48DE0", icon: "sunset.fill", startTime: nil, endTime: nil, isCustom: false),
        ShiftType(id: "FD", code: "FD", name: "Full Day", colorHex: "FF5D8F", icon: "sun.max.fill", startTime: nil, endTime: nil, isCustom: false),
        ShiftType(id: "ND", code: "N", name: "Night Duty", colorHex: "8E9AFF", icon: "moon.stars.fill", startTime: nil, endTime: nil, isCustom: false),
        ShiftType(id: "SD", code: "SD", name: "Sleeping Day", colorHex: "4FC1B4", icon: "bed.double.fill", startTime: nil, endTime: nil, isCustom: false),
        ShiftType(id: "OFF", code: "OFF", name: "Day Off", colorHex: "C9A0B3", icon: "cup.and.saucer.fill", startTime: nil, endTime: nil, isCustom: false)
    ]
}
