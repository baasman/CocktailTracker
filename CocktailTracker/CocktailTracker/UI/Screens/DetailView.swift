import SwiftUI
import SwiftData

/// Detail screen for a single cocktail.
/// Includes: name, version label (when versioned), Overall rating, ingredients,
/// notes, version list (when versioned), "Make again" button, "Compare" button.
/// Photos still land in a later pass.
struct DetailView: View {
    let cocktail: Cocktail

    @State private var showingMakeAgain = false
    @State private var showingCompare = false

    /// True if this cocktail is part of a multi-version chain (has parent or children).
    private var isVersioned: Bool {
        cocktail.parent != nil || !(cocktail.children?.isEmpty ?? true)
    }

    /// Full chain (root → ... → leaf) including this cocktail.
    private var chain: [Cocktail] {
        VersionChain.chain(from: cocktail)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                header
                ingredientsSection
                if !cocktail.notes.isEmpty {
                    notesSection
                }
                if isVersioned {
                    VersionListSection(chain: chain, current: cocktail)
                }
            }
            .padding(Spacing.md)
        }
        .background(Color.surface)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isVersioned {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCompare = true
                    } label: {
                        Image(systemName: "arrow.left.arrow.right")
                            .foregroundStyle(Color.accentBB)
                    }
                    .accessibilityLabel("Compare versions")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingMakeAgain = true
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .foregroundStyle(Color.accentBB)
                }
                .accessibilityLabel("Make again")
            }
        }
        .sheet(isPresented: $showingMakeAgain) {
            // Per design: Make Again always creates a child of the current chain LEAF,
            // never of an intermediate node. Prevents silent forks.
            let leaf = VersionChain.leaf(from: cocktail)
            NewEntryView(prefillFrom: leaf, parent: leaf)
        }
        .sheet(isPresented: $showingCompare) {
            CompareView(cocktail: cocktail)
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(cocktail.name)
                    .font(.displayLarge)
                    .foregroundStyle(Color.textPrimary)
                HStack(spacing: Spacing.sm) {
                    if isVersioned {
                        Text("v\(VersionChain.depth(of: cocktail))")
                            .font(.monoSmall)
                            .foregroundStyle(Color.accentBB)
                    }
                    Text(cocktail.createdAt.formatted(date: .long, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
            }
            Spacer()
            if let rating = cocktail.overallRating {
                Text(String(format: "%.1f", rating))
                    .font(.system(size: 32, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.accentBB)
                    .accessibilityLabel("Overall rating: \(String(format: "%.1f", rating)) out of 10")
            }
        }
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionHeader("INGREDIENTS")
            Divider().background(Color.divider)
            VStack(spacing: Spacing.sm) {
                ForEach(cocktail.orderedIngredients) { ingredient in
                    HStack {
                        Text(ingredient.name)
                            .font(.bodyText)
                            .foregroundStyle(Color.textPrimary)
                        Spacer()
                        Text(formatAmount(ingredient.amount, unit: ingredient.unit))
                            .font(.mono)
                            .foregroundStyle(Color.textPrimary)
                    }
                }
                if cocktail.orderedIngredients.isEmpty {
                    Text("No ingredients logged.")
                        .font(.bodyText)
                        .foregroundStyle(Color.textSecondary)
                        .italic()
                }
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionHeader("NOTES")
            Divider().background(Color.divider)
            Text(cocktail.notes)
                .font(.bodyText)
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.leading)
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.sectionHeader)
            .tracking(1.5)
            .foregroundStyle(Color.textSecondary)
    }

    private func formatAmount(_ amount: Double, unit: String) -> String {
        // Strip trailing zeros for cleaner display: 1.0 → "1", 0.75 → "0.75"
        let formatted: String
        if amount == amount.rounded() {
            formatted = String(format: "%.0f", amount)
        } else {
            formatted = String(format: "%g", amount)
        }
        return unit.isEmpty ? formatted : "\(formatted) \(unit)"
    }
}
