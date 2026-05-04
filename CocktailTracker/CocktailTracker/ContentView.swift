import SwiftUI
import SwiftData

/// Root view. Thin wrapper around JournalView so the App entry point
/// stays stable as we restructure UI screens.
/// (Named JournalView, not TimelineView, to avoid collision with SwiftUI's
/// built-in `TimelineView` type used for time-based UIs.)
struct ContentView: View {
    var body: some View {
        JournalView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Cocktail.self, Ingredient.self, RatingAxis.self], inMemory: true)
        .environmentObject(ToastCenter())
}
