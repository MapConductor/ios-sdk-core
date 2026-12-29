import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation

/// ``AbstractMarkerOverlayRenderer`` through ``AbstractMarkerController``: the
/// marker is hidden while its animation plays on the overlay and shown at the
/// end of the latest run, through the entity registered then. js-sdk-core's
/// MarkerAnimationRestart test and android-sdk-core's
/// MarkerAnimationVisibilityTest are the same cases.
@MainActor
final class AbstractMarkerOverlayRendererTests: XCTestCase {
    /// A native marker that is rebuilt on every change, as a provider whose
    /// markers are values (GeoJSON features) does.
    private final class Pin {
        var visible = true
    }

    private final class Renderer: AbstractMarkerOverlayRenderer<Pin> {
        override func onAdd(data: [MarkerOverlayAddParams]) async -> [Pin?] { data.map { _ in Pin() } }
        override func onChange(data: [MarkerOverlayChangeParams<Pin>]) async -> [Pin?] {
            data.map { params in
                let pin = Pin()
                pin.visible = params.prev.marker?.visible ?? true
                return pin
            }
        }
        override func onRemove(data _: [MarkerEntity<Pin>]) async {}
        override func setMarkerVisible(_ entity: MarkerEntity<Pin>, visible: Bool) {
            entity.marker?.visible = visible
        }
    }

    private final class Controller: AbstractMarkerController<Pin, Renderer> {
        override func find(position _: GeoPointProtocol) -> MarkerEntity<Pin>? { nil }
    }

    private let store = MarkerAnimationStore()
    private let renderer = Renderer()
    private lazy var controller = Controller(markerManager: MarkerManager<Pin>(), renderer: renderer)
    private let state = MarkerState(position: GeoPoint.fromLatLong(latitude: 0, longitude: 0), id: "m")
    private var starts = 0
    private var ends = 0

    override func setUp() async throws {
        renderer.animationOverlay = store
        state.onAnimateStart = { [unowned self] _ in starts += 1 }
        state.onAnimateEnd = { [unowned self] _ in ends += 1 }
        _ = controller
        // The controller hands the renderer its listeners and resolver on the main actor.
        await Task.yield()
        await controller.add(data: [state])
    }

    private var visible: Bool? { controller.markerManager.getEntity("m")?.marker?.visible }

    private func start(_ animation: MarkerAnimation) async {
        state.animate(animation)
        await controller.update(state: state)
    }

    /// The view layer's part: play the running animation to its end.
    private func finishRunning() {
        for entry in store.entries { entry.onFinished() }
    }

    func testASingleRunHidesTheMarkerAndShowsItAgain() async {
        await start(.Drop)
        XCTAssertEqual(visible, false)
        finishRunning()
        XCTAssertEqual(visible, true)
        XCTAssertNil(state.getAnimation())
        XCTAssertEqual(starts, 1)
        XCTAssertEqual(ends, 1)
    }

    func testAStateChangeWhileItPlaysDoesNotLeaveTheMarkerHidden() async {
        await start(.Bounce)
        state.position = GeoPoint.fromLatLong(latitude: 1, longitude: 1)
        await controller.update(state: state)
        XCTAssertEqual(visible, false)
        finishRunning()
        XCTAssertEqual(visible, true)
    }

    func testANewAnimationStartedMidRunShowsTheMarkerOnceAtItsOwnEnd() async {
        await start(.Bounce)
        await start(.Drop)
        // The first run ended when the second started; the marker stays hidden
        // under the second one, which still owns its animation value.
        XCTAssertEqual(store.entries.count, 1)
        XCTAssertEqual(visible, false)
        XCTAssertEqual(state.getAnimation(), .Drop)

        finishRunning()
        XCTAssertEqual(visible, true)
        XCTAssertNil(state.getAnimation())
        // Every start gets its end.
        XCTAssertEqual(starts, 2)
        XCTAssertEqual(ends, 2)
    }

    func testWithoutAnOverlayTheAnimationIsClearedAndTheMarkerStaysShown() async {
        renderer.animationOverlay = nil
        await start(.Drop)
        XCTAssertFalse(renderer.isAnimatingOnOverlay("m"))
        XCTAssertEqual(visible, true)
        XCTAssertNil(state.getAnimation())
    }
}
