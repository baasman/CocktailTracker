import Foundation

/// Normalizes an ingredient name to a canonical key used for autocomplete and diff matching.
/// Lowercased + whitespace-trimmed. "Campari" and "  campari  " both become "campari".
enum IngredientKey {
    static func normalize(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
