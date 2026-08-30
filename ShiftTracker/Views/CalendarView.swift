import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var dutyStore: DutyStore
    @EnvironmentObject var shiftStore: ShiftStore
    @State private var displayedMonth: Date = Date()
    @State private var selectedDate: IdentifiableDate? = nil
    @State private var showingManageShifts = false

    private var calendar: Calendar { Calendar.current }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        header
                        monthCard
                        legend
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedDate) { item in
                ShiftPickerSheet(date: item.date)
                    .environmentObject(dutyStore)
                    .environmentObject(shiftStore)
                    .presentationDetents([.fraction(0.58)])
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showingManageShifts) {
                ManageShiftsView()
                    .environmentObject(shiftStore)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Hello, My Love 🌸")
                    .font(.rounded(14, weight: .semibold))
                    .foregroundColor(Theme.textSecondary)
                Text("Your Roster")
                    .font(.rounded(28, weight: .heavy))
                    .foregroundColor(Theme.textPrimary)
            }
            Spacer()
        }
        .padding(.top, 8)
    }

    private var monthCard: some View {
        VStack(spacing: 14) {
            monthHeader
            weekdayHeader
            dayGrid
        }
        .cardBackground()
    }

    private var monthHeader: some View {
        HStack {
            CircleIconButton(systemImage: "chevron.left") { changeMonth(by: -1) }
            Spacer()
            Text(monthTitle)
                .font(.rounded(18, weight: .bold))
                .foregroundColor(Theme.textPrimary)
            Spacer()
            CircleIconButton(systemImage: "chevron.right") { changeMonth(by: 1) }
        }
    }

    private var weekdayHeader: some View {
        HStack {
            ForEach(shortWeekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.rounded(11, weight: .bold))
                    .foregroundColor(Theme.textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var dayGrid: some View {
        let days = daysInMonthGrid()
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                if let day = day {
                    dayCell(for: day)
                } else {
                    Color.clear.frame(height: 50)
                }
            }
        }
    }

    private func dayCell(for date: Date) -> some View {
        let shift = dutyStore.shift(for: date)
        let isToday = calendar.isDateInToday(date)
        return Button {
            selectedDate = IdentifiableDate(date: date)
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.rounded(13, weight: isToday ? .heavy : .semibold))
                    .foregroundColor(shift != nil ? .white : (isToday ? Theme.blushDeep : Theme.textPrimary))
                if let shift = shift {
                    Text(shift.code)
                        .font(.rounded(11, weight: .heavy))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    Circle()
                        .fill(isToday ? Theme.blushDeep : Color.clear)
                        .frame(width: 4, height: 4)
                        .padding(.top, 6)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(shift?.color ?? (isToday ? Theme.blush.opacity(0.12) : Color.clear))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isToday ? Theme.blushDeep : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionTitle(text: "Shift Legend")
                Spacer()
                Button {
                    showingManageShifts = true
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.blushDeep)
                        .frame(width: 34, height: 34)
                        .contentShape(Rectangle())
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(shiftStore.shifts) { shift in
                    ShiftChip(shift: shift)
                }
            }
        }
        .cardBackground()
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: displayedMonth)
    }

    private var shortWeekdaySymbols: [String] {
        var symbols = calendar.shortWeekdaySymbols
        let firstWeekday = calendar.firstWeekday
        if firstWeekday > 1 {
            let offset = firstWeekday - 1
            symbols = Array(symbols[offset...] + symbols[..<offset])
        }
        return symbols
    }

    private func changeMonth(by value: Int) {
        if let newDate = calendar.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = newDate
        }
    }

    /// Builds a 7-column grid of dates for the displayed month, padded
    /// with nils so the first day lines up under the correct weekday.
    private func daysInMonthGrid() -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth) else {
            return []
        }
        var days: [Date?] = []
        let firstWeekday = calendar.component(.weekday, from: monthInterval.start)
        let leadingEmpty = (firstWeekday - calendar.firstWeekday + 7) % 7
        for _ in 0..<leadingEmpty {
            days.append(nil)
        }
        var current = monthInterval.start
        while current < monthInterval.end {
            days.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }
        while days.count % 7 != 0 {
            days.append(nil)
        }
        return days
    }
}
