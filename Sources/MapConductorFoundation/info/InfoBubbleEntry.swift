import CoreGraphics

/// A bubble on a map: what it is attached to and what it shows.
/// android-sdk-core's and js-sdk-core's `InfoBubbleEntry` (MapConductor/parity
/// manifest).
///
/// ``content`` is the UI layer's own handle for the bubble's content (the
/// SwiftUI layer keeps an `AnyView` here, React Native a `UIView`); core never
/// looks inside it.
///
/// Unlike android's and js's, it keeps the marker rather than a position
/// provider: a bubble placed at a position gets a marker of its own, and the
/// marker's icon decides where the tail sits (``useIconMetrics``).
@_spi(MapConductorDriver)
public struct InfoBubbleEntry {
    public let id: String
    /// Read whenever the bubble is placed, so it follows a moving marker.
    public let marker: MarkerState
    /// The zIndex of the marker the bubble belongs to, read when the bubbles
    /// are stacked (``sortInfoBubblesForStacking(_:frame:)``). nil for a bubble
    /// at a position, which stacks as a marker with no zIndex there.
    public let zIndexProvider: (() -> Int?)?
    /// Where the tail meets the bubble, in the bubble's normalized (0...1) box.
    public let tailOffset: CGPoint
    /// false when the tail points at the position itself, with no icon to clear.
    public let useIconMetrics: Bool
    public let content: Any

    public init(
        id: String,
        marker: MarkerState,
        zIndexProvider: (() -> Int?)? = nil,
        tailOffset: CGPoint = CGPoint(x: 0.5, y: 1.0),
        useIconMetrics: Bool = true,
        content: Any
    ) {
        self.id = id
        self.marker = marker
        self.zIndexProvider = zIndexProvider
        self.tailOffset = tailOffset
        self.useIconMetrics = useIconMetrics
        self.content = content
    }
}

/// What shows a map's info bubbles on screen: the SwiftUI layer's
/// `InfoBubbleOverlayCoordinator`. ``MapViewBinder`` hands it the bubbles of
/// each content and tells it when a marker moved.
@_spi(MapConductorDriver)
@MainActor
public protocol InfoBubbleHost: AnyObject {
    /// The bubbles to show now; any other goes.
    func syncInfoBubbles(_ entries: [InfoBubbleEntry])
    /// The marker with this id moved: place its bubble again.
    func updateInfoBubblePosition(for id: String)
    /// Place every bubble again (the camera or the markers moved).
    func updateAllLayouts()
    /// Take every bubble off the screen.
    func unbind()
}
