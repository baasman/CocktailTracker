import SwiftUI

/// A single row in the Timeline. Compact card showing a cocktail's
/// name, date, optional thumbnail, and overall rating.
struct TimelineCard: View {
    let cocktail: Cocktail

    var body: some View {
        HStack(spacing: Spacing.md) {
            thumbnail
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(cocktail.name)
                    .font(.title)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                Text(cocktail.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
            Spacer()
            ratingBadge
        }
        .padding(Spacing.md)
        .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: CornerRadius.card))
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let filename = cocktail.photoFilename,
           let image = PhotoStore.read(filename: filename) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.thumb))
        } else {
            placeholderThumbnail
        }
    }

    private var placeholderThumbnail: some View {
        RoundedRectangle(cornerRadius: CornerRadius.thumb)
            .fill(Color.surface)
            .frame(width: 64, height: 64)
            .overlay {
                Text(String(cocktail.name.prefix(1)).uppercased())
                    .font(.title)
                    .foregroundStyle(Color.textSecondary)
            }
    }

    private var ratingBadge: some View {
        Text(cocktail.overallRating.map { String(format: "%.1f", $0) } ?? "—")
            .font(.mono)
            .foregroundStyle(cocktail.overallRating == nil ? Color.textSecondary : Color.textPrimary)
            .frame(minWidth: 32, alignment: .trailing)
    }
}
