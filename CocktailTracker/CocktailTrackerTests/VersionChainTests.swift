import Testing
import SwiftData
@testable import CocktailTracker

struct VersionChainTests {

    /// Builds an in-memory ModelContainer for a single test.
    /// Each test gets a fresh context so cross-test pollution is impossible.
    @MainActor
    private func makeContext() -> ModelContext {
        let schema = Schema([Cocktail.self, Ingredient.self, RatingAxis.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])
        return ModelContext(container)
    }

    /// Inserts and links a chain root → ... → leaf.
    /// Returns the array in order [root, v2, v3, ..., leaf].
    @MainActor
    private func buildChain(length: Int, in context: ModelContext) -> [Cocktail] {
        var entries: [Cocktail] = []
        for i in 1...length {
            let entry = Cocktail(name: "Negroni v\(i)", parent: entries.last)
            context.insert(entry)
            entries.append(entry)
        }
        try! context.save()
        return entries
    }

    @MainActor
    @Test func leaf_noChildren_returnsSelf() {
        let context = makeContext()
        let root = Cocktail(name: "Solo")
        context.insert(root)
        try! context.save()
        #expect(VersionChain.leaf(from: root) === root)
    }

    @MainActor
    @Test func leaf_chainOfThree_returnsBottom() {
        let context = makeContext()
        let chain = buildChain(length: 3, in: context)
        #expect(VersionChain.leaf(from: chain[0]) === chain[2])
    }

    @MainActor
    @Test func depth_root_returns1() {
        let context = makeContext()
        let root = Cocktail(name: "Solo")
        context.insert(root)
        try! context.save()
        #expect(VersionChain.depth(of: root) == 1)
    }

    @MainActor
    @Test func depth_threeDeep_returns3() {
        let context = makeContext()
        let chain = buildChain(length: 3, in: context)
        #expect(VersionChain.depth(of: chain[2]) == 3)
    }

    @MainActor
    @Test func ancestors_chainOfThree_returnsRootToSelf() {
        let context = makeContext()
        let chain = buildChain(length: 3, in: context)
        let result = VersionChain.ancestors(of: chain[2])
        #expect(result.count == 3)
        #expect(result[0] === chain[0])
        #expect(result[1] === chain[1])
        #expect(result[2] === chain[2])
    }
}
