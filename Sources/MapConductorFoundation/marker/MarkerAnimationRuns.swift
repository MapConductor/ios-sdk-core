import QuartzCore

/// Plays one renderer's marker animations on the screen-space overlay so that
/// starting a marker's animation while another of its animations runs leaves
/// the marker shown at the end.
///
/// Each start is a run, and the latest run of a marker owns its visibility:
///
/// - Start: the run becomes the marker's latest, `hide` runs, and the entry
///   starts on the host (which finishes the marker's previous entry first, see
///   ``MarkerAnimationStore``).
/// - Finish of the latest run: `show` runs, the state's animation is cleared,
///   then `ended`.
/// - Finish of a run a newer one replaced: only `ended`. Showing the marker
///   there would show it under the newer animation, and clearing the state's
///   animation would clear the newer one's.
///
/// Every run finishes once. `show` should reach the marker registered for the
/// id when it runs (the renderer's marker manager), not one captured at start:
/// the controller may have replaced it, or removed the marker.
@_spi(MapConductorDriver)
@MainActor
public final class MarkerAnimationRuns {
    private var latest: [String: Int] = [:]
    private var counter = 0

    public init() {}

    /// Whether an animation of the marker `id` is running.
    public func isRunning(_ id: String) -> Bool { latest[id] != nil }

    public func play(
        on host: any MarkerAnimationOverlayHost,
        state: MarkerState,
        icon: BitmapIcon,
        animation: MarkerAnimation,
        duration: CFTimeInterval,
        hide: () -> Void,
        show: @escaping @MainActor () -> Void,
        ended: @escaping @MainActor () -> Void
    ) {
        counter += 1
        let run = counter
        let id = state.id
        latest[id] = run
        hide()
        var finished = false
        host.start(MarkerAnimationOverlayEntry(
            id: id,
            state: state,
            icon: icon,
            animation: animation,
            duration: duration,
            onFinished: { [weak self] in
                MainActor.assumeIsolated {
                    if finished { return }
                    finished = true
                    if let self, self.latest[id] == run {
                        self.latest[id] = nil
                        show()
                        state.animate(nil)
                    }
                    ended()
                }
            }
        ))
    }
}
