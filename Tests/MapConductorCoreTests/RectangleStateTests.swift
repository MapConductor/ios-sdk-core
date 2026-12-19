import UIKit
import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation
@_spi(MapConductorDriver) @testable import MapConductorSwiftUI

/// `RectangleState` keeps its bounds and draws them through a backing polygon:
/// assigning bounds rewrites that polygon's points in place.
@MainActor
final class RectangleStateTests: XCTestCase {

    private func p(_ latitude: Double, _ longitude: Double) -> GeoPoint {
        GeoPoint(latitude: latitude, longitude: longitude)
    }

    private func bounds(_ south: Double, _ west: Double, _ north: Double, _ east: Double) -> GeoRectBounds {
        GeoRectBounds(southWest: p(south, west), northEast: p(north, east))
    }

    private func pairs(_ points: [GeoPointProtocol]) -> [[Double]] {
        points.map { [$0.latitude, $0.longitude] }
    }

    func testCornersFromSouthWestAnticlockwise() {
        let state = RectangleState(bounds: bounds(35, 139, 36, 140))

        XCTAssertEqual(pairs(state.polygon.points), [[35, 139], [35, 140], [36, 140], [36, 139]])
        XCTAssertEqual(state.polygon.id, "rectangle:\(state.id)")
        XCTAssertFalse(state.polygon.geodesic)
    }

    func testAssigningBoundsRewritesTheSamePolygonInPlace() {
        let state = RectangleState(bounds: bounds(35, 139, 36, 140), id: "r")
        let polygon = state.polygon
        var mutations = 0
        polygon.mutations.listen { mutations += 1 }
        defer { polygon.mutations.listen(nil) }

        state.bounds = bounds(34, 138, 35.5, 139.5)

        XCTAssertTrue(state.polygon === polygon)
        XCTAssertEqual(state.polygon.id, "rectangle:r")
        XCTAssertEqual(pairs(polygon.points), [[34, 138], [34, 139.5], [35.5, 139.5], [35.5, 138]])
        XCTAssertGreaterThan(mutations, 0)
    }

    func testBoundsAreCopiedOnGetAndSet() {
        let given = bounds(35, 139, 36, 140)
        let state = RectangleState(bounds: given)

        given.extend(point: p(40, 145))
        XCTAssertEqual(state.bounds.northEast, p(36, 140))

        let read = state.bounds
        read.extend(point: p(40, 145))
        XCTAssertEqual(state.bounds.northEast, p(36, 140))
        XCTAssertEqual(pairs(state.polygon.points)[2], [36, 140])
    }

    func testEastWestOfWestCrossesTheAntimeridian() {
        let state = RectangleState(bounds: bounds(-10, 170, 10, -170))

        XCTAssertEqual(pairs(state.polygon.points), [[-10, 170], [-10, 190], [10, 190], [10, 170]])
    }

    func testEmptyBoundsDrawNothing() {
        let state = RectangleState(bounds: GeoRectBounds())
        XCTAssertTrue(state.polygon.points.isEmpty)
        XCTAssertTrue(state.bounds.isEmpty)

        state.bounds = bounds(35, 139, 36, 140)
        XCTAssertEqual(state.polygon.points.count, 4)

        state.bounds = GeoRectBounds(southWest: p(35, 139))
        XCTAssertTrue(state.polygon.points.isEmpty)
    }

    func testPropertiesForwardToThePolygon() {
        let state = RectangleState(bounds: bounds(35, 139, 36, 140))
        state.strokeColor = .red
        state.strokeWidth = 3
        state.fillColor = .blue
        state.zIndex = 7
        state.extra = "x"

        XCTAssertEqual(state.polygon.strokeColor, .red)
        XCTAssertEqual(state.polygon.strokeWidth, 3)
        XCTAssertEqual(state.polygon.fillColor, .blue)
        XCTAssertEqual(state.polygon.zIndex, 7)
        XCTAssertEqual(state.polygon.extra as? String, "x")
    }

    func testPolygonClickForwardsARectangleEvent() {
        var received: RectangleEvent?
        let state = RectangleState(bounds: bounds(35, 139, 36, 140), onClick: { received = $0 })

        state.polygon.onClick?(PolygonEvent(state: state.polygon, clicked: p(35.5, 499.5)))

        XCTAssertTrue(received?.state === state)
        XCTAssertEqual(received?.clicked.latitude, 35.5)
        XCTAssertEqual(received?.clicked.longitude ?? 0, 139.5, accuracy: 1e-9)
    }

    func testClickReplacedAfterCreationIsTheOneCalled() {
        var calls: [String] = []
        let state = RectangleState(bounds: bounds(35, 139, 36, 140), onClick: { _ in calls.append("old") })
        state.onClick = { _ in calls.append("new") }

        state.polygon.onClick?(PolygonEvent(state: state.polygon, clicked: p(35.5, 139.5)))

        XCTAssertEqual(calls, ["new"])
    }

    /// `Rectangle(bounds:onClick:)` makes a state nobody keeps; only its
    /// polygon stays on the map. A tap still reaches the handler, with a
    /// rectangle around that same polygon.
    func testClickOnARectangleNobodyKeptStillArrives() {
        var received: RectangleEvent?
        var content = MapViewContent()
        weak var made: RectangleState?
        do {
            let item = Rectangle(bounds: bounds(35, 139, 36, 140), onClick: { received = $0 })
            made = item.state
            item.append(to: &content)
        }
        XCTAssertNil(made, "the rectangle and its polygon must not hold each other")
        let polygon = content.polygons[0].state

        polygon.onClick?(PolygonEvent(state: polygon, clicked: p(35.5, 139.5)))

        XCTAssertTrue(received?.state.polygon === polygon)
        received?.state.fillColor = .green
        XCTAssertEqual(polygon.fillColor, .green)
    }

    func testOnAddedIsCalledWithTheRectangle() {
        var added: RectangleState?
        let state = RectangleState(bounds: bounds(35, 139, 36, 140), onAdded: { added = $0 })

        state.polygon.onAdded?(state.polygon)

        XCTAssertTrue(added === state)
    }

    func testCopyRecomputesId() {
        let base = RectangleState(bounds: bounds(35, 139, 36, 140), id: "r1")
        let moved = base.copy(bounds: bounds(34, 138, 36, 140))

        XCTAssertNotEqual(moved.id, "r1")
        XCTAssertEqual(moved.id, RectangleState(bounds: bounds(34, 138, 36, 140)).id)
        XCTAssertEqual(moved.polygon.id, "rectangle:\(moved.id)")
        XCTAssertEqual(base.copy(id: "r1").id, "r1")
        XCTAssertNotEqual(
            RectangleState(bounds: bounds(35, 139, 36, 140)).id,
            RectangleState(bounds: bounds(35, 139, 36, 140), fillColor: .red).id
        )
    }

    func testRectanglesPutTheBackingPolygonsAndTrackThem() {
        let states = (0..<3).map { RectangleState(bounds: bounds(35, 139 + Double($0), 36, 139.5 + Double($0))) }
        var content = MapViewContent()
        Rectangles(states, onAddEnd: { _ in }).append(to: &content)

        XCTAssertEqual(content.polygons.map(\.id), states.map(\.polygon.id))
        XCTAssertEqual(content.addProgressRequests.count, 1)
        let list = content.addProgressRequests[0].list()
        XCTAssertTrue(list.objects.elementsEqual(states.map(\.polygon), by: { $0 === $1 }))
        XCTAssertEqual(list.id(1), states[1].polygon.id)
    }
}
