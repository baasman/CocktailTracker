import SwiftUI
import SwiftData

/// Sheet for creating a new cocktail entry. Form covers name + ingredients + notes
/// + rating (Overall slider + 5 optional secondary axes). No photo picker yet.
struct NewEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var toast: ToastCenter

    private let parent: Cocktail?

    @State private var name: String
    @State private var ingredientDrafts: [IngredientDraft]
    @State private var notes: String

    /// True if the user has opened the rating section. Untouched = no rating saved.
    @State private var ratingExpanded: Bool
    @State private var overallValue: Double
    @State private var axisDrafts: [AxisDraft]

    /// Default initializer: blank entry, no parent, no rating.
    init() {
        self.parent = nil
        self._name = State(initialValue: "")
        self._ingredientDrafts = State(initialValue: [IngredientDraft()])
        self._notes = State(initialValue: "")
        self._ratingExpanded = State(initialValue: false)
        self._overallValue = State(initialValue: 5.0)
        self._axisDrafts = State(initialValue: RatingAxis.secondaryAxisNames.map { AxisDraft(name: $0) })
    }

    /// Pre-fill initializer: used by "Make again" to copy ingredients, notes, AND ratings
    /// from `prefillFrom` and link the new entry to `parent` in the version chain.
    /// Per design: parent should always be the current chain leaf, computed by the caller.
    init(prefillFrom: Cocktail, parent: Cocktail) {
        self.parent = parent
        self._name = State(initialValue: prefillFrom.name)
        self._notes = State(initialValue: prefillFrom.notes)
        let drafts = prefillFrom.orderedIngredients.map {
            IngredientDraft(name: $0.name, amount: $0.amount, unit: $0.unit)
        }
        self._ingredientDrafts = State(
            initialValue: drafts.isEmpty ? [IngredientDraft()] : drafts
        )

        // Pre-fill Overall: open the section and seed the value if the parent had one.
        let hadOverall = prefillFrom.overallRating != nil
        self._ratingExpanded = State(initialValue: hadOverall)
        self._overallValue = State(initialValue: prefillFrom.overallRating ?? 5.0)

        // Pre-fill axis drafts: mark touched + carry the value for any axis the parent rated.
        let parentByName = Dictionary(
            uniqueKeysWithValues: (prefillFrom.ratings ?? []).map { ($0.name, $0.value) }
        )
        let prefilledAxes = RatingAxis.secondaryAxisNames.map { axisName -> AxisDraft in
            var draft = AxisDraft(name: axisName)
            if let value = parentByName[axisName] {
                draft.touched = true
                draft.value = value
            }
            return draft
        }
        self._axisDrafts = State(initialValue: prefilledAxes)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.surface.ignoresSafeArea()
                form
            }
            .navigationTitle(parent == nil ? "New cocktail" : "Make again")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .foregroundStyle(canSave ? Color.accentBB : Color.textSecondary)
                        .disabled(!canSave)
                }
            }
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                nameSection
                ingredientsSection
                ratingSection
                notesSection
            }
            .padding(Spacing.md)
        }
    }

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            sectionLabel("NAME")
            TextField("Negroni", text: $name)
                .font(.title)
                .foregroundStyle(Color.textPrimary)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding(Spacing.sm)
                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: CornerRadius.button))
        }
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            sectionLabel("INGREDIENTS")
            VStack(spacing: Spacing.xs) {
                ForEach($ingredientDrafts) { $draft in
                    HStack(spacing: Spacing.xs) {
                        IngredientRowEditor(draft: $draft)
                        Button {
                            removeIngredient(draft.id)
                        } label: {
                            Image(systemName: "minus.circle")
                                .foregroundStyle(Color.textSecondary)
                        }
                        .frame(width: TouchTarget.minimum, height: TouchTarget.minimum)
                    }
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: CornerRadius.button))
                }
            }
            Button {
                ingredientDrafts.append(IngredientDraft())
            } label: {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "plus.circle")
                    Text("Add ingredient")
                        .font(.bodyText)
                }
                .foregroundStyle(Color.accentBB)
                .frame(maxWidth: .infinity, minHeight: TouchTarget.minimum)
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            sectionLabel("NOTES")
            TextField("How was it?", text: $notes, axis: .vertical)
                .font(.bodyText)
                .foregroundStyle(Color.textPrimary)
                .lineLimit(3...8)
                .padding(Spacing.sm)
                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: CornerRadius.button))
        }
    }

    @ViewBuilder
    private var ratingSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            sectionLabel("RATING")
            if ratingExpanded {
                ratingExpandedContent
            } else {
                Button {
                    withAnimation(.easeOut(duration: 0.2)) {
                        ratingExpanded = true
                    }
                } label: {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "star.circle")
                        Text("Add rating")
                            .font(.bodyText)
                    }
                    .foregroundStyle(Color.accentBB)
                    .frame(maxWidth: .infinity, minHeight: TouchTarget.minimum)
                    .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: CornerRadius.button))
                }
            }
        }
    }

    private var ratingExpandedContent: some View {
        VStack(spacing: Spacing.lg) {
            OverallSliderView(value: $overallValue)
                .padding(Spacing.md)
                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: CornerRadius.card))

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("AXES (optional)")
                    .font(.sectionHeader)
                    .tracking(1.5)
                    .foregroundStyle(Color.textSecondary)

                VStack(spacing: Spacing.sm) {
                    ForEach($axisDrafts) { $draft in
                        AxisSliderRow(draft: $draft)
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.xs)
                            .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: CornerRadius.button))
                    }
                }
            }
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.sectionHeader)
            .tracking(1.5)
            .foregroundStyle(Color.textSecondary)
    }

    private func removeIngredient(_ id: IngredientDraft.ID) {
        ingredientDrafts.removeAll { $0.id == id }
        if ingredientDrafts.isEmpty {
            ingredientDrafts.append(IngredientDraft())
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        // Insert the cocktail FIRST, before setting any relationships. SwiftData
        // needs both sides of a relationship to be in the same context for the
        // link to register correctly — setting `parent` on a not-yet-inserted
        // model is silently ignored.
        let cocktail = Cocktail(
            name: trimmedName,
            notes: notes.trimmingCharacters(in: .whitespaces),
            overallRating: ratingExpanded ? overallValue : nil
        )
        context.insert(cocktail)

        if let parent {
            cocktail.parent = parent
        }

        // Ingredients (drop empty rows; cocktail is already in context).
        let validDrafts = ingredientDrafts.filter {
            !$0.name.trimmingCharacters(in: .whitespaces).isEmpty
        }
        for (idx, draft) in validDrafts.enumerated() {
            let ingredient = Ingredient(
                name: draft.name.trimmingCharacters(in: .whitespaces),
                amount: draft.amount,
                unit: draft.unit.trimmingCharacters(in: .whitespaces),
                order: idx,
                cocktail: cocktail
            )
            context.insert(ingredient)
        }

        // Secondary axes — only for rows the user actually touched.
        if ratingExpanded {
            for draft in axisDrafts where draft.touched {
                let axis = RatingAxis(name: draft.name, value: draft.value, cocktail: cocktail)
                context.insert(axis)
            }
        }

        // Save and dismiss only on success. On failure, leave the sheet open and
        // surface the error so the user can fix something or retry.
        do {
            try context.save()
            dismiss()
        } catch {
            toast.show("Couldn't save. Tap to retry.")
        }
    }
}

#Preview {
    NewEntryView()
        .modelContainer(for: [Cocktail.self, Ingredient.self, RatingAxis.self], inMemory: true)
        .environmentObject(ToastCenter())
}
