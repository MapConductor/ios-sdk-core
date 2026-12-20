import CoreGraphics
import QuartzCore
import UIKit

/// A marker animation delegated to the screen-space overlay layer.
///
/// Instead of interpolating geographic coordinates (which produces wrong
/// directions when the map is tilted, rotated, or rendered as a globe), the
/// overlay animates the marker's image in screen space above the map view and
/// calls `onFinished` when done so the native marker can be shown at its
/// final position.
public struct MarkerAnimationOverlayEntry {
    public let id: String
    public let state: MarkerState
    public let icon: BitmapIcon
    public let animation: MarkerAnimation
    public let duration: CFTimeInterval
    public let onFinished: () -> Void
    /// Which start of ``MarkerAnimationStore`` this is: a new animation of the
    /// same marker is another entry.
    @_spi(MapConductorDriver) public internal(set) var serial = 0

    public init(
        id: String,
        state: MarkerState,
        icon: BitmapIcon,
        animation: MarkerAnimation,
        duration: CFTimeInterval,
        onFinished: @escaping () -> Void
    ) {
        self.id = id
        self.state = state
        self.icon = icon
        self.animation = animation
        self.duration = duration
        self.onFinished = onFinished
    }
}

/// Implemented by the screen-space animation layer and handed to marker
/// renderers; renderers that support the overlay delegate their Drop/Bounce
/// animations here (counterpart of Android's `MarkerAnimationOverlayHost`).
@MainActor
public protocol MarkerAnimationOverlayHost: AnyObject {
    func start(_ entry: MarkerAnimationOverlayEntry)
}

