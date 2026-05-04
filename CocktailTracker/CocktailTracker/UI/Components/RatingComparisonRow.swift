import SwiftUI

/// Renders a rating delta between two values on a 0-10 scale.
/// Used for both the Overall hero (large) and the secondary axes (compact).
/// If either side is nil, renders an em-dash for that side and skips the delta.
struct RatingComparisonRow: View {
    let label: String
    let leftValue: Double?
    let rightValue: Double?
    let isHero: Bool

    init(label: String, leftValue: Double?, rightValue: Double?, isHero: Bool = false) {
        self.label = label
        self.leftValue = leftValue
        self.rightValue = rightValue
        self.isHero = isHero
    }

    var body: some View {
        if isHero {
            heroLayout
        } else {
            compactLayout
        }
    }

    /// Hero layout: large mono numerals, prominent scale below, accent delta.
    private var heroLayout: some View {
        VStack(spacing: Spacing.sm) {
            HStack(spacing: Spacing.md) {
                valueText(leftValue, large: true)
                Image(systemName: "arrow.right")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(Color.accentBB)
                valueText(rightValue, large: true)
                Spacer()
                if let delta = computedDelta {
                    Text(deltaString(delta))
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundStyle(deltaColor(delta))
                }
            }
            scaleVisual
        }
    }

    /// Compact layout: name on left, inline scale, delta on right.
    private var compactLayout: some View {
        HStack(spacing: Spacing.md) {
            Text(label)
                .font(.bodyText)
                .foregroundStyle(Color.textPrimary)
                .frame(width: 96, alignment: .leading)
            scaleVisual
                .frame(maxWidth: .infinity)
            if let delta = computedDelta {
                Text(deltaString(delta))
                    .font(.mono)
                    .foregroundStyle(deltaColor(delta))
                    .frame(width: 48, alignment: .trailing)
            } else {
                Text("—")
                    .font(.mono)
                    .foregroundStyle(Color.textSecondary)
                    .frame(width: 48, alignment: .trailing)
            }
        }
    }

    /// Inline horizontal scale showing both values as dots connected by a line.
    /// If either side is missing, falls back to an em-dash.
    private var scaleVisual: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.divider)
                    .frame(height: 2)

                if let l = leftValue, let r = rightValue {
                    let lx = position(for: l, width: width)
                    let rx = position(for: r, width: width)
                    Capsule()
                        .fill(Color.accentBB)
                        .frame(width: abs(rx - lx), height: 2)
                        .offset(x: min(lx, rx))
                    dot(at: lx)
                    dot(at: rx)
                } else if let l = leftValue {
                    dot(at: position(for: l, width: width))
                } else if let r = rightValue {
                    dot(at: position(for: r, width: width))
                }
            }
        }
        .frame(height: 12)
    }

    private func position(for value: Double, width: CGFloat) -> CGFloat {
        CGFloat(value / 10.0) * (width - 8) + 4
    }

    private func dot(at x: CGFloat) -> some View {
        Circle()
            .fill(Color.accentBB)
            .frame(width: 8, height: 8)
            .offset(x: x - 4)
    }

    private func valueText(_ value: Double?, large: Bool) -> some View {
        Group {
            if let v = value {
                Text(String(format: "%.1f", v))
                    .font(.system(size: large ? 36 : 17, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.textPrimary)
            } else {
                Text("—")
                    .font(.system(size: large ? 36 : 17, weight: .regular, design: .monospaced))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private var computedDelta: Double? {
        guard let l = leftValue, let r = rightValue else { return nil }
        return r - l
    }

    private func deltaString(_ delta: Double) -> String {
        let sign = delta > 0 ? "+" : (delta < 0 ? "" : "±")
        return "\(sign)\(String(format: "%.1f", delta))"
    }

    private func deltaColor(_ delta: Double) -> Color {
        if delta > 0 { return .diffAdded }
        if delta < 0 { return .diffRemoved }
        return .textSecondary
    }
}
