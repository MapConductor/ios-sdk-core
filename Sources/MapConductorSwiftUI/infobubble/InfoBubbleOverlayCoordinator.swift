import CoreGraphics
import SwiftUI
import UIKit
#if canImport(MapConductorFoundation)
    @_spi(MapConductorDriver) import MapConductorFoundation
#endif

public struct MarkerIconMetrics {
    public let size: CGSize
    public let anchor: CGPoint
    public let infoAnchor: CGPoint

    public init(size: CGSize, anchor: CGPoint, infoAnchor: CGPoint) {
        self.size = size
        self.anchor = anchor
        self.infoAnchor = infoAnchor
    }
}

@MainActor
public final class InfoBubbleOverlayCoordinator {
    public typealias Projection = (GeoPointProtocol) -> CGPoint?
    public typealias MarkerStateResolver = (_ markerId: String, _ bubbleMarker: MarkerState) -> MarkerState
    public typealias IconMetricsProvider = (_ markerState: MarkerState) -> MarkerIconMetrics

    private weak var container: UIView?
    private let project: Projection

    /// 同期投影が使えないと**分かっている**プロバイダでは吹き出しを出さない。
    /// 既定は常に true。``MapViewCoordinatorBase/screenProjectionGate(feature:)`` を渡す。
    private let projectionGate: () -> Bool
    private let resolveMarkerStateForIcon: MarkerStateResolver
    private let iconMetrics: IconMetricsProvider

    private var infoBubblesById: [String: InfoBubbleEntry] = [:]
    /// The bubbles as ``syncInfoBubbles(_:)`` last handed them: the add order,
    /// which breaks ties when they are stacked.
    private var infoBubblesInOrder: [InfoBubbleEntry] = []
    /// The ids back to front as the views were last stacked; nil when a view
    /// was added since and the stack must be set again.
    private var stackedIds: [String]?
    private var infoBubbleHosts: [String: UIHostingController<AnyView>] = [:]
    private var infoBubbleDirectViews: [String: UIView] = [:]

    /// 置いたばかりで、まだ出していない吹き出し。
    ///
    /// 新しいビューは container の左上（原点）に足され、位置は次のレイアウトで
    /// 決まる。UIHostingController の大きさも SwiftUI の最初のレイアウトが済むまで
    /// 正しくない。そのまま見せると、画面の端から本来の位置へ移ってくるように
    /// 見える。大きさが 2 回続けて同じになったとき（または遅らせた 2 回目の
    /// レイアウトが済んだとき）に初めて出す。
    private var pendingReveal: Set<String> = []
    private var lastSize: [String: CGSize] = [:]

    public init(
        container: UIView,
        project: @escaping Projection,
        projectionGate: @escaping () -> Bool = { true },
        resolveMarkerStateForIcon: @escaping MarkerStateResolver = { _, bubbleMarker in bubbleMarker },
        iconMetrics: @escaping IconMetricsProvider
    ) {
        self.container = container
        self.project = project
        self.projectionGate = projectionGate
        self.resolveMarkerStateForIcon = resolveMarkerStateForIcon
        self.iconMetrics = iconMetrics

        if let passthrough = container as? PassthroughContainerView {
            passthrough.onLayout = { [weak self] in
                guard let self else { return }
                Task { @MainActor in
                    self.updateAllLayouts()
                }
            }
        }
    }

    public func syncInfoBubbles(_ bubbles: [InfoBubble]) {
        syncInfoBubbles(bubbles.map(\.entry))
    }

    /// The bubbles to show now; any other goes. ``MapViewBinder`` calls it
    /// with each content's bubbles.
    @_spi(MapConductorDriver)
    public func syncInfoBubbles(_ entries: [InfoBubbleEntry]) {
        var newBubbles: [String: InfoBubbleEntry] = [:]
        var inOrder: [InfoBubbleEntry] = []
        for bubble in entries {
            if newBubbles[bubble.marker.id] == nil {
                inOrder.append(bubble)
            } else if let index = inOrder.firstIndex(where: { $0.marker.id == bubble.marker.id }) {
                inOrder[index] = bubble
            }
            newBubbles[bubble.marker.id] = bubble
        }
        infoBubblesById = newBubbles
        infoBubblesInOrder = inOrder
        syncInfoBubbleViews()
        restackBubbles()
        // Layout can be requested while the host view is still zero-sized (e.g. during makeUIView).
        // UIHostingController.sizeThatFits may return incorrect dimensions until SwiftUI completes its
        // first layout pass, which can take more than one runloop turn. Do two deferred passes to ensure
        // the bubble is positioned correctly after the view is fully laid out.
        DispatchQueue.main.async { [weak self] in
            self?.updateAllLayouts()
            DispatchQueue.main.async { [weak self] in
                self?.updateAllLayouts()
                self?.revealPlacedBubbles()
            }
        }
    }

    private func syncInfoBubbleViews() {
        guard let container else { return }
        for (id, bubble) in infoBubblesById {
            if let uiView = bubble.content as? UIView {
                // UIKit / React Native path: use the UIView directly
                if infoBubbleDirectViews[id] !== uiView {
                    infoBubbleDirectViews[id]?.removeFromSuperview()
                    infoBubbleDirectViews[id] = uiView
                }
                uiView.isUserInteractionEnabled = true
                if uiView.superview == nil {
                    hideUntilPlaced(uiView, id: id)
                    container.addSubview(uiView)
                    stackedIds = nil
                }
            } else if let anyView = bubble.content as? AnyView {
                // SwiftUI path: host via UIHostingController
                let host = infoBubbleHosts[id] ?? UIHostingController(rootView: anyView)
                host.rootView = anyView
                host.view.backgroundColor = .clear
                host.view.isUserInteractionEnabled = true
                if host.view.superview == nil {
                    hideUntilPlaced(host.view, id: id)
                    container.addSubview(host.view)
                    stackedIds = nil
                }
                infoBubbleHosts[id] = host
            }
        }

        let activeIds = Set(infoBubblesById.keys)
        for id in Set(infoBubbleHosts.keys).subtracting(activeIds) {
            removeInfoBubbleView(for: id)
        }
        for id in Set(infoBubbleDirectViews.keys).subtracting(activeIds) {
            removeInfoBubbleView(for: id)
        }
    }

    private func hideUntilPlaced(_ view: UIView, id: String) {
        view.isHidden = true
        pendingReveal.insert(id)
        lastSize[id] = nil
    }

    /// 位置が決まった吹き出しを出す。大きさが 0 のもの（まだ一度も置けていない
    /// もの。投影できない間など）は待たせたままにする。
    private func revealPlacedBubbles() {
        for id in pendingReveal {
            guard let view = infoBubbleHosts[id]?.view ?? infoBubbleDirectViews[id],
                  view.bounds.width > 0 || view.bounds.height > 0 else { continue }
            view.isHidden = false
            pendingReveal.remove(id)
        }
    }

    public func removeInfoBubbleView(for id: String) {
        pendingReveal.remove(id)
        lastSize[id] = nil
        if let host = infoBubbleHosts.removeValue(forKey: id) {
            host.view.removeFromSuperview()
        }
        if let view = infoBubbleDirectViews.removeValue(forKey: id) {
            view.removeFromSuperview()
        }
    }

    public func updateAllLayouts() {
        guard let container, !container.bounds.isEmpty else { return }
        for id in infoBubblesById.keys {
            placeInfoBubble(for: id)
        }
        // The camera turned or the markers moved: the bubbles' stacking may
        // have changed with them.
        restackBubbles()
    }

    public func updateInfoBubblePosition(for id: String) {
        guard let container, !container.bounds.isEmpty else { return }
        placeInfoBubble(for: id)
        // The marker moved or changed its zIndex.
        restackBubbles()
    }

    public func updateInfoBubblePosition(for id: String, screenPoint: CGPoint) {
        guard let container, !container.bounds.isEmpty else { return }
        guard let bubble = infoBubblesById[id] else { return }
        updateInfoBubblePosition(for: id, bubble: bubble, host: infoBubbleHosts[id], screenPoint: screenPoint)
        restackBubbles()
    }

    private func placeInfoBubble(for id: String) {
        guard let bubble = infoBubblesById[id],
              projectionGate(),
              let screenPoint = project(bubble.marker.position) else { return }
        updateInfoBubblePosition(for: id, bubble: bubble, host: infoBubbleHosts[id], screenPoint: screenPoint)
    }

    /// Stacks the bubble views as their markers are
    /// (``sortInfoBubblesForStacking(_:frame:)``, with the camera's frame from
    /// the container), ties in the add order. Bringing each to the front in
    /// that order keeps them all above whatever else the container holds (the
    /// marker animation layer). Does nothing while the order is unchanged.
    private func restackBubbles() {
        guard let container else { return }
        let frame = (container as? PassthroughContainerView)?.drawOrderFrame?() ?? .northUp
        let ids = sortInfoBubblesForStacking(infoBubblesInOrder, frame: frame).map(\.marker.id)
        guard ids != stackedIds else { return }
        for id in ids {
            guard let view = infoBubbleHosts[id]?.view ?? infoBubbleDirectViews[id],
                  view.superview === container else { continue }
            container.bringSubviewToFront(view)
        }
        stackedIds = ids
    }

    private func updateInfoBubblePosition(
        for id: String,
        bubble: InfoBubbleEntry,
        host: UIHostingController<AnyView>?,
        screenPoint: CGPoint
    ) {
        let bubbleView: UIView
        let targetSize: CGSize
        if let host {
            targetSize = host.sizeThatFits(in: CGSize(width: 260, height: 1000))
            UIView.performWithoutAnimation { host.view.bounds = CGRect(origin: .zero, size: targetSize) }
            bubbleView = host.view
        } else if let directView = infoBubbleDirectViews[id] {
            directView.layoutIfNeeded()
            targetSize = directView.systemLayoutSizeFitting(
                CGSize(width: 260, height: UIView.layoutFittingCompressedSize.height)
            )
            UIView.performWithoutAnimation { directView.bounds = CGRect(origin: .zero, size: targetSize) }
            bubbleView = directView
        } else {
            return
        }

        let origin: CGPoint
        if bubble.useIconMetrics {
            let markerStateForIcon = resolveMarkerStateForIcon(id, bubble.marker)
            let metrics = iconMetrics(markerStateForIcon)
            origin = infoBubbleOffset(
                position: screenPoint,
                iconSize: metrics.size,
                iconAnchor: metrics.anchor,
                infoAnchor: metrics.infoAnchor,
                tailOffset: bubble.tailOffset,
                bubbleSize: targetSize
            )
        } else {
            // No icon: tail points directly at the GeoPoint screen coordinate.
            origin = infoBubbleOffset(
                position: screenPoint,
                iconSize: .zero,
                iconAnchor: CGPoint(x: 0.5, y: 0.5),
                infoAnchor: CGPoint(x: 0.5, y: 0.5),
                tailOffset: bubble.tailOffset,
                bubbleSize: targetSize
            )
        }

        // 呼ばれた場所がアニメーションの中でも、吹き出しは動かさずに置く。
        // 置き直しが補間されると、前の位置（足した直後なら原点）から滑ってくる。
        UIView.performWithoutAnimation {
            bubbleView.frame = CGRect(
                origin: alignToPixel(origin, scale: UIScreen.main.scale),
                size: targetSize
            )
        }

        if pendingReveal.contains(id), targetSize.width > 0 || targetSize.height > 0 {
            if lastSize[id] == targetSize {
                bubbleView.isHidden = false
                pendingReveal.remove(id)
            }
            lastSize[id] = targetSize
        }
    }

    private func alignToPixel(_ point: CGPoint, scale: CGFloat) -> CGPoint {
        guard scale > 0 else { return point }
        return CGPoint(
            x: (point.x * scale).rounded() / scale,
            y: (point.y * scale).rounded() / scale
        )
    }

    public func unbind() {
        if let passthrough = container as? PassthroughContainerView {
            passthrough.onLayout = nil
        }
        infoBubbleHosts.values.forEach { $0.view.removeFromSuperview() }
        infoBubbleHosts.removeAll()
        infoBubbleDirectViews.values.forEach { $0.removeFromSuperview() }
        infoBubbleDirectViews.removeAll()
        infoBubblesById.removeAll()
        infoBubblesInOrder.removeAll()
        stackedIds = nil
        pendingReveal.removeAll()
        lastSize.removeAll()
    }
}

@_spi(MapConductorDriver)
extension InfoBubbleOverlayCoordinator: InfoBubbleHost {}
