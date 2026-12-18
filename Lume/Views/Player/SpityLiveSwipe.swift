import SwiftUI

/// A deliberate, mostly horizontal movement. Evaluated once on release so
/// one swipe cannot trigger multiple channel changes.
nonisolated enum SpityLiveSwipeDirection: Equatable {
    case next
    case previous

    nonisolated static func resolve(horizontal: CGFloat, vertical: CGFloat) -> Self? {
        guard abs(horizontal) >= 44, abs(horizontal) >= abs(vertical) * 1.5 else { return nil }
        return horizontal < 0 ? .next : .previous
    }
}

#if os(iOS)
    extension EnvironmentValues {
        @Entry var spityLiveSwipeAction: ((SpityLiveSwipeDirection) -> Void)?
    }

    private struct SpityLiveSwipeModifier: ViewModifier {
        let enabled: Bool
        @Environment(\.spityLiveSwipeAction) private var action

        func body(content: Content) -> some View {
            content.simultaneousGesture(
                DragGesture(minimumDistance: 24)
                    .onEnded { value in
                        guard enabled, let action,
                              let direction = SpityLiveSwipeDirection.resolve(
                                  horizontal: value.translation.width,
                                  vertical: value.translation.height
                              )
                        else { return }
                        action(direction)
                    },
                including: enabled && action != nil ? .all : .none
            )
        }
    }
#endif

extension View {
    /// Attach only to the engine's video/tap surface, not the channel guide.
    func spityLiveSwipe(enabled: Bool) -> some View {
        #if os(iOS)
            modifier(SpityLiveSwipeModifier(enabled: enabled))
        #else
            self
        #endif
    }
}
