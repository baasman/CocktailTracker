import Foundation
import SwiftData

@Model
final class Cocktail {
    var name: String
    var createdAt: Date
    var notes: String
    var photoFilename: String?
    var overallRating: Double?

    var parent: Cocktail?

    @Relationship(deleteRule: .cascade, inverse: \Cocktail.parent)
    var children: [Cocktail]?

    @Relationship(deleteRule: .cascade, inverse: \Ingredient.cocktail)
    var ingredients: [Ingredient]?

    @Relationship(deleteRule: .cascade, inverse: \RatingAxis.cocktail)
    var ratings: [RatingAxis]?

    init(
        name: String,
        createdAt: Date = .now,
        notes: String = "",
        photoFilename: String? = nil,
        overallRating: Double? = nil,
        parent: Cocktail? = nil
    ) {
        self.name = name
        self.createdAt = createdAt
        self.notes = notes
        self.photoFilename = photoFilename
        self.overallRating = overallRating
        self.parent = parent
    }
}

extension Cocktail {
    var orderedIngredients: [Ingredient] {
        (ingredients ?? []).sorted { $0.order < $1.order }
    }

    var diffInputs: [DiffInput] {
        orderedIngredients.map {
            DiffInput(key: $0.key, name: $0.name, amount: $0.amount, unit: $0.unit)
        }
    }
}


