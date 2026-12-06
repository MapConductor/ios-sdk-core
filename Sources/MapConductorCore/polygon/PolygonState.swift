import Combine
import UIKit

public struct PolygonFingerPrint: Equatable, Hashable {
    public let id: Int
    public let strokeColor: Int
    public let strokeWidth: Int
    public let fillColor: Int
    public let geodesic: Int
    public let zIndex: Int
    public let points: Int
    public let holes: Int
    public let extra: Int
}

public struct PolygonEvent {
    public let state: PolygonState
    public let clicked: GeoPointProtocol

    public init(state: PolygonState, clicked: GeoPointProtocol) {
        self.state = state
        // 生成時に wrap して [-180,180] / [-90,90] に正規化する（日付変更線対策）。
        // 正規化をここ（イベント型＝出口）に一元化することで、どの配送経路でも wrap 漏れが起きない。
        self.clicked = clicked.wrap()
    }
}

public typealias OnPolygonEventHandler = (PolygonEvent) -> Void

/// The type of ``PolygonState/onAdded``: called with the state that reached the map.
public typealias OnPolygonAddedHandler = (PolygonState) -> Void

public final class PolygonState: ObservableObject, Identifiable, Equatable, Hashable {
    public let id: String

    /// Writes to the fields below are announced here rather than discovered by
    /// subscribing to each state. See ``StateMutationSignal``.
    public let mutations = StateMutationSignal()

    @Published public var strokeColor: UIColor { didSet { mutations.notifyMutated() } }
    @Published public var strokeWidth: Double { didSet { mutations.notifyMutated() } }
    @Published public var fillColor: UIColor { didSet { mutations.notifyMutated() } }
    @Published public var geodesic: Bool { didSet { mutations.notifyMutated() } }
    @Published public var zIndex: Int { didSet { mutations.notifyMutated() } }
    @Published public var points: [GeoPointProtocol] { didSet { mutations.notifyMutated() } }
    @Published public var holes: [[GeoPointProtocol]] { didSet { mutations.notifyMutated() } }
    @Published public var extra: Any? { didSet { mutations.notifyMutated() } }
    @Published public var onClick: OnPolygonEventHandler? { didSet { mutations.notifyMutated() } }
    /// Called with this state each time the polygon goes from not being on the
    /// map to being on it.
    ///
    /// - Drawn natively: after the provider has created its native polygon.
    /// - Drawn into tiles: after the tile layer's URL template has been handed
    ///   to the map. The tile images may still be loading; this does not wait
    ///   for pixels.
    ///
    /// Not called for in-place changes or for a move between native drawing and tiles, on `clear`, or when the map goes
    /// away. Called again when the polygon is removed and later added again.
    /// Always on the main actor.
    ///
    /// Like `onClick` it is not part of the id, the fingerprint, `==` or the
    /// hash, and replacing it does not redraw anything.
    public var onAdded: OnPolygonAddedHandler?

    /// android-sdk の `Polygon(state)` コンポーザブルは `LaunchedEffect(state)` の中で
    /// `unionHolesInPlace()` を呼ぶため、穴のユニオンは「1 つの state インスタンスにつき 1 回」
    /// しか走らない。iOS では `Polygon` 値が SwiftUI の body 評価ごとに作り直されるので、
    /// 同じ「1 回だけ」を再現するためのフラグ。これが無いと再描画のたびに
    /// O(n²) の平面アレンジメントを回してしまう。
    var holesUnionApplied = false

    /// 引数順は android-sdk の `PolygonState`
    /// （points, holes, id, strokeColor, strokeWidth, fillColor, geodesic, zIndex, extra, onClick）
    /// に合わせてある。Swift は宣言順に引数を並べる必要があるため、順序自体が API の一部になる。
    public init(
        points: [GeoPointProtocol],
        holes: [[GeoPointProtocol]] = [],
        id: String? = nil,
        strokeColor: UIColor = .black,
        strokeWidth: Double = 1.0,
        fillColor: UIColor = .clear,
        geodesic: Bool = false,
        zIndex: Int = 0,
        extra: Any? = nil,
        onClick: OnPolygonEventHandler? = nil,
        onAdded: OnPolygonAddedHandler? = nil
    ) {
        let resolvedId = id ?? PolygonState.makePolygonId(
            points: points,
            holes: holes,
            strokeColor: strokeColor,
            strokeWidth: strokeWidth,
            fillColor: fillColor,
            geodesic: geodesic,
            extra: extra
        )
        self.id = resolvedId
        self.strokeColor = strokeColor
        self.strokeWidth = strokeWidth
        self.fillColor = fillColor
        self.geodesic = geodesic
        self.zIndex = zIndex
        self.points = points
        self.holes = holes
        self.extra = extra
        self.onClick = onClick
        self.onAdded = onAdded
    }

    /// `id` is not carried over: it is recomputed from the copied contents
    /// unless one is passed. Keeping it made the renderer, which keys overlays
    /// by id, treat the copy as an update of the original, so a polygon added
    /// with `copy()` replaced the original instead of appearing next to it.
    /// Pass `id: state.id` to update the same overlay.
    public func copy(
        points: [GeoPointProtocol]? = nil,
        holes: [[GeoPointProtocol]]? = nil,
        id: String? = nil,
        strokeColor: UIColor? = nil,
        strokeWidth: Double? = nil,
        fillColor: UIColor? = nil,
        geodesic: Bool? = nil,
        zIndex: Int? = nil,
        extra: Any? = nil,
        onClick: OnPolygonEventHandler? = nil,
        onAdded: OnPolygonAddedHandler? = nil
    ) -> PolygonState {
        PolygonState(
            points: points ?? self.points,
            holes: holes ?? self.holes,
            id: id,
            strokeColor: strokeColor ?? self.strokeColor,
            strokeWidth: strokeWidth ?? self.strokeWidth,
            fillColor: fillColor ?? self.fillColor,
            geodesic: geodesic ?? self.geodesic,
            zIndex: zIndex ?? self.zIndex,
            extra: extra ?? self.extra,
            onClick: onClick ?? self.onClick,
            onAdded: onAdded ?? self.onAdded
        )
    }

    public func fingerPrint() -> PolygonFingerPrint {
        PolygonFingerPrint(
            id: javaHash(id),
            strokeColor: javaHash(strokeColor),
            strokeWidth: javaHash(strokeWidth),
            fillColor: javaHash(fillColor),
            geodesic: javaHash(geodesic),
            zIndex: zIndex,
            points: listHashCode(points),
            holes: nestedListHashCode(holes),
            extra: javaHash(extra)
        )
    }

    public func asFlow() -> AnyPublisher<PolygonFingerPrint, Never> {
        let combined = Publishers.CombineLatest4($strokeColor, $strokeWidth, $fillColor, $geodesic)
        let combined2 = Publishers.CombineLatest(combined, $zIndex)
        let combined3 = Publishers.CombineLatest(combined2, $points)
        let combined4 = Publishers.CombineLatest(combined3, $holes)
        return combined4
            .map { [id] combined, holes in
                let strokeColor = combined.0.0.0
                let strokeWidth = combined.0.0.1
                let fillColor = combined.0.0.2
                let geodesic = combined.0.0.3
                let zIndex = combined.0.1
                let points = combined.1
                return PolygonFingerPrint(
                    id: javaHash(id),
                    strokeColor: javaHash(strokeColor),
                    strokeWidth: javaHash(strokeWidth),
                    fillColor: javaHash(fillColor),
                    geodesic: javaHash(geodesic),
                    zIndex: zIndex,
                    points: listHashCode(points),
                    holes: nestedListHashCode(holes),
                    extra: 0
                )
            }
            .combineLatest($extra)
            .map { finger, extra in
                PolygonFingerPrint(
                    id: finger.id,
                    strokeColor: finger.strokeColor,
                    strokeWidth: finger.strokeWidth,
                    fillColor: finger.fillColor,
                    geodesic: finger.geodesic,
                    zIndex: finger.zIndex,
                    points: finger.points,
                    holes: finger.holes,
                    extra: javaHash(extra)
                )
            }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    public static func == (lhs: PolygonState, rhs: PolygonState) -> Bool {
        lhs.hashCode() == rhs.hashCode()
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(hashCode())
    }

    public func hashCode() -> Int {
        var result: Int32 = Int32(truncatingIfNeeded: javaHash(extra))
        result = result &* 31 &+ Int32(truncatingIfNeeded: javaHash(strokeColor))
        result = result &* 31 &+ Int32(truncatingIfNeeded: javaHash(strokeWidth))
        result = result &* 31 &+ Int32(truncatingIfNeeded: javaHash(fillColor))
        result = result &* 31 &+ Int32(truncatingIfNeeded: javaHash(geodesic))
        result = result &* 31 &+ Int32(truncatingIfNeeded: zIndex)
        result = result &* 31 &+ Int32(truncatingIfNeeded: listHashCode(points))
        result = result &* 31 &+ Int32(truncatingIfNeeded: nestedListHashCode(holes))
        return Int(result)
    }

    /// The id a polygon with these contents gets when none is given.
    /// ``RectangleState`` takes its own default id from here too.
    static func makePolygonId(
        points: [GeoPointProtocol],
        holes: [[GeoPointProtocol]],
        strokeColor: UIColor,
        strokeWidth: Double,
        fillColor: UIColor,
        geodesic: Bool,
        extra: Any?
    ) -> String {
        let hashCodes = [
            listHashCode(points),
            nestedListHashCode(holes),
            javaHash(strokeColor),
            javaHash(strokeWidth),
            javaHash(fillColor),
            javaHash(geodesic),
            javaHash(extra)
        ]
        return polygonId(hashCodes: hashCodes)
    }
}

private func listHashCode(_ points: [GeoPointProtocol]) -> Int {
    var result: Int32 = 0
    for point in points {
        result = result &* 31 &+ Int32(truncatingIfNeeded: javaHash(point))
    }
    return Int(result)
}

private func nestedListHashCode(_ rings: [[GeoPointProtocol]]) -> Int {
    var result: Int32 = 0
    for ring in rings {
        result = result &* 31 &+ Int32(truncatingIfNeeded: listHashCode(ring))
    }
    return Int(result)
}

private func polygonId(hashCodes: [Int]) -> String {
    var result: Int32 = 0
    for hash in hashCodes {
        result = result &* 31 &+ Int32(truncatingIfNeeded: hash)
    }
    return String(result)
}

private func javaHash(_ value: Bool) -> Int {
    value ? 1231 : 1237
}

private func javaHash(_ value: Double) -> Int {
    let bits = value.bitPattern
    let combined = bits ^ (bits >> 32)
    return Int(Int32(truncatingIfNeeded: combined))
}

private func javaHash(_ value: String) -> Int {
    var result: Int32 = 0
    for unit in value.utf16 {
        result = result &* 31 &+ Int32(truncatingIfNeeded: unit)
    }
    return Int(result)
}

private func javaHash(_ value: Any?) -> Int {
    if value == nil { return 0 }

    if let value = value as? String {
        return javaHash(value)
    }

    if let value = value as? Bool {
        return javaHash(value)
    }

    if let value = value as? Double {
        return javaHash(value)
    }

    if let value = value as? Float {
        return javaHash(Double(value))
    }

    if let value = value as? Int {
        return Int(Int32(truncatingIfNeeded: value))
    }

    if let value = value as? Int64 {
        let combined = value ^ (value >> 32)
        return Int(Int32(truncatingIfNeeded: combined))
    }

    if let value = value as? UInt64 {
        let combined = value ^ (value >> 32)
        return Int(Int32(truncatingIfNeeded: combined))
    }

    if let value = value as? AnyHashable {
        return value.hashValue
    }

    if let value = value as? NSObject {
        return value.hash
    }

    return 0
}

private func javaHash(_ color: UIColor) -> Int {
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    if color.getRed(&r, green: &g, blue: &b, alpha: &a) {
        let ri = Int(r * 255.0)
        let gi = Int(g * 255.0)
        let bi = Int(b * 255.0)
        let ai = Int(a * 255.0)
        let argb = (ai << 24) | (ri << 16) | (gi << 8) | bi
        return Int(Int32(bitPattern: UInt32(argb)))
    }
    return color.hashValue
}

private func javaHash(_ point: GeoPointProtocol) -> Int {
    let latHash = Int64(point.latitude * 1e7)
    let lngHash = Int64(point.longitude * 1e7)
    let altHash = Int64((point.altitude ?? 0.0) * 1e7)

    var result: Int32 = Int32(truncatingIfNeeded: javaHash(latHash))
    result = result &* 31 &+ Int32(truncatingIfNeeded: javaHash(lngHash))
    result = result &* 31 &+ Int32(truncatingIfNeeded: javaHash(altHash))
    return Int(result)
}
