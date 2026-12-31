/// The bubbles back to front: each stacked as the marker it belongs to, so the
/// bubble of the marker in front is in front (a bubble at a position as a
/// marker with no zIndex there). `frame` is the camera's, as for the markers'
/// draw order (``MarkerDrawOrder/Frame/init(camera:)``). The UI layer draws
/// them in this order, all of them above all markers.
///
/// js-sdk-core's `sortInfoBubblesForStacking`.
@_spi(MapConductorDriver)
public func sortInfoBubblesForStacking(
    _ bubbles: [InfoBubbleEntry],
    frame: MarkerDrawOrder.Frame = .northUp
) -> [InfoBubbleEntry] {
    sortByMarkerDrawOrder(
        bubbles,
        zIndexOf: { $0.zIndexProvider?() ?? nil },
        positionOf: { $0.marker.position },
        frame: frame
    )
}
