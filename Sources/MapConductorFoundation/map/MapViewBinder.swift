/// One overlay kind's controller, as ``MapViewBinder/bindOverlays(markers:circles:polylines:polygons:groundImages:rasterLayers:infoBubbles:markerAnimations:)``
/// takes it: the list goes to `add(data:)`, an in-place change to `update(state:)`.
@_spi(MapConductorDriver)
public struct OverlaySink<S> {
    let add: ([S]) async -> Void
    let update: (S) async -> Void

    public init<C: OverlayControllerProtocol>(_ controller: C) where C.StateType == S {
        add = { await controller.add(data: $0) }
        update = { await controller.update(state: $0) }
    }

    /// For a controller with its own entry points (one that waits for its
    /// style, or is not an `OverlayControllerProtocol`).
    public init(add: @escaping ([S]) async -> Void, update: @escaping (S) async -> Void) {
        self.add = add
        self.update = update
    }
}

/// What a map view does with its controllers, without any UI: every provider's
/// host calls this instead of wiring the collectors itself.
/// android-sdk-core's and js-sdk-core's `MapViewBinder` (MapConductor/parity
/// manifest).
///
/// Before it, each of the twelve hosts created its own scope, bound each
/// collector by hand, synced each list, and forgot some of it: four hosts left
/// ground images off the collectors, eleven kept markers off them.
///
/// The host still decides *when* (the native map exists, the view leaves);
/// this decides *what*. The SwiftUI layer's `apply(_:)` hands it each content.
/// What shows bubbles and animations on screen needs the host's projection,
/// so the host makes it and hands it here.
///
/// Not here, unlike android: destroying the controller (each host's `unbind()`).
@_spi(MapConductorDriver)
@MainActor
public final class MapViewBinder {
    public let scope: MapViewScope

    /// The kinds bound to a controller. A kind that is not is drawn by the
    /// host itself, and `apply(_:)` hands its list back.
    package private(set) var routes = Routes()

    package struct Routes {
        package var markers = false
        package var circles = false
        package var polylines = false
        package var polygons = false
        package var groundImages = false
        package var rasterLayers = false
    }

    /// One owner per kind with bulk overlays: an id keeps the object that first
    /// brought it, and a later object's values are copied into it.
    package let ownedMarkers = OwnedOverlays<MarkerState>(sync: { syncMarkerState(target: $0, source: $1) })
    package let ownedCircles = OwnedOverlays<CircleState>(sync: { syncCircleState(target: $0, source: $1) })
    package let ownedPolylines = OwnedOverlays<PolylineState>(sync: { syncPolylineState(target: $0, source: $1) })
    package let ownedPolygons = OwnedOverlays<PolygonState>(sync: { syncPolygonState(target: $0, source: $1) })
    /// The marker list last handed back to the host, to answer the same list
    /// with nothing to walk (SwiftUI hands it back on every camera frame).
    package var markerIdentity = MarkerListIdentity()

    /// What shows the bubbles, while bound.
    package private(set) var infoBubbleHost: (any InfoBubbleHost)?
    private var setMarkerAnimationHost: ((MarkerAnimationOverlayHost?) -> Void)?

    /// Raster layers the host draws on top of the content's own: the marker
    /// tile layer of TomTom and ArcGIS. Set it whenever it changes; the
    /// collector then holds the content's layers and these.
    public var hostRasterLayers: [RasterLayerState] = [] {
        didSet { syncRasterLayers() }
    }

    /// The content's raster layers, as `apply(_:)` last handed them.
    package var contentRasterLayers: [RasterLayerState] = [] {
        didSet { syncRasterLayers() }
    }

    private func syncRasterLayers() {
        guard routes.rasterLayers else { return }
        scope.rasterLayerCollector.sync(
            hostRasterLayers.isEmpty ? contentRasterLayers : contentRasterLayers + hostRasterLayers
        )
    }

    /// - Parameter scope: nil makes one.
    public init(scope: MapViewScope? = nil) {
        self.scope = scope ?? MapViewScope()
    }

    /// The native map exists and these controllers draw on it: from now on
    /// each kind's list goes to its controller's `add(data:)`, and an in-place
    /// change to `update(state:)`. A kind left nil is the host's to draw.
    ///
    /// - Parameters:
    ///   - infoBubbles: shows the content's bubbles; it hears when a marker
    ///     moves, so its bubble follows.
    ///   - markerAnimations: sets the marker renderer's animation host. It is
    ///     handed ``MapViewScope/markerAnimations`` now and nil on unbind;
    ///     show the store with a `MarkerAnimationOverlayCoordinator` (MapConductorSwiftUI).
    public func bindOverlays(
        markers: OverlaySink<MarkerState>? = nil,
        circles: OverlaySink<CircleState>? = nil,
        polylines: OverlaySink<PolylineState>? = nil,
        polygons: OverlaySink<PolygonState>? = nil,
        groundImages: OverlaySink<GroundImageState>? = nil,
        rasterLayers: OverlaySink<RasterLayerState>? = nil,
        infoBubbles: (any InfoBubbleHost)? = nil,
        markerAnimations: ((MarkerAnimationOverlayHost?) -> Void)? = nil
    ) {
        unbindOverlays()
        infoBubbleHost = infoBubbles
        setMarkerAnimationHost = markerAnimations
        markerAnimations?(scope.markerAnimations)
        routes.markers = connect(scope.markerCollector, markers.map(followedByBubbles))
        routes.circles = connect(scope.circleCollector, circles)
        routes.polylines = connect(scope.polylineCollector, polylines)
        routes.polygons = connect(scope.polygonCollector, polygons)
        routes.groundImages = connect(scope.groundImageCollector, groundImages)
        routes.rasterLayers = connect(scope.rasterLayerCollector, rasterLayers)
    }

    /// A marker sink whose changes also move the marker's bubble: the bubble
    /// is placed from the marker's position, which the change just moved
    /// (android's Compose layer re-reads it when it recomposes; js-sdk-core's
    /// `onMarkerUpdated`).
    private func followedByBubbles(_ sink: OverlaySink<MarkerState>) -> OverlaySink<MarkerState> {
        OverlaySink(
            add: { [weak self] states in
                await sink.add(states)
                self?.infoBubbleHost?.updateAllLayouts()
            },
            update: { [weak self] state in
                await sink.update(state)
                self?.infoBubbleHost?.updateInfoBubblePosition(for: state.id)
            }
        )
    }

    /// The content's bubbles: kept on the scope, shown by the bound host.
    package func showInfoBubbles(_ entries: [InfoBubbleEntry]) {
        scope.infoBubbles = entries
        infoBubbleHost?.syncInfoBubbles(entries)
    }

    private func connect<S>(_ collector: OverlayCollector<S>, _ sink: OverlaySink<S>?) -> Bool {
        guard let sink else { return false }
        collector.onMembershipChange { states in Task { await sink.add(states) } }
        collector.onStateChange { state in Task { await sink.update(state) } }
        return true
    }

    /// Stops what ``bindOverlays(markers:circles:polylines:polygons:groundImages:rasterLayers:infoBubbles:markerAnimations:)``
    /// started and lets the collectors go of their states, finishes the
    /// running marker animations and takes the bubbles off the screen. The
    /// overlays stay on the map until the host clears or destroys its controllers.
    public func unbindOverlays() {
        for collector in [
            scope.markerCollector as AnyObject, scope.circleCollector, scope.polylineCollector,
            scope.polygonCollector, scope.groundImageCollector, scope.rasterLayerCollector,
        ] {
            (collector as? Detachable)?.detach()
        }
        scope.clear()
        setMarkerAnimationHost?(nil)
        setMarkerAnimationHost = nil
        // Each one's onFinished shows its native marker again.
        scope.markerAnimations.finishAll()
        infoBubbleHost?.unbind()
        infoBubbleHost = nil
        scope.infoBubbles = []
        routes = Routes()
        contentRasterLayers = []
        hostRasterLayers = []
        _ = ownedMarkers.clear()
        _ = ownedCircles.clear()
        _ = ownedPolylines.clear()
        _ = ownedPolygons.clear()
        markerIdentity = MarkerListIdentity()
    }

    /// The host emptied its controllers behind the collectors' back (HERE's
    /// scene reload): forget what was handed over, so that the next content
    /// hands everything again. Without it the collectors, and the marker
    /// list's identity check, see the same lists and hand nothing.
    public func forgetHandedContent() {
        scope.clear()
        markerIdentity = MarkerListIdentity()
    }

    /// Re-hands every bound kind's list, for a renderer that just became able
    /// to draw (a style finished loading). The same as each collector's `flush()`.
    public func flush() {
        if routes.markers { scope.markerCollector.flush() }
        if routes.circles { scope.circleCollector.flush() }
        if routes.polylines { scope.polylineCollector.flush() }
        if routes.polygons { scope.polygonCollector.flush() }
        if routes.groundImages { scope.groundImageCollector.flush() }
        if routes.rasterLayers { scope.rasterLayerCollector.flush() }
    }

    /// Takes back what the provider registered on the state's registry for
    /// this map. The registry belongs to the state, which outlives the view; a
    /// capability left there holds the dead controller.
    public func releaseServices(_ registry: MutableMapServiceRegistry) {
        registry.removeProviderRegistrations()
    }
}

private protocol Detachable { func detach() }

extension OverlayCollector: Detachable {
    fileprivate func detach() { removeHandlers() }
}
