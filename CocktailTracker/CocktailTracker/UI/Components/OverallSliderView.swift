import SwiftUI

/// Hero slider for Overall rating. Large mono numeric readout above a 0-10 slider
/// with anchor labels. Used in NewEntryView's rating section.
struct OverallSliderView: View {
    @Binding var value: Double

    var body: some View {
        VStack(spacing: Spacing.md) {
            Text(String(format: "%.1f", value))
                .font(.system(size: 56, weight: .bold, design: .monospaced))
                .foregroundStyle(Color.accentBB)
                .contentTransition(.numericText())
                .animation(.easeOut(duration: 0.15), value: value)

            Slider(value: $value, in: 0...10, step: 0.5)
                .tint(Color.accentBB)

            HStack {
                Text("0")
                Spacer()
                Text("5")
                Spacer()
                Text("10")
            }
            .font(.monoSmall)
            .foregroundStyle(Color.textSecondary)
        }
    }
}
