import SwiftUI

/// Section on Detail showing every version in the current cocktail's chain.
/// The current version is highlighted and not tappable; others push to their Detail.
struct VersionListSection: View {
    let chain: [Cocktail]
    let current: Cocktail

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            sectionHeader
            Divider().background(Color.divider)
            VStack(spacing: 0) {
                ForEach(Array(chain.enumerated()), id: \.element.persistentModelID) { idx, version in
                    let versionNumber = idx + 1
                    let isCurrent = version === current
                    if isCurrent {
                        VersionRow(version: versionNumber, cocktail: version, isCurrent: true)
                    } else {
                        NavigationLink(value: version) {
                            VersionRow(version: versionNumber, cocktail: version, isCurrent: false)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var sectionHeader: some View {
        Text("VERSIONS")
            .font(.sectionHeader)
            .tracking(1.5)
            .foregroundStyle(Color.textSecondary)
    }
}

/// Single row in the VersionListSection.
private struct VersionRow: View {
    let version: Int
    let cocktail: Cocktail
    let isCurrent: Bool

    var body: some View {
        HStack(spacing: Spacing.md) {
            Text("v\(version)")
                .font(.mono)
                .foregroundStyle(isCurrent ? Color.accentBB : Color.textPrimary)
                .frame(width: 32, alignment: .leading)

            Text(cocktail.createdAt.formatted(date: .abbreviated, time: .omitted))
                .font(.caption)
                .foregroundStyle(Color.textSecondary)

            Spacer()

            Text(cocktail.overallRating.map { String(format: "%.1f", $0) } ?? "—")
                .font(.mono)
                .foregroundStyle(cocktail.overallRating == nil ? Color.textSecondary : Color.textPrimary)

            if isCurrent {
                Image(systemName: "circle.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(Color.accentBB)
            } else {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(.vertical, Spacing.sm)
    }
}
