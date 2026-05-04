import Testing
@testable import CocktailTracker

struct IngredientKeyTests {
    @Test func capitalized_lowercased() {
        #expect(IngredientKey.normalize("Campari") == "campari")
    }

    @Test func padded_trimmed() {
        #expect(IngredientKey.normalize("  campari  ") == "campari")
    }

    @Test func empty_returnsEmpty() {
        #expect(IngredientKey.normalize("") == "")
    }

    @Test func mixedCaseAndPadding() {
        #expect(IngredientKey.normalize("  CaMpArI  ") == "campari")
    }
}
