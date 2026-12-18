@testable import Lume
import Testing

struct SpityLiveSwipeTests {
    @Test func `gesture mode requires full screen landscape live TV`() {
        #expect(SpityLiveSwipeMode.enabled(isLive: true, width: 844, height: 390, isSplit: false, fillsScreen: true))
        #expect(!SpityLiveSwipeMode.enabled(isLive: true, width: 390, height: 844, isSplit: false, fillsScreen: true))
        #expect(!SpityLiveSwipeMode.enabled(isLive: false, width: 844, height: 390, isSplit: false, fillsScreen: true))
        #expect(!SpityLiveSwipeMode.enabled(isLive: true, width: 844, height: 390, isSplit: true, fillsScreen: true))
        #expect(!SpityLiveSwipeMode.enabled(isLive: true, width: 844, height: 390, isSplit: false, fillsScreen: false))
    }

    @Test func `horizontal swipes select exactly one direction`() {
        #expect(SpityLiveSwipeDirection.resolve(horizontal: -80, vertical: 0) == .next)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 70, vertical: 10) == .previous)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: -44, vertical: 0) == .next)
    }

    @Test func `short vertical and diagonal gestures do not change channel`() {
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 43, vertical: 0) == nil)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: -20, vertical: 90) == nil)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: -60, vertical: 60) == nil)
        #expect(SpityLiveSwipeDirection.resolve(horizontal: 0, vertical: 0) == nil)
    }
}
