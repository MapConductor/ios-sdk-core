import CoreGraphics

/// How many times the pin itself (an `iconSize × scale` square) the rectangle
/// an icon covers on screen is. `anchor` / `infoAnchor` are fractions of that
/// rectangle, so hit tests and info bubbles multiply by this.
///
/// The default icons can be wider than the pin for their label, so theirs is
/// measured from the bitmap; every other icon is a square (1 × 1).
/// android-sdk-core's `MarkerIconExtent` and js-sdk-core's `markerIconExtentPx`
/// are the same.
@_spi(MapConductorDriver)
public enum MarkerIconExtent {
    public static func ratio(_ icon: any MarkerIconProtocol) -> CGSize {
        guard icon is ColorDefaultIcon || icon is ImageDefaultIcon else { return CGSize(width: 1, height: 1) }
        let base = icon.iconSize * icon.scale
        guard base > 0 else { return CGSize(width: 1, height: 1) }
        let size = icon.toBitmapIcon().size
        return CGSize(width: size.width / base, height: size.height / base)
    }
}
