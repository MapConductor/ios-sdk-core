import Foundation

/// Copies `source`'s values into `target`, the circle already on the map with
/// the same id (see ``OwnedOverlays``). android-sdk-core and js-sdk-core have
/// the same function. A field whose value is the same is not written: every
/// write counts as a change to redraw.
@_spi(MapConductorDriver)
public func syncCircleState(target: CircleState, source: CircleState) {
    let t = target.fingerPrint(), s = source.fingerPrint()
    if t.center != s.center { target.center = source.center }
    if t.radiusMeters != s.radiusMeters { target.radiusMeters = source.radiusMeters }
    if t.geodesic != s.geodesic { target.geodesic = source.geodesic }
    if t.clickable != s.clickable { target.clickable = source.clickable }
    if t.strokeColor != s.strokeColor { target.strokeColor = source.strokeColor }
    if t.strokeWidth != s.strokeWidth { target.strokeWidth = source.strokeWidth }
    if t.fillColor != s.fillColor { target.fillColor = source.fillColor }
    if t.zIndex != s.zIndex { target.zIndex = source.zIndex }
    if t.extra != s.extra { target.extra = source.extra }
    target.onClick = source.onClick
    target.onAdded = source.onAdded
}
