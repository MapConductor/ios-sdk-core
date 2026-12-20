import SwiftUI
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

    private final class Bubbles: InfoBubbleHost {
        var shown: [[String]] = []
        var moved: [String] = []
        var layouts = 0
        var unbound = 0
        func syncInfoBubbles(_ entries: [InfoBubbleEntry]) { shown.append(entries.map(\.id)) }
        func updateInfoBubblePosition(for id: String) { moved.append(id) }
        func updateAllLayouts() { layouts += 1 }
        func unbind() { unbound += 1 }
    }

    private final class AnimationHostBox {
        var host: MarkerAnimationOverlayHost?
    }

    private func content(
        circles: [CircleState] = [],
        markers: [MarkerState] = [],
        bubbles: [MarkerState] = []
    ) -> MapViewContent {
        var content = MapViewContent()
        content.circles = circles.map { Circle(state: $0) }
        content.markers = markers.map { Marker(state: $0) }
        content.infoBubbles = bubbles.map { InfoBubble(marker: $0) { Text("x") } }
        return content
    }

    private func marker(_ id: String, latitude: Double = 0) -> MarkerState {
        MarkerState(position: GeoPoint(latitude: latitude, longitude: 0), id: id)
    }

    private func animation(_ id: String, finished: @escaping () -> Void) -> MarkerAnimationOverlayEntry {
        MarkerAnimationOverlayEntry(
            id: id,
            state: marker(id),
            icon: DefaultMarkerIcon().toBitmapIcon(),
            animation: .Drop,
            duration: 1,
            onFinished: finished
        )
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

    func testMarkersGoThroughTheCollectorAndTheirBubblesFollow() async {
        let binder = MapViewBinder()
        let markers = Recorder<MarkerState>()
        let bubbles = Bubbles()
        binder.bindOverlays(markers: OverlaySink(markers), infoBubbles: bubbles)
        let m = marker("m")
        binder.apply(content(markers: [m], bubbles: [m]))
        await settle()
        XCTAssertEqual(markers.lists.last?.map(\.id), ["m"])
        XCTAssertEqual(bubbles.shown.last, ["m"])
        XCTAssertGreaterThan(bubbles.layouts, 0, "a new marker list places the bubbles again")
        m.position = GeoPoint(latitude: 1, longitude: 0)
        await settle()
        XCTAssertTrue(markers.updates.last === m)
        XCTAssertEqual(bubbles.moved.last, "m")
        XCTAssertEqual(binder.scope.infoBubbles.map(\.id), ["m"])
    }

    func testTheContentsTilingOptionsReachTheScope() {
        let binder = MapViewBinder()
        binder.bindOverlays()
        var c = content()
        c.markerTilingOptions = .Disabled
        binder.apply(c)
        XCTAssertFalse(binder.scope.markerTilingOptions.enabled)
        binder.apply(content())
        XCTAssertTrue(binder.scope.markerTilingOptions.enabled)
    }

    func testTheRenderersAnimationHostIsTheScopesStoreUntilUnbind() {
        let binder = MapViewBinder()
        let box = AnimationHostBox()
        let bubbles = Bubbles()
        binder.bindOverlays(infoBubbles: bubbles, markerAnimations: { box.host = $0 })
        XCTAssertTrue(box.host === binder.scope.markerAnimations)
        var finished = 0
        box.host?.start(animation("a") { finished += 1 })
        XCTAssertEqual(binder.scope.markerAnimations.entries.map(\.id), ["a"])
        binder.unbindOverlays()
        XCTAssertNil(box.host)
        XCTAssertEqual(finished, 1, "unbinding shows the native marker again")
        XCTAssertTrue(binder.scope.markerAnimations.entries.isEmpty)
        XCTAssertEqual(bubbles.unbound, 1)
    }

    func testAStoreReplacesAMarkersAnimationAfterFinishingTheOldOne() {
        let store = MarkerAnimationStore()
        var seen: [[String]] = []
        store.observe { seen.append($0.map(\.id)) }
        var log: [String] = []
        store.start(animation("a") { log.append("first") })
        store.start(animation("a") { log.append("second") })
        XCTAssertEqual(log, ["first"])
        XCTAssertEqual(store.entries.count, 1)
        store.entries[0].onFinished()
        XCTAssertEqual(log, ["first", "second"])
        XCTAssertTrue(store.entries.isEmpty)
        XCTAssertEqual(seen.last, [])
        // A finish that comes late (the old one's) leaves the new one alone.
        store.start(animation("b") {})
        let old = store.entries[0]
        store.start(animation("b") {})
        old.onFinished()
        XCTAssertEqual(store.entries.count, 1)
    }
}
