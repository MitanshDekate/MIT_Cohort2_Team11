import SwiftUI
import Combine

// The text fields on the medication screens
enum MedField: Hashable {
    case strength, currentStock, lowStock
}

extension View {
    // "Done" button above the keyboard (number pads have no return key).
    // It clears the focus of the screen's @FocusState, which closes the keyboard.
    func keyboardDoneButton<Field: Hashable>(focus: FocusState<Field?>.Binding) -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focus.wrappedValue = nil }
            }
        }
    }
}
