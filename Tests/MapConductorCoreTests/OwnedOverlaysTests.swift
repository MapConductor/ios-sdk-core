import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation
@_spi(MapConductorDriver) @testable import MapConductorSwiftUI

/// What the parity vectors (owned-overlays.json) leave to each platform: the
/// copy is silent, equal values are not written, and the list SwiftUI hands
/// back on every frame costs nothing.
@MainActor
final class OwnedOverlaysTests: XCTestCase {
    private func circle(_ id: String, radius: Double) -> CircleState {
        CircleState(center: GeoPoint(latitude: 0, longitude: 0), radiusMeters: radius, id: id)
    }

    func testACopyIsNotReportedStateByState() {
        let owned = OwnedOverlays<CircleState>(sync: { syncCircleState(target: $0, source: $1) })
        let first = circle("a", radius: 1)
        var heard = 0
        first.mutations.listen { heard += 1 }
        _ = owned.set([first])
        let change = owned.set([circle("a", radius: 5)])
        XCTAssertTrue(change.states[0] === first)
        XCTAssertTrue(change.copied)
        XCTAssertEqual(first.radiusMeters, 5)
        XCTAssertEqual(heard, 0)
        first.radiusMeters = 6
        XCTAssertEqual(heard, 1, "writes after the copy are reported again")
    }

    func testEqualValuesAreNotWritten() {
        let target = circle("a", radius: 1)
        syncCircleState(target: target, source: circle("a", radius: 1))
        // The handlers are always copied, and do not redraw (CircleEntity.changeMask).
        XCTAssertEqual(target.changedFields & 0x1ff, 0, "a drawn field was written and would redraw the circle")
    }

    func testTheSameListAgainIsNotWalked() {
        let owned = OwnedOverlays<CircleState>(sync: { _, _ in XCTFail("nothing to copy") })
        let list = [circle("a", radius: 1), circle("b", radius: 2)]
        _ = owned.set(list)
        let again = owned.set(list)
        XCTAssertTrue(again.added.isEmpty)
        XCTAssertTrue(again.removedIds.isEmpty)
        XCTAssertFalse(again.copied)
        XCTAssertTrue(again.states[1] === list[1])
    }

    func testMarkerHandlersAndValuesAreCopied() {
        let target = MarkerState(position: GeoPoint(latitude: 1, longitude: 1), id: "m")
        var clicked = false
        let source = MarkerState(position: GeoPoint(latitude: 2, longitude: 3), id: "m", onClick: { _ in clicked = true })
        syncMarkerState(target: target, source: source)
        XCTAssertEqual(target.position.latitude, 2)
        XCTAssertEqual(target.position.longitude, 3)
        target.onClick?(target)
        XCTAssertTrue(clicked)
    }
}
