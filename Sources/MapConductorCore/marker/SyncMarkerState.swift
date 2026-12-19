import Foundation

/// Copies `source`'s values into `target`, the marker already on the map with
/// the same id (see ``OwnedOverlays``). android-sdk-core and js-sdk-core have
/// the same function. A field whose value is the same is not written, so that
/// nothing is redrawn for it; handlers cannot be compared and are always copied.
@_spi(MapConductorDriver)
public func syncMarkerState(target: MarkerState, source: MarkerState) {
    let t = target.fingerPrint(), s = source.fingerPrint()
    if t.latitude != s.latitude || t.longitude != s.longitude { target.position = source.position }
    target.extra = source.extra
    if t.icon != s.icon { target.icon = source.icon }
    if t.animation != s.animation { target.animate(source.getAnimation()) }
    if target.clickable != source.clickable { target.clickable = source.clickable }
    if target.draggable != source.draggable { target.draggable = source.draggable }
    if target.zIndex != source.zIndex { target.zIndex = source.zIndex }
    target.onClick = source.onClick
    target.onDragStart = source.onDragStart
    target.onDrag = source.onDrag
    target.onDragEnd = source.onDragEnd
    target.onAnimateStart = source.onAnimateStart
    target.onAnimateEnd = source.onAnimateEnd
    target.onAdded = source.onAdded
}
