import Foundation

/// Value-type input for DiffEngine.
/// Decoupling from `Ingredient` (a SwiftData @Model) keeps DiffEngine testable
/// without a ModelContainer and free of SwiftData dependencies.
struct DiffInput: Equatable {
    let key: String
    let name: String
    let amount: Double
    let unit: String
}

/// One row of a Compare View ingredient diff.
enum DiffEntry: Equatable {
    case unchanged(name: String, amount: Double, unit: String)
    case added(name: String, amount: Double, unit: String)
    case removed(name: String, amount: Double, unit: String)
    case changed(name: String, oldAmount: Double, oldUnit: String, newAmount: Double, newUnit: String)
}

/// Set-diff on `key`, with amount/unit comparison for matched rows.
/// Order-independent: ingredient display order is irrelevant to the diff result.
enum DiffEngine {
    static func diff(left: [DiffInput], right: [DiffInput]) -> [DiffEntry] {
        // First-occurrence wins on duplicate keys (e.g. typo: "lime" + "Lime" both → "lime").
        let leftByKey = Dictionary(left.map { ($0.key, $0) }, uniquingKeysWith: { first, _ in first })
        let rightByKey = Dictionary(right.map { ($0.key, $0) }, uniquingKeysWith: { first, _ in first })
        let allKeys = Set(leftByKey.keys).union(rightByKey.keys).sorted()

        return allKeys.map { key -> DiffEntry in
            switch (leftByKey[key], rightByKey[key]) {
            case let (.some(l), .none):
                return .removed(name: l.name, amount: l.amount, unit: l.unit)
            case let (.none, .some(r)):
                return .added(name: r.name, amount: r.amount, unit: r.unit)
            case let (.some(l), .some(r)):
                if l.amount == r.amount && l.unit == r.unit {
                    return .unchanged(name: r.name, amount: r.amount, unit: r.unit)
                }
                return .changed(
                    name: r.name,
                    oldAmount: l.amount, oldUnit: l.unit,
                    newAmount: r.amount, newUnit: r.unit
                )
            case (.none, .none):
                // Unreachable: every key came from one of the two maps.
                return .unchanged(name: "", amount: 0, unit: "")
            }
        }
    }
}
