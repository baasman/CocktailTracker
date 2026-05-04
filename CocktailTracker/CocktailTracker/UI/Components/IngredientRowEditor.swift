import SwiftUI

/// Mutable draft for an ingredient. Used by NewEntryView's @State array
/// so we can edit ingredients before they become @Model rows.
struct IngredientDraft: Identifiable, Equatable {
    let id = UUID()
    var name: String = ""
    var amount: Double = 0
    var unit: String = "oz"
}

/// Editable row for one ingredient in the New Entry form.
/// Three fields: name (flex), amount (numeric), unit (short text).
struct IngredientRowEditor: View {
    @Binding var draft: IngredientDraft

    var body: some View {
        HStack(spacing: Spacing.sm) {
            TextField("Ingredient", text: $draft.name)
                .font(.bodyText)
                .foregroundStyle(Color.textPrimary)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
            TextField("0", value: $draft.amount, format: .number)
                .font(.mono)
                .foregroundStyle(Color.textPrimary)
                .keyboardType(.decimalPad)
                .frame(width: 56)
                .multilineTextAlignment(.trailing)
            TextField("oz", text: $draft.unit)
                .font(.mono)
                .foregroundStyle(Color.textSecondary)
                .frame(width: 56)
                .multilineTextAlignment(.leading)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
    }
}
