import Foundation
import XCTest

@testable import MapConductorCore

/// Runs the shared behaviour vectors of MapConductor/parity against this SDK.
/// The same JSON is run by android-sdk-core, js-sdk-core and flatter-sdk-core;
/// a case that passes here and fails there (or the reverse) is a drift.
///
/// The vectors live in the parity submodule of the umbrella repository
/// (ios-sdk/parity, next to this package). From a lone checkout there are none
/// and the test is skipped; `PARITY_VECTORS` points elsewhere.
final class ParityVectorsTests: XCTestCase {
    /// Functions the manifest still marks `pending` for ios. Remove a name when it lands.
    private let pending: Set<String> = []

    private var adapters: [String: ([String: Any]) -> Any] {
        [
            "resolveAttributionRules": { i in
                resolveAttributionRules(Self.rules(i["rules"]), camera: Self.camera(i["camera"]))
            },
            "resolveMapAttributions": { i in
                resolveMapAttributions(
                    designRules: Self.rules(i["designRules"]),
                    rasterLayers: Self.rasterLayers(i["rasterLayers"]),
                    camera: Self.camera(i["camera"])
                )
            },
        ]
    }

    func testVectors() throws {
        let packageRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let dir = ProcessInfo.processInfo.environment["PARITY_VECTORS"].map { URL(fileURLWithPath: $0) }
            ?? packageRoot.deletingLastPathComponent().appendingPathComponent("parity/vectors")
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: dir.path, isDirectory: &isDir), isDir.boolValue else {
            throw XCTSkip("no parity vectors at \(dir.path)")
        }
        let files = try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        var failures: [String] = []
        var ran = 0
        var skipped = 0
        for file in files {
            let doc = try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as! [String: Any]
            for c in doc["cases"] as! [[String: Any]] {
                let name = "\(file.lastPathComponent): \(c["id"] as! String)"
                let fn = c["fn"] as! String
                guard let run = adapters[fn] else {
                    if pending.contains(fn) { skipped += 1 } else {
                        failures.append("\(name): no adapter for \(fn) (add one, or list it as pending)")
                    }
                    continue
                }
                ran += 1
                let actual = run(c["input"] as! [String: Any]) as! [String]
                let expected = c["expected"] as! [String]
                if actual != expected { failures.append("\(name): expected \(expected), got \(actual)") }
            }
        }
        print("parity vectors: \(ran) ran, \(skipped) pending, \(failures.count) failed")
        XCTAssertTrue(failures.isEmpty, failures.joined(separator: "\n"))
        XCTAssertGreaterThan(ran, 0)
    }

    private static func point(_ v: Any?) -> GeoPoint {
        let m = v as! [String: Any]
        return GeoPoint(latitude: (m["latitude"] as! NSNumber).doubleValue, longitude: (m["longitude"] as! NSNumber).doubleValue)
    }

    private static func bounds(_ v: Any?) -> GeoRectBounds {
        let m = v as! [String: Any]
        return GeoRectBounds(southWest: point(m["southWest"]), northEast: point(m["northEast"]))
    }

    private static func int(_ v: Any?) -> Int? { (v as? NSNumber)?.intValue }

    private static func rules(_ v: Any?) -> [AttributionRule] {
        (v as! [[String: Any]]).map { r in
            AttributionRule(
                attribution: r["attribution"] as! String,
                minZoom: int(r["minZoom"]),
                maxZoom: int(r["maxZoom"]),
                bounds: r["bounds"].flatMap { $0 is NSNull ? nil : bounds($0) }
            )
        }
    }

    private static func camera(_ v: Any?) -> MapCameraPosition {
        let m = v as! [String: Any]
        let visible = m["visibleBounds"].flatMap { $0 is NSNull ? nil : VisibleRegion(bounds: bounds($0)) }
        return MapCameraPosition(
            position: point(m["position"]),
            zoom: (m["zoom"] as! NSNumber).doubleValue,
            visibleRegion: visible
        )
    }

    private static func rasterLayers(_ v: Any?) -> [RasterLayer] {
        (v as! [[String: Any]]).map { layer in
            let s = layer["source"] as! [String: Any]
            let source: RasterLayerSource
            switch s["type"] as! String {
            case "UrlTemplate":
                source = .urlTemplate(
                    template: s["template"] as! String,
                    minZoom: int(s["minZoom"]),
                    maxZoom: int(s["maxZoom"]),
                    attributionRules: rules(s["attributionRules"] ?? [Any]())
                )
            case "TileJson":
                source = .tileJson(url: s["url"] as! String)
            case let type:
                fatalError("unknown source type \(type)")
            }
            return RasterLayer(state: RasterLayerState(source: source, visible: layer["visible"] as! Bool))
        }
    }
}
