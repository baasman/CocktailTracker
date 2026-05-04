import Foundation

/// Pure functions over Cocktail's parent/children chain.
/// All functions are O(chain depth) and assume linear chains (no forks).
enum VersionChain {
    /// Returns the leaf (latest descendant) of the chain rooted at this cocktail.
    /// In a linear chain, walks down children until none remain.
    static func leaf(from cocktail: Cocktail) -> Cocktail {
        guard let children = cocktail.children, let next = children.last else {
            return cocktail
        }
        return leaf(from: next)
    }

    /// Returns the depth (1-based) of this cocktail in its parent chain.
    /// Root version returns 1. Each parent step adds 1.
    static func depth(of cocktail: Cocktail) -> Int {
        guard let parent = cocktail.parent else { return 1 }
        return 1 + depth(of: parent)
    }

    /// Returns the chain from root → ... → self.
    static func ancestors(of cocktail: Cocktail) -> [Cocktail] {
        if let parent = cocktail.parent {
            return ancestors(of: parent) + [cocktail]
        }
        return [cocktail]
    }

    /// Convenience: full chain from root through every descendant in order.
    /// Useful for the version timeline UI.
    static func chain(from cocktail: Cocktail) -> [Cocktail] {
        var current: Cocktail = ancestors(of: cocktail).first ?? cocktail
        var result: [Cocktail] = [current]
        while let next = current.children?.last {
            result.append(next)
            current = next
        }
        return result
    }
}
