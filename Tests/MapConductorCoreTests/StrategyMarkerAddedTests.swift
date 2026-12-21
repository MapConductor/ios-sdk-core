import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation

/// ``StrategyMarkerController/add(data:)`` reports the states the strategy has
/// taken (`onAdded`, ``OverlayAddedListeners``), even those a cluster swallows
/// and that have no entity of their own. The collections inside a
/// `MarkerClusterGroup` end their add progress on it. android-sdk-core's
/// StrategyMarkerAddedTest and js-sdk-core's StrategyMarkerAdded test are the same.
@MainActor
final class StrategyMarkerAddedTests: XCTestCase {
    private let camera = MapCameraPosition(
        position: GeoPoint(latitude: 35.0, longitude: 139.0),
        zoom: 10,
        visibleRegion: VisibleRegion(bounds: GeoRectBounds(
            southWest: GeoPoint(latitude: 34.0, longitude: 138.0),
            northEast: GeoPoint(latitude: 36.0, longitude: 140.0)
        ))
    )

    private final class NoRenderer: MarkerOverlayRendererProtocol {
        typealias ActualMarker = String
        var animateStartListener: OnMarkerEventHandler?
        var animateEndListener: OnMarkerEventHandler?
        func onAdd(data: [MarkerOverlayAddParams]) async -> [String?] { data.map { $0.state.id } }
        func onChange(data: [MarkerOverlayChangeParams<String>]) async -> [String?] { data.map { $0.current.state.id } }
        func onRemove(data _: [MarkerEntity<String>]) async {}
        func onAnimate(entity _: MarkerEntity<String>) async {}
        func onPostProcess() async {}
    }

    /// Takes every state into one cluster: no state gets an entity.
    private final class OneClusterStrategy: MarkerRenderingStrategyProtocol {
        typealias ActualMarker = String
        let markerManager = MarkerManager<String>()
        func clear() { markerManager.clear() }
        func onAdd<Renderer: MarkerOverlayRendererProtocol>(
            data _: [MarkerState], viewport _: GeoRectBounds, renderer _: Renderer
        ) async -> Bool where Renderer.ActualMarker == String { true }
        func onUpdate<Renderer: MarkerOverlayRendererProtocol>(
            state _: MarkerState, viewport _: GeoRectBounds, renderer _: Renderer
        ) async -> Bool where Renderer.ActualMarker == String { true }
        func onCameraChanged<Renderer: MarkerOverlayRendererProtocol>(
            mapCameraPosition _: MapCameraPosition, renderer _: Renderer
        ) async where Renderer.ActualMarker == String {}
    }

    private final class Log {
        var ids: [String] = []
    }

    private func marker(_ id: String, _ log: Log) -> MarkerState {
        MarkerState(position: GeoPoint(latitude: 35.0, longitude: 139.0), id: id, onAdded: { log.ids.append($0.id) })
    }

    private func controller() -> StrategyMarkerController<String, OneClusterStrategy, NoRenderer> {
        StrategyMarkerController(strategy: OneClusterStrategy(), renderer: NoRenderer())
    }

    func testStatesAClusterSwallowsAreAddedOnce() async {
        let added = Log()
        let heard = Log()
        let remove = OverlayAddedListeners.add { states in
            heard.ids += states.compactMap { ($0 as? MarkerState)?.id }
        }
        defer { remove() }
        let controller = controller()
        await controller.onCameraChanged(mapCameraPosition: camera)
        let m1 = marker("m1", added)
        let m2 = marker("m2", added)
        await controller.add(data: [m1, m2])
        XCTAssertEqual(added.ids, ["m1", "m2"])
        XCTAssertEqual(heard.ids, ["m1", "m2"])

        // The same list again (a content pass) is not an add.
        await controller.add(data: [m1, m2])
        XCTAssertEqual(added.ids, ["m1", "m2"])

        // A new id is; one that left and came back is again.
        await controller.add(data: [m2, marker("m3", added)])
        await controller.add(data: [m1, m2])
        XCTAssertEqual(added.ids, ["m1", "m2", "m3", "m1"])
    }

    func testStatesHeldForTheFirstCameraAreAddedWhenItComes() async {
        let added = Log()
        let controller = controller()
        await controller.add(data: [marker("m1", added)])
        XCTAssertEqual(added.ids, [])
        await controller.onCameraChanged(mapCameraPosition: camera)
        XCTAssertEqual(added.ids, ["m1"])
    }

    func testClearCallsNothingAndAddingAgainCallsAgain() async {
        let added = Log()
        let controller = controller()
        await controller.onCameraChanged(mapCameraPosition: camera)
        let m1 = marker("m1", added)
        await controller.add(data: [m1])
        await controller.clear()
        XCTAssertEqual(added.ids, ["m1"])
        await controller.add(data: [m1])
        XCTAssertEqual(added.ids, ["m1", "m1"])
    }
}
