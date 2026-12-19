import Foundation
import XCTest

@_spi(MapConductorDriver) @testable import MapConductorFoundation
@_spi(MapConductorDriver) @testable import MapConductorSwiftUI

/// Runs the shared behaviour vectors of MapConductor/parity against this SDK.
/// The same JSON is run by android-sdk-core, js-sdk-core and flatter-sdk-core;
/// a case that passes here and fails there (or the reverse) is a drift.
///
/// The vectors and the manifest live in the parity submodule of the umbrella
/// repository (ios-sdk/parity, next to this package). From a lone checkout
/// there are none and the test is skipped; `PARITY_DIR` points elsewhere.
///
/// Which cases run is the manifest's call, not this file's: a case whose unit
/// is `pending` for ios, or `"behaviour": "pending"`, is skipped and reported;
/// every other case must pass, and one without an adapter fails.
@MainActor
final class ParityVectorsTests: XCTestCase {
    private let platform = "ios"

    private var adapters: [String: ([String: Any]) -> Any] {
        [
            "resolveAttributionRules": { i in
                resolveAttributionRules(Self.rules(i["rules"]), camera: Self.camera(i["camera"]))
            },
            "AddProgressTracker": { i in Self.addProgress(i) },
            "OwnedOverlays": { i in Self.ownedOverlays(i) },
            "infoBubbleOffset": { i in
                let p = infoBubbleOffset(
                    position: Self.cgPoint(i["position"]),
                    iconSize: Self.cgSize(i["iconSize"]),
                    iconAnchor: Self.cgPoint(i["iconAnchor"]),
                    infoAnchor: Self.cgPoint(i["infoAnchor"]),
                    tailOffset: Self.cgPoint(i["tailOffset"]),
                    bubbleSize: Self.cgSize(i["bubbleSize"])
                )
                return ["x": Double(p.x), "y": Double(p.y)]
            },
            "resolveMapAttributions": { i in
                resolveMapAttributions(
                    designRules: Self.rules(i["designRules"]),
                    rasterLayers: Self.rasterLayers(i["rasterLayers"]).map(\.state),
                    camera: Self.camera(i["camera"])
                )
            },
        ]
    }

    func testVectors() throws {
        let packageRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let parity = ProcessInfo.processInfo.environment["PARITY_DIR"].map { URL(fileURLWithPath: $0) }
            ?? packageRoot.deletingLastPathComponent().appendingPathComponent("parity")
        let dir = parity.appendingPathComponent("vectors")
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: dir.path, isDirectory: &isDir), isDir.boolValue else {
            throw XCTSkip("no parity at \(parity.path)")
        }
        let pending = try Self.pendingUnits(parity.appendingPathComponent("manifest"), platform: platform)
        var skippedNames: [String] = []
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
                if let why = pending[fn] {
                    skipped += 1
                    skippedNames.append("\(name) (\(fn) \(why))")
                    continue
                }
                guard let run = adapters[fn] else {
                    failures.append("\(name): \(fn) is ok on \(platform) in the parity manifest, but this runner has no adapter for it")
                    continue
                }
                ran += 1
                let actual = run(c["input"] as! [String: Any])
                if !Self.same(actual, c["expected"]) { failures.append("\(name): expected \(c["expected"]!), got \(actual)") }
            }
        }
        print("parity vectors: \(ran) ran, \(skipped) pending, \(failures.count) failed")
        skippedNames.forEach { print("  skipped: \($0)") }
        XCTAssertTrue(failures.isEmpty, failures.joined(separator: "\n"))
        XCTAssertGreaterThan(ran, 0)
    }

    /// unit name -> why its cases are skipped on this platform (absent: they must pass).
    private static func pendingUnits(_ dir: URL, platform: String) throws -> [String: String] {
        var pending: [String: String] = [:]
        for file in try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)
            where file.pathExtension == "json" {
            let doc = try JSONSerialization.jsonObject(with: Data(contentsOf: file)) as! [String: Any]
            for unit in doc["units"] as! [[String: Any]] {
                guard let entry = unit[platform] as? [String: Any] else { continue }
                let name = unit["name"] as! String
                if entry["status"] as? String == "pending" {
                    pending[name] = "pending on \(platform): \(entry["note"] as? String ?? "")"
                } else if entry["behaviour"] as? String == "pending" {
                    pending[name] = "behaviour pending on \(platform): \(entry["behaviourNote"] as? String ?? "")"
                }
            }
        }
        return pending
    }

    /// JSON-shaped equality (numbers compared as doubles).
    private static func same(_ a: Any, _ b: Any?) -> Bool {
        guard let b else { return false }
        return NSDictionary(dictionary: ["v": a]).isEqual(to: ["v": b])
    }

    /// The `AddProgressTracker` timeline: a manual clock (ms in the vectors), the same delays as android.
    private static func addProgress(_ input: [String: Any]) -> [String] {
        var calls: [String] = []
        let clock = ManualClock()
        let tracker = AddProgressTracker(scheduler: clock.scheduler, settleDelay: 0.4, drawStartDelay: 0.2)
        let callbacks = AddProgressCallbacks(
            onAddStart: { calls.append("start \($0)") },
            onAddProgress: { calls.append("progress \($0)/\($1)") },
            onAddEnd: { calls.append("end \($0)") }
        )
        var objects: [String: CircleState] = [:]
        func object(_ s: [String: Any]) -> CircleState {
            let ref = s["ref"] as! String
            if let o = objects[ref] { return o }
            let o = CircleState(center: GeoPoint(latitude: 0, longitude: 0), radiusMeters: 1, id: s["id"] as! String)
            objects[ref] = o
            return o
        }
        // A collection hands its (possibly empty) list over on its first render;
        // that is where the tracker gets its callbacks (android's has them from creation).
        tracker.sync(AddProgressRequest(kind: "circles", states: [CircleState](), callbacks: callbacks, fileID: "parity", line: 1, column: 1))
        for step in input["steps"] as! [[String: Any]] {
            if let set = step["set"] as? [[String: Any]] {
                let states = set.map(object)
                tracker.sync(AddProgressRequest(kind: "circles", states: states, callbacks: callbacks, fileID: "parity", line: 1, column: 1))
            } else if let arrived = step["arrived"] as? [String] {
                tracker.arrived(arrived.map { objects[$0]! })
            } else if let drawing = step["drawing"] as? Bool {
                tracker.drawingChanged(drawing)
            } else if let ms = step["advance"] as? NSNumber {
                clock.advance(ms.doubleValue / 1000)
            }
        }
        return calls
    }

    /// The vector's lists through OwnedOverlays into a map standing for the
    /// map's collector, with `others` there from other overlays. A state's
    /// `value` is a circle's radius, which syncCircleState copies.
    private static func ownedOverlays(_ input: [String: Any]) -> [[String: Any]] {
        var objects: [String: CircleState] = [:]
        var refs: [ObjectIdentifier: String] = [:]
        func object(_ s: [String: Any]) -> CircleState {
            let ref = s["ref"] as! String
            if let o = objects[ref] { return o }
            let o = CircleState(
                center: GeoPoint(latitude: 0, longitude: 0),
                radiusMeters: (s["value"] as! NSNumber).doubleValue,
                id: s["id"] as! String
            )
            objects[ref] = o
            refs[ObjectIdentifier(o)] = ref
            return o
        }
        var held: [String: CircleState] = [:]
        for s in input["others"] as? [[String: Any]] ?? [] {
            let o = object(s)
            held[o.id] = o
        }
        let owned = OwnedOverlays<CircleState>(sync: { syncCircleState(target: $0, source: $1) })
        return (input["steps"] as! [[String: Any]]).map { step in
            var added: [CircleState] = []
            var removedIds: [String] = []
            if step["clear"] != nil {
                removedIds = Array(owned.clear())
            } else {
                let change = owned.set((step["set"] as! [[String: Any]]).map(object))
                added = change.added
                removedIds = change.removedIds
            }
            for id in removedIds { held[id] = nil }
            for s in added { held[s.id] = s }
            var holds: [String: Any] = [:]
            for (id, s) in held {
                holds[id] = ["ref": refs[ObjectIdentifier(s)]!, "value": s.radiusMeters]
            }
            return [
                "added": added.map { refs[ObjectIdentifier($0)]! },
                "removedIds": removedIds.sorted(),
                "holds": holds,
            ]
        }
    }

    private static func cgPoint(_ v: Any?) -> CGPoint {
        let m = v as! [String: Any]
        return CGPoint(x: (m["x"] as! NSNumber).doubleValue, y: (m["y"] as! NSNumber).doubleValue)
    }

    private static func cgSize(_ v: Any?) -> CGSize {
        let m = v as! [String: Any]
        return CGSize(width: (m["width"] as! NSNumber).doubleValue, height: (m["height"] as! NSNumber).doubleValue)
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
