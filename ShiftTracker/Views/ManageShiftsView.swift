import SwiftUI

/// Lists every shift type — the seeded defaults plus anything she's added
/// — with the ability to add, edit, or (for custom ones) delete.
struct ManageShiftsView: View {
    @EnvironmentObject var shiftStore: ShiftStore
    @Environment(\.dismiss) var dismiss
    @State private var editingShift: ShiftType?
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.cream.ignoresSafeArea()
                List {
                    ForEach(shiftStore.shifts) { shift in
                        Button {
                            editingShift = shift
                        } label: {
                            row(for: shift)
                        }
                        .listRowBackground(Theme.card)
                        .swipeActions(edge: .trailing) {
                            if shift.isCustom {
                                Button(role: .destructive) {
                                    shiftStore.deleteShift(shift)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Manage Shifts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(item: $editingShift) { shift in
                ShiftEditorView(existingShift: shift)
                    .environmentObject(shiftStore)
            }
            .sheet(isPresented: $showingAddSheet) {
                ShiftEditorView(existingShift: nil)
                    .environmentObject(shiftStore)
            }
        }
    }

    private func row(for shift: ShiftType) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(shift.color.opacity(0.2)).frame(width: 40, height: 40)
                shiftGlyph(shift, size: 15)
                    .foregroundColor(shift.color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(shift.name)
                    .font(.rounded(15, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
                if let timeRange = shift.timeRangeText {
                    Text(timeRange)
                        .font(.rounded(12, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                } else {
                    Text(shift.code)
                        .font(.rounded(12, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Theme.textSecondary.opacity(0.5))
        }
        .padding(.vertical, 4)
    }
}

/// Add or edit a shift's code, name, and optional time range. Color is
/// auto-picked when adding and shown read-only — no manual color picker.
struct ShiftEditorView: View {
    @EnvironmentObject var shiftStore: ShiftStore
    @Environment(\.dismiss) var dismiss
    let existingShift: ShiftType?

    @State private var code: String
    @State private var name: String
    @State private var hasTimeRange: Bool
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var previewColorHex: String

    init(existingShift: ShiftType?) {
        self.existingShift = existingShift
        _code = State(initialValue: existingShift?.code ?? "")
        _name = State(initialValue: existingShift?.name ?? "")
        _hasTimeRange = State(initialValue: existingShift?.startTime != nil && existingShift?.endTime != nil)
        _startTime = State(initialValue: Self.date(from: existingShift?.startTime) ?? Self.defaultStart)
        _endTime = State(initialValue: Self.date(from: existingShift?.endTime) ?? Self.defaultEnd)
        _previewColorHex = State(initialValue: existingShift?.colorHex ?? "")
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.cream.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        colorPreview

                        VStack(alignment: .leading, spacing: 14) {
                            field(title: "Code") {
                                TextField("e.g. TRN", text: $code)
                                    .textInputAutocapitalization(.characters)
                            }
                            field(title: "Name") {
                                TextField("e.g. Training Day", text: $name)
                            }
                        }
                        .cardBackground()

                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Has set hours", isOn: $hasTimeRange)
                                .font(.rounded(14, weight: .semibold))
                                .foregroundColor(Theme.textPrimary)
                                .tint(Theme.blushDeep)

                            if hasTimeRange {
                                DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                                DatePicker("End", selection: $endTime, displayedComponents: .hourAndMinute)
                            }
                        }
                        .font(.rounded(14, weight: .medium))
                        .foregroundColor(Theme.textPrimary)
                        .cardBackground()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle(existingShift == nil ? "Add Shift" : "Edit Shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(code.trimmingCharacters(in: .whitespaces).isEmpty
                            || name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private var colorPreview: some View {
        VStack(spacing: 8) {
            Circle()
                .fill(previewColorHex.isEmpty ? Theme.blush : Color(hex: previewColorHex))
                .frame(width: 56, height: 56)
            Text(existingShift == nil ? "Color picked automatically" : "Current color")
                .font(.rounded(12, weight: .medium))
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.top, 8)
    }

    private func field<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.rounded(12, weight: .bold))
                .foregroundColor(Theme.textSecondary)
            content()
                .font(.rounded(15, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
        }
    }

    private func save() {
        let trimmedCode = code.trimmingCharacters(in: .whitespaces)
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let start = hasTimeRange ? Self.timeString(from: startTime) : nil
        let end = hasTimeRange ? Self.timeString(from: endTime) : nil

        if var shift = existingShift {
            shift.code = trimmedCode
            shift.name = trimmedName
            shift.startTime = start
            shift.endTime = end
            shiftStore.updateShift(shift)
        } else {
            shiftStore.addShift(code: trimmedCode, name: trimmedName, startTime: start, endTime: end)
        }
        dismiss()
    }

    private static let defaultStart = Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date()
    private static let defaultEnd = Calendar.current.date(bySettingHour: 15, minute: 0, second: 0, of: Date()) ?? Date()

    private static func date(from timeString: String?) -> Date? {
        guard let timeString else { return nil }
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.date(from: timeString)
    }

    private static func timeString(from date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }
}
