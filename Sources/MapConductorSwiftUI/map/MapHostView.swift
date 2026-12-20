import UIKit
#if canImport(MapConductorFoundation)
    @_spi(MapConductorDriver) import MapConductorFoundation
#endif

/// The view a provider's `UIViewRepresentable` returns: the native map view
/// with the info-bubble container laid over it as a **sibling**.
///
/// The bubbles must not be subviews of the map view. MKMapView, MLNMapView,
/// Mapbox's MapView and the other GL map views are accessibility containers
/// that list only their own elements (annotations, labels), so anything
/// added inside them is invisible to VoiceOver and to UI tests. Google Maps
/// and TomTom already had a wrapper like this; this is the shared one.
///
/// Touches outside a bubble go through the container (it is a
/// ``PassthroughContainerView``) to the map below.
@MainActor
public final class MapHostView<Map: UIView>: UIView {
    public let map: Map

    /// Lays [map] out to fill this view and moves the coordinator's bubble
    /// container on top of it.
    public init<State>(map: Map, coordinator: MapViewCoordinatorBase<State>) {
        self.map = map
        super.init(frame: .zero)
        backgroundColor = .clear
        map.frame = bounds
        map.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(map)
        coordinator.attachInfoBubbleContainer(to: self)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
