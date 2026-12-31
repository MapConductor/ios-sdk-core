import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation

/// 吹き出しの重なり順は、付いているマーカーの重なり順と同じ（js-sdk-core の
/// InfoBubbleStacking.test.mjs と同じ例）。
final class InfoBubbleStackingTests: XCTestCase {
    private func bubble(_ id: String, _ lat: Double, _ lng: Double, zIndex: (() -> Int?)? = nil) -> InfoBubbleEntry {
        InfoBubbleEntry(
            id: id,
            marker: MarkerState(position: GeoPoint(latitude: lat, longitude: lng), id: id),
            zIndexProvider: zIndex,
            content: ()
        )
    }

    private func ids(_ list: [InfoBubbleEntry]) -> [String] { list.map(\.id) }

    func testTheBubbleOfTheMarkerLowerOnScreenIsInFrontWhateverTheAddOrder() {
        // info-bubble-multiple: Pier 39 is added last but is north of Coit Tower, so it is behind.
        let bridge = bubble("golden-gate-bridge", 37.8199, -122.4783, zIndex: { nil })
        let tower = bubble("coit-tower", 37.8024, -122.4058, zIndex: { nil })
        let pier = bubble("pier-39", 37.8087, -122.4098, zIndex: { nil })
        let expected = ["golden-gate-bridge", "pier-39", "coit-tower"]
        XCTAssertEqual(ids(sortInfoBubblesForStacking([bridge, tower, pier])), expected)
        XCTAssertEqual(ids(sortInfoBubblesForStacking([tower, pier, bridge])), expected)
    }

    func testFollowsTheMarkerZIndexFirstReadWhenSorted() {
        var z: Int? = 1
        let north = bubble("north", 36, 139, zIndex: { z })
        let south = bubble("south", 35, 139, zIndex: { nil })
        XCTAssertEqual(ids(sortInfoBubblesForStacking([north, south])), ["south", "north"])
        z = nil
        XCTAssertEqual(ids(sortInfoBubblesForStacking([north, south])), ["north", "south"])
    }

    func testABubbleAtAPositionStacksAsAMarkerWithNoZIndexThere() {
        let atPoint = bubble("point", 35, 139)
        let marker = bubble("marker", 36, 139, zIndex: { 0 })
        XCTAssertEqual(ids(sortInfoBubblesForStacking([atPoint, marker])), ["marker", "point"])
        let raised = bubble("raised", 36, 139, zIndex: { 1 })
        XCTAssertEqual(ids(sortInfoBubblesForStacking([raised, atPoint])), ["point", "raised"])
    }

    func testTurnsWithTheMapWithTheHeadingAt180TheNorthernOneIsLowerOnScreen() {
        let north = bubble("north", 36, 139)
        let south = bubble("south", 35, 139)
        let frame = MarkerDrawOrder.Frame(headingDegrees: 180, originLongitude: 139)
        XCTAssertEqual(ids(sortInfoBubblesForStacking([north, south], frame: frame)), ["south", "north"])
    }

    func testTheCameraFrameUsesTheMarkersHeadingConversion() {
        // bearing は heading と符号が逆（CameraBearing.toNativeHeading）。
        let camera = MapCameraPosition(position: GeoPoint(latitude: 35.5, longitude: 139), bearing: -180)
        let frame = MarkerDrawOrder.Frame(camera: camera)
        let north = bubble("north", 36, 139)
        let south = bubble("south", 35, 139)
        XCTAssertEqual(ids(sortInfoBubblesForStacking([north, south], frame: frame)), ["south", "north"])
    }
}

final class SortByMarkerDrawOrderTests: XCTestCase {
    func testKeepsTheGivenOrderForTheSameDrawOrder() {
        let p = GeoPoint(latitude: 35, longitude: 139)
        XCTAssertEqual(sortByMarkerDrawOrder(["a", "b", "c"], zIndexOf: { _ in nil }, positionOf: { _ in p }), ["a", "b", "c"])
    }

    func testZIndexThenLowerThenLeft() {
        struct Item { let id: String; let z: Int?; let p: GeoPoint }
        let items = [
            Item(id: "raised-north", z: 1, p: GeoPoint(latitude: 36, longitude: 139)),
            Item(id: "south", z: nil, p: GeoPoint(latitude: 35, longitude: 139)),
            Item(id: "north-west", z: nil, p: GeoPoint(latitude: 36, longitude: 138)),
            Item(id: "north-east", z: nil, p: GeoPoint(latitude: 36, longitude: 140)),
            Item(id: "lowered", z: -1, p: GeoPoint(latitude: 30, longitude: 139)),
        ]
        let sorted = sortByMarkerDrawOrder(items, zIndexOf: { $0.z }, positionOf: { $0.p }).map(\.id)
        XCTAssertEqual(sorted, ["lowered", "north-east", "north-west", "south", "raised-north"])
    }
}
