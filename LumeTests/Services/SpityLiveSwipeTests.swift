@testable import Lume
import Testing

struct SpityLiveSwipeTests {
    @Test func `vertical swipes select exactly one direction`() {
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 0, vertical: -80) == .next)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 10, vertical: 70) == .previous)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 0, vertical: -44) == .next)
    }

    @Test func `short horizontal and diagonal gestures do not change channel`() {
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 0, vertical: 43) == nil)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 90, vertical: -20) == nil)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 60, vertical: -60) == nil)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 0, vertical: 0) == nil)
    }
}
