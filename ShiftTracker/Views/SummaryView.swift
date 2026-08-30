import SwiftUI

struct SummaryView: View {
    @EnvironmentObject var dutyStore: DutyStore
    @EnvironmentObject var shiftStore: ShiftStore
    @State private var displayedMonth: Date = Date()

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        header
                        monthNav
                        statsRow
                        breakdownGrid
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        HStack {
            Text("Summary")
                .font(.rounded(28, weight: .heavy))
                .foregroundColor(Theme.textPrimary)
            Spacer()
        }
        .padding(.top, 8)
    }

    private var monthNav: some View {
        HStack {
            CircleIconButton(systemImage: "chevron.left") { changeMonth(by: -1) }
            Spacer()
            Text(monthTitle)
                .font(.rounded(17, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            Spacer()
            CircleIconButton(systemImage: "chevron.right") { changeMonth(by: 1) }
        }
        .cardBackground(padding: 12)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            heroStat(title: "Days Scheduled", value: "\(totalCount)", icon: "sparkles", gradient: Theme.heroGradient)
            heroStat(title: "Hours Worked", value: hoursWorkedText, icon: "clock.fill", gradient: Theme.hoursGradient)
        }
    }

    private func heroStat(title: String, value: String, icon: String, gradient: LinearGradient) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.white.opacity(0.85))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.rounded(11, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                Text(value)
                    .font(.rounded(24, weight: .heavy))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                .fill(gradient)
                .shadow(color: Theme.blushDeep.opacity(0.25), radius: 14, x: 0, y: 8)
        )
    }

    private var breakdownGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "Shift Breakdown")
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(shiftStore.shifts) { shift in
                    statCard(shift)
                }
            }
        }
    }

    private func statCard(_ shift: ShiftType) -> some View {
        let count = counts[shift.id] ?? 0
        let maxCount = max(counts.values.max() ?? 0, 1)
        let fraction = Double(count) / Double(maxCount)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    Circle().fill(shift.color.opacity(0.18)).frame(width: 34, height: 34)
                    shiftGlyph(shift, size: 14)
                        .foregroundColor(shift.color)
                }
                Spacer()
                Text("\(count)")
                    .font(.rounded(22, weight: .heavy))
                    .foregroundColor(Theme.textPrimary)
            }
            Text(shift.name)
                .font(.rounded(12, weight: .semibold))
                .foregroundColor(Theme.textSecondary)

            if count > 0, let perShift = shift.durationMinutes {
                Text("\(formatMinutes(perShift * count)) worked")
                    .font(.rounded(10, weight: .medium))
                    .foregroundColor(shift.color)
            }

            GeometryReader { geo in
                Capsule()
                    .fill(Color.black.opacity(0.05))
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(shift.color)
                            .frame(width: geo.size.width * fraction)
                    }
            }
            .frame(height: 6)
        }
        .cardBackground(padding: 14)
    }

    private var counts: [String: Int] { dutyStore.counts(forMonthOf: displayedMonth) }
    private var totalCount: Int { counts.values.reduce(0, +) }

    private var hasAnyShiftHours: Bool { shiftStore.shifts.contains { $0.durationMinutes != nil } }

    private var totalMinutesWorked: Int {
        shiftStore.shifts.reduce(0) { partial, shift in
            guard let duration = shift.durationMinutes else { return partial }
            return partial + duration * (counts[shift.id] ?? 0)
        }
    }

    private var hoursWorkedText: String {
        hasAnyShiftHours ? formatMinutes(totalMinutesWorked) : "Set hours ✏️"
    }

    private func formatMinutes(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        if h == 0 { return "\(m)m" }
        if m == 0 { return "\(h)h" }
        return "\(h)h \(m)m"
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: displayedMonth)
    }

    private func changeMonth(by value: Int) {
        if let newDate = Calendar.current.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = newDate
        }
    }
}
