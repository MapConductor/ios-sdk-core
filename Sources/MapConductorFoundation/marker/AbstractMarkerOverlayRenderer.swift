import QuartzCore

/// The base of the providers' marker renderers, as android-sdk-core's and
/// js-sdk-core's `AbstractMarkerOverlayRenderer`: it plays a marker's Drop and
/// Bounce animations on the screen-space overlay, the same way on every map.
///
/// A provider says how its native marker is hidden and shown
/// (``setMarkerVisible(_:visible:)``) and draws markers in `onAdd` / `onChange`
/// / `onRemove`. The rest is here:
///
/// - The marker is hidden while its animation plays on the overlay, and
///   ``animateStartListener`` / ``animateEndListener`` are called once for
///   each start.
/// - The latest run of a marker owns its visibility: a run that a newer one
///   replaced only reports its end. Showing the marker there would show it
///   under the newer animation, and clearing the state's animation would clear
///   the newer one's.
/// - The marker is shown through the entity registered for its id when the
///   animation ends (``currentEntity``), not the one the animation started
///   with: the controller registers a new entity on every state change, and
///   the marker may be gone.
///
/// A provider whose map has no overlay host animates in ``onAnimate(entity:)``
/// itself after ``animateOnOverlay(entity:)`` returns `false`.
@_spi(MapConductorDriver)
@MainActor
open class AbstractMarkerOverlayRenderer<ActualMarker>: MarkerOverlayRendererProtocol {
    public var animateStartListener: OnMarkerEventHandler?
    public var animateEndListener: OnMarkerEventHandler?

    /// Set by the map's binder: the screen-space layer the animations play on.
    /// `nil` until the map view is bound, and again once it is unbound.
    public var animationOverlay: (any MarkerAnimationOverlayHost)?

    public var dropAnimateDuration: CFTimeInterval
    public var bounceAnimateDuration: CFTimeInterval

    /// The entity the controller holds for a marker id now, or `nil` once the
    /// marker is gone. Set by the controller that owns the marker manager
    /// (``AbstractMarkerController``, ``StrategyMarkerController``). Without
    /// it, the entity the animation started with is used.
    public var currentEntity: ((String) -> MarkerEntity<ActualMarker>?)?

    private let overlayRuns = MarkerAnimationRuns()

    public init(
        dropAnimateDuration: CFTimeInterval = Settings.Default.markerDropAnimateInterval,
        bounceAnimateDuration: CFTimeInterval = Settings.Default.markerBounceAnimateInterval
    ) {
        self.dropAnimateDuration = dropAnimateDuration
        self.bounceAnimateDuration = bounceAnimateDuration
    }

    open func onAdd(data _: [MarkerOverlayAddParams]) async -> [ActualMarker?] {
        fatalError("Override in subclass")
    }

    open func onChange(data _: [MarkerOverlayChangeParams<ActualMarker>]) async -> [ActualMarker?] {
        fatalError("Override in subclass")
    }

    open func onRemove(data _: [MarkerEntity<ActualMarker>]) async {
        fatalError("Override in subclass")
    }

    open func onPostProcess() async {}

    /// Plays the marker's animation on the overlay. Without an overlay the
    /// marker stays where it is and its animation is cleared; a provider that
    /// can animate without the overlay overrides this.
    open func onAnimate(entity: MarkerEntity<ActualMarker>) async {
        guard entity.state.getAnimation() != nil else { return }
        if animateOnOverlay(entity: entity) { return }
        setMarkerVisible(entity, visible: true)
        entity.state.animate(nil)
    }

    /// Hides or shows the native marker of `entity` while its animation plays
    /// on the overlay. Showing it also puts it where its state now is: the
    /// state may have moved while it was hidden.
    open func setMarkerVisible(_: MarkerEntity<ActualMarker>, visible _: Bool) {}

    /// Starts the marker's animation on the overlay, or returns `false` when
    /// there is no overlay or no animation.
    @discardableResult
    public func animateOnOverlay(entity: MarkerEntity<ActualMarker>) -> Bool {
        guard let host = animationOverlay, let animation = entity.state.getAnimation() else { return false }
        let id = entity.state.id
        overlayRuns.play(
            on: host,
            state: entity.state,
            icon: (entity.state.icon ?? DefaultMarkerIcon()).toBitmapIcon(),
            animation: animation,
            duration: animation == .Bounce ? bounceAnimateDuration : dropAnimateDuration,
            hide: {
                setMarkerVisible(entity, visible: false)
                animateStartListener?(entity.state)
            },
            show: { [weak self] in
                guard let self else { return }
                let shown = self.currentEntity.map { $0(id) } ?? entity
                if let shown { self.setMarkerVisible(shown, visible: true) }
            },
            ended: { [weak self] in self?.animateEndListener?(entity.state) }
        )
        return true
    }

    /// Whether an animation of the marker `id` is playing on the overlay.
    public func isAnimatingOnOverlay(_ id: String) -> Bool {
        overlayRuns.isRunning(id)
    }

    /// Releases what the renderer holds of the map view. The binder takes the
    /// overlay away and finishes the running animations itself
    /// (`MapViewBinder.unbindOverlays`).
    open func unbind() {}
}
