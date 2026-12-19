import CoreGraphics

/// The top-left corner of an info bubble on screen, so that its tail touches
/// the point of the icon it belongs to.
///
/// - Parameters:
///   - position: the marker's point on screen.
///   - iconSize: the icon as drawn; `.zero` for a bubble at a bare position.
///   - iconAnchor: where on the icon the map point is (0...1); with
///     (0.5, 0.5) the icon's centre is on `position`.
///   - infoAnchor: where on the icon the bubble attaches (0...1).
///   - tailOffset: where on the bubble that point is (0...1); (0.5, 1) is
///     the middle of its bottom edge.
///   - bubbleSize: the bubble as measured; before it is measured the result
///     is not where the bubble will be, so do not show it yet.
///
/// The same arithmetic as android-sdk-core / js-sdk-core / flatter-sdk-core;
/// the shared cases are MapConductor/parity `vectors/info-bubble.json`.
@_spi(MapConductorDriver)
public func infoBubbleOffset(
    position: CGPoint,
    iconSize: CGSize,
    iconAnchor: CGPoint,
    infoAnchor: CGPoint,
    tailOffset: CGPoint,
    bubbleSize: CGSize
) -> CGPoint {
    func axis(_ point: CGFloat, _ tail: CGFloat, _ bubble: CGFloat, _ anchor: CGFloat, _ info: CGFloat, _ icon: CGFloat) -> CGFloat {
        point +
            (-tail * bubble) + // tail 0.5: the bubble's middle on the point
            ((0.5 - anchor) * icon) + // anchor 0.5: the icon's middle on the map point
            ((info - 0.5) * icon) // info 0.5: the bubble at the icon's middle
    }
    return CGPoint(
        x: axis(position.x, tailOffset.x, bubbleSize.width, iconAnchor.x, infoAnchor.x, iconSize.width),
        y: axis(position.y, tailOffset.y, bubbleSize.height, iconAnchor.y, infoAnchor.y, iconSize.height)
    )
}
