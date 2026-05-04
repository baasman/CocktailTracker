import Testing
@testable import CocktailTracker

struct DiffEngineTests {

    private func ingredient(_ name: String, _ amount: Double, _ unit: String) -> DiffInput {
        DiffInput(key: IngredientKey.normalize(name), name: name, amount: amount, unit: unit)
    }

    @Test func allSame_returnsAllUnchanged() {
        let lhs = [ingredient("Gin", 1, "oz"), ingredient("Campari", 1, "oz")]
        let rhs = lhs
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result.count == 2)
        #expect(result.allSatisfy {
            if case .unchanged = $0 { return true } else { return false }
        })
    }

    @Test func addedIngredient_returnsAdded() {
        let lhs = [ingredient("Gin", 1, "oz")]
        let rhs = [ingredient("Gin", 1, "oz"), ingredient("Bruto", 1, "oz")]
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result.contains(.added(name: "Bruto", amount: 1, unit: "oz")))
    }

    @Test func removedIngredient_returnsRemoved() {
        let lhs = [ingredient("Gin", 1, "oz"), ingredient("Sweet vermouth", 1, "oz")]
        let rhs = [ingredient("Gin", 1, "oz")]
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result.contains(.removed(name: "Sweet vermouth", amount: 1, unit: "oz")))
    }

    @Test func sameKeyDifferentAmount_returnsChanged() {
        let lhs = [ingredient("Campari", 0.75, "oz")]
        let rhs = [ingredient("Campari", 1, "oz")]
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result == [.changed(
            name: "Campari",
            oldAmount: 0.75, oldUnit: "oz",
            newAmount: 1, newUnit: "oz"
        )])
    }

    @Test func sameKeyDifferentUnit_returnsChanged() {
        let lhs = [ingredient("Lime", 1, "oz")]
        let rhs = [ingredient("Lime", 1, "dash")]
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result == [.changed(
            name: "Lime",
            oldAmount: 1, oldUnit: "oz",
            newAmount: 1, newUnit: "dash"
        )])
    }

    @Test func sameKeyBothDiffer_returnsChanged() {
        let lhs = [ingredient("Bitters", 2, "dash")]
        let rhs = [ingredient("Bitters", 1, "barspoon")]
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result == [.changed(
            name: "Bitters",
            oldAmount: 2, oldUnit: "dash",
            newAmount: 1, newUnit: "barspoon"
        )])
    }

    @Test func emptyLeft_returnsAllAdded() {
        let lhs: [DiffInput] = []
        let rhs = [ingredient("Gin", 1, "oz"), ingredient("Tonic", 4, "oz")]
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result.count == 2)
        #expect(result.allSatisfy {
            if case .added = $0 { return true } else { return false }
        })
    }

    @Test func emptyRight_returnsAllRemoved() {
        let lhs = [ingredient("Gin", 1, "oz")]
        let rhs: [DiffInput] = []
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result == [.removed(name: "Gin", amount: 1, unit: "oz")])
    }

    @Test func keyMatching_isCaseInsensitive() {
        let lhs = [ingredient("Campari", 1, "oz")]
        let rhs = [ingredient("CAMPARI", 1, "oz")]
        let result = DiffEngine.diff(left: lhs, right: rhs)
        #expect(result.count == 1)
        if case .unchanged = result[0] {
            // Pass — case difference doesn't trigger a diff
        } else {
            Issue.record("Expected unchanged for case-different same key")
        }
    }
}
