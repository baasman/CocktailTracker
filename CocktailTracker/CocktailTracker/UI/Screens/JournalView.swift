import SwiftUI
import SwiftData

/// Home screen. Shows all logged cocktails in reverse chronological order,
/// or an empty-state CTA on first launch.
struct JournalView: View {
    @Query(sort: \Cocktail.createdAt, order: .reverse) private var cocktails: [Cocktail]
    @State private var showingNewEntry = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.surface.ignoresSafeArea()
                content
            }
            .navigationTitle("Bartender Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewEntry = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(Color.accentBB)
                    }
                    .accessibilityLabel("New cocktail")
                }
            }
            .sheet(isPresented: $showingNewEntry) {
                NewEntryView()
            }
            .navigationDestination(for: Cocktail.self) { cocktail in
                DetailView(cocktail: cocktail)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if cocktails.isEmpty {
            emptyState
        } else {
            populatedList
        }
    }

    private var emptyState: some View {
        VStack(spacing: Spacing.lg) {
            Spacer()
            Text("Your first cocktail.")
                .font(.displayLarge)
                .foregroundStyle(Color.textPrimary)
            Text("Make one. Log it. Then make it again, better.")
                .font(.bodyText)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.xl)
            Button {
                showingNewEntry = true
            } label: {
                Text("Add cocktail")
                    .font(.bodyText.weight(.semibold))
                    .foregroundStyle(Color.surface)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.sm)
                    .background(Color.accentBB, in: Capsule())
            }
            .frame(minHeight: TouchTarget.minimum)
            .padding(.top, Spacing.md)
            Spacer()
        }
        .padding(.horizontal, Spacing.xl)
    }

    private var populatedList: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.sm) {
                ForEach(cocktails) { cocktail in
                    NavigationLink(value: cocktail) {
                        TimelineCard(cocktail: cocktail)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
    }
}

#Preview("Empty") {
    JournalView()
        .modelContainer(for: [Cocktail.self, Ingredient.self, RatingAxis.self], inMemory: true)
        .environmentObject(ToastCenter())
}
