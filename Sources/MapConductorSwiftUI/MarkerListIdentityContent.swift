#if canImport(MapConductorFoundation)
    @_spi(MapConductorDriver) import MapConductorFoundation
#endif

@_spi(MapConductorDriver)
public extension MarkerListIdentity {
    /// ``shouldProcess(count:stateAt:)`` for the markers of a content.
    mutating func shouldProcess(_ markers: [Marker]) -> Bool {
        shouldProcess(count: markers.count) { markers[$0].state }
    }
}
