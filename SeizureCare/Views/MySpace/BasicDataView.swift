import SwiftUI
import Combine

enum BasicField: Hashable {
    case name, height, weight
}

// The user's basic data. Changes are saved as you type.
struct BasicDataView: View {
    @EnvironmentObject var store: ProfileStore
    @FocusState private var focus: BasicField?

    private let sexOptions = ["Female", "Male", "Non-binary", "Prefer not to say"]
    private let bloodGroups = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"]

    var body: some View {
        Form {
            Section("About you") {
                TextField("Name", text: $store.profile.name)
                    .focused($focus, equals: .name)
                dateOfBirthRows
                Picker("Sex", selection: $store.profile.sex) {
                    Text("Not set").tag(String?.none)
                    ForEach(sexOptions, id: \.self) { Text($0).tag(String?.some($0)) }
                }
            }

            Section {
                numberRow("Height", value: $store.profile.heightCm, unit: "cm", field: .height)
                numberRow("Weight", value: $store.profile.weightKg, unit: "kg", field: .weight)
                Picker("Blood group", selection: $store.profile.bloodGroup) {
                    Text("Not set").tag(String?.none)
                    ForEach(bloodGroups, id: \.self) { Text($0).tag(String?.some($0)) }
                }
            } header: {
                Text("Body")
            } footer: {
                Text("Your details stay on this device.")
            }
        }
        .scrollContentBackground(.hidden)
        .waveBackground()
        .navigationTitle("Basic Data")
        .navigationBarTitleDisplayMode(.inline)
        .keyboardDoneButton(focus: $focus)
    }

    @ViewBuilder
    private var dateOfBirthRows: some View {
        if let birthday = store.profile.dateOfBirth {
            DatePicker("Date of birth",
                       selection: Binding(get: { birthday }, set: { store.profile.dateOfBirth = $0 }),
                       in: ...Date(), displayedComponents: .date)
            if let age = store.profile.age {
                LabeledContent("Age", value: "\(age) years")
            }
        } else {
            Button("Add date of birth") {
                store.profile.dateOfBirth = Calendar.current.date(byAdding: .year, value: -20, to: Date())
            }
        }
    }

    private func numberRow(_ title: String, value: Binding<Double?>, unit: String, field: BasicField) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("Not set", value: value, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
                .focused($focus, equals: field)
            Text(unit).foregroundColor(.secondaryText)
        }
    }
}
