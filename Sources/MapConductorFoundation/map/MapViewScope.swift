/// What one map collects from its content: a collector per overlay kind, the
/// info bubbles, the running marker animations and the tiling options.
/// android-sdk-core's and js-sdk-core's `MapViewScope` (MapConductor/parity
/// manifest); ``MapViewBinder`` connects it to the provider's controllers.
@MainActor
public final class MapViewScope {
    public let markerCollector = OverlayCollector<MarkerState>()
    public let circleCollector = OverlayCollector<CircleState>()
    public let polylineCollector = OverlayCollector<PolylineState>()
    public let polygonCollector = OverlayCollector<PolygonState>()
    public let groundImageCollector = OverlayCollector<GroundImageState>()
    public let rasterLayerCollector = OverlayCollector<RasterLayerState>()

    /// The marker animations running now; the marker renderers start them
    /// here (android's `markerAnimationFlow`).
    public let markerAnimations = MarkerAnimationStore()

    /// The content's bubbles, as the SwiftUI layer's `apply(_:)` last handed
    /// them (android's `bubbleFlow`).
    @_spi(MapConductorDriver)
    public package(set) var infoBubbles: [InfoBubbleEntry] = []

    /// This map's marker tiling, as the content last set it.
    public package(set) var markerTilingOptions: MarkerTilingOptions = .Default
    /// This map's polyline tiling, as the content last set it.
    public package(set) var polylineTilingOptions: PolylineTilingOptions = .Default
    /// This map's circle tiling, as the content last set it.
    public package(set) var circleTilingOptions: CircleTilingOptions = .Default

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
