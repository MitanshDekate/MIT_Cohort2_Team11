import SwiftUI
import Combine

// Reusable rows for the Add, Edit and Refill screens

// Typed strength value + unit dropdown
struct StrengthRow: View {
    @Binding var med: Medication
    var focus: FocusState<MedField?>.Binding

    var body: some View {
        HStack {
            Text("Strength")
            TextField("500", text: $med.strength)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .focused(focus, equals: .strength)
            Picker("Unit", selection: $med.unit) {
                ForEach(StrengthUnit.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.menu)
            .labelsHidden()
        }
    }
}

// Reminder times with time pickers and toggles
struct ReminderTimeRows: View {
    @Binding var med: Medication

    var body: some View {
        ForEach($med.reminders) { $reminder in
            HStack {
                Image(systemName: "clock").foregroundColor(.primaryPurple)
                DatePicker("Time", selection: $reminder.time, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                Spacer()
                Toggle("Reminder", isOn: $reminder.isOn).labelsHidden()
            }
        }
        .onDelete { med.reminders.remove(atOffsets: $0) }

        if med.frequency == .onceWeekly {
            Picker("Day of the week", selection: $med.weekday) {
                ForEach(1...7, id: \.self) { Text(Calendar.current.weekdaySymbols[$0 - 1]).tag($0) }
            }
        }

        Button {
            med.reminders.append(Reminder(time: Medication.time(hour: 12, minute: 0)))
            // Three or more times a day no longer fits "once" or "twice" daily
            if med.frequency == .onceDaily || med.frequency == .twiceDaily { med.frequency = .custom }
        } label: {
            Label("Add Another Time", systemImage: "plus.circle")
        }
    }
}

// "How often?" options
struct FrequencyGrid: View {
    @Binding var med: Medication

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(Frequency.allCases) { option in
                let isSelected = med.frequency == option
                Button { med.applyFrequency(option) } label: {
                    Text(option.rawValue)
                        .font(.subheadline)
                        .foregroundColor(isSelected ? .primaryPurple : .primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 44)   // minimum touch target (HIG)
                        .background(isSelected ? Color.lavenderTint : Color.clear)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(isSelected ? Color.primaryPurple : Color.softLavender, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}

// Shown when "Custom" is selected: repeat every N days / weeks
struct CustomFrequencyRows: View {
    @Binding var med: Medication

    var body: some View {
        if med.frequency == .custom {
            Stepper("Repeat every \(med.customEvery)", value: $med.customEvery, in: 1...30)
            Picker("Unit", selection: $med.customUnit) {
                ForEach(CustomUnit.allCases) { Text($0.rawValue.capitalized).tag($0) }
            }
            .pickerStyle(.menu)
        }
    }
}

// Current stock and low-stock level, typed as numbers.
// The same rows are used when adding a medication and when refilling it.
struct StockInputRows: View {
    @Binding var med: Medication
    var focus: FocusState<MedField?>.Binding

    var body: some View {
        numberRow("Current Stock", value: $med.currentStock, field: .currentStock)
        numberRow("Remind me when", value: $med.lowThreshold, field: .lowStock)
    }

    private func numberRow(_ title: String, value: Binding<Int>, field: MedField) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 80)
                .focused(focus, equals: field)
            Text(med.type.stockUnit).foregroundColor(.secondaryText)
        }
    }
}

struct RefillRows: View {
    @Binding var med: Medication
    var focus: FocusState<MedField?>.Binding

    var body: some View {
        Toggle("Track Medication Stock", isOn: $med.tracksStock)
        if med.tracksStock {
            StockInputRows(med: $med, focus: focus)
        }
    }
}
