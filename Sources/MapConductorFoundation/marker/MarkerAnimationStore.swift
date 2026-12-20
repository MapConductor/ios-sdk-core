import Foundation

/// The marker animations running on one map, as the marker renderers start
/// them. android-sdk-core's `MapViewScope.markerAnimationFlow` and
/// js-sdk-core's `MarkerAnimationStore` (MapConductor/parity manifest).
///
/// The renderers are handed this as their ``MarkerAnimationOverlayHost``
/// (``MapViewBinder`` does it); `MarkerAnimationOverlayCoordinator` (MapConductorSwiftUI) shows
/// what it holds.
///
/// An animation leaves when its `onFinished` is called, by whoever shows it.
/// A new animation for a marker that is still animating finishes the old one
/// first, so its side effects (showing the native marker again) still happen.
@MainActor
public final class MarkerAnimationStore: MarkerAnimationOverlayHost {
    /// The running animations, in the order they started.
    public private(set) var entries: [MarkerAnimationOverlayEntry] = []
    private var serial = 0
    private var observers: [Int: ([MarkerAnimationOverlayEntry]) -> Void] = [:]
    private var nextObserver = 0

    public init() {}

    public func start(_ entry: MarkerAnimationOverlayEntry) {
        if let old = entries.first(where: { $0.id == entry.id }) {
            old.onFinished()
        }
        serial += 1
        let mine = serial
        let finished = entry.onFinished
        var running = MarkerAnimationOverlayEntry(
            id: entry.id,
            state: entry.state,
            icon: entry.icon,
            animation: entry.animation,
            duration: entry.duration,
            onFinished: { [weak self] in
                self?.remove(entry.id, serial: mine)
                finished()
            }
        )
        running.serial = mine
        entries.append(running)
        notify()
    }

    /// Finishes every running animation now (calling its `onFinished`).
    public func finishAll() {
        for entry in entries { entry.onFinished() }
    }

    /// Calls `handler` with the running animations now and whenever they
    /// change, until the returned token is passed to ``removeObserver(_:)``.
    @discardableResult
    public func observe(_ handler: @escaping ([MarkerAnimationOverlayEntry]) -> Void) -> Int {
        nextObserver += 1
        observers[nextObserver] = handler
        handler(entries)
        return nextObserver
    }

    public func removeObserver(_ token: Int) {
        observers[token] = nil
    }

    private func remove(_ id: String, serial: Int) {
        guard let index = entries.firstIndex(where: { $0.id == id && $0.serial == serial }) else { return }
        entries.remove(at: index)
        notify()
    }

    private func notify() {
        let list = entries
        for handler in observers.values { handler(list) }
    }
}
