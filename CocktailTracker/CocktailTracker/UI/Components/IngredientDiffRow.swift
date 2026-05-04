import SwiftUI

/// One row in the Compare View ingredient diff. Renders a `DiffEntry` with the
/// appropriate color treatment per the design doc:
///   - unchanged: plain text both sides
///   - added:     green "+" prefix, name + amount in diffAdded
///   - removed:   strikethrough name + amount in diffRemoved
///   - changed:   name + old amount → new amount with the arrow in accent color
struct IngredientDiffRow: View {
    let entry: DiffEntry

    var body: some View {
        HStack(spacing: Spacing.sm) {
            switch entry {
            case .unchanged(let name, let amount, let unit):
                Text(name)
                    .font(.bodyText)
                    .foregroundStyle(Color.textPrimary)
                Spacer()
                Text(formatAmount(amount, unit: unit))
                    .font(.mono)
                    .foregroundStyle(Color.textPrimary)

            case .added(let name, let amount, let unit):
                HStack(spacing: 4) {
                    Text("+")
                        .font(.mono)
                    Text(name)
                        .font(.bodyText)
                }
                .foregroundStyle(Color.diffAdded)
                Spacer()
                Text(formatAmount(amount, unit: unit))
                    .font(.mono)
                    .foregroundStyle(Color.diffAdded)

            case .removed(let name, let amount, let unit):
                Text(name)
                    .font(.bodyText)
                    .foregroundStyle(Color.diffRemoved)
                    .strikethrough()
                Spacer()
                Text(formatAmount(amount, unit: unit))
                    .font(.mono)
                    .foregroundStyle(Color.diffRemoved)
                    .strikethrough()

            case .changed(let name, let oldAmount, let oldUnit, let newAmount, let newUnit):
                Text(name)
                    .font(.bodyText)
                    .foregroundStyle(Color.diffChanged)
                Spacer()
                HStack(spacing: 4) {
                    Text(formatAmount(oldAmount, unit: oldUnit))
                        .font(.mono)
                        .foregroundStyle(Color.diffChanged)
                    Image(systemName: "arrow.right")
                        .font(.monoSmall)
                        .foregroundStyle(Color.accentBB)
                    Text(formatAmount(newAmount, unit: newUnit))
                        .font(.mono)
                        .foregroundStyle(Color.diffChanged)
                }
            }
        }
    }

    private func formatAmount(_ amount: Double, unit: String) -> String {
        let formatted = amount == amount.rounded() ? String(format: "%.0f", amount) : String(format: "%g", amount)
        return unit.isEmpty ? formatted : "\(formatted) \(unit)"
    }
}
