import CoreGraphics
import QuartzCore
import UIKit
#if canImport(MapConductorFoundation)
    @_spi(MapConductorDriver) import MapConductorFoundation
#endif

/// Screen-space marker animation layer (UIKit counterpart of the Compose
/// `MarkerAnimationOverlayLayer` on Android).
///
/// Drop/Bounce animations move the marker's image vertically on screen from
/// above the container's top edge down to the marker's projected position.
/// Because the motion happens in screen coordinates it is independent of the
/// map projection — tilted, rotated, or globe views all get a straight drop
/// from the top of the map view. The projected target is re-resolved every
/// frame, so the animation tracks a moving camera.
///
/// The layer shares the InfoBubble overlay container; animation views live in
/// a clipped sub-container inserted at the bottom so info bubbles stay on top
/// and the falling icon never draws outside the map bounds.
@MainActor
public final class MarkerAnimationOverlayCoordinator: MarkerAnimationOverlayHost {
    public typealias Projection = (GeoPointProtocol) -> CGPoint?

    private weak var container: UIView?
    private let project: Projection

    /// 同期投影が使えないと**分かっている**プロバイダではアニメーションを出さない。
    /// 既定は常に true。``MapViewCoordinatorBase/screenProjectionGate(feature:)`` を渡す。
    private let projectionGate: () -> Bool

    /// Clips the animated icons to the map bounds (the icon starts above the
    /// container's top edge) without forcing clipping on the shared
    /// info-bubble container.
    private let clipView: UIView = {
        let view = UIView()
        view.clipsToBounds = true
        view.isUserInteractionEnabled = false
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        return view
    }()

    private final class ActiveAnimation {
        let entry: MarkerAnimationOverlayEntry
        let view: UIImageView
        let startTime: CFTimeInterval

        init(entry: MarkerAnimationOverlayEntry, view: UIImageView, startTime: CFTimeInterval) {
            self.entry = entry
            self.view = view
            self.startTime = startTime
        }
    }

    private var active: [String: ActiveAnimation] = [:]
    private var displayLink: CADisplayLink?

    /// What it shows: the scope's store (``MapViewScope/markerAnimations``),
    /// which ``MapViewBinder`` hands to the marker renderers.
    public let store: MarkerAnimationStore
    private var observer: Int?

    /// - Parameter store: nil makes one, for a renderer that is handed this
    ///   coordinator as its host.
    public init(
        container: UIView,
        project: @escaping Projection,
        projectionGate: @escaping () -> Bool = { true },
        store: MarkerAnimationStore? = nil
    ) {
        self.container = container
        self.project = project
        self.projectionGate = projectionGate
        self.store = store ?? MarkerAnimationStore()
        observer = self.store.observe { [weak self] entries in self?.show(entries) }
    }

    public func start(_ entry: MarkerAnimationOverlayEntry) {
        store.start(entry)
    }

    /// Shows the store's animations: a view for each new one, none for any
    /// that finished.
    private func show(_ entries: [MarkerAnimationOverlayEntry]) {
        var running: [String: MarkerAnimationOverlayEntry] = [:]
        for entry in entries { running[entry.id] = entry }
        for (id, animation) in active where running[id]?.serial != animation.entry.serial {
            animation.view.removeFromSuperview()
            active[id] = nil
        }
        for entry in entries where active[entry.id] == nil {
            begin(entry)
        }
        stopDisplayLinkIfIdle()
    }

    private func begin(_ entry: MarkerAnimationOverlayEntry) {
        guard let container else {
            entry.onFinished()
            return
        }

        // Keep animations below info bubbles sharing the same container: the
        // clipped sub-container sits at the bottom of the shared container.
        if clipView.superview !== container {
            clipView.removeFromSuperview()
            clipView.frame = container.bounds
            container.insertSubview(clipView, at: 0)
        }

        let view = UIImageView(image: entry.icon.bitmap)
        view.isUserInteractionEnabled = false
        view.frame = CGRect(origin: .zero, size: entry.icon.size)
        clipView.addSubview(view)

        let animation = ActiveAnimation(entry: entry, view: view, startTime: CACurrentMediaTime())
        active[entry.id] = animation
        position(animation, easedProgress: 0)
        ensureDisplayLink()
    }

    /// Finishes all running animations immediately (invoking their
    /// completions), stops showing the store and releases the display link.
    public func unbind() {
        if let observer { store.removeObserver(observer) }
        observer = nil
        let views = active.values.map(\.view)
        active.removeAll()
        stopDisplayLinkIfIdle()
        views.forEach { $0.removeFromSuperview() }
        store.finishAll()
        clipView.removeFromSuperview()
    }

    // MARK: - Private

    private final class DisplayLinkTarget: NSObject {
        weak var coordinator: MarkerAnimationOverlayCoordinator?

        @objc func step() {
            MainActor.assumeIsolated {
                coordinator?.tick()
            }
        }
    }

    private func ensureDisplayLink() {
        guard displayLink == nil else { return }
        let target = DisplayLinkTarget()
        target.coordinator = self
        let link = CADisplayLink(target: target, selector: #selector(DisplayLinkTarget.step))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    private func stopDisplayLinkIfIdle() {
        guard active.isEmpty else { return }
        displayLink?.invalidate()
        displayLink = nil
    }

    private func tick() {
        let now = CACurrentMediaTime()
        var finished: [ActiveAnimation] = []

        for animation in active.values {
            let elapsed = now - animation.startTime
            let progress = min(CGFloat(elapsed / max(animation.entry.duration, 0.001)), 1.0)
            let eased = ease(progress, animation: animation.entry.animation)
            position(animation, easedProgress: eased)
            if progress >= 1.0 {
                finished.append(animation)
            }
        }

        // The store drops each one and ``show(_:)`` takes its view away.
        for animation in finished {
            animation.entry.onFinished()
        }
        stopDisplayLinkIfIdle()
    }

    private func position(_ animation: ActiveAnimation, easedProgress: CGFloat) {
        // Re-project every frame so the drop tracks a moving camera. When the
        // position is not projectable (e.g. rotated behind the globe), hide
        // the image but keep the clock running so the native marker is still
        // revealed at the end.
        guard projectionGate(), let target = project(animation.entry.state.position) else {
            animation.view.isHidden = true
            return
        }
        animation.view.isHidden = false

        let size = animation.entry.icon.size
        let anchor = animation.entry.icon.anchor
        // Top-left of the icon when it has landed on its anchor.
        let endX = target.x - anchor.x * size.width
        let endY = target.y - anchor.y * size.height
        // Start fully above the container's top edge.
        let startY = -size.height
        animation.view.frame = CGRect(
            x: endX,
            y: startY + (endY - startY) * easedProgress,
            width: size.width,
            height: size.height
        )
    }

    private func ease(_ t: CGFloat, animation: MarkerAnimation) -> CGFloat {
        switch animation {
        case .Drop:
            return t
        case .Bounce:
            return Self.bounceInterpolation(t)
        }
    }

    private static func bounce(_ t: CGFloat) -> CGFloat {
        8.0 * t * t
    }

    /// AOSP `android.view.animation.BounceInterpolator` — the exact easing the
    /// Android SDK uses for `MarkerAnimation.Bounce`.
    static func bounceInterpolation(_ input: CGFloat) -> CGFloat {
        let t = input * 1.1226
        if t < 0.3535 {
            return bounce(t)
        } else if t < 0.7408 {
            return bounce(t - 0.54719) + 0.7
        } else if t < 0.9644 {
            return bounce(t - 0.8526) + 0.9
        } else {
            return bounce(t - 1.0435) + 0.95
        }
    }
}
