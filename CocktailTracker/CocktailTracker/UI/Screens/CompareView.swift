import SwiftUI
import SwiftData

/// The differentiator. Side-by-side comparison of two versions of a cocktail —
/// ingredient diff with color-coded changes, Overall rating delta as the headline,
/// and per-axis comparison rows for shared rating axes.
struct CompareView: View {
    @Environment(\.dismiss) private var dismiss

    private let chain: [Cocktail]
    @State private var leftCocktail: Cocktail
    @State private var rightCocktail: Cocktail

    init(cocktail: Cocktail) {
        let computedChain = VersionChain.chain(from: cocktail)
        self.chain = computedChain
        // Default: earliest vs latest. User can change via the pickers.
        let first = computedChain.first ?? cocktail
        let last = computedChain.last ?? cocktail
        self._leftCocktail = State(initialValue: first)
        self._rightCocktail = State(initialValue: last)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.surface.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.xl) {
                        versionPickers
                        ingredientsSection
                        overallSection
                        if !axisRows.isEmpty {
                            axesSection
                        }
                    }
                    .padding(Spacing.md)
                }
            }
            .navigationTitle(rightCocktail.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.accentBB)
                }
            }
        }
    }

    // MARK: - Sections

    private var versionPickers: some View {
        HStack(spacing: Spacing.md) {
            VersionPickerControl(selection: $leftCocktail, options: chain, label: "Left")
            Image(systemName: "arrow.right")
                .font(.title3)
                .foregroundStyle(Color.accentBB)
            VersionPickerControl(selection: $rightCocktail, options: chain, label: "Right")
        }
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionHeader("INGREDIENTS")
            Divider().background(Color.divider)
            VStack(spacing: Spacing.sm) {
                ForEach(Array(diff.enumerated()), id: \.offset) { _, entry in
                    IngredientDiffRow(entry: entry)
                }
                if diff.isEmpty {
                    Text("No ingredients on either side.")
                        .font(.bodyText)
                        .foregroundStyle(Color.textSecondary)
                        .italic()
                }
            }
        }
    }

    private var overallSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionHeader("OVERALL")
            Divider().background(Color.divider)
            RatingComparisonRow(
                label: "Overall",
                leftValue: leftCocktail.overallRating,
                rightValue: rightCocktail.overallRating,
                isHero: true
            )
            .padding(.vertical, Spacing.sm)
        }
    }

    private var axesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionHeader("AXES")
            Divider().background(Color.divider)
            VStack(spacing: Spacing.md) {
                ForEach(axisRows, id: \.name) { row in
                    RatingComparisonRow(
                        label: row.name,
                        leftValue: row.left,
                        rightValue: row.right
                    )
                }
            }
        }
    }

    // MARK: - Computed

    /// Ingredient diff using the engine. Order-independent on key.
    private var diff: [DiffEntry] {
        DiffEngine.diff(left: leftCocktail.diffInputs, right: rightCocktail.diffInputs)
    }

    /// One row per secondary axis where at least one side has a rating.
    /// Axes neither side rated are omitted entirely.
    private var axisRows: [(name: String, left: Double?, right: Double?)] {
        let leftByName = Dictionary(
            uniqueKeysWithValues: (leftCocktail.ratings ?? []).map { ($0.name, $0.value) }
        )
        let rightByName = Dictionary(
            uniqueKeysWithValues: (rightCocktail.ratings ?? []).map { ($0.name, $0.value) }
        )
        return RatingAxis.secondaryAxisNames.compactMap { name in
            let l = leftByName[name]
            let r = rightByName[name]
            guard l != nil || r != nil else { return nil }
            return (name: name, left: l, right: r)
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.sectionHeader)
            .tracking(1.5)
            .foregroundStyle(Color.textSecondary)
    }
}

/// Picker for a single side of the comparison. Tapping shows a Menu of all
/// versions in the chain. Each menu item shows "vN — date".
private struct VersionPickerControl: View {
    @Binding var selection: Cocktail
    let options: [Cocktail]
    let label: String

    var body: some View {
        Menu {
            ForEach(Array(options.enumerated()), id: \.element.persistentModelID) { idx, option in
                Button {
                    selection = option
                } label: {
                    Label(
                        "v\(idx + 1) — \(option.createdAt.formatted(date: .abbreviated, time: .omitted))",
                        systemImage: option === selection ? "checkmark" : ""
                    )
                }
            }
        } label: {
            VStack(spacing: Spacing.xxs) {
                Text("v\(versionNumber(of: selection))")
                    .font(.title)
                    .foregroundStyle(Color.textPrimary)
                Text(selection.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.md)
            .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: CornerRadius.card))
        }
    }

    private func versionNumber(of cocktail: Cocktail) -> Int {
        (options.firstIndex(where: { $0 === cocktail }) ?? 0) + 1
    }
}
