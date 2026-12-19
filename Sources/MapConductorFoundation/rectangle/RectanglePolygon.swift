import Foundation

/// The polygon that draws `state`: ``Rectangle`` and ``Rectangles`` hand it to
/// the map as a polygon. The same object for as long as the state lives.
/// android-sdk-core and js-sdk-core have the same function.
@_spi(MapConductorDriver)
public func polygonOf(_ state: RectangleState) -> PolygonState {
    state.polygon
}
