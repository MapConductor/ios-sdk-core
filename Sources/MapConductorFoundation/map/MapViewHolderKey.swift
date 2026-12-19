import Foundation

/// Lets add-on modules reach this map's ``AnyMapViewHolder`` (screen projection)
/// through ``MapServiceRegistry``.
///
/// Android's plugins read it from `MarkerOverlayRendererInterface.holder`. Swift's
/// strategy renderers are provider-specific concrete types the plugin cannot name
/// (see ``MarkerRenderingSupport``), so the holder is offered from the registry
/// instead. Every ``MapViewState`` registers it once at init, which covers every
/// provider without each one wiring it.
///
/// The holder is resolved on each read: it is nil until the map view is created, and
/// it changes when the view is recreated for the same state.
public final class MapViewHolderAccess {
    private let resolve: () -> AnyMapViewHolder?

    public init(_ resolve: @escaping () -> AnyMapViewHolder?) {
        self.resolve = resolve
    }

    /// The holder of the map view currently attached to the state, if any.
    public var holder: AnyMapViewHolder? { resolve() }
}

/// Registry key for ``MapViewHolderAccess``.
public enum MapViewHolderKey: MapServiceKey {
    public typealias Value = MapViewHolderAccess
}
