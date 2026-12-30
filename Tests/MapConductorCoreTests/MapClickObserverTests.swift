import XCTest

@testable import MapConductorFoundation

/// 地図クリックを横で聞く口（addMapClickObserver）。
///
/// js-sdk-core の `MapClickObserver.test.mjs`、android-sdk の `MapClickObserverTest` と 1 対 1 で対応する。
///
/// - アプリのリスナーの後に、登録順で全員に届く（コーディネータの `onMapClick` からも、
///   基底を持たないプロバイダが直接呼ぶ `dispatchMapClick` からも）。
/// - オーバーレイが取ったクリックは届かない（アプリのリスナーと同じ）。iOS ではこの分岐が
///   コアではなく各プロバイダのホストのタップ処理にあるので、ここでは試せない
///   （web の 2 本目のテストに当たるものは無い）。
/// - 返り値の関数で聞くのをやめる。
@MainActor
final class MapClickObserverTests: XCTestCase {
    private final class TestState: MapViewState<String> {
        override var mapDesignType: String {
            get { "" }
            set {}
        }
    }

    /// プロバイダのホストがするように、地図とコントローラをつなぐ。
    private func host(
        onMapClick: OnMapEventHandler?
    ) -> (MapViewCoordinatorBase<TestState>, OverlayControllerRegistry) {
        let state = TestState()
        let overlays = OverlayControllerRegistry()
        state.serviceRegistry.put(OverlayControllerRegistryKey.self, overlays)
        let coordinator = MapViewCoordinatorBase(state: state, handlers: MapViewHandlers(onMapClick: onMapClick))
        return (coordinator, overlays)
    }

    private func point(_ latitude: Double) -> GeoPoint { GeoPoint(latitude: latitude, longitude: 0) }

    func testObserversHearMapClicksAfterTheAppAndStopWhenTold() throws {
        var heard: [String] = []
        let (coordinator, overlays) = host { heard.append("app \($0.latitude)") }
        let stopA = overlays.addMapClickObserver { heard.append("a \($0.latitude)") }
        _ = overlays.addMapClickObserver { heard.append("b \($0.latitude)") }
        // A host that derives from the coordinator base: its onMapClick.
        try XCTUnwrap(coordinator.onMapClick)(point(1))
        // One that does not (ArcGIS, the template): the app's listener, then dispatchMapClick.
        heard.append("app 2.0")
        overlays.dispatchMapClick(point(2))
        stopA()
        try XCTUnwrap(coordinator.onMapClick)(point(3))
        XCTAssertEqual(heard, ["app 1.0", "a 1.0", "b 1.0", "app 2.0", "a 2.0", "b 2.0", "app 3.0", "b 3.0"])
    }

    func testObserversHearMapClicksWhenTheAppDoesNotListen() throws {
        var heard: [Double] = []
        let (coordinator, overlays) = host(onMapClick: nil)
        _ = overlays.addMapClickObserver { heard.append($0.latitude) }
        try XCTUnwrap(coordinator.onMapClick)(point(1))
        XCTAssertEqual(heard, [1])
    }

    /// An observer may stop itself, or start another, while being told.
    func testAnObserverMayStopWhileBeingTold() {
        let overlays = OverlayControllerRegistry()
        var heard: [String] = []
        var stop: (() -> Void)?
        stop = overlays.addMapClickObserver { _ in
            heard.append("once")
            stop?()
        }
        _ = overlays.addMapClickObserver { _ in heard.append("always") }
        overlays.dispatchMapClick(point(1))
        overlays.dispatchMapClick(point(2))
        XCTAssertEqual(heard, ["once", "always", "always"])
    }
}
