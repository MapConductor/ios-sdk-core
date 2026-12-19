import Combine
import Foundation
import SwiftUI
import UIKit
#if canImport(MapConductorFoundation)
    @_spi(MapConductorDriver) import MapConductorFoundation
#endif

public struct MapAttributionOverlay: View {
    private let designRules: [AttributionRule]
    private let rasterLayers: [RasterLayer]
    private let camera: MapCameraPositionProtocol
    /// Redraws this overlay when a raster layer's state changes in place.
    ///
    /// The layers are handed over as values when the map's content is built,
    /// but a layer state is often changed later without a rebuild -- a
    /// GeoPackage or PMTiles layer gets its source and credit once its file is
    /// open, a vector tile layer once its style is parsed. Read only at build
    /// time, those credits stayed off the map until something else redrew it.
    /// android-sdk reads the same states as snapshot state, so they are
    /// followed there already.
    @StateObject private var watcher = RasterLayerStateWatcher()

    public init(
        designRules: [AttributionRule],
        rasterLayers: [RasterLayer],
        camera: MapCameraPositionProtocol
    ) {
        self.designRules = designRules
        self.rasterLayers = rasterLayers
        self.camera = camera
    }

    private var attributions: [String] {
        resolveMapAttributions(designRules: designRules, rasterLayers: rasterLayers.map(\.state), camera: camera)
    }

    public var body: some View {
        let _ = watcher.watch(rasterLayers.map(\.state))
        let attributions = attributions
        if !attributions.isEmpty {
            VStack {
                Spacer()
                HStack {
                    Spacer(minLength: 8)
                    Text(Self.makeAttributedString(from: attributions.joined(separator: " | ")))
                        .font(.system(size: 10))
                        .multilineTextAlignment(.trailing)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.85))
                }
                .padding(.trailing, 4)
                // 下辺は地図にぴったり付ける。浮かせると「地図の外の帯」に見えてしまい、
                // どの地図に対する出典なのかが伝わりにくい。3 プラットフォームとも同じ。
            }
        }
    }

    private static func makeAttributedString(from html: String) -> AttributedString {
        guard let data = html.data(using: .utf8),
              let value = try? NSAttributedString(
                  data: data,
                  options: [
                      .documentType: NSAttributedString.DocumentType.html,
                      .characterEncoding: String.Encoding.utf8.rawValue
                  ],
                  documentAttributes: nil
              )
        else {
            return AttributedString(html)
        }
        return AttributedString(value)
    }
}

/// Tells the overlay when any of the raster layer states it shows changes.
private final class RasterLayerStateWatcher: ObservableObject {
    private var watched: [ObjectIdentifier] = []
    private var subscriptions: [AnyCancellable] = []

    func watch(_ states: [RasterLayerState]) {
        let next = states.map(ObjectIdentifier.init)
        guard next != watched else { return }
        watched = next
        subscriptions = states.map { state in
            // `objectWillChange` fires before the new value is stored: the
            // redraw is asked for once it is.
            state.objectWillChange.sink { [weak self] _ in
                DispatchQueue.main.async { self?.objectWillChange.send() }
            }
        }
    }
}

/// The attributions for `rasterLayers` as the map content lists them.
@available(*, deprecated, message: "Pass the layers' states: rasterLayers.map(\\.state)")
public func resolveMapAttributions(
    designRules: [AttributionRule],
    rasterLayers: [RasterLayer],
    camera: MapCameraPositionProtocol
) -> [String] {
    resolveMapAttributions(designRules: designRules, rasterLayers: rasterLayers.map(\.state), camera: camera)
}
