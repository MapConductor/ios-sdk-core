import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation

/// A marker's animation started while another of its animations runs: the
/// latest run owns the marker's visibility, so the marker ends up shown.
@MainActor
final class MarkerAnimationRunsTests: XCTestCase {
    private var log: [String] = []
    private let store = MarkerAnimationStore()
    private let runs = MarkerAnimationRuns()
    private let state = MarkerState(position: GeoPoint.fromLatLong(latitude: 0, longitude: 0), id: "m")
    private let icon = DefaultMarkerIcon().toBitmapIcon()

    private func play(_ name: String, _ animation: MarkerAnimation) {
        state.animate(animation)
        runs.play(
            on: store, state: state, icon: icon, animation: animation, duration: 1,
            hide: { log.append("hide \(name)") },
            show: { [unowned self] in log.append("show \(name)") },
            ended: { [unowned self] in log.append("ended \(name)") }
        )
    }

    private func finish(_ index: Int = 0) { store.entries[index].onFinished() }

    func testARunShowsTheMarkerAndClearsTheAnimationWhenItFinishes() {
        play("a", .Bounce)
        XCTAssertTrue(runs.isRunning("m"))
        finish()
        XCTAssertEqual(log, ["hide a", "show a", "ended a"])
        XCTAssertNil(state.getAnimation())
        XCTAssertFalse(runs.isRunning("m"))
        XCTAssertTrue(store.entries.isEmpty)
    }

    func testARestartLeavesTheMarkerToTheNewRun() {
        play("a", .Bounce)
        play("b", .Drop)
        // The store finished a when b started: a ends without showing the marker
        // under b, and without clearing b's animation.
        XCTAssertEqual(log, ["hide a", "hide b", "ended a"])
        XCTAssertEqual(state.getAnimation(), .Drop)
        XCTAssertEqual(store.entries.count, 1)

        finish()
        XCTAssertEqual(log, ["hide a", "hide b", "ended a", "show b", "ended b"])
        XCTAssertNil(state.getAnimation())
        XCTAssertFalse(runs.isRunning("m"))
    }

    func testEachRunFinishesOnce() {
        play("a", .Bounce)
        let entry = store.entries[0]
        entry.onFinished()
        entry.onFinished()
        XCTAssertEqual(log, ["hide a", "show a", "ended a"])
    }

    func testFinishAllShowsTheMarker() {
        play("a", .Bounce)
        play("b", .Drop)
        store.finishAll()
        XCTAssertEqual(log, ["hide a", "hide b", "ended a", "show b", "ended b"])
    }
}
