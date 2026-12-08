import Combine
import UIKit

public struct RectangleEvent {
    public let state: RectangleState
    /// Where it was tapped, already wrapped into [-180, 180] by the polygon event.
    public let clicked: GeoPointProtocol

    public init(state: RectangleState, clicked: GeoPointProtocol) {
        self.state = state
        self.clicked = clicked.wrap()
    }
}

public typealias OnRectangleEventHandler = (RectangleEvent) -> Void

/// The type of ``RectangleState/onAdded``: called with the state whose
/// rectangle was just added to the map.
public typealias OnRectangleAddedHandler = (RectangleState) -> Void

/// A rectangle between two corners: edges along a meridian and a parallel.
///
/// Unlike a polygon made from the corners once, the rectangle keeps its
/// ``bounds``: assign new bounds and the rectangle on the map changes shape in
/// place, which is what an area being chosen by dragging two markers needs.
///
/// A rectangle whose east edge is west of its west edge crosses the 180th
/// meridian and is drawn the short way across it. Empty bounds draw nothing.
///
/// It is drawn as a polygon, so it sits where polygons sit among the overlays
/// and is tiled with them.
public final class RectangleState: ObservableObject, Identifiable, Equatable, Hashable {
    public let id: String

    /// The polygon that draws this rectangle. Its id is this rectangle's id
    /// with `rectangle:` in front, so it never takes the place of a polygon.
    @_spi(MapConductorDriver)
    public let polygon: PolygonState

    /// What the rectangle keeps besides the polygon. The polygon's handlers
    /// hold this, not the rectangle, so that the two do not hold each other.
    private let shared: Shared

    /// Changes whenever the backing polygon does.
    public var objectWillChange: ObservableObjectPublisher { polygon.objectWillChange }

    /// Argument order follows android-sdk's `RectangleState`
    /// (bounds, id, strokeColor, strokeWidth, fillColor, zIndex, extra,
    /// onClick, onAdded).
    public init(
        bounds: GeoRectBounds,
        id: String? = nil,
        strokeColor: UIColor = .black,
        strokeWidth: Double = 1.0,
        fillColor: UIColor = .clear,
        zIndex: Int = 0,
        extra: Any? = nil,
        onClick: OnRectangleEventHandler? = nil,
        onAdded: OnRectangleAddedHandler? = nil
    ) {
        let points = RectangleState.corners(bounds)
        let resolvedId = id ?? PolygonState.makePolygonId(
            points: points,
            holes: [],
            strokeColor: strokeColor,
            strokeWidth: strokeWidth,
            fillColor: fillColor,
            geodesic: false,
            extra: extra
        )
        let shared = Shared(bounds: RectangleState.copyOf(bounds), onClick: onClick, onAdded: onAdded)
        self.id = resolvedId
        self.shared = shared
        self.polygon = PolygonState(
            points: points,
            id: "rectangle:\(resolvedId)",
            strokeColor: strokeColor,
            strokeWidth: strokeWidth,
            fillColor: fillColor,
            geodesic: false,
            zIndex: zIndex,
            extra: extra
        )
        // The handlers find the rectangle weakly. One nobody keeps (made in
        // the content closure each time) is gone by the time of a tap; it is
        // then made again around the same polygon, which is the one on the map.
        polygon.onClick = { [weak self, shared] event in
            guard let onClick = shared.onClick else { return }
            let rectangle = self ?? RectangleState(id: resolvedId, polygon: event.state, shared: shared)
            onClick(RectangleEvent(state: rectangle, clicked: event.clicked))
        }
        polygon.onAdded = { [weak self, shared] added in
            guard let onAdded = shared.onAdded else { return }
            onAdded(self ?? RectangleState(id: resolvedId, polygon: added, shared: shared))
        }
    }

    private init(id: String, polygon: PolygonState, shared: Shared) {
        self.id = id
        self.polygon = polygon
        self.shared = shared
    }

    /// The corners. A copy is kept and handed out: extending the bounds that
    /// were assigned does not change the rectangle; assign them again.
    public var bounds: GeoRectBounds {
        get { RectangleState.copyOf(shared.bounds) }
        set {
            shared.bounds = RectangleState.copyOf(newValue)
            polygon.points = RectangleState.corners(newValue)
        }
    }

    public var strokeColor: UIColor {
        get { polygon.strokeColor }
        set { polygon.strokeColor = newValue }
    }

    public var strokeWidth: Double {
        get { polygon.strokeWidth }
        set { polygon.strokeWidth = newValue }
    }

    public var fillColor: UIColor {
        get { polygon.fillColor }
        set { polygon.fillColor = newValue }
    }

    public var zIndex: Int {
        get { polygon.zIndex }
        set { polygon.zIndex = newValue }
    }

    public var extra: Any? {
        get { polygon.extra }
        set { polygon.extra = newValue }
    }

    public var onClick: OnRectangleEventHandler? {
        get { shared.onClick }
        set { shared.onClick = newValue }
    }

    /// Called as ``PolygonState/onAdded`` is, with this rectangle.
    public var onAdded: OnRectangleAddedHandler? {
        get { shared.onAdded }
        set { shared.onAdded = newValue }
    }

    /// Copies this state, carrying every property over unless overridden.
    /// As for the other states, `id` is recomputed unless one is passed.
    public func copy(
        bounds: GeoRectBounds? = nil,
        id: String? = nil,
        strokeColor: UIColor? = nil,
        strokeWidth: Double? = nil,
        fillColor: UIColor? = nil,
        zIndex: Int? = nil,
        extra: Any? = nil,
        onClick: OnRectangleEventHandler? = nil,
        onAdded: OnRectangleAddedHandler? = nil
    ) -> RectangleState {
        RectangleState(
            bounds: bounds ?? self.bounds,
            id: id,
            strokeColor: strokeColor ?? self.strokeColor,
            strokeWidth: strokeWidth ?? self.strokeWidth,
            fillColor: fillColor ?? self.fillColor,
            zIndex: zIndex ?? self.zIndex,
            extra: extra ?? self.extra,
            onClick: onClick ?? self.onClick,
            onAdded: onAdded ?? self.onAdded
        )
    }

    public static func == (lhs: RectangleState, rhs: RectangleState) -> Bool {
        lhs.polygon == rhs.polygon
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(polygon)
    }

    private final class Shared {
        var bounds: GeoRectBounds
        var onClick: OnRectangleEventHandler?
        var onAdded: OnRectangleAddedHandler?

        init(bounds: GeoRectBounds, onClick: OnRectangleEventHandler?, onAdded: OnRectangleAddedHandler?) {
            self.bounds = bounds
            self.onClick = onClick
            self.onAdded = onAdded
        }
    }

    private static func copyOf(_ bounds: GeoRectBounds) -> GeoRectBounds {
        GeoRectBounds(southWest: bounds.southWest, northEast: bounds.northEast)
    }

    /// The ring, from the south-west corner anticlockwise. Across the 180th
    /// meridian the east edge goes past 180 so the ring takes the short way.
    static func corners(_ bounds: GeoRectBounds) -> [GeoPointProtocol] {
        guard let sw = bounds.southWest, let ne = bounds.northEast else { return [] }
        let west = sw.longitude
        let east = ne.longitude < west ? ne.longitude + 360.0 : ne.longitude
        return [
            GeoPoint(latitude: sw.latitude, longitude: west),
            GeoPoint(latitude: sw.latitude, longitude: east),
            GeoPoint(latitude: ne.latitude, longitude: east),
            GeoPoint(latitude: ne.latitude, longitude: west),
        ]
    }
}
