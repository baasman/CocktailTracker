import Foundation
import SwiftData

@Model
final class RatingAxis {
    var name: String
    var value: Double
    var cocktail: Cocktail?

    init(name: String, value: Double, cocktail: Cocktail? = nil) {
        self.name = name
        self.value = value
        self.cocktail = cocktail
    }
}

extension RatingAxis {
    /// The five secondary rating axes available in the Slider Sheet.
    /// Order matches the Slider Sheet display order.
    static let secondaryAxisNames: [String] = [
        "Balance",
        "Sweetness",
        "Strength",
        "Complexity",
        "Make again"
    ]
}
