import CoreGraphics
import XCTest

@testable import MapConductorFoundation
@testable import MapConductorSwiftUI

/// Every ``MapViewState`` offers its map view holder through the service registry,
/// so add-on modules (marker clustering's spiderfy) can project in screen space.
final class MapViewHolderKeyTests: XCTestCase {
    private struct FixedHolder: MapViewHolderProtocol {
        let mapView: Void = ()
        let map: Void = ()

        func toScreenOffset(position _: GeoPointProtocol) -> CGPoint? { CGPoint(x: 12, y: 34) }
        func viewportSizePx() -> CGSize? { nil }
    }

    private final class TestState: MapViewState<String> {
        var holder: AnyMapViewHolder?

        init() {
            super.init()
        }

        override var mapDesignType: String {
            get { "" }
            set {}
        }

        override func getMapViewHolder() -> AnyMapViewHolder? { holder }
    }

    func testRegistryResolvesTheHolderOnEachRead() throws {
        let state = TestState()
        let access = try XCTUnwrap(state.serviceRegistry.get(MapViewHolderKey.self))
        XCTAssertNil(access.holder, "no map view yet")

        state.holder = AnyMapViewHolder(FixedHolder())
        let point = access.holder?.toScreenOffset(position: GeoPoint(latitude: 0, longitude: 0))
        XCTAssertEqual(point, CGPoint(x: 12, y: 34))
    }

    func testProviderUnbindKeepsTheHolderKey() {
        let state = TestState()
        state.serviceRegistry.removeProviderRegistrations()
        XCTAssertNotNil(state.serviceRegistry.get(MapViewHolderKey.self))
    }

    func testAccessDoesNotRetainTheState() throws {
        var state: TestState? = TestState()
        let access = try XCTUnwrap(state?.serviceRegistry.get(MapViewHolderKey.self))
        weak var weakState = state
        state = nil
        XCTAssertNil(weakState)
        XCTAssertNil(access.holder)
    }
}

/// Every ``MapViewState`` offers its camera through the service registry, so
/// add-on modules (VectorTileLayer's onClick) read the zoom the map is at.
final class MapCameraPositionKeyTests: XCTestCase {
    private final class TestState: MapViewState<String> {
        override var mapDesignType: String {
            get { "" }
            set {}
        }
    }

    func testRegistryReadsTheStatesCameraOnEachRead() throws {
        let state = TestState(initialCameraPosition: MapCameraPosition(position: GeoPoint(latitude: 35.68, longitude: 139.77), zoom: 12))
        let access = try XCTUnwrap(state.serviceRegistry.get(MapCameraPositionKey.self))
        XCTAssertEqual(access.cameraPosition?.zoom, 12)
        state.setCameraPositionInternal(MapCameraPosition(position: GeoPoint(latitude: 35.68, longitude: 139.77), zoom: 16.5))
        XCTAssertEqual(access.cameraPosition?.zoom, 16.5)
        state.serviceRegistry.removeProviderRegistrations()
        XCTAssertNotNil(state.serviceRegistry.get(MapCameraPositionKey.self))
    }

    func testAccessDoesNotRetainTheState() throws {
        var state: TestState? = TestState()
        let access = try XCTUnwrap(state?.serviceRegistry.get(MapCameraPositionKey.self))
        weak var weakState = state
        state = nil
        XCTAssertNil(weakState)
        XCTAssertNil(access.cameraPosition)
    }
}
