import SwiftUI

struct ShiftPickerSheet: View {
    @EnvironmentObject var dutyStore: DutyStore
    @EnvironmentObject var shiftStore: ShiftStore
    @Environment(\.dismiss) var dismiss
    let date: Date

    private var rows: [[ShiftType]] {
        stride(from: 0, to: shiftStore.shifts.count, by: 2).map { start in
            Array(shiftStore.shifts[start..<min(start + 2, shiftStore.shifts.count)])
        }
    }

    var body: some View {
        ZStack {
            Theme.cream.ignoresSafeArea()
            VStack(spacing: 14) {
                VStack(spacing: 2) {
                    Color.clear.frame(height: 8)
                    Text(dayText)
                        .font(.rounded(12, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                    Text(dateText)
                        .font(.rounded(18, weight: .heavy))
                        .foregroundColor(Theme.textPrimary)
                }
                .padding(.top, 8)

                VStack(spacing: 10) {
                    ForEach(rows, id: \.self) { row in
                        HStack(spacing: 10) {
                            ForEach(row) { shift in
                                shiftCard(shift)
                            }
                        }
                    }
                }

                if dutyStore.shift(for: date) != nil {
                    Button(role: .destructive) {
                        dutyStore.setShift(nil, for: date)
                        dismiss()
                    } label: {
                        Label("Clear this day", systemImage: "xmark.circle.fill")
                            .font(.rounded(14, weight: .bold))
                    }
                    .foregroundColor(Theme.mauve)
                    .padding(.top, 2)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
    }

    private func shiftCard(_ shift: ShiftType) -> some View {
        let isSelected = dutyStore.shift(for: date) == shift
        return Button {
            dutyStore.setShift(shift, for: date)
            dismiss()
        } label: {
            VStack(spacing: 5) {
                ZStack {
                    Circle()
                        .fill(isSelected ? shift.color : shift.color.opacity(0.15))
                        .frame(width: 36, height: 36)
                    shiftGlyph(shift, size: 14)
                        .foregroundColor(isSelected ? .white : shift.color)
                }
                Text(shift.code)
                    .font(.rounded(13, weight: .heavy))
                    .foregroundColor(Theme.textPrimary)
                Text(shift.name)
                    .font(.rounded(10, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                if let timeRange = shift.timeRangeText {
                    Text(timeRange)
                        .font(.rounded(9, weight: .medium))
                        .foregroundColor(Theme.textSecondary.opacity(0.8))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: Theme.smallCornerRadius, style: .continuous)
                    .fill(Theme.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.smallCornerRadius, style: .continuous)
                            .stroke(isSelected ? shift.color : Color.clear, lineWidth: 2)
                    )
                    .shadow(color: Theme.blushDeep.opacity(0.08), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(.plain)
    }

    private var dayText: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE"
        return f.string(from: date)
    }

    private var dateText: String {
        let f = DateFormatter()
        f.dateFormat = "d MMMM yyyy"
        return f.string(from: date)
    }
}
