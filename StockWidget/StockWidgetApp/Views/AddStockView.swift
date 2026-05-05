import SwiftUI

struct AddStockView: View {
    @Binding var newTicker: String
    var onAdd: () -> Void

    var body: some View {
        HStack {
            TextField("Enter ticker (e.g. AAPL)", text: $newTicker)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .autocapitalization(.allCharacters)
                .disableAutocorrection(true)
            Button("Add", action: onAdd)
                .buttonStyle(.borderedProminent)
                .disabled(newTicker.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }
}
