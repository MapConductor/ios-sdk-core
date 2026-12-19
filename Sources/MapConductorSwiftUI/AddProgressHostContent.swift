#if canImport(MapConductorFoundation)
    @_spi(MapConductorDriver) import MapConductorFoundation
#endif

@_spi(MapConductorDriver)
public extension AddProgressHost {
    /// The collections in `content` (``Circles``, ``Polylines``, ... given
    /// onAddStart / onAddProgress / onAddEnd). Call it before the map is
    /// handed `content`, so that the collections know their lists ahead of
    /// the first arrival.
    func sync(content: MapViewContent) {
        sync(content.addProgressRequests)
    }
}
