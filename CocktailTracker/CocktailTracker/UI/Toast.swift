import SwiftUI
import Combine

/// Centralized toast queue. Inject as a `@StateObject` at app root and access
/// via `@EnvironmentObject` from any view. Auto-dismisses after `displayDuration`.
@MainActor
final class ToastCenter: ObservableObject {
    @Published var current: String?

    private let displayDuration: TimeInterval

    init(displayDuration: TimeInterval = 3.0) {
        self.displayDuration = displayDuration
    }

    func show(_ message: String) {
        current = message
        Task { [message] in
            try? await Task.sleep(nanoseconds: UInt64(displayDuration * 1_000_000_000))
            if current == message { current = nil }
        }
    }

    func dismiss() {
        current = nil
    }
}

/// View modifier that overlays the current toast (if any) at the bottom of the view.
/// Uses `.thinMaterial` so the toast adapts to light/dark.
struct ToastOverlay: ViewModifier {
    @ObservedObject var center: ToastCenter

    func body(content: Content) -> some View {
        ZStack(alignment: .bottom) {
            content
            if let message = center.current {
                Text(message)
                    .font(.bodyText)
                    .foregroundStyle(Color.textPrimary)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .background(.thinMaterial, in: Capsule())
                    .padding(.bottom, Spacing.xl)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onTapGesture { center.dismiss() }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: center.current)
    }
}

extension View {
    /// Adds the toast overlay to this view. Apply once at the root of each scene.
    func toastOverlay(_ center: ToastCenter) -> some View {
        modifier(ToastOverlay(center: center))
    }
}
