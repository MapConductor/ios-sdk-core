import Foundation

/// The overlays one bulk overlay (``Markers``, ``Circles``, ...) has put on a
/// map, kept in step with the list it is given.
///
/// An id keeps the state object that first brought it. A later list may carry
/// a new object with that id; its values are copied into the first one
/// (`sync`) and the first one stays on the map. So the map keeps drawing the
/// object it was given, and what the app later changes on the newer object
/// does not reach the map — its values do, at the next list. android-sdk-core,
/// js-sdk-core and flatter-sdk-core behave the same; the shared cases are
/// MapConductor/parity `vectors/owned-overlays.json`.
///
/// The copy is not reported to the collector state by state
/// (``StateMutationSignal/silently(_:)``): the caller hands the resulting list
/// over in one go, and the renderer compares each state with what it drew. A
/// copy of hundreds of thousands of states would otherwise queue as many
/// single updates.
///
/// Only the ids this set added are its own: several bulk overlays and single
/// overlays can share one collector.
@_spi(MapConductorDriver)
public final class OwnedOverlays<S: OverlayCollectableState> {
    /// What ``set(_:)`` did.
    public struct Change {
        /// The list as it goes to the map: each state replaced by the object that owns its id.
        public let states: [S]
        /// The states whose id was not owned before, in list order.
        public let added: [S]
        /// The owned ids the list no longer has.
        public let removedIds: [String]
        /// Whether a value was copied into an owned object by this call, which
        /// the map has to be handed again to see.
        public let copied: Bool
        /// Whether ``states`` holds other objects than the list given: some
        /// were replaced by the objects that own their ids.
        public let replaced: Bool
    }

    private let sync: (_ target: S, _ source: S) -> Void
    private var owned: [String: S] = [:]
    /// The list ``set(_:)`` was last given and what it made of it. SwiftUI
    /// rebuilds the content on every camera frame and hands back the same
    /// objects in a new array, so the same objects in the same order are
    /// recognised without walking them through the dictionaries.
    private var last: (input: [S], change: Change)?

    public init(sync: @escaping (_ target: S, _ source: S) -> Void) {
        self.sync = sync
    }

    /// Every id owned now.
    public var ids: Set<String> { Set(owned.keys) }

    public var count: Int { owned.count }

    /// Makes the owned set `states`.
    public func set(_ states: [S]) -> Change {
        if let last, Self.sameObjects(last.input, states) {
            return Change(states: last.change.states, added: [], removedIds: [], copied: false, replaced: last.change.replaced)
        }
        let previous = owned
        var next: [String: S] = [:]
        next.reserveCapacity(states.count)
        var added: [S] = []
        var out: [S]?
        var copied = false
        for (index, state) in states.enumerated() {
            if let stable = next[state.id] ?? previous[state.id] {
                next[state.id] = stable
                if stable !== state {
                    stable.mutations.silently { sync(stable, state) }
                    copied = true
                    // Copied only from the first object that differs.
                    if out == nil { out = Array(states[0..<index]) }
                    out!.append(stable)
                    continue
                }
            } else {
                next[state.id] = state
                added.append(state)
            }
            out?.append(next[state.id]!)
        }
        let removedIds = previous.keys.filter { next[$0] == nil }
        owned = next
        let change = Change(states: out ?? states, added: added, removedIds: removedIds, copied: copied, replaced: out != nil)
        last = (states, change)
        return change
    }

    /// Lets go of every id; returns them, for the caller to take off the map. Nothing else is touched.
    public func clear() -> Set<String> {
        let ids = Set(owned.keys)
        owned = [:]
        last = nil
        return ids
    }

    /// The same instances in the same order. `S` is a class, so each element
    /// is one reference and the two buffers compare as bytes (as
    /// ``OverlayCollector`` does).
    private static func sameObjects(_ a: [S], _ b: [S]) -> Bool {
        guard a.count == b.count else { return false }
        if a.isEmpty { return true }
        return a.withUnsafeBytes { x in
            b.withUnsafeBytes { y in memcmp(x.baseAddress!, y.baseAddress!, x.count) == 0 }
        }
    }
}
