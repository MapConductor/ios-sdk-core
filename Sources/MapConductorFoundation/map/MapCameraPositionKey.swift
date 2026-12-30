import Foundation

/// Lets add-on modules read this map's camera -- the state's
/// ``MapViewStateProtocol/cameraPosition``, the one place the camera lives --
/// through ``MapServiceRegistry``.
///
/// Android's and the web's extensions read it from the map's state
/// (`LocalMapViewState` / the map state). iOS content is a value built inside
/// ``MapServiceRegistryScope``, with no state in reach, so the state offers it
/// here instead. Every ``MapViewState`` registers it once at init, like
/// ``MapViewHolderKey``, which covers every provider without each one wiring it.
///
/// Read when it is needed (on a click, say): it is the camera the map last
/// reported, not a value to copy.
public final class MapCameraPositionAccess {
    private let resolve: () -> MapCameraPosition?

    public init(_ resolve: @escaping () -> MapCameraPosition?) {
        self.resolve = resolve
    }

    /// The state's camera; nil once the state is gone.
    public var cameraPosition: MapCameraPosition? { resolve() }
}

/// Registry key for ``MapCameraPositionAccess``.
public enum MapCameraPositionKey: MapServiceKey {
    public typealias Value = MapCameraPositionAccess
}
