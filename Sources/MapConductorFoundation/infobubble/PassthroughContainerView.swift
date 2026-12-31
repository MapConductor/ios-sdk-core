import UIKit

/// A container view that only intercepts touches on its subviews (e.g. InfoBubbles),
/// allowing touches elsewhere to pass through to the view below (the map view).
public final class PassthroughContainerView: UIView {
    public var onLayout: (() -> Void)?
    /// The camera's frame for stacking the bubbles in this container as their
    /// markers are (``sortInfoBubblesForStacking(_:frame:)``). Set by
    /// ``MapViewCoordinatorBase``; nil stacks them as if north were up.
    @_spi(MapConductorDriver)
    public var drawOrderFrame: (() -> MarkerDrawOrder.Frame)?
    private var lastBounds: CGRect = .zero

    public override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds != lastBounds else { return }
        lastBounds = bounds
        onLayout?()
    }

    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hitView = super.hitTest(point, with: event)
        return hitView == self ? nil : hitView
    }
}
