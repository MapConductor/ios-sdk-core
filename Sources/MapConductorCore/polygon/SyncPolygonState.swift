import Foundation

/// Copies `source`'s values into `target`, the polygon already on the map with
/// the same id (see ``OwnedOverlays``). android-sdk-core and js-sdk-core have
/// the same function. A field whose value is the same is not written.
@_spi(MapConductorDriver)
public func syncPolygonState(target: PolygonState, source: PolygonState) {
    let t = target.fingerPrint(), s = source.fingerPrint()
    if t.points != s.points { target.points = source.points }
    if t.holes != s.holes { target.holes = source.holes }
    if t.strokeColor != s.strokeColor { target.strokeColor = source.strokeColor }
    if t.strokeWidth != s.strokeWidth { target.strokeWidth = source.strokeWidth }
    if t.fillColor != s.fillColor { target.fillColor = source.fillColor }
    if t.geodesic != s.geodesic { target.geodesic = source.geodesic }
    if t.zIndex != s.zIndex { target.zIndex = source.zIndex }
    if t.extra != s.extra { target.extra = source.extra }
    target.onClick = source.onClick
    target.onAdded = source.onAdded
}
