import SwiftUI
import UIKit
#if canImport(MapConductorFoundation)
    import MapConductorFoundation
#endif

/**
 Keeps a ``MapViewStyle`` applied from inside a pure-SwiftUI map.

 Most providers wrap a `UIView`, so their representable's `updateUIView`
 is already the hook that runs on every evaluation of the app's `body`.
 ArcGIS and the template draw with SwiftUI views instead and have no such
 hook — and `body` itself is the wrong place, because reading a style
 there and installing it would be a side effect in a view's description
 of itself.

 So they mount this: an empty view whose only job is to have an
 `updateUIView`. Zero-sized and hidden, it draws nothing and lays nothing
 out.
 */
public struct MapViewStyleApplier: UIViewRepresentable {
    private let host: MapViewStyleHost
    private let style: MapViewStyle?
    private let onDiagnostics: (([String]) -> Void)?

    public init(
        host: MapViewStyleHost,
        style: MapViewStyle?,
        onDiagnostics: (([String]) -> Void)? = nil
    ) {
        self.host = host
        self.style = style
        self.onDiagnostics = onDiagnostics
    }

    public func makeUIView(context _: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isHidden = true
        view.isUserInteractionEnabled = false
        return view
    }

    public func updateUIView(_: UIView, context _: Context) {
        host.apply(style, onDiagnostics: onDiagnostics)
    }
}
