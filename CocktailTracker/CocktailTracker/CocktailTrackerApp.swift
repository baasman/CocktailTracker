import SwiftUI
import SwiftData

@main
struct CocktailTrackerApp: App {
    @StateObject private var toastCenter = ToastCenter()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Cocktail.self,
            Ingredient.self,
            RatingAxis.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(toastCenter)
                .toastOverlay(toastCenter)
        }
        .modelContainer(sharedModelContainer)
    }
}
