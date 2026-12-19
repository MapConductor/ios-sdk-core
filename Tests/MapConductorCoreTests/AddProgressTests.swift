import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation
@_spi(MapConductorDriver) @testable import MapConductorSwiftUI

/// `Markers` / `Circles` / `Polylines` / `Polygons` の onAddStart / onAddProgress / onAddEnd
/// （AddProgressTracker / AddProgressHost）。js-sdk-react の `addProgress.test.mjs`、
/// android-sdk-compose の `AddProgressTrackerTest` と同じ内容に、iOS だけの事情を足す:
///
/// - リストを渡したら onAddStart(total)。total は地図に未だ無い state の数（削除・更新だけなら 0、空のあとの空は何も呼ばない）。
/// - 全部載り、タイルの描画も止まって静かになったら onAddProgress(total, total) と onAddEnd(total)。
/// - タイルの描画だけ（カメラの移動）は一定時間続いたら onAddStart(0)。それより短ければ何も呼ばない。
/// - content は描き直しのたびに作り直される。同じ配列なら何もしない。
/// - コレクションは書かれた場所で見分ける。content から消えたら数え直し。
/// - コールバックはビューの更新中には呼ばない（start はその直後）。
///
/// 時間はテストが進める時計（``ManualClock``）で数える。本物の時間は待たない:
/// 実時間で待っていたころは、CI の遅いランナーで settle のタイマーが遅れて
/// 「遅れたのでもう一度待つ」に入り、end が次の段に食い込んで落ちていた。
@MainActor
final class AddProgressTests: XCTestCase {
    private var calls: [String] = []
    private let clock = ManualClock()
    private let settle: TimeInterval = 0.05
    private let drawStart: TimeInterval = 0.03

    private func circle(_ id: String) -> CircleState {
        CircleState(center: GeoPoint(latitude: 42.35, longitude: -71.06), radiusMeters: 5, id: id)
    }

    private var callbacks: AddProgressCallbacks {
        AddProgressCallbacks(
            onAddStart: { [weak self] in self?.calls.append("start \($0)") },
            onAddProgress: { [weak self] in self?.calls.append("progress \($0)/\($1)") },
            onAddEnd: { [weak self] in self?.calls.append("end \($0)") }
        )
    }

    private func request(_ states: [CircleState], line: UInt = 1) -> AddProgressRequest {
        AddProgressRequest(kind: "circles", states: states, callbacks: callbacks, fileID: "Test.swift", line: line, column: 1)
    }

    private func tracker() -> AddProgressTracker {
        AddProgressTracker(scheduler: clock.scheduler, settleDelay: settle, drawStartDelay: drawStart)
    }

    /// Moves the clock by `seconds`, running what the tracker deferred out of
    /// the view update and every timer that comes due on the way.
    private func drain(_ seconds: TimeInterval = 0) {
        clock.advance(seconds)
    }

    /// Long enough for the quiet stretch before an end.
    private func settleDown() { drain(settle * 3) }

    /// As ``drain(_:)``, after letting the main queue run (the host hears
    /// arrivals through ``OverlayAddedTracker``, which hops onto it).
    private func drainAsync(_ seconds: TimeInterval = 0) async {
        let done = expectation(description: "main queue")
        DispatchQueue.main.async { done.fulfill() }
        await fulfillment(of: [done], timeout: 2)
        clock.advance(seconds)
    }

    func testAllOnTheMapStartProgressEndOnceQuiet() {
        let tracker = tracker()
        let states = [circle("a"), circle("b"), circle("c")]
        tracker.sync(request(states))
        XCTAssertEqual(calls, [], "nothing during the view update")
        drain()
        XCTAssertEqual(calls, ["start 3"])
        tracker.arrived([states[0]])
        tracker.arrived([states[1], states[2]])
        XCTAssertEqual(calls, ["start 3", "progress 1/3"])
        settleDown()
        XCTAssertEqual(calls, ["start 3", "progress 1/3", "progress 3/3", "end 3"])
    }

    func testAnArrivalAheadOfTheDeferredStartStillStartsFirst() {
        let tracker = tracker()
        let states = [circle("a")]
        tracker.sync(request(states))
        tracker.arrived(states)
        settleDown()
        XCTAssertEqual(calls, ["start 1", "progress 1/1", "end 1"])
    }

    func testProgressAtMostEvery100ms() {
        let tracker = tracker()
        let states = (0..<5).map { circle("s\($0)") }
        tracker.sync(request(states))
        drain()
        tracker.arrived([states[0]])
        clock.hold(0.01)
        tracker.arrived([states[1]])
        tracker.arrived([states[2]])
        XCTAssertEqual(calls, ["start 5", "progress 1/5"])
        drain(0.15)
        XCTAssertEqual(calls, ["start 5", "progress 1/5", "progress 3/5"])
        tracker.arrived([states[3], states[4]])
        settleDown()
        XCTAssertEqual(calls.last, "end 5")
    }

    func testTheSameArrayAgainDoesNothing() {
        let tracker = tracker()
        let states = [circle("a"), circle("b")]
        tracker.sync(request(states))
        drain()
        tracker.arrived(states)
        settleDown()
        calls.removeAll()
        for _ in 0..<3 { tracker.sync(request(states)) }
        settleDown()
        XCTAssertEqual(calls, [])
    }

    func testAStateRemovedBeforeItArrivedNoLongerCounts() {
        let tracker = tracker()
        let (a, b, c) = (circle("a"), circle("b"), circle("c"))
        tracker.sync(request([a, b, c]))
        drain()
        tracker.arrived([a])
        tracker.sync(request([a, b]))
        tracker.arrived([b])
        settleDown()
        XCTAssertEqual(Array(calls.suffix(2)), ["progress 2/2", "end 2"])
    }

    func testRemovingTheRestEndsOnceQuiet() {
        let tracker = tracker()
        let (a, b) = (circle("a"), circle("b"))
        tracker.sync(request([a, b]))
        drain()
        tracker.arrived([a])
        tracker.sync(request([a]))
        settleDown()
        XCTAssertEqual(Array(calls.suffix(2)), ["progress 1/1", "end 1"])
    }

    func testAStillComingStateHandedOverAsANewObjectIsCountedByTheNewOne() {
        let tracker = tracker()
        tracker.sync(request([circle("a")]))
        let a2 = circle("a")
        tracker.sync(request([a2]))
        tracker.arrived([a2])
        settleDown()
        XCTAssertEqual(calls, ["start 1", "progress 1/1", "end 1"])
    }

    func testNewStatesWhileOthersAreComingStartOverWithoutAnEnd() {
        let tracker = tracker()
        let (a, b, c) = (circle("a"), circle("b"), circle("c"))
        tracker.sync(request([a, b]))
        drain()
        tracker.sync(request([a, b, c]))
        drain()
        XCTAssertEqual(calls, ["start 2", "start 1"])
        tracker.arrived([a, b])
        tracker.arrived([c])
        settleDown()
        XCTAssertEqual(calls, ["start 2", "start 1", "progress 1/1", "end 1"])
    }

    func testUpdatesAndRemovalsStartAndEndWithZeroAndOtherStatesDoNotCount() {
        let tracker = tracker()
        let (a, b) = (circle("a"), circle("b"))
        tracker.sync(request([a, b]))
        drain()
        tracker.arrived([a, b])
        settleDown()
        calls.removeAll()
        tracker.sync(request([circle("a")]))
        tracker.arrived([circle("other"), circle("a")])
        drain()
        XCTAssertEqual(calls, ["start 0"])
        settleDown()
        XCTAssertEqual(calls, ["start 0", "end 0"])
    }

    func testAnEmptyListAfterNothingCallsNothing() {
        let tracker = tracker()
        tracker.sync(request([]))
        settleDown()
        XCTAssertEqual(calls, [])
    }

    func testDrawingKeepsTheEndWaitingUntilItHasBeenQuiet() {
        let tracker = tracker()
        let a = circle("a")
        tracker.sync(request([a]))
        tracker.arrived([a])
        tracker.drawingChanged(true)
        drain(settle * 4)
        XCTAssertEqual(calls, ["start 1"])
        tracker.drawingChanged(false)
        settleDown()
        XCTAssertEqual(calls, ["start 1", "progress 1/1", "end 1"])
    }

    func testDrawingAloneStartsAfterTheDelayAndEndsOnceQuiet() {
        let tracker = tracker()
        tracker.sync(request([])) // a collection with nothing in it yet
        tracker.drawingChanged(true)
        drain(drawStart * 3)
        XCTAssertEqual(calls, ["start 0"])
        tracker.drawingChanged(false)
        settleDown()
        XCTAssertEqual(calls, ["start 0", "end 0"])
    }

    func testBriefDrawingCallsNothing() {
        let tracker = tracker()
        tracker.sync(request([])) // a collection with nothing in it yet
        tracker.drawingChanged(true)
        tracker.drawingChanged(false)
        drain(drawStart * 3)
        settleDown()
        XCTAssertEqual(calls, [])
    }

    /// The tracker follows the tilers it is handed with the list.
    func testATilerDrawingIsFollowed() {
        let tracker = tracker()
        let activity = TileActivity()
        var request = request([])
        request.activity = [activity]
        tracker.sync(request)
        activity.begin()
        drain(drawStart * 3)
        XCTAssertEqual(calls, ["start 0"])
        activity.end()
        settleDown()
        XCTAssertEqual(calls, ["start 0", "end 0"])
    }

    /// The host: one tracker per place in the content; arrivals come through the listener.
    func testHostHearsArrivalsAndStartsOverWhenACollectionComesBack() async {
        let host = AddProgressHost(scheduler: clock.scheduler)
        let states = [circle("a"), circle("b")]
        host.sync([request(states, line: 10)])
        await drainAsync()
        await OverlayAddedTracker.notify(states)
        await drainAsync(0.6)
        XCTAssertEqual(calls, ["start 2", "progress 2/2", "end 2"])

        calls.removeAll()
        host.sync([]) // the collection left the content
        host.sync([request(states, line: 10)]) // and came back with the same array
        await drainAsync()
        XCTAssertEqual(calls, ["start 2"])

        host.sync([])
        XCTAssertFalse(OverlayAddedListeners.isActive, "no collection, no listener")
    }

    func testCollectionsWithoutCallbacksAddNoRequest() {
        var content = MapViewContent()
        Circles([circle("a")]).append(to: &content)
        XCTAssertTrue(content.addProgressRequests.isEmpty)
        Circles([circle("a")], onAddEnd: { _ in }).append(to: &content)
        XCTAssertEqual(content.addProgressRequests.count, 1)
    }

    // MARK: - Comparing lists

    func testAFilterThatDropsALongRunStartsAndEndsWithZeroAndTheRunComesBackAsNew() {
        let tracker = tracker()
        let states = (0..<300).map { circle("s\($0)") }
        tracker.sync(request(states))
        drain()
        tracker.arrived(states)
        settleDown()
        calls.removeAll()
        tracker.sync(request(Array(states[..<50]) + Array(states[250...])))
        settleDown()
        XCTAssertEqual(calls, ["start 0", "end 0"])
        calls.removeAll()
        tracker.sync(request(states))
        drain()
        XCTAssertEqual(calls, ["start 200"])
    }

    func testARunOfNewStatesInTheMiddleIsCounted() {
        let tracker = tracker()
        let states = (0..<300).map { circle("s\($0)") }
        tracker.sync(request(states))
        drain()
        tracker.arrived(states)
        settleDown()
        calls.removeAll()
        let inserted = (0..<120).map { circle("n\($0)") }
        tracker.sync(request(Array(states[..<100]) + inserted + Array(states[100...])))
        drain()
        XCTAssertEqual(calls, ["start 120"])
        tracker.arrived(inserted)
        settleDown()
        XCTAssertEqual(Array(calls.suffix(2)), ["progress 120/120", "end 120"])
    }

    /// A carrier that comes back brings its cells all over the list. Each of them
    /// scanned to the end of the last list: 3 to 10 s over 723,800 circles.
    ///
    /// Timed against a baseline from the same run (handing the same number of
    /// states to a tracker that had none), not against a fixed second: a fixed
    /// bound failed on a slow CI runner (1.5 s) with nothing wrong. The scan to
    /// the end is hundreds of times the baseline; the walk it was replaced with
    /// is a few times it.
    func testNewStatesSpreadThroughALongListAreCountedQuickly() {
        let states = (0..<60_000).map { circle("s\($0)") }

        let baseline = tracker()
        let baselineStart = Date()
        baseline.sync(request(states))
        let baselineElapsed = max(Date().timeIntervalSince(baselineStart), 0.001)
        baseline.dispose()
        calls.removeAll()

        let tracker = tracker()
        let kept = states.indices.filter { $0 % 3 != 0 }.map { states[$0] }
        tracker.sync(request(kept))
        drain()
        tracker.arrived(kept)
        settleDown()
        calls.removeAll()
        let start = Date()
        tracker.sync(request(states))
        let elapsed = Date().timeIntervalSince(start)
        drain()
        XCTAssertEqual(calls, ["start 20000"])
        XCTAssertLessThan(
            elapsed, baselineElapsed * 20,
            "spread new states took \(elapsed) s; a list of the same length from nothing took \(baselineElapsed) s"
        )
        tracker.arrived(states)
        settleDown()
        XCTAssertEqual(Array(calls.suffix(2)), ["progress 20000/20000", "end 20000"])
    }

    func testTheSameStatesInAnotherOrderAreNotNew() {
        let tracker = tracker()
        let states = (0..<300).map { circle("s\($0)") }
        tracker.sync(request(states))
        drain()
        tracker.arrived(states)
        settleDown()
        calls.removeAll()
        tracker.sync(request(states.reversed()))
        settleDown()
        XCTAssertEqual(calls, ["start 0", "end 0"])
    }

    /// The settle timer comes late when the main thread was held (by the
    /// hand-over itself, typically); it then waits once more instead of ending
    /// before the work the hand-over queued has shown up.
    func testALateSettleTimerWaitsOnceMore() {
        let tracker = tracker()
        let a = circle("a")
        tracker.sync(request([a]))
        drain()
        tracker.arrived([a])
        clock.hold(settle + 0.2) // the main thread is held past the settle timer
        drain()
        XCTAssertEqual(calls, ["start 1"], "late: waits once more")
        settleDown()
        XCTAssertEqual(calls, ["start 1", "progress 1/1", "end 1"])
    }
}

/// A clock the test moves. ``AddProgressTracker`` reads its time and queues its
/// deferred work and timers on it; nothing runs until the test moves it, and
/// then everything due runs in order (time, then the order it was queued), as
/// the main queue would run it.
@MainActor
final class ManualClock {
    private(set) var time: TimeInterval = 1000
    private var tasks: [(due: TimeInterval, order: Int, body: @MainActor () -> Void)] = []
    private var queued = 0

    var scheduler: AddProgressScheduler {
        AddProgressScheduler(
            now: { [unowned self] in MainActor.assumeIsolated { self.time } },
            after: { [unowned self] delay, body in
                MainActor.assumeIsolated { self.queue(at: self.time + max(0, delay), body) }
            },
            soon: { [unowned self] body in MainActor.assumeIsolated { self.queue(at: self.time, body) } }
        )
    }

    private func queue(at due: TimeInterval, _ body: @escaping @MainActor () -> Void) {
        queued += 1
        tasks.append((due, queued, body))
    }

    /// Moves the time by `seconds`, running everything that comes due on the way.
    func advance(_ seconds: TimeInterval) {
        let end = time + seconds
        while let next = tasks.enumerated()
            .filter({ $0.element.due <= end })
            .min(by: { ($0.element.due, $0.element.order) < ($1.element.due, $1.element.order) }) {
            tasks.remove(at: next.offset)
            time = max(time, next.element.due)
            next.element.body()
        }
        time = end
    }

    /// Moves the time without running anything: the main thread is busy.
    func hold(_ seconds: TimeInterval) {
        time += seconds
    }
}
