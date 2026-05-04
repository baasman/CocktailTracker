import SwiftUI

/// Mutable draft for a secondary rating axis. `touched` separates "user rated this"
/// from "user skipped this." Untouched axes do NOT create RatingAxis rows on save.
struct AxisDraft: Identifiable, Equatable {
    let id = UUID()
    let name: String
    var touched: Bool = false
    var value: Double = 5.0
}

/// Single secondary axis row. Two states:
/// - Untouched: shows axis name + "Tap to rate" affordance, no slider thumb
/// - Touched:   shows axis name + slider + value, plus a long-press to un-rate
struct AxisSliderRow: View {
    @Binding var draft: AxisDraft

    var body: some View {
        HStack(spacing: Spacing.md) {
            Text(draft.name)
                .font(.bodyText)
                .foregroundStyle(draft.touched ? Color.textPrimary : Color.textSecondary)
                .frame(width: 96, alignment: .leading)

            if draft.touched {
                Slider(value: $draft.value, in: 0...10, step: 0.5)
                    .tint(Color.accentBB)
                Text(String(format: "%.1f", draft.value))
                    .font(.mono)
                    .foregroundStyle(Color.textPrimary)
                    .frame(width: 36, alignment: .trailing)
            } else {
                Button {
                    draft.touched = true
                    draft.value = 5.0
                } label: {
                    Text("Tap to rate")
                        .font(.bodyText)
                        .foregroundStyle(Color.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(height: TouchTarget.minimum)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .contentShape(Rectangle())
        .onLongPressGesture {
            // Long-press to un-rate, returning the row to "untouched" state.
            // Only meaningful when already touched; no-op otherwise.
            if draft.touched {
                draft.touched = false
            }
        }
    }
}
