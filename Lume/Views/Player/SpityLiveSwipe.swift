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

/// Only full-screen landscape live playback gets swipe-only channel navigation.
nonisolated enum SpityLiveSwipeMode {
    static func enabled(isLive: Bool, width: CGFloat, height: CGFloat, isSplit: Bool, fillsScreen: Bool) -> Bool {
        isLive && width > height && !isSplit && fillsScreen
    }
}

extension EnvironmentValues {
    @Entry var spityLandscapeSwipeOnly = false
}

#if os(iOS)
    import UIKit

    @MainActor
    enum SpityLiveSwipeFeedback {
        static func accepted() {
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }

    extension EnvironmentValues {
        @Entry var spityLiveSwipeAction: ((SpityLiveSwipeDirection) -> Void)?
    }

    private struct SpityLiveSwipeModifier: ViewModifier {
        let enabled: Bool
        @Environment(\.spityLiveSwipeAction) private var action
        @Environment(\.spityLandscapeSwipeOnly) private var landscapeSwipeOnly

        func body(content: Content) -> some View {
            content.simultaneousGesture(
                DragGesture(minimumDistance: 24)
                    .onEnded { value in
                        guard enabled, landscapeSwipeOnly, let action,
                              let direction = SpityLiveSwipeDirection.resolve(
                                  horizontal: value.translation.width,
                                  vertical: value.translation.height
                              )
                        else { return }
                        action(direction)
                    },
                including: enabled && landscapeSwipeOnly && action != nil ? .all : .none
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
