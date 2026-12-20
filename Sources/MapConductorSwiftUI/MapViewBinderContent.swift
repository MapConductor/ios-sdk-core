#if canImport(MapConductorFoundation)
    @_spi(MapConductorDriver) import MapConductorFoundation
#endif

@_spi(MapConductorDriver)
public extension MapViewBinder {
    /// What `apply(_:)` leaves to the host: the kinds no controller was bound
    /// for, which the host draws itself (its `syncMarkers`, `syncGroundImages`).
    struct HostContent {
        /// With each id's first object: hand these, not the content's, to the map.
        public let markers: [Marker]
        public let groundImages: [GroundImage]
    }

    /// Hands one content to the map: each kind's list through its owner (an
    /// id keeps its first object, later values are copied into it; android's
    /// `OwnedOverlays`), then into the scope's collector when the kind is
    /// bound. The bubbles go to the bound ``InfoBubbleHost`` and the tiling
    /// options to the scope. Call it on every content, as `updateUIView` does.
    @discardableResult
    func apply(_ content: MapViewContent) -> HostContent {
        let markers = ownMarkers(content.markers)
        if routes.markers, let states = markers.states {
            sync(scope.markerCollector, states, copied: markers.copied)
        }
        sync(scope.circleCollector, owned: ownedCircles, content.circles.map(\.state), bound: routes.circles)
        sync(scope.polylineCollector, owned: ownedPolylines, content.polylines.map(\.state), bound: routes.polylines)
        sync(scope.polygonCollector, owned: ownedPolygons, content.polygons.map(\.state), bound: routes.polygons)
        if routes.groundImages {
            scope.groundImageCollector.sync(content.groundImages.map(\.state))
        }
        if routes.rasterLayers {
            contentRasterLayers = content.rasterLayers.map(\.state)
        }
        showInfoBubbles(content.infoBubbles.map(\.entry))
        scope.markerTilingOptions = content.markerTilingOptions
        scope.polylineTilingOptions = content.polylineTilingOptions
        scope.circleTilingOptions = content.circleTilingOptions
        return HostContent(
            markers: markers.items ?? content.markers,
            groundImages: content.groundImages
        )
    }

    /// The bubbles alone, for a host that hands them more often than the rest
    /// of the content: ArcGIS hands the content only when an overlay id
    /// changes, and a bubble's content can change without that.
    func applyInfoBubbles(_ bubbles: [InfoBubble]) {
        showInfoBubbles(bubbles.map(\.entry))
    }

    private func sync<S>(
        _ collector: OverlayCollector<S>,
        owned: OwnedOverlays<S>,
        _ states: [S],
        bound: Bool
    ) {
        let change = owned.set(states)
        guard bound else { return }
        sync(collector, change.states, copied: change.copied)
    }

    private func sync<S>(_ collector: OverlayCollector<S>, _ states: [S], copied: Bool) {
        collector.sync(states)
        // The copies were not reported state by state, and the list holds the
        // same objects as before: the collector would see nothing new.
        if copied { collector.resend() }
    }

    /// The markers with each id's first object. `states` is nil when the list
    /// holds the same objects as last time (nothing to hand over again);
    /// `items` is nil when the content's own list can go to the host, so the
    /// common case allocates nothing.
    private func ownMarkers(_ markers: [Marker]) -> (states: [MarkerState]?, items: [Marker]?, copied: Bool) {
        // 144,000 markers come back on every camera frame (MarkerListIdentity).
        guard markerIdentity.shouldProcess(markers) else { return (nil, nil, false) }
        let change = ownedMarkers.set(markers.map(\.state))
        guard change.replaced else { return (change.states, nil, change.copied) }
        // Some objects were replaced by the ones already on the map; the host
        // is handed those, so that what it subscribed to stays.
        let items = change.states.map { Marker(state: $0) }
        _ = markerIdentity.shouldProcess(items)
        return (change.states, items, change.copied)
    }
}
