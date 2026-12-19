import SwiftUI
import UIKit
#if canImport(MapConductorFoundation)
    @_spi(MapConductorDriver) import MapConductorFoundation
#endif

// MARK: - MapViewBase

/// Shared SwiftUI host for the provider map views. It layers, in the same
/// order on every provider:
///
/// 1. the provider's native map view (`mapContent`)
/// 2. the view-based overlays declared through the content DSL (`content.views`)
/// 3. the map attribution overlay
/// 4. optional provider-specific top layers (`topContent`)
public struct MapViewBase<MapContent: View, TopContent: View>: View {
    private let attributionRules: [AttributionRule]
    private let camera: MapCameraPositionProtocol
    private let content: MapViewContent
    private let mapContent: () -> MapContent
    private let topContent: () -> TopContent
    @StateObject private var addProgress = AddProgressHost()

    public init(
        attributionRules: [AttributionRule],
        camera: MapCameraPositionProtocol,
        content: MapViewContent,
        @ViewBuilder mapContent: @escaping () -> MapContent,
        @ViewBuilder topContent: @escaping () -> TopContent
    ) {
        self.attributionRules = attributionRules
        self.camera = camera
        self.content = content
        self.mapContent = mapContent
        self.topContent = topContent
    }

    public var body: some View {
        // Before the map below is handed the content, so that the collections
        // know their lists ahead of the first arrival.
        let _ = addProgress.sync(content.addProgressRequests)
        ZStack {
            mapContent()
            ForEach(0..<content.views.count, id: \.self) { index in
                content.views[index]
            }
            MapAttributionOverlay(
                designRules: attributionRules,
                rasterLayers: content.rasterLayers,
                camera: camera
            )
            topContent()
        }
    }
}

public extension MapViewBase where TopContent == EmptyView {
    init(
        attributionRules: [AttributionRule],
        camera: MapCameraPositionProtocol,
        content: MapViewContent,
        @ViewBuilder mapContent: @escaping () -> MapContent
    ) {
        self.init(
            attributionRules: attributionRules,
            camera: camera,
            content: content,
            mapContent: mapContent,
            topContent: { EmptyView() }
        )
    }
}
