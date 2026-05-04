import Foundation
import SwiftData

@Model
final class Ingredient {
    var name: String
    var key: String
    var amount: Double
    var unit: String
    var order: Int
    var cocktail: Cocktail?

    init(
        name: String,
        amount: Double,
        unit: String,
        order: Int,
        cocktail: Cocktail? = nil
    ) {
        self.name = name
        self.key = IngredientKey.normalize(name)
        self.amount = amount
        self.unit = unit
        self.order = order
        self.cocktail = cocktail
    }
}
