/// What one map collects from its content: a collector per overlay kind.
/// android-sdk-core's and js-sdk-core's `MapViewScope`; ``MapViewBinder``
/// connects it to the provider's controllers.
///
/// android-sdk-core's also holds the info bubbles, the running marker
/// animations and the tiling options; on iOS those still go from the content
/// to the provider's host directly (MapConductor/parity manifest, `MapViewScope`).
@MainActor
public final class MapViewScope {
    public let markerCollector = OverlayCollector<MarkerState>()
    public let circleCollector = OverlayCollector<CircleState>()
    public let polylineCollector = OverlayCollector<PolylineState>()
    public let polygonCollector = OverlayCollector<PolygonState>()
    public let groundImageCollector = OverlayCollector<GroundImageState>()
    public let rasterLayerCollector = OverlayCollector<RasterLayerState>()

    public init() {}

    public func clear() {
        markerCollector.clear()
        circleCollector.clear()
        polylineCollector.clear()
        polygonCollector.clear()
        groundImageCollector.clear()
        rasterLayerCollector.clear()
    }
}

/// The name ``MapViewScope`` had before it took the name it has on the other platforms.
@available(*, deprecated, renamed: "MapViewScope")
public typealias MapOverlayScope = MapViewScope
