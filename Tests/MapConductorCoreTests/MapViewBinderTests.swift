import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation
@_spi(MapConductorDriver) @testable import MapConductorSwiftUI

/// MapViewBinder: what every host hands to core (android-sdk-core's and
/// js-sdk-core's MapViewBinderTest cover the same points).
@MainActor
final class MapViewBinderTests: XCTestCase {
    /// A controller that records what it is handed.
    private final class Recorder<S: AnyObject>: OverlayControllerProtocol {
        var lists: [[S]] = []
        var updates: [S] = []
        var zIndex: Int { 0 }
        var clickListener: ((S) -> Void)?
        func add(data: [S]) async { lists.append(data) }
        func update(state: S) async { updates.append(state) }
        func clear() async {}
        func find(position _: GeoPointProtocol) -> S? { nil }
        func onCameraChanged(mapCameraPosition _: MapCameraPosition) async {}
        func destroy() {}
    }

    private func circle(_ id: String, radius: Double) -> CircleState {
        CircleState(center: GeoPoint(latitude: 0, longitude: 0), radiusMeters: radius, id: id)
    }

    private func content(circles: [CircleState] = [], markers: [MarkerState] = []) -> MapViewContent {
        var content = MapViewContent()
        content.circles = circles.map { Circle(state: $0) }
        content.markers = markers.map { Marker(state: $0) }
        return content
    }

    /// The collectors hand over after their 5 ms window.
    private func settle() async {
        try? await Task.sleep(nanoseconds: 60_000_000)
    }

    func testABoundKindReachesItsController() async {
        let binder = MapViewBinder()
        let circles = Recorder<CircleState>()
        binder.bindOverlays(circles: OverlaySink(circles))
        let a = circle("a", radius: 1)
        binder.apply(content(circles: [a]))
        await settle()
        XCTAssertEqual(circles.lists.last?.map(\.id), ["a"])
        a.radiusMeters = 2
        await settle()
        XCTAssertTrue(circles.updates.last === a)
    }

    func testANewObjectWithTheSameIdIsCopiedIntoTheFirstAndHandedAgain() async {
        let binder = MapViewBinder()
        let circles = Recorder<CircleState>()
        binder.bindOverlays(circles: OverlaySink(circles))
        let first = circle("a", radius: 1)
        binder.apply(content(circles: [first]))
        await settle()
        let handed = circles.lists.count
        binder.apply(content(circles: [circle("a", radius: 5)]))
        await settle()
        XCTAssertEqual(first.radiusMeters, 5)
        XCTAssertEqual(circles.lists.count, handed + 1, "the copy has to reach the renderer")
        XCTAssertTrue(circles.lists.last?.first === first)
    }

    func testTheHostGetsTheFirstObjectsOfAKindItDrawsItself() {
        let binder = MapViewBinder()
        binder.bindOverlays()
        let first = MarkerState(position: GeoPoint(latitude: 1, longitude: 1), id: "m")
        let same = binder.apply(content(markers: [first]))
        XCTAssertTrue(same.markers.first?.state === first)
        let newer = MarkerState(position: GeoPoint(latitude: 2, longitude: 2), id: "m")
        let host = binder.apply(content(markers: [newer]))
        XCTAssertTrue(host.markers.first?.state === first)
        XCTAssertEqual(first.position.latitude, 2)
        // The app keeps handing the newer object: the host still gets the first.
        let again = binder.apply(content(markers: [newer]))
        XCTAssertTrue(again.markers.first?.state === first)
    }

    func testUnbindStopsHandingOver() async {
        let binder = MapViewBinder()
        let circles = Recorder<CircleState>()
        binder.bindOverlays(circles: OverlaySink(circles))
        let a = circle("a", radius: 1)
        binder.apply(content(circles: [a]))
        await settle()
        binder.unbindOverlays()
        let lists = circles.lists.count, updates = circles.updates.count
        a.radiusMeters = 3
        binder.apply(content(circles: [a, circle("b", radius: 1)]))
        await settle()
        XCTAssertEqual(circles.lists.count, lists)
        XCTAssertEqual(circles.updates.count, updates)
    }
}
