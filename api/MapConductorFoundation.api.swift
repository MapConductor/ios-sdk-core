import CTilePng
import Combine
import CoreGraphics
import CoreLocation
import CoreText
import Darwin
import Foundation
import Metal
import Network
import QuartzCore
import Swift
import UIKit
import _Concurrency
import _StringProcessing
import _SwiftConcurrencyShims
import os
public enum InternalMapConductorApi {
  public static let spiGroup: Swift::String
}
@_hasMissingDesignatedInitializers final public class LocalTileServer : @unchecked Swift::Sendable {
  final public var baseUrl: Swift::String {
    get
  }
  final public func register(routeId: Swift::String, provider: any MapConductorFoundation::TileProvider)
  final public func unregister(routeId: Swift::String)
  final public func registerDocument(id: Swift::String, contentType: Swift::String, body: Foundation::Data)
  final public func unregisterDocument(id: Swift::String)
  final public func documentUrl(id: Swift::String) -> Swift::String
  final public func registerFiles(routeId: Swift::String, directory: Foundation::URL, fallback: (@Sendable (_ relativePath: Swift::String) -> Foundation::Data?)? = nil)
  final public func unregisterFiles(routeId: Swift::String)
  final public func filesUrl(routeId: Swift::String) -> Swift::String
  final public var isListening: Swift::Bool {
    get
  }
  final public func setForceNoStoreCache(_ value: Swift::Bool)
  final public func urlTemplate(routeId: Swift::String, tileSize: Swift::Int) -> Swift::String
  final public func urlTemplate(routeId: Swift::String, tileSize: Swift::Int, cacheKey: Swift::String) -> Swift::String
  final public func renderLocalTile(url: Foundation::URL, isCancelled: @escaping @Sendable () -> Swift::Bool = { false }) -> Foundation::Data?
  @available(*, deprecated, message: "Use `urlTemplate(routeId:tileSize:cacheKey:)` instead.")
  final public func urlTemplate(routeId: Swift::String, version: Swift::Int64) -> Swift::String
  final public func stop()
  public static func startServer(forceNoStoreCache: Swift::Bool = false) -> MapConductorFoundation::LocalTileServer
  @objc deinit
}
public struct MapUISettings : Swift::Equatable {
  public var scrollGesture: Swift::Bool
  public var zoomGesture: Swift::Bool
  public var rotateGesture: Swift::Bool
  public var tiltGesture: Swift::Bool
  public init(scrollGesture: Swift::Bool = true, zoomGesture: Swift::Bool = true, rotateGesture: Swift::Bool = true, tiltGesture: Swift::Bool = true)
  public static let Default: MapConductorFoundation::MapUISettings
  public static let None: MapConductorFoundation::MapUISettings
  public static func == (a: MapConductorFoundation::MapUISettings, b: MapConductorFoundation::MapUISettings) -> Swift::Bool
}
public enum MapGesture : Swift::String, Swift::CaseIterable, Swift::Sendable {
  case scroll
  case zoom
  case rotate
  case tilt
  public var settingName: Swift::String {
    get
  }
  public init?(rawValue: Swift::String)
  public typealias AllCases = [MapConductorFoundation::MapGesture]
  public typealias RawValue = Swift::String
  nonisolated public static var allCases: [MapConductorFoundation::MapGesture] {
    get
  }
  public var rawValue: Swift::String {
    get
  }
}
public enum MapUISettingsDiagnostics {
  public static func warnIfRequested(_ requested: Swift::Bool, gesture: MapConductorFoundation::MapGesture, provider: Swift::String, reason: Swift::String)
  public static func resetWarnings()
}
public protocol TileProvider : AnyObject {
  func renderTile(request: MapConductorFoundation::TileRequest) -> Foundation::Data?
  func renderTile(request: MapConductorFoundation::TileRequest, isCancelled: () -> Swift::Bool) throws -> Foundation::Data?
  func prepareTile(request: MapConductorFoundation::TileRequest, isCancelled: () -> Swift::Bool)
}
extension MapConductorFoundation::TileProvider {
  public func renderTile(request: MapConductorFoundation::TileRequest, isCancelled: () -> Swift::Bool) throws -> Foundation::Data?
  public func prepareTile(request: MapConductorFoundation::TileRequest, isCancelled: () -> Swift::Bool)
}
public struct TileRequest : Swift::Hashable {
  public let x: Swift::Int
  public let y: Swift::Int
  public let z: Swift::Int
  public let pixelRatio: Swift::Int
  public let sourceZoomOffset: Swift::Int
  public init(x: Swift::Int, y: Swift::Int, z: Swift::Int, pixelRatio: Swift::Int = 1, sourceZoomOffset: Swift::Int = 0)
  public static func == (a: MapConductorFoundation::TileRequest, b: MapConductorFoundation::TileRequest) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public enum TileServerRegistry {
  public static func get() -> MapConductorFoundation::LocalTileServer
  public static func get(forceNoStoreCache: Swift::Bool) -> MapConductorFoundation::LocalTileServer
  public static func setForceNoStoreCache(_ value: Swift::Bool)
}
public enum TransparentTile {
  public static func png(size: Swift::Int) -> Foundation::Data?
}
public typealias Long = Swift::Int64
final public class CoroutineScope {
  public init()
  @objc deinit
}
open class CircleController<ActualCircle, Renderer> : MapConductorFoundation::OverlayControllerProtocol, MapConductorFoundation::SlottedOverlayController where ActualCircle == Renderer.ActualCircle, Renderer : MapConductorFoundation::CircleOverlayRendererProtocol {
  public typealias StateType = MapConductorFoundation::CircleState
  public typealias EntityType = MapConductorFoundation::CircleEntity<ActualCircle>
  public typealias EventType = MapConductorFoundation::CircleEvent
  final public let circleManager: MapConductorFoundation::CircleManager<ActualCircle>
  open var renderer: Renderer
  final public let zIndex: Swift::Int
  public var clickListener: ((MapConductorFoundation::CircleEvent) -> Swift::Void)?
  public init(circleManager: MapConductorFoundation::CircleManager<ActualCircle>, renderer: Renderer, clickListener: ((MapConductorFoundation::CircleEvent) -> Swift::Void)? = nil)
  public func dispatchClick(event: MapConductorFoundation::CircleEvent)
  open func add(data: [MapConductorFoundation::CircleState]) async
  open func update(state: MapConductorFoundation::CircleState) async
  open func clear() async
  open func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::CircleEntity<ActualCircle>?
  public func setCurrentCameraPosition(_ cameraPosition: MapConductorFoundation::MapCameraPosition?)
  open func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  open func destroy()
  public var kind: MapConductorFoundation::OverlayKind {
    get
  }
  public func hasId(_ id: Swift::String) -> Swift::Bool
  public func resolveTap(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::OverlayHit?
  @objc deinit
}
public protocol CircleEntityProtocol {
  associatedtype ActualCircle
  var circle: Self.ActualCircle? { get set }
  var state: MapConductorFoundation::CircleState { get }
  var fingerPrint: MapConductorFoundation::CircleFingerPrint { get }
}
final public class CircleEntity<ActualCircle> : MapConductorFoundation::CircleEntityProtocol {
  final public var circle: ActualCircle?
  final public let state: MapConductorFoundation::CircleState
  final public let fingerPrint: MapConductorFoundation::CircleFingerPrint
  public init(circle: ActualCircle?, state: MapConductorFoundation::CircleState)
  @objc deinit
}
public protocol CircleManagerProtocol {
  associatedtype ActualCircle
  func registerEntity(_ entity: MapConductorFoundation::CircleEntity<Self.ActualCircle>)
  func removeEntity(_ id: Swift::String) -> MapConductorFoundation::CircleEntity<Self.ActualCircle>?
  func getEntity(_ id: Swift::String) -> MapConductorFoundation::CircleEntity<Self.ActualCircle>?
  func hasEntity(_ id: Swift::String) -> Swift::Bool
  func allEntities() -> [MapConductorFoundation::CircleEntity<Self.ActualCircle>]
  func clear()
  func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::CircleEntity<Self.ActualCircle>?
}
final public class CircleManager<ActualCircle> : MapConductorFoundation::CircleManagerProtocol {
  public init()
  final public func registerEntity(_ entity: MapConductorFoundation::CircleEntity<ActualCircle>)
  final public func removeEntity(_ id: Swift::String) -> MapConductorFoundation::CircleEntity<ActualCircle>?
  final public func getEntity(_ id: Swift::String) -> MapConductorFoundation::CircleEntity<ActualCircle>?
  final public func hasEntity(_ id: Swift::String) -> Swift::Bool
  final public func allEntities() -> [MapConductorFoundation::CircleEntity<ActualCircle>]
  final public func clear()
  final public func destroy()
  final public var isDestroyed: Swift::Bool {
    get
  }
  final public func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::CircleEntity<ActualCircle>?
  final public func find(position: any MapConductorFoundation::GeoPointProtocol, cameraPosition: MapConductorFoundation::MapCameraPosition?) -> MapConductorFoundation::CircleEntity<ActualCircle>?
  @objc deinit
}
public protocol CircleOverlayRendererProtocol {
  associatedtype ActualCircle
  func onAdd(data: [MapConductorFoundation::CircleOverlayAddParams]) async -> [Self.ActualCircle?]
  func onChange(data: [MapConductorFoundation::CircleOverlayChangeParams<Self.ActualCircle>]) async -> [Self.ActualCircle?]
  func onRemove(data: [MapConductorFoundation::CircleEntity<Self.ActualCircle>]) async
  func onPostProcess() async
}
open class AbstractCircleOverlayRenderer<ActualCircle> : MapConductorFoundation::CircleOverlayRendererProtocol {
  public init()
  open func onPostProcess() async
  open func createCircle(state: MapConductorFoundation::CircleState) async -> ActualCircle?
  open func updateCircleProperties(circle: ActualCircle, current: MapConductorFoundation::CircleEntity<ActualCircle>, prev: MapConductorFoundation::CircleEntity<ActualCircle>) async -> ActualCircle?
  open func removeCircle(entity: MapConductorFoundation::CircleEntity<ActualCircle>) async
  public func onAdd(data: [MapConductorFoundation::CircleOverlayAddParams]) async -> [ActualCircle?]
  public func onChange(data: [MapConductorFoundation::CircleOverlayChangeParams<ActualCircle>]) async -> [ActualCircle?]
  public func onRemove(data: [MapConductorFoundation::CircleEntity<ActualCircle>]) async
  @objc deinit
}
public struct CircleOverlayAddParams {
  public let state: MapConductorFoundation::CircleState
  public init(state: MapConductorFoundation::CircleState)
}
public struct CircleOverlayChangeParams<ActualCircle> {
  public let current: MapConductorFoundation::CircleEntity<ActualCircle>
  public let prev: MapConductorFoundation::CircleEntity<ActualCircle>
  public init(current: MapConductorFoundation::CircleEntity<ActualCircle>, prev: MapConductorFoundation::CircleEntity<ActualCircle>)
}
public struct CircleFingerPrint : Swift::Equatable, Swift::Hashable {
  public let id: Swift::Int
  public let center: Swift::Int
  public let radiusMeters: Swift::Int
  public let clickable: Swift::Int
  public let geodesic: Swift::Int
  public let strokeColor: Swift::Int
  public let strokeWidth: Swift::Int
  public let fillColor: Swift::Int
  public let zIndex: Swift::Int
  public let extra: Swift::Int
  public static func == (a: MapConductorFoundation::CircleFingerPrint, b: MapConductorFoundation::CircleFingerPrint) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct CircleEvent {
  public let state: MapConductorFoundation::CircleState
  public let clicked: any MapConductorFoundation::GeoPointProtocol
  public init(state: MapConductorFoundation::CircleState, clicked: any MapConductorFoundation::GeoPointProtocol)
}
public typealias OnCircleEventHandler = (MapConductorFoundation::CircleEvent) -> Swift::Void
public typealias OnCircleAddedHandler = (MapConductorFoundation::CircleState) -> Swift::Void
final public class CircleState : Combine::ObservableObject, Swift::Identifiable, Swift::Equatable, Swift::Hashable {
  final public let id: Swift::String
  final public let mutations: MapConductorFoundation::StateMutationSignal
  @Combine::Published<any MapConductorFoundation::GeoPointProtocol> @_projectedValueProperty($center) final public var center: any MapConductorFoundation::GeoPointProtocol {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $center: Combine::Published<any MapConductorFoundation::GeoPointProtocol>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Double> @_projectedValueProperty($radiusMeters) final public var radiusMeters: Swift::Double {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $radiusMeters: Combine::Published<Swift::Double>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Bool> @_projectedValueProperty($geodesic) final public var geodesic: Swift::Bool {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $geodesic: Combine::Published<Swift::Bool>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Bool> @_projectedValueProperty($clickable) final public var clickable: Swift::Bool {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $clickable: Combine::Published<Swift::Bool>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<UIKit::UIColor> @_projectedValueProperty($strokeColor) final public var strokeColor: UIKit::UIColor {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $strokeColor: Combine::Published<UIKit::UIColor>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Double> @_projectedValueProperty($strokeWidth) final public var strokeWidth: Swift::Double {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $strokeWidth: Combine::Published<Swift::Double>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<UIKit::UIColor> @_projectedValueProperty($fillColor) final public var fillColor: UIKit::UIColor {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $fillColor: Combine::Published<UIKit::UIColor>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Any?> @_projectedValueProperty($extra) final public var extra: Any? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $extra: Combine::Published<Any?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Int?> @_projectedValueProperty($zIndex) final public var zIndex: Swift::Int? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $zIndex: Combine::Published<Swift::Int?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnCircleEventHandler?> @_projectedValueProperty($onClick) final public var onClick: MapConductorFoundation::OnCircleEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onClick: Combine::Published<MapConductorFoundation::OnCircleEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  final public var onAdded: MapConductorFoundation::OnCircleAddedHandler?
  public init(center: any MapConductorFoundation::GeoPointProtocol, radiusMeters: Swift::Double, geodesic: Swift::Bool = true, clickable: Swift::Bool = true, strokeColor: UIKit::UIColor = .red, strokeWidth: Swift::Double = 1.0, fillColor: UIKit::UIColor = UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.5), id: Swift::String? = nil, zIndex: Swift::Int? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnCircleEventHandler? = nil, onAdded: MapConductorFoundation::OnCircleAddedHandler? = nil)
  final public func copy(center: (any MapConductorFoundation::GeoPointProtocol)? = nil, radiusMeters: Swift::Double? = nil, geodesic: Swift::Bool? = nil, clickable: Swift::Bool? = nil, strokeColor: UIKit::UIColor? = nil, strokeWidth: Swift::Double? = nil, fillColor: UIKit::UIColor? = nil, id: Swift::String? = nil, zIndex: Swift::Int? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnCircleEventHandler? = nil, onAdded: MapConductorFoundation::OnCircleAddedHandler? = nil) -> MapConductorFoundation::CircleState
  final public func fingerPrint() -> MapConductorFoundation::CircleFingerPrint
  final public func asFlow() -> Combine::AnyPublisher<MapConductorFoundation::CircleFingerPrint, Swift::Never>
  public static func == (lhs: MapConductorFoundation::CircleState, rhs: MapConductorFoundation::CircleState) -> Swift::Bool
  final public func hash(into hasher: inout Swift::Hasher)
  final public func hashCode() -> Swift::Int
  public typealias ID = Swift::String
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
  @objc deinit
  final public var hashValue: Swift::Int {
    get
  }
}
public struct CircleTilingOptions : Swift::Equatable {
  public let enabled: Swift::Bool
  public let minCircleCount: Swift::Int
  public static let Default: MapConductorFoundation::CircleTilingOptions
  public static let Disabled: MapConductorFoundation::CircleTilingOptions
  public init(enabled: Swift::Bool = true, minCircleCount: Swift::Int = 2001)
  public func shouldUseTiles(circleCount: Swift::Int) -> Swift::Bool
  public static func == (a: MapConductorFoundation::CircleTilingOptions, b: MapConductorFoundation::CircleTilingOptions) -> Swift::Bool
}
public enum MapDriverConformance {
  public struct ViolationError : Swift::Error, Swift::CustomStringConvertible {
    public let description: Swift::String
    public init(_ description: Swift::String)
  }
  public static func checkZoomConverter(_ converter: MapConductorFoundation::WebMercatorZoomAltitudeConverter, latitudes: [Swift::Double] = [0.0, 35.0, 60.0, 85.0, -85.0], zooms: [Swift::Double] = [0.0, 1.0, 5.5, 10.0, 15.25, 22.0]) throws
  public static func checkOverlaySlots(_ controllers: [any MapConductorFoundation::AnyOverlayController], expected: Swift::Set<MapConductorFoundation::OverlayKind> = Set(OverlayKind.allCases)) throws
  public static func checkCascadeOrder(_ order: [MapConductorFoundation::OverlayKind] = OverlayHitResolver.canonicalOrder) throws
  public static func checkCapabilityDeclarations(_ registry: any MapConductorFoundation::MapServiceRegistry) throws
  public static func checkProjectionRoundTrip(toScreen: (any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?, fromScreen: (CoreFoundation::CGPoint) -> (any MapConductorFoundation::GeoPointProtocol)?, samples: [any MapConductorFoundation::GeoPointProtocol]) throws
}
public typealias OnMapInitializedHandler = (MapConductorFoundation::InitState) -> Swift::Void
public protocol MapViewControllerProtocol {
  var holder: MapConductorFoundation::AnyMapViewHolder { get }
  var coroutine: MapConductorFoundation::CoroutineScope { get }
  func clearOverlays() async
  func setCameraMoveStartListener(listener: MapConductorFoundation::OnCameraMoveHandler?)
  func setCameraMoveListener(listener: MapConductorFoundation::OnCameraMoveHandler?)
  func setCameraMoveEndListener(listener: MapConductorFoundation::OnCameraMoveHandler?)
  func setMapClickListener(listener: MapConductorFoundation::OnMapEventHandler?)
  func setMapLongClickListener(listener: MapConductorFoundation::OnMapEventHandler?)
  func setMapInitializedListener(listener: MapConductorFoundation::OnMapInitializedHandler?)
  func moveCamera(position: MapConductorFoundation::MapCameraPosition)
  func animateCamera(position: MapConductorFoundation::MapCameraPosition, duration: MapConductorFoundation::Long)
  func fitBounds(bounds: MapConductorFoundation::GeoRectBounds, padding: Swift::Int)
  var overlayControllers: MapConductorFoundation::OverlayControllerRegistry { get }
  func destroy()
  func applyUISettings(_ settings: MapConductorFoundation::MapUISettings)
  func setCameraRestriction(_ restriction: MapConductorFoundation::CameraRestriction?)
}
extension MapConductorFoundation::MapViewControllerProtocol {
  public func setCameraRestriction(_ restriction: MapConductorFoundation::CameraRestriction?)
  public func registerOverlayController(_ controller: any MapConductorFoundation::AnyOverlayController)
  public func unregisterOverlayController(_ controller: any MapConductorFoundation::AnyOverlayController)
  public func destroy()
  public func applyUISettings(_ settings: MapConductorFoundation::MapUISettings)
}
public protocol OverlayControllerProtocol : MapConductorFoundation::AnyOverlayController {
  associatedtype StateType
  associatedtype EntityType
  associatedtype EventType
  var zIndex: Swift::Int { get }
  func add(data: [Self.StateType]) async
  func update(state: Self.StateType) async
  func clear() async
  var clickListener: ((Self.EventType) -> Swift::Void)? { get set }
  func find(position: any MapConductorFoundation::GeoPointProtocol) -> Self.EntityType?
  func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  func destroy()
}
public protocol AnyOverlayController : AnyObject {
  var zIndex: Swift::Int { get }
  func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  func destroy()
}
final public class OverlayControllerRegistry {
  public init()
  final public func register(_ controller: any MapConductorFoundation::AnyOverlayController)
  final public func unregister(_ controller: any MapConductorFoundation::AnyOverlayController)
  final public func all() -> [any MapConductorFoundation::AnyOverlayController]
  final public func dispatchCameraChanged(_ mapCameraPosition: MapConductorFoundation::MapCameraPosition)
  final public func destroyAll()
  @objc deinit
}
public enum OverlayControllerRegistryKey : MapConductorFoundation::MapServiceKey {
  public typealias Value = MapConductorFoundation::OverlayControllerRegistry
}
final public class OverlayHit {
  final public let kind: MapConductorFoundation::OverlayKind
  final public let clicked: any MapConductorFoundation::GeoPointProtocol
  public init(kind: MapConductorFoundation::OverlayKind, clicked: any MapConductorFoundation::GeoPointProtocol, deliver: @escaping () -> Swift::Void)
  final public func dispatch()
  @objc deinit
}
public enum OverlayHitResolver {
  public static let canonicalOrder: [MapConductorFoundation::OverlayKind]
  public static func firstHit<T>(_ controllers: [any MapConductorFoundation::AnyOverlayController], order: [MapConductorFoundation::OverlayKind] = canonicalOrder, probe: (any MapConductorFoundation::SlottedOverlayController) -> T?) -> T?
  public static func resolve(_ controllers: [any MapConductorFoundation::AnyOverlayController], position: any MapConductorFoundation::GeoPointProtocol, order: [MapConductorFoundation::OverlayKind] = canonicalOrder) -> MapConductorFoundation::OverlayHit?
}
extension MapConductorFoundation::OverlayControllerRegistry {
  @discardableResult
  final public func dispatchOverlayTap(position: any MapConductorFoundation::GeoPointProtocol, order: [MapConductorFoundation::OverlayKind] = OverlayHitResolver.canonicalOrder) -> Swift::Bool
}
extension MapConductorFoundation::MapViewControllerProtocol {
  @discardableResult
  public func dispatchOverlayTap(position: any MapConductorFoundation::GeoPointProtocol) -> Swift::Bool
}
public enum OverlayKind : Swift::String, Swift::CaseIterable, Swift::Sendable {
  case marker
  case circle
  case groundImage
  case polyline
  case polygon
  case rasterLayer
  public init?(rawValue: Swift::String)
  public typealias AllCases = [MapConductorFoundation::OverlayKind]
  public typealias RawValue = Swift::String
  nonisolated public static var allCases: [MapConductorFoundation::OverlayKind] {
    get
  }
  public var rawValue: Swift::String {
    get
  }
}
public protocol SlottedOverlayController : MapConductorFoundation::AnyOverlayController {
  var kind: MapConductorFoundation::OverlayKind { get }
  func hasId(_ id: Swift::String) -> Swift::Bool
  func resolveTap(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::OverlayHit?
}
extension MapConductorFoundation::OverlayControllerRegistry {
  final public func slotted() -> [any MapConductorFoundation::SlottedOverlayController]
  final public func primary(_ kind: MapConductorFoundation::OverlayKind) -> (any MapConductorFoundation::SlottedOverlayController)?
  final public func controllers(of kind: MapConductorFoundation::OverlayKind) -> [any MapConductorFoundation::SlottedOverlayController]
  final public func hasOverlay(_ kind: MapConductorFoundation::OverlayKind, id: Swift::String) -> Swift::Bool
}
public enum MCLog {
  public static let isEnabled: Swift::Bool
  public static func marker(_ message: Swift::String)
  public static func map(_ message: Swift::String)
  public static func tileServer(_ message: Swift::String)
  public static func tileDetail(_ message: Swift::String)
  public static func probe(_ message: Swift::String)
}
public protocol GeoPointProtocol {
  func wrap() -> any MapConductorFoundation::GeoPointProtocol
  var latitude: Swift::Double { get }
  var longitude: Swift::Double { get }
  var altitude: Swift::Double? { get }
}
public struct GeoPoint : MapConductorFoundation::GeoPointProtocol, Swift::Equatable, Swift::Hashable {
  public let latitude: Swift::Double
  public let longitude: Swift::Double
  public var altitude: Swift::Double? {
    get
  }
  public init(latitude: Swift::Double, longitude: Swift::Double, altitude: Swift::Double = 0.0)
  public func toUrlValue(precision: Swift::Int = 6) -> Swift::String
  public static func == (lhs: MapConductorFoundation::GeoPoint, rhs: MapConductorFoundation::GeoPoint) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public func wrap() -> any MapConductorFoundation::GeoPointProtocol
  public static func fromLatLong(latitude: Swift::Double, longitude: Swift::Double) -> MapConductorFoundation::GeoPoint
  public static func fromLongLat(longitude: Swift::Double, latitude: Swift::Double) -> MapConductorFoundation::GeoPoint
  public static func from(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::GeoPoint
  public var hashValue: Swift::Int {
    get
  }
}
extension MapConductorFoundation::GeoPointProtocol {
  public func normalize() -> MapConductorFoundation::GeoPoint
  public func isValid() -> Swift::Bool
}
final public class GeoRectBounds : Swift::Equatable, Swift::Hashable {
  public init(southWest: MapConductorFoundation::GeoPoint? = nil, northEast: MapConductorFoundation::GeoPoint? = nil)
  final public var isEmpty: Swift::Bool {
    get
  }
  final public var southWest: MapConductorFoundation::GeoPoint? {
    get
  }
  final public var northEast: MapConductorFoundation::GeoPoint? {
    get
  }
  final public func extend(point: any MapConductorFoundation::GeoPointProtocol)
  final public func contains(point: any MapConductorFoundation::GeoPointProtocol) -> Swift::Bool
  final public var center: MapConductorFoundation::GeoPoint? {
    get
  }
  final public func union(other: MapConductorFoundation::GeoRectBounds) -> MapConductorFoundation::GeoRectBounds
  final public func toSpan() -> MapConductorFoundation::GeoPoint?
  final public func toUrlValue(precision: Swift::Int = 6) -> Swift::String
  final public func expandedByDegrees(latPad: Swift::Double, lonPad: Swift::Double) -> MapConductorFoundation::GeoRectBounds
  final public func intersects(other: MapConductorFoundation::GeoRectBounds) -> Swift::Bool
  final public func equals(other: MapConductorFoundation::GeoRectBounds) -> Swift::Bool
  final public func toString() -> Swift::String
  public static func == (lhs: MapConductorFoundation::GeoRectBounds, rhs: MapConductorFoundation::GeoRectBounds) -> Swift::Bool
  final public func hash(into hasher: inout Swift::Hasher)
  @objc deinit
  final public var hashValue: Swift::Int {
    get
  }
}
public enum Earth {
  public static let radiusMeters: Swift::Double
  public static let circumferenceMeters: Swift::Double
  public static let flattening: Swift::Double
  public static let semiMinorAxisMeters: Swift::Double
  public static let eccentricitySquared: Swift::Double
}
public struct HexCoord : Swift::Sendable, Swift::Hashable, Swift::CustomStringConvertible {
  public let q: Swift::Int
  public let r: Swift::Int
  public let depth: Swift::Int
  public init(q: Swift::Int, r: Swift::Int, depth: Swift::Int = 0)
  public var description: Swift::String {
    get
  }
  public var s: Swift::Int {
    get
  }
  public func neighbors() -> [MapConductorFoundation::HexCoord]
  public static func == (a: MapConductorFoundation::HexCoord, b: MapConductorFoundation::HexCoord) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public enum Direction6 : Swift::CaseIterable, Swift::Sendable {
  case right
  case rightUp
  case leftUp
  case left
  case leftDown
  case rightDown
  public static func == (a: MapConductorFoundation::Direction6, b: MapConductorFoundation::Direction6) -> Swift::Bool
  public typealias AllCases = [MapConductorFoundation::Direction6]
  nonisolated public static var allCases: [MapConductorFoundation::Direction6] {
    get
  }
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct HexCell : Swift::Sendable, Swift::Hashable {
  public let coord: MapConductorFoundation::HexCoord
  public let centerLatLng: MapConductorFoundation::GeoPoint
  public let centerXY: CoreFoundation::CGPoint
  public let id: Swift::String
  public init(coord: MapConductorFoundation::HexCoord, centerLatLng: MapConductorFoundation::GeoPoint, centerXY: CoreFoundation::CGPoint, id: Swift::String)
  public func idPrefix(levels: Swift::Int) -> Swift::String
  public static func == (lhs: MapConductorFoundation::HexCell, rhs: MapConductorFoundation::HexCell) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct IdentifiedHexCell : Swift::Sendable, Swift::Hashable {
  public let id: Swift::String
  public let cell: MapConductorFoundation::HexCell
  public static func == (a: MapConductorFoundation::IdentifiedHexCell, b: MapConductorFoundation::IdentifiedHexCell) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public protocol HexGeocellProtocol : Swift::Sendable {
  var projection: any MapConductorFoundation::ProjectionProtocol { get }
  var baseHexSideLength: Swift::Int { get }
  func latLngToHexCoord(position: any MapConductorFoundation::GeoPointProtocol, zoom: Swift::Double) -> MapConductorFoundation::HexCoord
  func latLngToHexCell(position: any MapConductorFoundation::GeoPointProtocol, zoom: Swift::Double) -> MapConductorFoundation::HexCell
  func hexToLatLngCenter(coord: MapConductorFoundation::HexCoord, latHint: Swift::Double, zoom: Swift::Double) -> MapConductorFoundation::GeoPoint
  func hexToCellId(coord: MapConductorFoundation::HexCoord, zoom: Swift::Double) -> Swift::String
  func hexToPolygonLatLng(coord: MapConductorFoundation::HexCoord, latHint: Swift::Double, zoom: Swift::Double) -> [MapConductorFoundation::GeoPoint]
  func enclosingCell(of points: [MapConductorFoundation::MarkerState], zoom: Swift::Double) -> MapConductorFoundation::HexCell
  func hexCellsForPointsWithId(points: [MapConductorFoundation::MarkerState], zoom: Swift::Double) -> Swift::Set<MapConductorFoundation::IdentifiedHexCell>
  func hexDistance(a: MapConductorFoundation::HexCoord, b: MapConductorFoundation::HexCoord) -> Swift::Int
  func hexRange(center: MapConductorFoundation::HexCoord, radius: Swift::Int) -> [MapConductorFoundation::HexCoord]
}
public struct HexGeocell : MapConductorFoundation::HexGeocellProtocol {
  public let projection: any MapConductorFoundation::ProjectionProtocol
  public let baseHexSideLength: Swift::Int
  public init(projection: any MapConductorFoundation::ProjectionProtocol, baseHexSideLength: Swift::Int = 1_000)
  public func latLngToHexCoord(position: any MapConductorFoundation::GeoPointProtocol, zoom: Swift::Double) -> MapConductorFoundation::HexCoord
  public func latLngToHexCell(position: any MapConductorFoundation::GeoPointProtocol, zoom: Swift::Double) -> MapConductorFoundation::HexCell
  public func hexToLatLngCenter(coord: MapConductorFoundation::HexCoord, latHint: Swift::Double, zoom: Swift::Double) -> MapConductorFoundation::GeoPoint
  public func hexToCellId(coord: MapConductorFoundation::HexCoord, zoom: Swift::Double) -> Swift::String
  public func hexToPolygonLatLng(coord: MapConductorFoundation::HexCoord, latHint: Swift::Double, zoom: Swift::Double) -> [MapConductorFoundation::GeoPoint]
  public func enclosingCell(of points: [MapConductorFoundation::MarkerState], zoom: Swift::Double) -> MapConductorFoundation::HexCell
  public func hexCellsForPointsWithId(points: [MapConductorFoundation::MarkerState], zoom: Swift::Double) -> Swift::Set<MapConductorFoundation::IdentifiedHexCell>
  public func hexDistance(a: MapConductorFoundation::HexCoord, b: MapConductorFoundation::HexCoord) -> Swift::Int
  public func hexRange(center: MapConductorFoundation::HexCoord, radius: Swift::Int) -> [MapConductorFoundation::HexCoord]
  public static func defaultGeocell() -> any MapConductorFoundation::HexGeocellProtocol
}
public struct MapCoordinateSystem : Swift::Equatable, Swift::Hashable, Swift::Sendable {
  public let code: Swift::String?
  public let unit: MapConductorFoundation::ProjectedUnit
  public init(code: Swift::String?, unit: MapConductorFoundation::ProjectedUnit)
  public static let webMercator: MapConductorFoundation::MapCoordinateSystem
  public static let wgs84: MapConductorFoundation::MapCoordinateSystem
  public static func == (a: MapConductorFoundation::MapCoordinateSystem, b: MapConductorFoundation::MapCoordinateSystem) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public enum ProjectedUnit : Swift::String, Swift::Sendable {
  case meters
  case degrees
  case other
  public init?(rawValue: Swift::String)
  public typealias RawValue = Swift::String
  public var rawValue: Swift::String {
    get
  }
}
public protocol ProjectionProtocol : Swift::Sendable {
  func project(_ point: any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint
  func unproject(_ point: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint
}
public struct WebMercator : MapConductorFoundation::ProjectionProtocol {
  public init()
  public func project(_ point: any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint
  public func unproject(_ point: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint
}
public enum WebMercatorScreenProjection {
  public static func toScreenOffset(_ position: any MapConductorFoundation::GeoPointProtocol, camera: MapConductorFoundation::MapCameraPosition, size: CoreFoundation::CGSize) -> CoreFoundation::CGPoint?
  public static func fromScreenOffset(_ offset: CoreFoundation::CGPoint, camera: MapConductorFoundation::MapCameraPosition, size: CoreFoundation::CGSize) -> MapConductorFoundation::GeoPoint?
}
public let defaultCircleSegments: Swift::Int
public func circleToRing(center: any MapConductorFoundation::GeoPointProtocol, radiusMeters: Swift::Double, geodesic: Swift::Bool, segments: Swift::Int = defaultCircleSegments) -> [any MapConductorFoundation::GeoPointProtocol]
public func closeRing(_ ring: [any MapConductorFoundation::GeoPointProtocol]) -> [any MapConductorFoundation::GeoPointProtocol]
public enum OverlayGeoJson {
  public static func multiLineStringFeature(_ segments: [[any MapConductorFoundation::GeoPointProtocol]]) -> Swift::String?
  public static func polygonFeature(_ rings: MapConductorFoundation::PolygonRings) -> Swift::String?
  public static func ringsFeature(_ rings: [[any MapConductorFoundation::GeoPointProtocol]]) -> Swift::String?
}
public struct PolygonRings {
  public let outerRings: [[any MapConductorFoundation::GeoPointProtocol]]
  public let holeRings: [[any MapConductorFoundation::GeoPointProtocol]]
  public init(outerRings: [[any MapConductorFoundation::GeoPointProtocol]], holeRings: [[any MapConductorFoundation::GeoPointProtocol]])
}
public func densifyAndNormalize(_ points: [any MapConductorFoundation::GeoPointProtocol], geodesic: Swift::Bool, maxSegmentLength: Swift::Double = 10_000.0) -> [any MapConductorFoundation::GeoPointProtocol]
public func densifyPolygonRing(_ ring: [any MapConductorFoundation::GeoPointProtocol], geodesic: Swift::Bool, maxSegmentLength: Swift::Double = 10_000.0) -> [any MapConductorFoundation::GeoPointProtocol]
public func buildPolylineSegments(_ points: [any MapConductorFoundation::GeoPointProtocol], geodesic: Swift::Bool) -> [[any MapConductorFoundation::GeoPointProtocol]]
public func buildPolygonRings(points: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]], geodesic: Swift::Bool) -> MapConductorFoundation::PolygonRings
public func buildUnwrappedPolylinePath(_ points: [any MapConductorFoundation::GeoPointProtocol], geodesic: Swift::Bool, maxSegmentLength: Swift::Double = 10_000.0) -> [any MapConductorFoundation::GeoPointProtocol]
public func buildUnwrappedPolygonRings(points: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]], geodesic: Swift::Bool, maxSegmentLength: Swift::Double = 10_000.0) -> MapConductorFoundation::PolygonRings
public func splitRingByMeridian(_ ring: [any MapConductorFoundation::GeoPointProtocol], geodesic: Swift::Bool) -> [[any MapConductorFoundation::GeoPointProtocol]]
open class GroundImageController<ActualGroundImage, Renderer> : MapConductorFoundation::OverlayControllerProtocol, MapConductorFoundation::SlottedOverlayController where ActualGroundImage == Renderer.ActualGroundImage, Renderer : MapConductorFoundation::GroundImageOverlayRendererProtocol {
  public typealias StateType = MapConductorFoundation::GroundImageState
  public typealias EntityType = MapConductorFoundation::GroundImageEntity<ActualGroundImage>
  public typealias EventType = MapConductorFoundation::GroundImageEvent
  final public let groundImageManager: MapConductorFoundation::GroundImageManager<ActualGroundImage>
  open var renderer: Renderer
  final public let zIndex: Swift::Int
  public var clickListener: ((MapConductorFoundation::GroundImageEvent) -> Swift::Void)?
  public init(groundImageManager: MapConductorFoundation::GroundImageManager<ActualGroundImage>, renderer: Renderer, clickListener: ((MapConductorFoundation::GroundImageEvent) -> Swift::Void)? = nil)
  public func dispatchClick(event: MapConductorFoundation::GroundImageEvent)
  open func add(data: [MapConductorFoundation::GroundImageState]) async
  open func update(state: MapConductorFoundation::GroundImageState) async
  open func clear() async
  open func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::GroundImageEntity<ActualGroundImage>?
  open func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  open func destroy()
  public var kind: MapConductorFoundation::OverlayKind {
    get
  }
  public func hasId(_ id: Swift::String) -> Swift::Bool
  public func resolveTap(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::OverlayHit?
  @objc deinit
}
public protocol GroundImageEntityProtocol {
  associatedtype ActualGroundImage
  var groundImage: Self.ActualGroundImage? { get set }
  var state: MapConductorFoundation::GroundImageState { get }
  var fingerPrint: MapConductorFoundation::GroundImageFingerPrint { get }
}
final public class GroundImageEntity<ActualGroundImage> : MapConductorFoundation::GroundImageEntityProtocol {
  final public var groundImage: ActualGroundImage?
  final public let state: MapConductorFoundation::GroundImageState
  final public let fingerPrint: MapConductorFoundation::GroundImageFingerPrint
  public init(groundImage: ActualGroundImage?, state: MapConductorFoundation::GroundImageState)
  @objc deinit
}
public protocol GroundImageManagerProtocol {
  associatedtype ActualGroundImage
  func registerEntity(_ entity: MapConductorFoundation::GroundImageEntity<Self.ActualGroundImage>)
  func removeEntity(_ id: Swift::String) -> MapConductorFoundation::GroundImageEntity<Self.ActualGroundImage>?
  func getEntity(_ id: Swift::String) -> MapConductorFoundation::GroundImageEntity<Self.ActualGroundImage>?
  func hasEntity(_ id: Swift::String) -> Swift::Bool
  func allEntities() -> [MapConductorFoundation::GroundImageEntity<Self.ActualGroundImage>]
  func clear()
  func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::GroundImageEntity<Self.ActualGroundImage>?
}
final public class GroundImageManager<ActualGroundImage> : MapConductorFoundation::GroundImageManagerProtocol {
  public init()
  final public func registerEntity(_ entity: MapConductorFoundation::GroundImageEntity<ActualGroundImage>)
  final public func removeEntity(_ id: Swift::String) -> MapConductorFoundation::GroundImageEntity<ActualGroundImage>?
  final public func getEntity(_ id: Swift::String) -> MapConductorFoundation::GroundImageEntity<ActualGroundImage>?
  final public func hasEntity(_ id: Swift::String) -> Swift::Bool
  final public func allEntities() -> [MapConductorFoundation::GroundImageEntity<ActualGroundImage>]
  final public func clear()
  final public func destroy()
  final public var isDestroyed: Swift::Bool {
    get
  }
  final public func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::GroundImageEntity<ActualGroundImage>?
  @objc deinit
}
public protocol GroundImageOverlayRendererProtocol {
  associatedtype ActualGroundImage
  func onAdd(data: [MapConductorFoundation::GroundImageOverlayAddParams]) async -> [Self.ActualGroundImage?]
  func onChange(data: [MapConductorFoundation::GroundImageOverlayChangeParams<Self.ActualGroundImage>]) async -> [Self.ActualGroundImage?]
  func onRemove(data: [MapConductorFoundation::GroundImageEntity<Self.ActualGroundImage>]) async
  func onPostProcess() async
}
open class AbstractGroundImageOverlayRenderer<ActualGroundImage> : MapConductorFoundation::GroundImageOverlayRendererProtocol {
  public init()
  open func onPostProcess() async
  open func createGroundImage(state: MapConductorFoundation::GroundImageState) async -> ActualGroundImage?
  open func updateGroundImageProperties(groundImage: ActualGroundImage, current: MapConductorFoundation::GroundImageEntity<ActualGroundImage>, prev: MapConductorFoundation::GroundImageEntity<ActualGroundImage>) async -> ActualGroundImage?
  open func removeGroundImage(entity: MapConductorFoundation::GroundImageEntity<ActualGroundImage>) async
  public func onAdd(data: [MapConductorFoundation::GroundImageOverlayAddParams]) async -> [ActualGroundImage?]
  public func onChange(data: [MapConductorFoundation::GroundImageOverlayChangeParams<ActualGroundImage>]) async -> [ActualGroundImage?]
  public func onRemove(data: [MapConductorFoundation::GroundImageEntity<ActualGroundImage>]) async
  @objc deinit
}
public struct GroundImageOverlayAddParams {
  public let state: MapConductorFoundation::GroundImageState
  public init(state: MapConductorFoundation::GroundImageState)
}
public struct GroundImageOverlayChangeParams<ActualGroundImage> {
  public let current: MapConductorFoundation::GroundImageEntity<ActualGroundImage>
  public let prev: MapConductorFoundation::GroundImageEntity<ActualGroundImage>
  public init(current: MapConductorFoundation::GroundImageEntity<ActualGroundImage>, prev: MapConductorFoundation::GroundImageEntity<ActualGroundImage>)
}
public struct GroundImageFingerPrint : Swift::Equatable, Swift::Hashable {
  public let id: Swift::Int
  public let bounds: Swift::Int
  public let image: Swift::Int
  public let opacity: Swift::Int
  public let tileSize: Swift::Int
  public let extra: Swift::Int
  public static func == (a: MapConductorFoundation::GroundImageFingerPrint, b: MapConductorFoundation::GroundImageFingerPrint) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct GroundImageEvent {
  public let state: MapConductorFoundation::GroundImageState
  public let clicked: (any MapConductorFoundation::GeoPointProtocol)?
  public init(state: MapConductorFoundation::GroundImageState, clicked: (any MapConductorFoundation::GeoPointProtocol)?)
}
public typealias OnGroundImageEventHandler = (MapConductorFoundation::GroundImageEvent) -> Swift::Void
public typealias OnGroundImageAddedHandler = (MapConductorFoundation::GroundImageState) -> Swift::Void
final public class GroundImageState : Combine::ObservableObject, Swift::Identifiable, Swift::Equatable, Swift::Hashable {
  final public let id: Swift::String
  final public let mutations: MapConductorFoundation::StateMutationSignal
  @Combine::Published<MapConductorFoundation::GeoRectBounds> @_projectedValueProperty($bounds) final public var bounds: MapConductorFoundation::GeoRectBounds {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $bounds: Combine::Published<MapConductorFoundation::GeoRectBounds>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<UIKit::UIImage> @_projectedValueProperty($image) final public var image: UIKit::UIImage {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $image: Combine::Published<UIKit::UIImage>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Foundation::URL?> @_projectedValueProperty($imageUrl) final public var imageUrl: Foundation::URL? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $imageUrl: Combine::Published<Foundation::URL?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Double> @_projectedValueProperty($opacity) final public var opacity: Swift::Double {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $opacity: Combine::Published<Swift::Double>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Int> @_projectedValueProperty($tileSize) final public var tileSize: Swift::Int {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $tileSize: Combine::Published<Swift::Int>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Any?> @_projectedValueProperty($extra) final public var extra: Any? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $extra: Combine::Published<Any?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnGroundImageEventHandler?> @_projectedValueProperty($onClick) final public var onClick: MapConductorFoundation::OnGroundImageEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onClick: Combine::Published<MapConductorFoundation::OnGroundImageEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  final public var onAdded: MapConductorFoundation::OnGroundImageAddedHandler?
  public init(bounds: MapConductorFoundation::GeoRectBounds, image: UIKit::UIImage, opacity: Swift::Double = 1.0, tileSize: Swift::Int = 512, id: Swift::String? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnGroundImageEventHandler? = nil, onAdded: MapConductorFoundation::OnGroundImageAddedHandler? = nil)
  convenience public init(bounds: MapConductorFoundation::GeoRectBounds, imageUrl: Foundation::URL, opacity: Swift::Double = 1.0, tileSize: Swift::Int = 512, id: Swift::String? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnGroundImageEventHandler? = nil, onAdded: MapConductorFoundation::OnGroundImageAddedHandler? = nil)
  final public func copy(bounds: MapConductorFoundation::GeoRectBounds? = nil, image: UIKit::UIImage? = nil, opacity: Swift::Double? = nil, tileSize: Swift::Int? = nil, id: Swift::String? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnGroundImageEventHandler? = nil, onAdded: MapConductorFoundation::OnGroundImageAddedHandler? = nil) -> MapConductorFoundation::GroundImageState
  final public func fingerPrint() -> MapConductorFoundation::GroundImageFingerPrint
  final public func asFlow() -> Combine::AnyPublisher<MapConductorFoundation::GroundImageFingerPrint, Swift::Never>
  public static func == (lhs: MapConductorFoundation::GroundImageState, rhs: MapConductorFoundation::GroundImageState) -> Swift::Bool
  final public func hash(into hasher: inout Swift::Hasher)
  final public func hashCode() -> Swift::Int
  public typealias ID = Swift::String
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
  @objc deinit
  final public var hashValue: Swift::Int {
    get
  }
}
final public class GroundImageTileProvider : MapConductorFoundation::TileProvider {
  public static let defaultTileSize: Swift::Int
  final public let tileSize: Swift::Int
  public init(tileSize: Swift::Int = GroundImageTileProvider.defaultTileSize, cacheSizeKb: Swift::Int = 8 * 1024)
  final public func update(state: MapConductorFoundation::GroundImageState, opacity: Swift::Double? = nil)
  final public func renderTile(request: MapConductorFoundation::TileRequest) -> Foundation::Data?
  @objc deinit
}
@objc @_inheritsConvenienceInitializers @_Concurrency::MainActor @preconcurrency final public class PassthroughContainerView : UIKit::UIView {
  @_Concurrency::MainActor @preconcurrency final public var onLayout: (() -> Swift::Void)?
  @_Concurrency::MainActor @preconcurrency @objc override final public func layoutSubviews()
  @_Concurrency::MainActor @preconcurrency @objc override final public func hitTest(_ point: CoreFoundation::CGPoint, with event: UIKit::UIEvent?) -> UIKit::UIView?
  @_Concurrency::MainActor @preconcurrency @objc override dynamic public init(frame: CoreFoundation::CGRect)
  @_Concurrency::MainActor @preconcurrency @objc required dynamic public init?(coder: Foundation::NSCoder)
  @objc deinit
}
public protocol StyleMutationTarget {
  var isReady: Swift::Bool { get }
  func hasLayer(_ layerId: Swift::String) -> Swift::Bool
  func setPaint(_ layerId: Swift::String, _ key: Swift::String, _ valueJson: Swift::String) throws
  func setLayout(_ layerId: Swift::String, _ key: Swift::String, _ valueJson: Swift::String) throws
  func setFilter(_ layerId: Swift::String, _ filterJson: Swift::String) throws
  func setZoomRange(_ layerId: Swift::String, _ minZoom: Swift::Double, _ maxZoom: Swift::Double) throws
  func addLayer(_ layerId: Swift::String, _ layerJson: Swift::String, _ beforeId: Swift::String?) throws
  func removeLayer(_ layerId: Swift::String) throws
}
extension MapConductorFoundation::StyleMutationTarget {
  public var isReady: Swift::Bool {
    get
  }
}
public func applyStyleMutations(_ target: any MapConductorFoundation::StyleMutationTarget, _ mutations: [MapConductorFoundation::StyleMutation]) -> [MapConductorFoundation::StyleMutation]
public func describeStyleMutations(_ mutations: [MapConductorFoundation::StyleMutation]) -> Swift::String
public struct AttributionRule : Swift::Hashable {
  public let attribution: Swift::String
  public let minZoom: Swift::Int?
  public let maxZoom: Swift::Int?
  public let bounds: MapConductorFoundation::GeoRectBounds?
  public init(attribution: Swift::String, minZoom: Swift::Int? = nil, maxZoom: Swift::Int? = nil, bounds: MapConductorFoundation::GeoRectBounds? = nil)
  public static func == (a: MapConductorFoundation::AttributionRule, b: MapConductorFoundation::AttributionRule) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public func resolveAttributionRules(_ rules: [MapConductorFoundation::AttributionRule], camera: any MapConductorFoundation::MapCameraPositionProtocol) -> [Swift::String]
public func resolveMapAttributions(designRules: [MapConductorFoundation::AttributionRule], rasterLayers: [MapConductorFoundation::RasterLayerState], camera: any MapConductorFoundation::MapCameraPositionProtocol) -> [Swift::String]
public enum BlankMapStyle {
  public static let backgroundColor: Swift::String
  public static let json: Swift::String
  public static let fileURL: Foundation::URL
}
public struct CameraRestriction : Swift::Equatable {
  public let bounds: MapConductorFoundation::GeoRectBounds?
  public let minZoom: Swift::Double?
  public let maxZoom: Swift::Double?
  public init(bounds: MapConductorFoundation::GeoRectBounds? = nil, minZoom: Swift::Double? = nil, maxZoom: Swift::Double? = nil)
  public var isEmpty: Swift::Bool {
    get
  }
  public static let None: MapConductorFoundation::CameraRestriction
  public static func == (lhs: MapConductorFoundation::CameraRestriction, rhs: MapConductorFoundation::CameraRestriction) -> Swift::Bool
}
final public class CameraRestrictionClamp {
  public static let zoomEps: Swift::Double
  public static let coordEps: Swift::Double
  public init()
  final public func set(_ restriction: MapConductorFoundation::CameraRestriction?)
  final public var current: MapConductorFoundation::CameraRestriction? {
    get
  }
  final public var hasRestriction: Swift::Bool {
    get
  }
  final public func correction(for current: MapConductorFoundation::MapCameraPosition) -> MapConductorFoundation::MapCameraPosition?
  @objc deinit
}
public struct VisibleRegion : Swift::Equatable, Swift::Hashable {
  public let bounds: MapConductorFoundation::GeoRectBounds
  public let nearLeft: MapConductorFoundation::GeoPoint?
  public let nearRight: MapConductorFoundation::GeoPoint?
  public let farLeft: MapConductorFoundation::GeoPoint?
  public let farRight: MapConductorFoundation::GeoPoint?
  public init(bounds: MapConductorFoundation::GeoRectBounds, nearLeft: MapConductorFoundation::GeoPoint? = nil, nearRight: MapConductorFoundation::GeoPoint? = nil, farLeft: MapConductorFoundation::GeoPoint? = nil, farRight: MapConductorFoundation::GeoPoint? = nil)
  public static func == (lhs: MapConductorFoundation::VisibleRegion, rhs: MapConductorFoundation::VisibleRegion) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public protocol MapCameraPositionProtocol {
  var position: any MapConductorFoundation::GeoPointProtocol { get }
  var zoom: Swift::Double { get }
  var bearing: Swift::Double { get }
  var tilt: Swift::Double { get }
  var paddings: (any MapConductorFoundation::MapPaddingsProtocol)? { get }
  var visibleRegion: MapConductorFoundation::VisibleRegion? { get }
  var fov: Swift::Double? { get }
}
extension MapConductorFoundation::MapCameraPositionProtocol {
  public var fov: Swift::Double? {
    get
  }
}
final public class MapCameraPosition : MapConductorFoundation::MapCameraPositionProtocol {
  final public var position: any MapConductorFoundation::GeoPointProtocol {
    get
  }
  final public let zoom: Swift::Double
  final public let bearing: Swift::Double
  final public let tilt: Swift::Double
  final public let paddings: (any MapConductorFoundation::MapPaddingsProtocol)?
  final public let visibleRegion: MapConductorFoundation::VisibleRegion?
  final public let fov: Swift::Double?
  final public let isZoomSpecified: Swift::Bool
  final public let isBearingSpecified: Swift::Bool
  final public let isTiltSpecified: Swift::Bool
  public init(position: any MapConductorFoundation::GeoPointProtocol, zoom: Swift::Double? = nil, bearing: Swift::Double? = nil, tilt: Swift::Double? = nil, paddings: (any MapConductorFoundation::MapPaddingsProtocol)? = MapPaddings.Zeros, visibleRegion: MapConductorFoundation::VisibleRegion? = nil, fov: Swift::Double? = nil)
  final public func resolved(onto current: any MapConductorFoundation::MapCameraPositionProtocol) -> MapConductorFoundation::MapCameraPosition
  final public func equals(other: any MapConductorFoundation::MapCameraPositionProtocol) -> Swift::Bool
  final public func copy(position: (any MapConductorFoundation::GeoPointProtocol)? = nil, zoom: Swift::Double? = nil, bearing: Swift::Double? = nil, tilt: Swift::Double? = nil, paddings: (any MapConductorFoundation::MapPaddingsProtocol)? = nil, visibleRegion: MapConductorFoundation::VisibleRegion? = nil, fov: Swift::Double? = nil) -> MapConductorFoundation::MapCameraPosition
  final public func hashCode() -> Swift::Int
  public static let Default: MapConductorFoundation::MapCameraPosition
  @objc deinit
}
public enum MapCapability : Swift::String, Swift::CaseIterable, Swift::Sendable {
  case marker
  case polyline
  case polygon
  case circle
  case groundImage
  case rasterLayer
  case polygonHoles
  case clickPassthrough
  case markerDrag
  case cameraTilt
  case cameraRotate
  case cameraRestriction
  case screenProjectionSync
  case gestureScroll
  case gestureZoom
  case gestureRotate
  case gestureTilt
  public var id: Swift::String {
    get
  }
  public static func fromId(_ id: Swift::String) -> MapConductorFoundation::MapCapability?
  public init?(rawValue: Swift::String)
  public typealias AllCases = [MapConductorFoundation::MapCapability]
  public typealias RawValue = Swift::String
  nonisolated public static var allCases: [MapConductorFoundation::MapCapability] {
    get
  }
  public var rawValue: Swift::String {
    get
  }
}
extension MapConductorFoundation::MapGesture {
  public var capability: MapConductorFoundation::MapCapability {
    get
  }
}
public enum MapCapabilityStatus : Swift::Equatable, Swift::Sendable {
  case supported
  case degraded(Swift::String)
  case approximated(Swift::String)
  case unsupported(Swift::String)
  case unknown
  public var reason: Swift::String? {
    get
  }
  public var isFullySupported: Swift::Bool {
    get
  }
  public var isUsable: Swift::Bool {
    get
  }
  public var isKnownUnsupported: Swift::Bool {
    get
  }
  public static func == (a: MapConductorFoundation::MapCapabilityStatus, b: MapConductorFoundation::MapCapabilityStatus) -> Swift::Bool
}
public protocol MapDesignTypeProtocol {
  associatedtype Identifier
  var id: Self.Identifier { get }
  var attributionRules: [MapConductorFoundation::AttributionRule] { get }
  func getValue() -> Self.Identifier
}
extension MapConductorFoundation::MapDesignTypeProtocol {
  public var attributionRules: [MapConductorFoundation::AttributionRule] {
    get
  }
}
public enum MapDiagnostics {
  public typealias Sink = @Sendable (Swift::String) -> Swift::Void
  public static var sink: MapConductorFoundation::MapDiagnostics.MapConductorFoundation::Sink {
    get
    set
  }
  @discardableResult
  public static func report(capability: MapConductorFoundation::MapCapability, level: MapConductorFoundation::MapDiagnosticLevel, provider: Swift::String, reason: Swift::String, subject: Swift::String? = nil) -> Swift::Bool
  @discardableResult
  public static func reportIfRequested(_ requested: Swift::Bool, capability: MapConductorFoundation::MapCapability, level: MapConductorFoundation::MapDiagnosticLevel, provider: Swift::String, reason: Swift::String, subject: Swift::String? = nil) -> Swift::Bool
  public static func resetWarnings()
}
public enum MapDiagnosticLevel : Swift::String, Swift::Sendable {
  case unsupported
  case degraded
  case approximated
  case ignored
  public init?(rawValue: Swift::String)
  public typealias RawValue = Swift::String
  public var rawValue: Swift::String {
    get
  }
}
public protocol MapPaddingsProtocol {
  var top: Swift::Double { get }
  var left: Swift::Double { get }
  var bottom: Swift::Double { get }
  var right: Swift::Double { get }
}
open class MapPaddings : MapConductorFoundation::MapPaddingsProtocol {
  final public let top: Swift::Double
  final public let left: Swift::Double
  final public let bottom: Swift::Double
  final public let right: Swift::Double
  final public let isTopSpecified: Swift::Bool
  final public let isLeftSpecified: Swift::Bool
  final public let isBottomSpecified: Swift::Bool
  final public let isRightSpecified: Swift::Bool
  public var isFullySpecified: Swift::Bool {
    get
  }
  public init(top: Swift::Double? = nil, left: Swift::Double? = nil, bottom: Swift::Double? = nil, right: Swift::Double? = nil)
  public static let Zeros: MapConductorFoundation::MapPaddings
  public static func from(paddings: any MapConductorFoundation::MapPaddingsProtocol) -> MapConductorFoundation::MapPaddings
  public func resolved(onto current: (any MapConductorFoundation::MapPaddingsProtocol)?) -> MapConductorFoundation::MapPaddings
  public func hashCode() -> Swift::Int
  @objc deinit
}
public enum MapProjection : Swift::Hashable, Swift::Sendable {
  case mercator
  case globe
  public static func == (a: MapConductorFoundation::MapProjection, b: MapConductorFoundation::MapProjection) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public protocol MapServiceKey {
  associatedtype Value
  static var capability: MapConductorFoundation::MapCapability? { get }
}
extension MapConductorFoundation::MapServiceKey {
  public static var capability: MapConductorFoundation::MapCapability? {
    get
  }
}
public protocol MapServiceRegistry : AnyObject {
  func get<Key>(_ key: Key.Type) -> Key.Value? where Key : MapConductorFoundation::MapServiceKey
  func has<Key>(_ key: Key.Type) -> Swift::Bool where Key : MapConductorFoundation::MapServiceKey
  func capabilityStatus(_ capability: MapConductorFoundation::MapCapability) -> MapConductorFoundation::MapCapabilityStatus
}
extension MapConductorFoundation::MapServiceRegistry {
  public func has<Key>(_ key: Key.Type) -> Swift::Bool where Key : MapConductorFoundation::MapServiceKey
  public func capabilityStatus(_: MapConductorFoundation::MapCapability) -> MapConductorFoundation::MapCapabilityStatus
}
@_hasMissingDesignatedInitializers final public class MapServiceRegistration {
  final public func dispose()
  @objc deinit
}
final public class MapServiceRegistrations {
  public init()
  @discardableResult
  final public func add(_ registration: MapConductorFoundation::MapServiceRegistration) -> MapConductorFoundation::MapServiceRegistration
  final public func disposeAll()
  @objc deinit
}
final public class MutableMapServiceRegistry : MapConductorFoundation::MapServiceRegistry {
  public init()
  final public func put<Key>(_ key: Key.Type, _ value: Key.Value) where Key : MapConductorFoundation::MapServiceKey
  @discardableResult
  final public func register<Key>(_ key: Key.Type, _ value: Key.Value) -> MapConductorFoundation::MapServiceRegistration where Key : MapConductorFoundation::MapServiceKey
  final public func remove<Key>(_ key: Key.Type) where Key : MapConductorFoundation::MapServiceKey
  final public func clear()
  @discardableResult
  final public func declare(_ capability: MapConductorFoundation::MapCapability, _ status: MapConductorFoundation::MapCapabilityStatus) -> MapConductorFoundation::MapServiceRegistration
  @discardableResult
  final public func declareUnsupported(_ capability: MapConductorFoundation::MapCapability, _ reason: Swift::String) -> MapConductorFoundation::MapServiceRegistration
  final public func declaredCapabilities() -> [MapConductorFoundation::MapCapability : MapConductorFoundation::MapCapabilityStatus]
  final public func capabilityStatus(_ capability: MapConductorFoundation::MapCapability) -> MapConductorFoundation::MapCapabilityStatus
  final public func get<Key>(_ key: Key.Type) -> Key.Value? where Key : MapConductorFoundation::MapServiceKey
  @objc deinit
}
extension MapConductorFoundation::MutableMapServiceRegistry {
  final public func removeProviderRegistrations()
}
@_hasMissingDesignatedInitializers final public class EmptyMapServiceRegistry : MapConductorFoundation::MapServiceRegistry {
  public static let shared: MapConductorFoundation::EmptyMapServiceRegistry
  final public func get<Key>(_: Key.Type) -> Key.Value? where Key : MapConductorFoundation::MapServiceKey
  @objc deinit
}
@_Concurrency::MainActor public enum MapServiceRegistryScope {
  @_Concurrency::MainActor public static var current: any MapConductorFoundation::MapServiceRegistry {
    get
  }
  @_Concurrency::MainActor public static func with<Result>(_ registry: any MapConductorFoundation::MapServiceRegistry, _ body: () -> Result) -> Result
}
public typealias OnMapLoadedHandler<State> = (State) -> Swift::Void where State : MapConductorFoundation::MapViewStateProtocol
public typealias OnMapEventHandler = (MapConductorFoundation::GeoPoint) -> Swift::Void
public typealias OnCameraMoveHandler = (MapConductorFoundation::MapCameraPosition) -> Swift::Void
public struct MapViewHandlers<State> where State : MapConductorFoundation::MapViewStateProtocol {
  public let onMapLoaded: MapConductorFoundation::OnMapLoadedHandler<State>?
  public let onMapClick: MapConductorFoundation::OnMapEventHandler?
  public let onMapLongClick: MapConductorFoundation::OnMapEventHandler?
  public let onCameraMoveStart: MapConductorFoundation::OnCameraMoveHandler?
  public let onCameraMove: MapConductorFoundation::OnCameraMoveHandler?
  public let onCameraMoveEnd: MapConductorFoundation::OnCameraMoveHandler?
  public let sdkInitialize: (() -> Swift::Void)?
  public init(onMapLoaded: MapConductorFoundation::OnMapLoadedHandler<State>? = nil, onMapClick: MapConductorFoundation::OnMapEventHandler? = nil, onMapLongClick: MapConductorFoundation::OnMapEventHandler? = nil, onCameraMoveStart: MapConductorFoundation::OnCameraMoveHandler? = nil, onCameraMove: MapConductorFoundation::OnCameraMoveHandler? = nil, onCameraMoveEnd: MapConductorFoundation::OnCameraMoveHandler? = nil, sdkInitialize: (() -> Swift::Void)? = nil)
}
@_Concurrency::MainActor open class MapViewCoordinatorBase<State> : ObjectiveC::NSObject where State : MapConductorFoundation::MapViewStateProtocol {
  @_Concurrency::MainActor final public let state: State
  @_Concurrency::MainActor final public let handlers: MapConductorFoundation::MapViewHandlers<State>
  @_Concurrency::MainActor final public let infoBubbleContainer: MapConductorFoundation::PassthroughContainerView
  @_Concurrency::MainActor public var didCallMapLoaded: Swift::Bool {
    get
  }
  @_Concurrency::MainActor public init(state: State, handlers: MapConductorFoundation::MapViewHandlers<State>)
  @_Concurrency::MainActor public var styleHost: MapConductorFoundation::MapViewStyleHost {
    get
  }
  @_Concurrency::MainActor public func screenProjectionGate(feature: Swift::String) -> () -> Swift::Bool
  @_Concurrency::MainActor public var onMapLoaded: MapConductorFoundation::OnMapLoadedHandler<State>? {
    get
  }
  @_Concurrency::MainActor public var onMapClick: MapConductorFoundation::OnMapEventHandler? {
    get
  }
  @_Concurrency::MainActor public var onMapLongClick: MapConductorFoundation::OnMapEventHandler? {
    get
  }
  @_Concurrency::MainActor public var onCameraMoveStart: MapConductorFoundation::OnCameraMoveHandler? {
    get
  }
  @_Concurrency::MainActor public var onCameraMove: MapConductorFoundation::OnCameraMoveHandler? {
    get
  }
  @_Concurrency::MainActor public var onCameraMoveEnd: MapConductorFoundation::OnCameraMoveHandler? {
    get
  }
  @_Concurrency::MainActor public static func runOnce(_ initializer: () -> Swift::Void)
  @_Concurrency::MainActor public func performMapLoadedOnce(_ body: () -> Swift::Void)
  @_Concurrency::MainActor public func applyCameraRestriction(_ restriction: MapConductorFoundation::CameraRestriction?, to controller: (any MapConductorFoundation::MapViewControllerProtocol)?)
  @_Concurrency::MainActor public func reapplyCameraRestriction(to controller: (any MapConductorFoundation::MapViewControllerProtocol)?)
  @_Concurrency::MainActor public func attachInfoBubbleContainer(to hostView: UIKit::UIView)
  @objc deinit
}
public protocol MapViewHolderProtocol {
  associatedtype ActualMapView
  associatedtype ActualMap
  var mapView: Self.ActualMapView { get }
  var map: Self.ActualMap { get }
  func toScreenOffset(position: any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?
  func fromScreenOffset(offset: CoreFoundation::CGPoint) async -> MapConductorFoundation::GeoPoint?
  func fromScreenOffsetSync(offset: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint?
  func viewportSizePx() -> CoreFoundation::CGSize?
  var coordinateSystem: MapConductorFoundation::MapCoordinateSystem { get }
  func toProjectedPoint(_ position: any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?
  func fromProjectedPoint(_ point: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint?
}
extension MapConductorFoundation::MapViewHolderProtocol {
  public func fromScreenOffset(offset: CoreFoundation::CGPoint) async -> MapConductorFoundation::GeoPoint?
  public func fromScreenOffsetSync(offset _: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint?
  public var coordinateSystem: MapConductorFoundation::MapCoordinateSystem {
    get
  }
  public func toProjectedPoint(_ position: any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?
  public func fromProjectedPoint(_ point: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint?
}
public struct AnyMapViewHolder : MapConductorFoundation::MapViewHolderProtocol {
  public typealias ActualMapView = Any
  public typealias ActualMap = Any
  public let mapView: Any
  public let map: Any
  public init<H>(_ holder: H) where H : MapConductorFoundation::MapViewHolderProtocol
  public func toScreenOffset(position: any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?
  public func fromScreenOffset(offset: CoreFoundation::CGPoint) async -> MapConductorFoundation::GeoPoint?
  public func fromScreenOffsetSync(offset: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint?
  public func viewportSizePx() -> CoreFoundation::CGSize?
  public var coordinateSystem: MapConductorFoundation::MapCoordinateSystem {
    get
  }
  public func toProjectedPoint(_ position: any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?
  public func fromProjectedPoint(_ point: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint?
}
final public class MapViewHolderAccess {
  public init(_ resolve: @escaping () -> MapConductorFoundation::AnyMapViewHolder?)
  final public var holder: MapConductorFoundation::AnyMapViewHolder? {
    get
  }
  @objc deinit
}
public enum MapViewHolderKey : MapConductorFoundation::MapServiceKey {
  public typealias Value = MapConductorFoundation::MapViewHolderAccess
}
@_Concurrency::MainActor final public class MapViewScope {
  @_Concurrency::MainActor final public let markerCollector: MapConductorFoundation::OverlayCollector<MapConductorFoundation::MarkerState>
  @_Concurrency::MainActor final public let circleCollector: MapConductorFoundation::OverlayCollector<MapConductorFoundation::CircleState>
  @_Concurrency::MainActor final public let polylineCollector: MapConductorFoundation::OverlayCollector<MapConductorFoundation::PolylineState>
  @_Concurrency::MainActor final public let polygonCollector: MapConductorFoundation::OverlayCollector<MapConductorFoundation::PolygonState>
  @_Concurrency::MainActor final public let groundImageCollector: MapConductorFoundation::OverlayCollector<MapConductorFoundation::GroundImageState>
  @_Concurrency::MainActor final public let rasterLayerCollector: MapConductorFoundation::OverlayCollector<MapConductorFoundation::RasterLayerState>
  @_Concurrency::MainActor final public let markerAnimations: MapConductorFoundation::MarkerAnimationStore
  @_Concurrency::MainActor final public var markerTilingOptions: MapConductorFoundation::MarkerTilingOptions {
    get
  }
  @_Concurrency::MainActor final public var polylineTilingOptions: MapConductorFoundation::PolylineTilingOptions {
    get
  }
  @_Concurrency::MainActor final public var circleTilingOptions: MapConductorFoundation::CircleTilingOptions {
    get
  }
  @_Concurrency::MainActor public init()
  @_Concurrency::MainActor final public func clear()
  @objc deinit
}
@available(*, deprecated, renamed: "MapViewScope")
public typealias MapOverlayScope = MapConductorFoundation::MapViewScope
public enum InitState {
  case NotStarted
  case Initializing
  case SdkInitialized
  case MapViewCreated
  case MapCreating
  case MapCreated
  case MapLoaded
  case Failed
  public static func == (a: MapConductorFoundation::InitState, b: MapConductorFoundation::InitState) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public protocol MapViewStateProtocol : Combine::ObservableObject {
  associatedtype ActualMapDesignType
  var id: Swift::String { get }
  var cameraPosition: MapConductorFoundation::MapCameraPosition { get }
  var mapDesignType: Self.ActualMapDesignType { get set }
  var uiSettings: MapConductorFoundation::MapUISettings { get set }
  var serviceRegistry: MapConductorFoundation::MutableMapServiceRegistry { get }
  func moveCameraTo(cameraPosition: MapConductorFoundation::MapCameraPosition, durationMillis: MapConductorFoundation::Long?)
  func moveCameraTo(position: MapConductorFoundation::GeoPoint, durationMillis: MapConductorFoundation::Long?)
  func fitBounds(bounds: MapConductorFoundation::GeoRectBounds, padding: Swift::Int)
  func getMapViewHolder() -> MapConductorFoundation::AnyMapViewHolder?
}
extension MapConductorFoundation::MapViewStateProtocol {
  public func moveCameraTo(cameraPosition: MapConductorFoundation::MapCameraPosition)
  public func moveCameraTo(position: MapConductorFoundation::GeoPoint)
}
open class MapViewState<ActualMapDesignType> : Combine::ObservableObject, MapConductorFoundation::MapViewStateProtocol {
  final public let serviceRegistry: MapConductorFoundation::MutableMapServiceRegistry
  public var attachedMapController: (any MapConductorFoundation::MapViewControllerProtocol)? {
    get
  }
  public init(id: Swift::String = UUID().uuidString, initialCameraPosition: MapConductorFoundation::MapCameraPosition = .Default, uiSettings: MapConductorFoundation::MapUISettings = MapUISettings(), optimisticCameraUpdate: Swift::Bool = false)
  open var id: Swift::String {
    get
  }
  open var cameraPosition: MapConductorFoundation::MapCameraPosition {
    get
  }
  open var mapDesignType: ActualMapDesignType {
    get
    set
  }
  open var uiSettings: MapConductorFoundation::MapUISettings {
    get
    set
  }
  public func attachController(_ controller: (any MapConductorFoundation::MapViewControllerProtocol)?, moveToInitialCamera: Swift::Bool = true)
  public func detachController()
  public func setCameraPositionInternal(_ cameraPosition: MapConductorFoundation::MapCameraPosition)
  open func moveCameraTo(cameraPosition: MapConductorFoundation::MapCameraPosition, durationMillis: MapConductorFoundation::Long? = 0)
  open func moveCameraTo(position: MapConductorFoundation::GeoPoint, durationMillis: MapConductorFoundation::Long? = 0)
  open func fitBounds(bounds: MapConductorFoundation::GeoRectBounds, padding: Swift::Int)
  open func getMapViewHolder() -> MapConductorFoundation::AnyMapViewHolder?
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
  @objc deinit
}
public protocol MapOverlayProtocol : AnyObject {
  associatedtype DataType
  var flow: Combine::CurrentValueSubject<[Swift::String : Self.DataType], Swift::Never> { get }
  func render(data: [Swift::String : Self.DataType], controller: any MapConductorFoundation::MapViewControllerProtocol) async
}
final public class MapOverlayRegistry {
  public init()
  final public func register(overlay: any MapConductorFoundation::MapOverlayProtocol)
  final public func getAll() -> [any MapConductorFoundation::MapOverlayProtocol]
  @objc deinit
}
public protocol MapViewStyle {
  var key: Swift::String { get }
  func install(host: any MapConductorFoundation::MapStyleHost) -> MapConductorFoundation::MapStyleInstallation
}
public struct MapStyleInstallation {
  public init(dispose: @escaping () -> Swift::Void, update: @escaping (any MapConductorFoundation::MapViewStyle) -> Swift::Bool = { _ in false })
  public func dispose()
  public func update(_ next: any MapConductorFoundation::MapViewStyle) -> Swift::Bool
  public static let none: MapConductorFoundation::MapStyleInstallation
}
public protocol MapStyleHost : AnyObject {
  var serviceRegistry: any MapConductorFoundation::MapServiceRegistry { get }
  var tileServer: MapConductorFoundation::LocalTileServer { get }
  var vectorStyleUrl: Swift::String? { get }
  func onStyleLoaded(_ block: @escaping () -> Swift::Void) -> MapConductorFoundation::MapStyleInstallation
  func upsertRaster(_ state: MapConductorFoundation::RasterLayerState)
  func removeRaster(id: Swift::String)
  func report(_ diagnostics: [Swift::String])
}
extension MapConductorFoundation::MapStyleHost {
  public var vectorStyleUrl: Swift::String? {
    get
  }
}
public protocol RasterLayerMounting : AnyObject {
  func upsert(state: MapConductorFoundation::RasterLayerState) async
  func removeById(_ id: Swift::String) async
}
final public class MapViewStyleHost : MapConductorFoundation::MapStyleHost {
  final public let serviceRegistry: any MapConductorFoundation::MapServiceRegistry
  public init(serviceRegistry: any MapConductorFoundation::MapServiceRegistry)
  @objc deinit
  final public func apply(_ style: (any MapConductorFoundation::MapViewStyle)?, onDiagnostics: (([Swift::String]) -> Swift::Void)? = nil)
  final public func dispose()
  final public func notifyStyleLoaded()
  final public var tileServer: MapConductorFoundation::LocalTileServer {
    get
  }
  final public var vectorStyleUrl: Swift::String? {
    get
  }
  final public func onStyleLoaded(_ block: @escaping () -> Swift::Void) -> MapConductorFoundation::MapStyleInstallation
  final public func upsertRaster(_ state: MapConductorFoundation::RasterLayerState)
  final public func removeRaster(id: Swift::String)
  final public func report(_ diagnostics: [Swift::String])
}
extension MapConductorFoundation::MapViewCoordinatorBase {
  @_Concurrency::MainActor public func applyStyle(_ style: (any MapConductorFoundation::MapViewStyle)?, onDiagnostics: (([Swift::String]) -> Swift::Void)? = nil)
  @_Concurrency::MainActor public func disposeStyle()
  @_Concurrency::MainActor public func notifyStyleLoaded()
}
public enum ScreenProjectionRequirement {
  @discardableResult
  public static func check(registry: any MapConductorFoundation::MapServiceRegistry, provider: Swift::String, feature: Swift::String) -> Swift::Bool
}
public enum StyleMutation : Swift::Equatable, Swift::Sendable {
  case setPaint(layerId: Swift::String, key: Swift::String, value: Swift::String, previous: Swift::String)
  case setLayout(layerId: Swift::String, key: Swift::String, value: Swift::String, previous: Swift::String)
  case setFilter(layerId: Swift::String, value: Swift::String, previous: Swift::String)
  case setZoomRange(layerId: Swift::String, minZoom: Swift::Double?, maxZoom: Swift::Double?, previousMinZoom: Swift::Double?, previousMaxZoom: Swift::Double?)
  case addLayer(layerId: Swift::String, layer: Swift::String, beforeId: Swift::String?)
  case removeLayer(layerId: Swift::String)
  public var layerId: Swift::String {
    get
  }
  public var target: Swift::String {
    get
  }
  public var propertyName: Swift::String {
    get
  }
  public func reversed() -> MapConductorFoundation::StyleMutation?
  public static func parseList(_ json: Swift::String) -> [MapConductorFoundation::StyleMutation]
  public static func jsonText(of value: Any?) -> Swift::String
  public static func == (a: MapConductorFoundation::StyleMutation, b: MapConductorFoundation::StyleMutation) -> Swift::Bool
}
public protocol VectorStyleMutationSupport : AnyObject {
  func apply(_ mutations: [MapConductorFoundation::StyleMutation]) -> [MapConductorFoundation::StyleMutation]
  func clear()
}
public enum VectorStyleMutationSupportKey : MapConductorFoundation::MapServiceKey {
  public typealias Value = MapConductorFoundation::VectorStyleMutationSupport
}
final public class StyleMutationStore : MapConductorFoundation::VectorStyleMutationSupport, @unchecked Swift::Sendable {
  public init(applyNow: @escaping ([MapConductorFoundation::StyleMutation]) -> [MapConductorFoundation::StyleMutation])
  final public func apply(_ mutations: [MapConductorFoundation::StyleMutation]) -> [MapConductorFoundation::StyleMutation]
  final public func clear()
  final public func onStyleLoaded()
  final public var applied: [MapConductorFoundation::StyleMutation] {
    get
  }
  @objc deinit
}
public protocol VectorStyleSupport : AnyObject {
  func showStyle(url: Swift::String, attributionRules: [MapConductorFoundation::AttributionRule])
  func clearStyle()
  var currentStyleUrl: Swift::String? { get }
}
extension MapConductorFoundation::VectorStyleSupport {
  public var currentStyleUrl: Swift::String? {
    get
  }
}
public enum VectorStyleSupportKey : MapConductorFoundation::MapServiceKey {
  public typealias Value = MapConductorFoundation::VectorStyleSupport
}
final public class VectorStyleAsDesign<State> : MapConductorFoundation::VectorStyleSupport where State : MapConductorFoundation::MapViewStateProtocol {
  public init(state: State, designId: @escaping (State.ActualMapDesignType) -> Swift::String, urlOf: ((State.ActualMapDesignType) -> Swift::String?)? = nil, designFor: @escaping (_ url: Swift::String, _ attributionRules: [MapConductorFoundation::AttributionRule]) -> State.ActualMapDesignType)
  final public var currentStyleUrl: Swift::String? {
    get
  }
  final public func showStyle(url: Swift::String, attributionRules: [MapConductorFoundation::AttributionRule])
  final public func clearStyle()
  @objc deinit
}
extension MapConductorFoundation::MapViewHolderProtocol {
  public func buildVisibleRegion(inset: CoreFoundation::CGFloat = 0, requireAllCorners: Swift::Bool = true) -> MapConductorFoundation::VisibleRegion?
  public func buildVisibleRegion(size: CoreFoundation::CGSize, inset: CoreFoundation::CGFloat = 0, requireAllCorners: Swift::Bool = true) -> MapConductorFoundation::VisibleRegion?
  public func viewportSizePx() -> CoreFoundation::CGSize?
}
open class AbstractMarkerController<ActualMarker, Renderer> : MapConductorFoundation::OverlayControllerProtocol, MapConductorFoundation::SlottedOverlayController where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol {
  public typealias StateType = MapConductorFoundation::MarkerState
  public typealias EntityType = MapConductorFoundation::MarkerEntity<ActualMarker>
  public typealias EventType = MapConductorFoundation::MarkerState
  final public let markerManager: MapConductorFoundation::MarkerManager<ActualMarker>
  open var renderer: Renderer
  final public let zIndex: Swift::Int
  public var clickListener: ((MapConductorFoundation::MarkerState) -> Swift::Void)?
  public var dragStartListener: MapConductorFoundation::OnMarkerEventHandler?
  public var dragListener: MapConductorFoundation::OnMarkerEventHandler?
  public var dragEndListener: MapConductorFoundation::OnMarkerEventHandler?
  public var animateStartListener: MapConductorFoundation::OnMarkerEventHandler?
  public var animateEndListener: MapConductorFoundation::OnMarkerEventHandler?
  public init(markerManager: MapConductorFoundation::MarkerManager<ActualMarker>, renderer: Renderer, clickListener: ((MapConductorFoundation::MarkerState) -> Swift::Void)? = nil)
  public func dispatchClick(state: MapConductorFoundation::MarkerState)
  public func dispatchDragStart(state: MapConductorFoundation::MarkerState)
  public func dispatchDrag(state: MapConductorFoundation::MarkerState)
  public func dispatchDragEnd(state: MapConductorFoundation::MarkerState)
  public func dispatchAnimateStart(state: MapConductorFoundation::MarkerState)
  public func dispatchAnimateEnd(state: MapConductorFoundation::MarkerState)
  open func setDraggingState(markerState: MapConductorFoundation::MarkerState, dragging: Swift::Bool)
  public func isDragging(_ markerState: MapConductorFoundation::MarkerState) -> Swift::Bool
  open func add(data: [MapConductorFoundation::MarkerState]) async
  open func update(state: MapConductorFoundation::MarkerState) async
  open func clear() async
  open func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  open func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::MarkerEntity<ActualMarker>?
  open func destroy()
  public var kind: MapConductorFoundation::OverlayKind {
    get
  }
  public func hasId(_ id: Swift::String) -> Swift::Bool
  public func resolveTap(position _: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::OverlayHit?
  @objc deinit
}
open class AbstractViewportStrategy<ActualMarker> : MapConductorFoundation::AbstractMarkerRenderingStrategy<ActualMarker> {
  public init(semaphore: MapConductorFoundation::AsyncSemaphore = AsyncSemaphore(1), geocell: any MapConductorFoundation::HexGeocellProtocol = HexGeocell.defaultGeocell())
  override open func onAdd<Renderer>(data: [MapConductorFoundation::MarkerState], viewport: MapConductorFoundation::GeoRectBounds, renderer: Renderer) async -> Swift::Bool where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
  override open func onUpdate<Renderer>(state: MapConductorFoundation::MarkerState, viewport: MapConductorFoundation::GeoRectBounds, renderer: Renderer) async -> Swift::Bool where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
  override open func clear()
  @objc deinit
}
final public class AsyncSemaphore {
  public init(_ permits: Swift::Int)
  final public func withPermit<T>(_ operation: () async throws -> T) async rethrows -> T
  @objc deinit
}
final public class ColorDefaultIcon : MapConductorFoundation::MarkerIconProtocol {
  public static let defaultIconSize: CoreFoundation::CGFloat
  public static let defaultStrokeWidth: CoreFoundation::CGFloat
  public static let defaultFillColor: UIKit::UIColor
  public static let defaultStrokeColor: UIKit::UIColor
  public static let defaultLabelTextSize: CoreFoundation::CGFloat
  public static let defaultLabelTextColor: UIKit::UIColor
  public static let defaultLabelStrokeColor: UIKit::UIColor
  public static let defaultLabelTypeFace: UIKit::UIFont
  public static let defaultInfoAnchor: CoreFoundation::CGPoint
  public static let defaultLabelPosition: Swift::String
  public static let defaultLabelWritingMode: Swift::String
  final public let scale: CoreFoundation::CGFloat
  final public let anchor: CoreFoundation::CGPoint
  final public let iconSize: CoreFoundation::CGFloat
  final public let infoAnchor: CoreFoundation::CGPoint
  final public let debug: Swift::Bool
  final public let labelPosition: Swift::String
  final public let labelWritingMode: Swift::String
  public init(fillColor: UIKit::UIColor = defaultFillColor, strokeColor: UIKit::UIColor = defaultStrokeColor, strokeWidth: CoreFoundation::CGFloat = defaultStrokeWidth, scale: CoreFoundation::CGFloat = 1.0, label: Swift::String? = nil, labelTextColor: UIKit::UIColor? = defaultLabelTextColor, labelTextSize: CoreFoundation::CGFloat = defaultLabelTextSize, labelTypeFace: UIKit::UIFont = defaultLabelTypeFace, labelStrokeColor: UIKit::UIColor = defaultLabelStrokeColor, labelPosition: Swift::String = defaultLabelPosition, labelWritingMode: Swift::String = defaultLabelWritingMode, infoAnchor: CoreFoundation::CGPoint = defaultInfoAnchor, iconSize: CoreFoundation::CGFloat = defaultIconSize, debug: Swift::Bool = false)
  final public func toBitmapIcon() -> MapConductorFoundation::BitmapIcon
  final public func hashCode() -> Swift::Int
  final public func copy(fillColor: UIKit::UIColor? = nil, strokeColor: UIKit::UIColor? = nil, strokeWidth: CoreFoundation::CGFloat? = nil, scale: CoreFoundation::CGFloat? = nil, label: Swift::String? = nil, labelTextColor: UIKit::UIColor? = nil, labelTextSize: CoreFoundation::CGFloat? = nil, labelTypeFace: UIKit::UIFont? = nil, labelStrokeColor: UIKit::UIColor? = nil, labelPosition: Swift::String? = nil, labelWritingMode: Swift::String? = nil, iconSize: CoreFoundation::CGFloat? = nil, debug: Swift::Bool? = nil) -> MapConductorFoundation::ColorDefaultIcon
  @objc deinit
}
public typealias DefaultMarkerIcon = MapConductorFoundation::ColorDefaultIcon
public protocol MarkerDragSurface : AnyObject {
  var isScrollEnabled: Swift::Bool { get set }
  func geoPoint(atScreenPoint point: CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint?
}
public protocol MarkerEventHostProtocol : AnyObject {
  func markerId(atScreenPoint point: CoreFoundation::CGPoint) -> Swift::String?
  func markerState(for id: Swift::String) -> MapConductorFoundation::MarkerState?
  func handleTiledMarkerTap(atScreenPoint point: CoreFoundation::CGPoint) -> Swift::Bool
  func dispatchClick(state: MapConductorFoundation::MarkerState)
  func dispatchDragStart(state: MapConductorFoundation::MarkerState)
  func dispatchDrag(state: MapConductorFoundation::MarkerState)
  func dispatchDragEnd(state: MapConductorFoundation::MarkerState)
  func onUpdateInfoBubble(_ markerId: Swift::String)
}
@_Concurrency::MainActor open class DefaultMarkerEventController {
  @_Concurrency::MainActor public init(surface: (any MapConductorFoundation::MarkerDragSurface)?, host: any MapConductorFoundation::MarkerEventHostProtocol)
  @_Concurrency::MainActor open func handleTap(at point: CoreFoundation::CGPoint) -> Swift::Bool
  @_Concurrency::MainActor open func handleLongPress(state recognizerState: MapConductorFoundation::MarkerDragGestureState, at point: CoreFoundation::CGPoint) -> Swift::Bool
  @_Concurrency::MainActor open func unbind()
  @objc deinit
}
public enum MarkerDragGestureState {
  case began
  case changed
  case ended
  case cancelled
  case other
  public static func == (a: MapConductorFoundation::MarkerDragGestureState, b: MapConductorFoundation::MarkerDragGestureState) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
final public class ImageDefaultIcon : MapConductorFoundation::MarkerIconProtocol {
  public static let defaultIconSize: CoreFoundation::CGFloat
  public static let defaultStrokeWidth: CoreFoundation::CGFloat
  public static let defaultStrokeColor: UIKit::UIColor
  public static let defaultLabelTextSize: CoreFoundation::CGFloat
  public static let defaultLabelTextColor: UIKit::UIColor
  public static let defaultLabelStrokeColor: UIKit::UIColor
  public static let defaultLabelTypeFace: UIKit::UIFont
  public static let defaultInfoAnchor: CoreFoundation::CGPoint
  public static let defaultLabelPosition: Swift::String
  public static let defaultAnchor: CoreFoundation::CGPoint
  final public let scale: CoreFoundation::CGFloat
  final public let anchor: CoreFoundation::CGPoint
  final public let iconSize: CoreFoundation::CGFloat
  final public let infoAnchor: CoreFoundation::CGPoint
  final public let debug: Swift::Bool
  final public let strokeColor: UIKit::UIColor
  final public let strokeWidth: CoreFoundation::CGFloat
  final public let label: Swift::String?
  final public let labelTextColor: UIKit::UIColor?
  final public let labelTextSize: CoreFoundation::CGFloat
  final public let labelTypeFace: UIKit::UIFont
  final public let labelStrokeColor: UIKit::UIColor
  final public let labelPosition: Swift::String
  public init(backgroundImage: UIKit::UIImage, strokeColor: UIKit::UIColor = defaultStrokeColor, strokeWidth: CoreFoundation::CGFloat = defaultStrokeWidth, scale: CoreFoundation::CGFloat = 1.0, label: Swift::String? = nil, labelTextColor: UIKit::UIColor? = defaultLabelTextColor, labelTextSize: CoreFoundation::CGFloat = defaultLabelTextSize, labelTypeFace: UIKit::UIFont = defaultLabelTypeFace, labelStrokeColor: UIKit::UIColor = defaultLabelStrokeColor, labelPosition: Swift::String = defaultLabelPosition, infoAnchor: CoreFoundation::CGPoint = defaultInfoAnchor, iconSize: CoreFoundation::CGFloat = defaultIconSize, debug: Swift::Bool = false)
  final public func toBitmapIcon() -> MapConductorFoundation::BitmapIcon
  final public func hashCode() -> Swift::Int
  final public func copy(backgroundImage: UIKit::UIImage? = nil, strokeColor: UIKit::UIColor? = nil, strokeWidth: CoreFoundation::CGFloat? = nil, scale: CoreFoundation::CGFloat? = nil, label: Swift::String? = nil, labelTextColor: UIKit::UIColor? = nil, labelTextSize: CoreFoundation::CGFloat? = nil, labelTypeFace: UIKit::UIFont? = nil, labelStrokeColor: UIKit::UIColor? = nil, labelPosition: Swift::String? = nil, iconSize: CoreFoundation::CGFloat? = nil, debug: Swift::Bool? = nil) -> MapConductorFoundation::ImageDefaultIcon
  @objc deinit
}
@_hasMissingDesignatedInitializers final public class ImageIcon : MapConductorFoundation::MarkerIconProtocol {
  public static let defaultIconSize: CoreFoundation::CGFloat
  public static let defaultAnchor: CoreFoundation::CGPoint
  public static let defaultInfoAnchor: CoreFoundation::CGPoint
  final public let iconSize: CoreFoundation::CGFloat
  final public let scale: CoreFoundation::CGFloat
  final public let anchor: CoreFoundation::CGPoint
  final public let infoAnchor: CoreFoundation::CGPoint
  final public let debug: Swift::Bool
  final public let label: Swift::String?
  final public let labelTextColor: UIKit::UIColor?
  final public let labelTextSize: CoreFoundation::CGFloat
  final public let labelTypeFace: UIKit::UIFont
  final public let labelStrokeColor: UIKit::UIColor
  final public let labelPosition: Swift::String
  final public let labelWritingMode: Swift::String
  final public let imageUrl: Foundation::URL?
  convenience public init(image: UIKit::UIImage, iconSize: CoreFoundation::CGFloat = defaultIconSize, scale: CoreFoundation::CGFloat = 1.0, anchor: CoreFoundation::CGPoint = defaultAnchor, infoAnchor: CoreFoundation::CGPoint = defaultInfoAnchor, debug: Swift::Bool = false, label: Swift::String? = nil, labelTextColor: UIKit::UIColor? = ColorDefaultIcon.defaultLabelTextColor, labelTextSize: CoreFoundation::CGFloat = ColorDefaultIcon.defaultLabelTextSize, labelTypeFace: UIKit::UIFont = ColorDefaultIcon.defaultLabelTypeFace, labelStrokeColor: UIKit::UIColor = ColorDefaultIcon.defaultLabelStrokeColor, labelPosition: Swift::String = ColorDefaultIcon.defaultLabelPosition, labelWritingMode: Swift::String = ColorDefaultIcon.defaultLabelWritingMode)
  convenience public init(imageUrl: Foundation::URL, iconSize: CoreFoundation::CGFloat = defaultIconSize, scale: CoreFoundation::CGFloat = 1.0, anchor: CoreFoundation::CGPoint = defaultAnchor, infoAnchor: CoreFoundation::CGPoint = defaultInfoAnchor, debug: Swift::Bool = false, label: Swift::String? = nil, labelTextColor: UIKit::UIColor? = ColorDefaultIcon.defaultLabelTextColor, labelTextSize: CoreFoundation::CGFloat = ColorDefaultIcon.defaultLabelTextSize, labelTypeFace: UIKit::UIFont = ColorDefaultIcon.defaultLabelTypeFace, labelStrokeColor: UIKit::UIColor = ColorDefaultIcon.defaultLabelStrokeColor, labelPosition: Swift::String = ColorDefaultIcon.defaultLabelPosition, labelWritingMode: Swift::String = ColorDefaultIcon.defaultLabelWritingMode)
  final public func toBitmapIcon() -> MapConductorFoundation::BitmapIcon
  final public func hashCode() -> Swift::Int
  final public func copy(image: UIKit::UIImage? = nil, iconSize: CoreFoundation::CGFloat? = nil, scale: CoreFoundation::CGFloat? = nil, anchor: CoreFoundation::CGPoint? = nil, infoAnchor: CoreFoundation::CGPoint? = nil, debug: Swift::Bool? = nil, label: Swift::String? = nil, labelTextColor: UIKit::UIColor? = nil, labelTextSize: CoreFoundation::CGFloat? = nil, labelTypeFace: UIKit::UIFont? = nil, labelStrokeColor: UIKit::UIColor? = nil, labelPosition: Swift::String? = nil, labelWritingMode: Swift::String? = nil) -> MapConductorFoundation::ImageIcon
  @objc deinit
}
public struct MarkerAnimationOverlayEntry {
  public let id: Swift::String
  public let state: MapConductorFoundation::MarkerState
  public let icon: MapConductorFoundation::BitmapIcon
  public let animation: MapConductorFoundation::MarkerAnimation
  public let duration: CoreFoundation::CFTimeInterval
  public let onFinished: () -> Swift::Void
  public init(id: Swift::String, state: MapConductorFoundation::MarkerState, icon: MapConductorFoundation::BitmapIcon, animation: MapConductorFoundation::MarkerAnimation, duration: CoreFoundation::CFTimeInterval, onFinished: @escaping () -> Swift::Void)
}
@_Concurrency::MainActor public protocol MarkerAnimationOverlayHost : AnyObject {
  @_Concurrency::MainActor func start(_ entry: MapConductorFoundation::MarkerAnimationOverlayEntry)
}
@_Concurrency::MainActor final public class MarkerAnimationOverlayCoordinator : MapConductorFoundation::MarkerAnimationOverlayHost {
  public typealias Projection = (any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?
  @_Concurrency::MainActor final public let store: MapConductorFoundation::MarkerAnimationStore
  @_Concurrency::MainActor public init(container: UIKit::UIView, project: @escaping MapConductorFoundation::MarkerAnimationOverlayCoordinator.MapConductorFoundation::Projection, projectionGate: @escaping () -> Swift::Bool = { true }, store: MapConductorFoundation::MarkerAnimationStore? = nil)
  @_Concurrency::MainActor final public func start(_ entry: MapConductorFoundation::MarkerAnimationOverlayEntry)
  @_Concurrency::MainActor final public func unbind()
  @objc deinit
}
final public class MarkerAnimationRunner {
  public init(duration: CoreFoundation::CFTimeInterval, pointAtProgress: @escaping (CoreFoundation::CGFloat) -> MapConductorFoundation::GeoPoint, onUpdate: @escaping (MapConductorFoundation::GeoPoint) -> Swift::Void, onCompletion: @escaping () -> Swift::Void)
  convenience public init(duration: CoreFoundation::CFTimeInterval, pathPoints: [MapConductorFoundation::GeoPoint], onUpdate: @escaping (MapConductorFoundation::GeoPoint) -> Swift::Void, onCompletion: @escaping () -> Swift::Void)
  final public func start()
  final public func stop()
  public static func makeLinearPath(start: MapConductorFoundation::GeoPoint, target: MapConductorFoundation::GeoPoint) -> [MapConductorFoundation::GeoPoint]
  public static func makeEaseOutBounceSamples(start: MapConductorFoundation::GeoPoint, target: MapConductorFoundation::GeoPoint, samples: Swift::Int = 30) -> [MapConductorFoundation::GeoPoint]
  @objc deinit
}
@_Concurrency::MainActor final public class MarkerAnimationStore : MapConductorFoundation::MarkerAnimationOverlayHost {
  @_Concurrency::MainActor final public var entries: [MapConductorFoundation::MarkerAnimationOverlayEntry] {
    get
  }
  @_Concurrency::MainActor public init()
  @_Concurrency::MainActor final public func start(_ entry: MapConductorFoundation::MarkerAnimationOverlayEntry)
  @_Concurrency::MainActor final public func finishAll()
  @discardableResult
  @_Concurrency::MainActor final public func observe(_ handler: @escaping ([MapConductorFoundation::MarkerAnimationOverlayEntry]) -> Swift::Void) -> Swift::Int
  @_Concurrency::MainActor final public func removeObserver(_ token: Swift::Int)
  @objc deinit
}
public protocol MarkerEntityProtocol {
  associatedtype ActualMarker
  var marker: Self.ActualMarker? { get set }
  var state: MapConductorFoundation::MarkerState { get }
  var fingerPrint: MapConductorFoundation::MarkerFingerPrint { get }
  var visible: Swift::Bool { get set }
  var isRendered: Swift::Bool { get set }
  var tiling: Swift::Bool { get set }
}
final public class MarkerEntity<ActualMarker> : MapConductorFoundation::MarkerEntityProtocol {
  final public var marker: ActualMarker?
  final public let state: MapConductorFoundation::MarkerState
  final public let fingerPrint: MapConductorFoundation::MarkerFingerPrint
  final public var visible: Swift::Bool
  final public var isRendered: Swift::Bool
  final public var tiling: Swift::Bool
  public init(marker: ActualMarker?, state: MapConductorFoundation::MarkerState, visible: Swift::Bool = true, isRendered: Swift::Bool = false, tiling: Swift::Bool = false)
  @objc deinit
}
public enum MarkerHitTest {
  public static func hitsIcon(touchScreen: CoreFoundation::CGPoint, markerScreen: CoreFoundation::CGPoint, state: MapConductorFoundation::MarkerState, defaultIcon: any MapConductorFoundation::MarkerIconProtocol = DefaultMarkerIcon()) -> Swift::Bool
}
public protocol MarkerIconProtocol {
  var scale: CoreFoundation::CGFloat { get }
  var anchor: CoreFoundation::CGPoint { get }
  var iconSize: CoreFoundation::CGFloat { get }
  var infoAnchor: CoreFoundation::CGPoint { get }
  var debug: Swift::Bool { get }
  func toBitmapIcon() -> MapConductorFoundation::BitmapIcon
  func hashCode() -> Swift::Int
}
public struct BitmapIcon : MapConductorFoundation::MarkerIconProtocol, Swift::Equatable, Swift::Hashable {
  public let bitmap: UIKit::UIImage
  public let anchor: CoreFoundation::CGPoint
  public let size: CoreFoundation::CGSize
  public let scale: CoreFoundation::CGFloat
  public let iconSize: CoreFoundation::CGFloat
  public let infoAnchor: CoreFoundation::CGPoint
  public let debug: Swift::Bool
  public init(bitmap: UIKit::UIImage, anchor: CoreFoundation::CGPoint = CGPoint(x: 0.5, y: 1.0), size: CoreFoundation::CGSize? = nil, scale: CoreFoundation::CGFloat = 1.0, iconSize: CoreFoundation::CGFloat? = nil, infoAnchor: CoreFoundation::CGPoint = CGPoint(x: 0.5, y: 0.0), debug: Swift::Bool = false)
  public func toBitmapIcon() -> MapConductorFoundation::BitmapIcon
  public func hashCode() -> Swift::Int
  public func toByteArray() -> [Swift::UInt8]
  public static func == (a: MapConductorFoundation::BitmapIcon, b: MapConductorFoundation::BitmapIcon) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public enum MarkerIngestionEngine {
  public struct Result {
    public let tiledDataChanged: Swift::Bool
    public let hasTiledMarkers: Swift::Bool
    public let tiledAdded: [MapConductorFoundation::MarkerState]
    public init(tiledDataChanged: Swift::Bool, hasTiledMarkers: Swift::Bool, tiledAdded: [MapConductorFoundation::MarkerState] = [])
  }
  @_Concurrency::MainActor public static func ingest<ActualMarker, Renderer>(data: [MapConductorFoundation::MarkerState], markerManager: MapConductorFoundation::MarkerManager<ActualMarker>, renderer: Renderer, defaultMarkerIcon: MapConductorFoundation::BitmapIcon, tilingEnabled: Swift::Bool, tiledMarkerIds: inout Swift::Set<Swift::String>, shouldTile: (MapConductorFoundation::MarkerState) -> Swift::Bool) async -> MapConductorFoundation::MarkerIngestionEngine.MapConductorFoundation::Result where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
}
public struct MarkerManagerStats : Swift::Sendable, Swift::Hashable {
  public let entityCount: Swift::Int
  public let hasSpatialIndex: Swift::Bool
  public let spatialIndexInitialized: Swift::Bool
  public let estimatedMemoryKB: Swift::Int
  public static func == (a: MapConductorFoundation::MarkerManagerStats, b: MapConductorFoundation::MarkerManagerStats) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
final public class MarkerManager<ActualMarker> {
  final public let minMarkerCount: Swift::Int
  public init(geocell: any MapConductorFoundation::HexGeocellProtocol = HexGeocell.defaultGeocell(), minMarkerCount: Swift::Int = 2000)
  final public func getEntity(_ id: Swift::String) -> MapConductorFoundation::MarkerEntity<ActualMarker>?
  final public func hasEntity(_ id: Swift::String) -> Swift::Bool
  @discardableResult
  final public func removeEntity(_ id: Swift::String) -> MapConductorFoundation::MarkerEntity<ActualMarker>?
  final public func registerEntity(_ entity: MapConductorFoundation::MarkerEntity<ActualMarker>)
  final public func updateEntity(_ entity: MapConductorFoundation::MarkerEntity<ActualMarker>)
  final public func metersPerPixel(position: any MapConductorFoundation::GeoPointProtocol, zoom: Swift::Double, pixels: Swift::Double, tileSize: Swift::Int = 256) -> Swift::Double
  final public func findNearest(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::MarkerEntity<ActualMarker>?
  final public func allEntities() -> [MapConductorFoundation::MarkerEntity<ActualMarker>]
  final public func findMarkersInBounds(_ bounds: MapConductorFoundation::GeoRectBounds) -> [MapConductorFoundation::MarkerEntity<ActualMarker>]
  final public func findMarkersInBounds(_ bounds: MapConductorFoundation::GeoRectBounds, minSeparationDegrees: Swift::Double) -> [MapConductorFoundation::MarkerEntity<ActualMarker>]
  final public func getMemoryStats() -> MapConductorFoundation::MarkerManagerStats
  final public func clear()
  final public func destroy()
  final public var isDestroyed: Swift::Bool {
    get
  }
  public static func defaultManager() -> MapConductorFoundation::MarkerManager<ActualMarker>
  public static func defaultManager(geocell: any MapConductorFoundation::HexGeocellProtocol) -> MapConductorFoundation::MarkerManager<ActualMarker>
  public static func defaultManager(geocell: (any MapConductorFoundation::HexGeocellProtocol)? = nil, minMarkerCount: Swift::Int = 2000) -> MapConductorFoundation::MarkerManager<ActualMarker>
  @objc deinit
}
@_Concurrency::MainActor public protocol MarkerOverlayRendererProtocol {
  associatedtype ActualMarker
  @_Concurrency::MainActor var animateStartListener: MapConductorFoundation::OnMarkerEventHandler? { get set }
  @_Concurrency::MainActor var animateEndListener: MapConductorFoundation::OnMarkerEventHandler? { get set }
  @_Concurrency::MainActor func onAdd(data: [MapConductorFoundation::MarkerOverlayAddParams]) async -> [Self.ActualMarker?]
  @_Concurrency::MainActor func onChange(data: [MapConductorFoundation::MarkerOverlayChangeParams<Self.ActualMarker>]) async -> [Self.ActualMarker?]
  @_Concurrency::MainActor func onRemove(data: [MapConductorFoundation::MarkerEntity<Self.ActualMarker>]) async
  @_Concurrency::MainActor func onAnimate(entity: MapConductorFoundation::MarkerEntity<Self.ActualMarker>) async
  @_Concurrency::MainActor func onPostProcess() async
  @_Concurrency::MainActor func unbind()
}
extension MapConductorFoundation::MarkerOverlayRendererProtocol {
  @_Concurrency::MainActor public func unbind()
}
public struct MarkerOverlayAddParams {
  public let state: MapConductorFoundation::MarkerState
  public let bitmapIcon: MapConductorFoundation::BitmapIcon
  public init(state: MapConductorFoundation::MarkerState, bitmapIcon: MapConductorFoundation::BitmapIcon)
}
public struct MarkerOverlayChangeParams<ActualMarker> {
  public let current: MapConductorFoundation::MarkerEntity<ActualMarker>
  public let bitmapIcon: MapConductorFoundation::BitmapIcon
  public let prev: MapConductorFoundation::MarkerEntity<ActualMarker>
  public init(current: MapConductorFoundation::MarkerEntity<ActualMarker>, bitmapIcon: MapConductorFoundation::BitmapIcon, prev: MapConductorFoundation::MarkerEntity<ActualMarker>)
}
public protocol MarkerRenderingStrategyProtocol {
  associatedtype ActualMarker
  var markerManager: MapConductorFoundation::MarkerManager<Self.ActualMarker> { get }
  func clear()
  func onAdd<Renderer>(data: [MapConductorFoundation::MarkerState], viewport: MapConductorFoundation::GeoRectBounds, renderer: Renderer) async -> Swift::Bool where Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol, Self.ActualMarker == Renderer.ActualMarker
  func onUpdate<Renderer>(state: MapConductorFoundation::MarkerState, viewport: MapConductorFoundation::GeoRectBounds, renderer: Renderer) async -> Swift::Bool where Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol, Self.ActualMarker == Renderer.ActualMarker
  func onCameraChanged<Renderer>(mapCameraPosition: MapConductorFoundation::MapCameraPosition, renderer: Renderer) async where Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol, Self.ActualMarker == Renderer.ActualMarker
}
public struct AnyMarkerRenderingStrategy<ActualMarker> : MapConductorFoundation::MarkerRenderingStrategyProtocol {
  public let markerManager: MapConductorFoundation::MarkerManager<ActualMarker>
  public init<Strategy>(_ strategy: Strategy) where ActualMarker == Strategy.ActualMarker, Strategy : MapConductorFoundation::MarkerRenderingStrategyProtocol
  public func clear()
  public func onAdd<Renderer>(data: [MapConductorFoundation::MarkerState], viewport: MapConductorFoundation::GeoRectBounds, renderer: Renderer) async -> Swift::Bool where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
  public func onUpdate<Renderer>(state: MapConductorFoundation::MarkerState, viewport: MapConductorFoundation::GeoRectBounds, renderer: Renderer) async -> Swift::Bool where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
  public func onCameraChanged<Renderer>(mapCameraPosition: MapConductorFoundation::MapCameraPosition, renderer: Renderer) async where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
}
@_Concurrency::MainActor public struct AnyMarkerOverlayRenderer<ActualMarker> : MapConductorFoundation::MarkerOverlayRendererProtocol {
  @_Concurrency::MainActor public var animateStartListener: MapConductorFoundation::OnMarkerEventHandler? {
    get
    set
  }
  @_Concurrency::MainActor public var animateEndListener: MapConductorFoundation::OnMarkerEventHandler? {
    get
    set
  }
  @_Concurrency::MainActor public init<Renderer>(_ renderer: Renderer) where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
  @_Concurrency::MainActor public func onAdd(data: [MapConductorFoundation::MarkerOverlayAddParams]) async -> [ActualMarker?]
  @_Concurrency::MainActor public func onChange(data: [MapConductorFoundation::MarkerOverlayChangeParams<ActualMarker>]) async -> [ActualMarker?]
  @_Concurrency::MainActor public func onRemove(data: [MapConductorFoundation::MarkerEntity<ActualMarker>]) async
  @_Concurrency::MainActor public func onAnimate(entity: MapConductorFoundation::MarkerEntity<ActualMarker>) async
  @_Concurrency::MainActor public func onPostProcess() async
}
open class AbstractMarkerRenderingStrategy<ActualMarker> : MapConductorFoundation::MarkerRenderingStrategyProtocol {
  final public let markerManager: MapConductorFoundation::MarkerManager<ActualMarker>
  final public let semaphore: MapConductorFoundation::AsyncSemaphore
  final public let defaultMarkerIcon: MapConductorFoundation::BitmapIcon
  public init(markerManager: MapConductorFoundation::MarkerManager<ActualMarker> = MarkerManager<ActualMarker>(), semaphore: MapConductorFoundation::AsyncSemaphore = AsyncSemaphore(1))
  open func clear()
  open func onAdd<Renderer>(data: [MapConductorFoundation::MarkerState], viewport: MapConductorFoundation::GeoRectBounds, renderer: Renderer) async -> Swift::Bool where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
  open func onUpdate<Renderer>(state: MapConductorFoundation::MarkerState, viewport: MapConductorFoundation::GeoRectBounds, renderer: Renderer) async -> Swift::Bool where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
  open func onCameraChanged<Renderer>(mapCameraPosition: MapConductorFoundation::MapCameraPosition, renderer: Renderer) async where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol
  @objc deinit
}
@_Concurrency::MainActor public protocol MarkerRenderingSupport : AnyObject {
  @discardableResult
  @_Concurrency::MainActor func connect(strategy: Any, markers: [MapConductorFoundation::MarkerState]) -> Swift::Bool
  @_Concurrency::MainActor func syncMarkers(_ markers: [MapConductorFoundation::MarkerState])
  @_Concurrency::MainActor func disconnect()
  @_Concurrency::MainActor func clearMarkers() async
  @_Concurrency::MainActor func beginContentPass()
  @_Concurrency::MainActor func endContentPass()
}
public enum MarkerRenderingSupportKey : MapConductorFoundation::MapServiceKey {
  public typealias Value = any MapConductorFoundation::MarkerRenderingSupport
}
extension MapConductorFoundation::MapServiceRegistry {
  @_Concurrency::MainActor public func clearMarkerRendering() async
}
public enum MarkerAnimation {
  case Drop
  case Bounce
  public static func == (a: MapConductorFoundation::MarkerAnimation, b: MapConductorFoundation::MarkerAnimation) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct MarkerFingerPrint : Swift::Equatable, Swift::Hashable {
  public let id: Swift::Int
  public let icon: Swift::Int?
  public let clickable: Swift::Int
  public let draggable: Swift::Int
  public let latitude: Swift::Int
  public let longitude: Swift::Int
  public let zIndex: Swift::Int?
  public let animation: Swift::Int?
  public static func == (a: MapConductorFoundation::MarkerFingerPrint, b: MapConductorFoundation::MarkerFingerPrint) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public typealias OnMarkerEventHandler = (MapConductorFoundation::MarkerState) -> Swift::Void
final public class MarkerState : Combine::ObservableObject, Swift::Identifiable, Swift::Equatable, Swift::Hashable {
  final public let id: Swift::String
  final public var extra: Any?
  final public let mutations: MapConductorFoundation::StateMutationSignal
  @Combine::Published<(any MapConductorFoundation::MarkerIconProtocol)?> @_projectedValueProperty($icon) final public var icon: (any MapConductorFoundation::MarkerIconProtocol)? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $icon: Combine::Published<(any MapConductorFoundation::MarkerIconProtocol)?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Bool> @_projectedValueProperty($clickable) final public var clickable: Swift::Bool {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $clickable: Combine::Published<Swift::Bool>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Bool> @_projectedValueProperty($draggable) final public var draggable: Swift::Bool {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $draggable: Combine::Published<Swift::Bool>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Int?> @_projectedValueProperty($zIndex) final public var zIndex: Swift::Int? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $zIndex: Combine::Published<Swift::Int?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnMarkerEventHandler?> @_projectedValueProperty($onClick) final public var onClick: MapConductorFoundation::OnMarkerEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onClick: Combine::Published<MapConductorFoundation::OnMarkerEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnMarkerEventHandler?> @_projectedValueProperty($onDragStart) final public var onDragStart: MapConductorFoundation::OnMarkerEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onDragStart: Combine::Published<MapConductorFoundation::OnMarkerEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnMarkerEventHandler?> @_projectedValueProperty($onDrag) final public var onDrag: MapConductorFoundation::OnMarkerEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onDrag: Combine::Published<MapConductorFoundation::OnMarkerEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnMarkerEventHandler?> @_projectedValueProperty($onDragEnd) final public var onDragEnd: MapConductorFoundation::OnMarkerEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onDragEnd: Combine::Published<MapConductorFoundation::OnMarkerEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnMarkerEventHandler?> @_projectedValueProperty($onAnimateStart) final public var onAnimateStart: MapConductorFoundation::OnMarkerEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onAnimateStart: Combine::Published<MapConductorFoundation::OnMarkerEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnMarkerEventHandler?> @_projectedValueProperty($onAnimateEnd) final public var onAnimateEnd: MapConductorFoundation::OnMarkerEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onAnimateEnd: Combine::Published<MapConductorFoundation::OnMarkerEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::GeoPoint> @_projectedValueProperty($position) final public var position: MapConductorFoundation::GeoPoint {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $position: Combine::Published<MapConductorFoundation::GeoPoint>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  final public var onAdded: MapConductorFoundation::OnMarkerEventHandler?
  public init(position: MapConductorFoundation::GeoPoint, id: Swift::String? = nil, extra: Any? = nil, icon: (any MapConductorFoundation::MarkerIconProtocol)? = nil, animation: MapConductorFoundation::MarkerAnimation? = nil, clickable: Swift::Bool = true, draggable: Swift::Bool = false, zIndex: Swift::Int? = nil, onClick: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onDrag: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragEnd: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateEnd: MapConductorFoundation::OnMarkerEventHandler? = nil, onAdded: MapConductorFoundation::OnMarkerEventHandler? = nil)
  convenience public init(position: MapConductorFoundation::GeoPoint, id: Swift::String? = nil, extra: Any? = nil, icon: MapConductorFoundation::DefaultMarkerIcon, animation: MapConductorFoundation::MarkerAnimation? = nil, clickable: Swift::Bool = true, draggable: Swift::Bool = false, zIndex: Swift::Int? = nil, onClick: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onDrag: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragEnd: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateEnd: MapConductorFoundation::OnMarkerEventHandler? = nil, onAdded: MapConductorFoundation::OnMarkerEventHandler? = nil)
  final public func animate(_ animation: MapConductorFoundation::MarkerAnimation?)
  final public func getAnimation() -> MapConductorFoundation::MarkerAnimation?
  final public func copy(id: Swift::String? = nil, position: MapConductorFoundation::GeoPoint? = nil, extra: Any? = nil, icon: (any MapConductorFoundation::MarkerIconProtocol)? = nil, animation: MapConductorFoundation::MarkerAnimation?? = nil, clickable: Swift::Bool? = nil, draggable: Swift::Bool? = nil, zIndex: Swift::Int?? = nil, onClick: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onDrag: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragEnd: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateEnd: MapConductorFoundation::OnMarkerEventHandler? = nil, onAdded: MapConductorFoundation::OnMarkerEventHandler? = nil) -> MapConductorFoundation::MarkerState
  public static func == (lhs: MapConductorFoundation::MarkerState, rhs: MapConductorFoundation::MarkerState) -> Swift::Bool
  final public func hash(into hasher: inout Swift::Hasher)
  final public func hashCode() -> Swift::Int
  final public func fingerPrint() -> MapConductorFoundation::MarkerFingerPrint
  final public func asFlow() -> Combine::AnyPublisher<MapConductorFoundation::MarkerFingerPrint, Swift::Never>
  public typealias ID = Swift::String
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
  @objc deinit
  final public var hashValue: Swift::Int {
    get
  }
}
public enum MarkerTilePhaseTrace {
  public static var enabled: Swift::Bool
}
final public class MarkerTileRenderer<ActualMarker> : MapConductorFoundation::TileProvider {
  final public let tileSize: Swift::Int
  final public let extraIconScale: Swift::Double
  public init(markerManager: MapConductorFoundation::MarkerManager<ActualMarker>, tileSize: Swift::Int = 256, extraIconScale: Swift::Double = 1.0, cacheSizeBytes: Swift::Int = 8 * 1024 * 1024, debugTileOverlay: Swift::Bool = false, iconScaleCallback: ((MapConductorFoundation::MarkerState, Swift::Int) -> Swift::Double)? = nil, declutterPx: Swift::Int = 0)
  final public func invalidate()
  final public func clear()
  final public func hitTest(screenPoint: CoreFoundation::CGPoint, markerIds: Swift::Set<Swift::String>, zoom: Swift::Int, tolerance: CoreFoundation::CGFloat = 14, renderScaleToScreenScale: CoreFoundation::CGFloat = UIScreen.main.scale, unproject: (CoreFoundation::CGPoint) -> MapConductorFoundation::GeoPoint?, project: (MapConductorFoundation::GeoPoint) -> CoreFoundation::CGPoint?) -> MapConductorFoundation::MarkerState?
  final public var onEmptyTileWhilePopulated: ((MapConductorFoundation::TileRequest) -> Swift::Void)?
  final public func tileStillEmpty(request: MapConductorFoundation::TileRequest) -> Swift::Bool
  final public func renderTile(request: MapConductorFoundation::TileRequest) -> Foundation::Data?
  @objc deinit
}
public struct MarkerTilingOptions {
  public let enabled: Swift::Bool
  public let debugTileOverlay: Swift::Bool
  public let minMarkerCount: Swift::Int
  public let cacheSize: Swift::Int
  public let iconScaleCallback: ((MapConductorFoundation::MarkerState, Swift::Int) -> Swift::Double)?
  public let declutterPx: Swift::Int
  public static let Disabled: MapConductorFoundation::MarkerTilingOptions
  public static let Default: MapConductorFoundation::MarkerTilingOptions
  public init(enabled: Swift::Bool = true, debugTileOverlay: Swift::Bool = false, minMarkerCount: Swift::Int = 2000, cacheSize: Swift::Int = 8 * 1024 * 1024, iconScaleCallback: ((MapConductorFoundation::MarkerState, Swift::Int) -> Swift::Double)? = nil, declutterPx: Swift::Int = 0)
  public func shouldUseTiles(markerCount: Swift::Int) -> Swift::Bool
}
final public class StrategyMarkerController<ActualMarker, Strategy, Renderer> : MapConductorFoundation::OverlayControllerProtocol, MapConductorFoundation::SlottedOverlayController where ActualMarker == Strategy.ActualMarker, Strategy : MapConductorFoundation::MarkerRenderingStrategyProtocol, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol, Strategy.ActualMarker == Renderer.ActualMarker {
  public typealias StateType = MapConductorFoundation::MarkerState
  public typealias EntityType = MapConductorFoundation::MarkerEntity<ActualMarker>
  public typealias EventType = MapConductorFoundation::MarkerState
  final public let markerManager: MapConductorFoundation::MarkerManager<ActualMarker>
  final public let strategy: Strategy
  final public var renderer: Renderer
  final public var clickListener: ((MapConductorFoundation::MarkerState) -> Swift::Void)?
  final public var markerProjector: ((any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?)?
  final public var dragStartListener: MapConductorFoundation::OnMarkerEventHandler?
  final public var dragListener: MapConductorFoundation::OnMarkerEventHandler?
  final public var dragEndListener: MapConductorFoundation::OnMarkerEventHandler?
  final public var animateStartListener: MapConductorFoundation::OnMarkerEventHandler?
  final public var animateEndListener: MapConductorFoundation::OnMarkerEventHandler?
  final public let zIndex: Swift::Int
  public init(strategy: Strategy, renderer: Renderer, clickListener: ((MapConductorFoundation::MarkerState) -> Swift::Void)? = nil)
  final public func dispatchClick(_ state: MapConductorFoundation::MarkerState)
  final public func dispatchDragStart(_ state: MapConductorFoundation::MarkerState)
  final public func dispatchDrag(_ state: MapConductorFoundation::MarkerState)
  final public func dispatchDragEnd(_ state: MapConductorFoundation::MarkerState)
  final public func dispatchAnimateStart(_ state: MapConductorFoundation::MarkerState)
  final public func dispatchAnimateEnd(_ state: MapConductorFoundation::MarkerState)
  final public func add(data: [MapConductorFoundation::MarkerState]) async
  final public func update(state: MapConductorFoundation::MarkerState) async
  final public func clear() async
  final public func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::MarkerEntity<ActualMarker>?
  final public func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  final public func destroy()
  final public var kind: MapConductorFoundation::OverlayKind {
    get
  }
  final public func hasId(_ id: Swift::String) -> Swift::Bool
  final public func resolveTap(position _: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::OverlayHit?
  @objc deinit
}
@_Concurrency::MainActor final public class StrategyMarkerManager<ActualMarker, Renderer> : MapConductorFoundation::MarkerRenderingSupport where ActualMarker == Renderer.ActualMarker, Renderer : MapConductorFoundation::MarkerOverlayRendererProtocol {
  public typealias RendererFactory = (MapConductorFoundation::AnyMarkerRenderingStrategy<ActualMarker>) -> Renderer
  @_Concurrency::MainActor final public var controller: MapConductorFoundation::StrategyMarkerController<ActualMarker, MapConductorFoundation::AnyMarkerRenderingStrategy<ActualMarker>, Renderer>? {
    get
  }
  @_Concurrency::MainActor final public var renderer: Renderer? {
    get
  }
  @_Concurrency::MainActor final public var latestMarkers: [MapConductorFoundation::MarkerState] {
    get
  }
  @_Concurrency::MainActor final public var onMarkersChanged: (([MapConductorFoundation::MarkerState]) -> Swift::Void)?
  @_Concurrency::MainActor final public var onRendererCreated: ((Renderer) -> Swift::Void)?
  @_Concurrency::MainActor public init(makeRenderer: @escaping MapConductorFoundation::StrategyMarkerManager<ActualMarker, Renderer>.MapConductorFoundation::RendererFactory, shouldAddMarkers: @escaping () -> Swift::Bool = { true }, currentCamera: @escaping () -> MapConductorFoundation::MapCameraPosition? = { nil })
  @discardableResult
  @_Concurrency::MainActor final public func connect(strategy: Any, markers: [MapConductorFoundation::MarkerState]) -> Swift::Bool
  @_Concurrency::MainActor final public func disconnect()
  @_Concurrency::MainActor final public func beginContentPass()
  @_Concurrency::MainActor final public func endContentPass()
  @_Concurrency::MainActor final public func onCameraChanged(_ position: MapConductorFoundation::MapCameraPosition) async
  @_Concurrency::MainActor final public func flush()
  @_Concurrency::MainActor final public func clearMarkers() async
  @_Concurrency::MainActor final public func clear()
  @_Concurrency::MainActor final public func syncMarkers(_ markers: [MapConductorFoundation::MarkerState])
  @objc deinit
}
public struct AddProgressCallbacks {
  public var onAddStart: ((_ total: Swift::Int) -> Swift::Void)?
  public var onAddProgress: ((_ added: Swift::Int, _ total: Swift::Int) -> Swift::Void)?
  public var onAddEnd: ((_ total: Swift::Int) -> Swift::Void)?
  public init(onAddStart: ((_ total: Swift::Int) -> Swift::Void)? = nil, onAddProgress: ((_ added: Swift::Int, _ total: Swift::Int) -> Swift::Void)? = nil, onAddEnd: ((_ total: Swift::Int) -> Swift::Void)? = nil)
}
@_Concurrency::MainActor final public class DeferredUntilReady<Input> {
  @_Concurrency::MainActor final public var isReady: Swift::Bool {
    get
  }
  @_Concurrency::MainActor final public var latest: Input? {
    get
  }
  @_Concurrency::MainActor public init(apply: @escaping (Input) -> Swift::Void)
  @_Concurrency::MainActor final public func submit(_ input: Input)
  @_Concurrency::MainActor final public func markReady()
  @_Concurrency::MainActor final public func reset()
  @objc deinit
}
public protocol OverlayCollectableState : AnyObject {
  var id: Swift::String { get }
  var mutations: MapConductorFoundation::StateMutationSignal { get }
}
extension MapConductorFoundation::MarkerState : MapConductorFoundation::OverlayCollectableState {
}
extension MapConductorFoundation::CircleState : MapConductorFoundation::OverlayCollectableState {
}
extension MapConductorFoundation::PolylineState : MapConductorFoundation::OverlayCollectableState {
}
extension MapConductorFoundation::PolygonState : MapConductorFoundation::OverlayCollectableState {
}
extension MapConductorFoundation::GroundImageState : MapConductorFoundation::OverlayCollectableState {
}
extension MapConductorFoundation::RasterLayerState : MapConductorFoundation::OverlayCollectableState {
}
@_Concurrency::MainActor final public class OverlayCollector<S> where S : MapConductorFoundation::OverlayCollectableState {
  @_Concurrency::MainActor public init(shouldApply: @escaping () -> Swift::Bool = { true })
  @_Concurrency::MainActor final public func setShouldApply(_ gate: @escaping () -> Swift::Bool)
  @_Concurrency::MainActor final public func onMembershipChange(_ handler: @escaping ([S]) -> Swift::Void)
  @_Concurrency::MainActor final public func onStateChange(_ handler: @escaping (S) -> Swift::Void)
  @_Concurrency::MainActor final public func sync(_ states: [S])
  @_Concurrency::MainActor final public func flush()
  @_Concurrency::MainActor final public func values() -> [S]
  @_Concurrency::MainActor final public func get(_ id: Swift::String) -> S?
  @objc deinit
  @_Concurrency::MainActor final public func clear()
}
@_Concurrency::MainActor public func bindOverlayCollector<S, C>(_ collector: MapConductorFoundation::OverlayCollector<S>, to controller: C) where S : MapConductorFoundation::OverlayCollectableState, S == C.StateType, C : MapConductorFoundation::OverlayControllerProtocol
final public class StateMutationSignal {
  public init()
  final public func listen(_ listener: (() -> Swift::Void)?)
  final public func notifyMutated()
  @objc deinit
}
public func bridgeHolesIntoSingleRing(outer: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]], separation: Swift::Double = 0.0) -> [any MapConductorFoundation::GeoPointProtocol]
public func bridgeHolesIntoSingleRingWrapAware(outer: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]], separation: Swift::Double = 0.0) -> [any MapConductorFoundation::GeoPointProtocol]
open class PolygonController<ActualPolygon, Renderer> : MapConductorFoundation::OverlayControllerProtocol, MapConductorFoundation::SlottedOverlayController where ActualPolygon == Renderer.ActualPolygon, Renderer : MapConductorFoundation::PolygonOverlayRendererProtocol {
  public typealias StateType = MapConductorFoundation::PolygonState
  public typealias EntityType = MapConductorFoundation::PolygonEntity<ActualPolygon>
  public typealias EventType = MapConductorFoundation::PolygonEvent
  final public let polygonManager: MapConductorFoundation::PolygonManager<ActualPolygon>
  open var renderer: Renderer
  final public let zIndex: Swift::Int
  public var clickListener: ((MapConductorFoundation::PolygonEvent) -> Swift::Void)?
  public init(polygonManager: MapConductorFoundation::PolygonManager<ActualPolygon>, renderer: Renderer, clickListener: ((MapConductorFoundation::PolygonEvent) -> Swift::Void)? = nil)
  public func dispatchClick(event: MapConductorFoundation::PolygonEvent)
  open func add(data: [MapConductorFoundation::PolygonState]) async
  open func update(state: MapConductorFoundation::PolygonState) async
  open func clear() async
  open func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::PolygonEntity<ActualPolygon>?
  open func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  open func destroy()
  public var kind: MapConductorFoundation::OverlayKind {
    get
  }
  public func hasId(_ id: Swift::String) -> Swift::Bool
  public func resolveTap(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::OverlayHit?
  @objc deinit
}
public protocol PolygonEntityProtocol {
  associatedtype ActualPolygon
  var polygon: Self.ActualPolygon? { get set }
  var state: MapConductorFoundation::PolygonState { get }
  var fingerPrint: MapConductorFoundation::PolygonFingerPrint { get }
}
final public class PolygonEntity<ActualPolygon> : MapConductorFoundation::PolygonEntityProtocol {
  final public var polygon: ActualPolygon?
  final public let state: MapConductorFoundation::PolygonState
  final public let fingerPrint: MapConductorFoundation::PolygonFingerPrint
  public init(polygon: ActualPolygon?, state: MapConductorFoundation::PolygonState)
  @objc deinit
}
public func partitionPolygonByHoles(outer: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]]) -> [(outer: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]])]
public func splitPolygonWithHolesIntoSimpleRings(outer: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]]) -> [[any MapConductorFoundation::GeoPointProtocol]]
public protocol PolygonManagerProtocol {
  associatedtype ActualPolygon
  func registerEntity(_ entity: MapConductorFoundation::PolygonEntity<Self.ActualPolygon>)
  func removeEntity(_ id: Swift::String) -> MapConductorFoundation::PolygonEntity<Self.ActualPolygon>?
  func getEntity(_ id: Swift::String) -> MapConductorFoundation::PolygonEntity<Self.ActualPolygon>?
  func hasEntity(_ id: Swift::String) -> Swift::Bool
  func allEntities() -> [MapConductorFoundation::PolygonEntity<Self.ActualPolygon>]
  func clear()
  func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::PolygonEntity<Self.ActualPolygon>?
}
final public class PolygonManager<ActualPolygon> : MapConductorFoundation::PolygonManagerProtocol {
  public init()
  final public func registerEntity(_ entity: MapConductorFoundation::PolygonEntity<ActualPolygon>)
  final public func removeEntity(_ id: Swift::String) -> MapConductorFoundation::PolygonEntity<ActualPolygon>?
  final public func getEntity(_ id: Swift::String) -> MapConductorFoundation::PolygonEntity<ActualPolygon>?
  final public func hasEntity(_ id: Swift::String) -> Swift::Bool
  final public func allEntities() -> [MapConductorFoundation::PolygonEntity<ActualPolygon>]
  final public func clear()
  final public func destroy()
  final public var isDestroyed: Swift::Bool {
    get
  }
  final public func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::PolygonEntity<ActualPolygon>?
  @objc deinit
}
public protocol PolygonOverlayRendererProtocol {
  associatedtype ActualPolygon
  func onAdd(data: [MapConductorFoundation::PolygonOverlayAddParams]) async -> [Self.ActualPolygon?]
  func onChange(data: [MapConductorFoundation::PolygonOverlayChangeParams<Self.ActualPolygon>]) async -> [Self.ActualPolygon?]
  func onRemove(data: [MapConductorFoundation::PolygonEntity<Self.ActualPolygon>]) async
  func onPostProcess() async
}
open class AbstractPolygonOverlayRenderer<ActualPolygon> : MapConductorFoundation::PolygonOverlayRendererProtocol {
  public init()
  open func onPostProcess() async
  open func createPolygon(state: MapConductorFoundation::PolygonState) async -> ActualPolygon?
  open func updatePolygonProperties(polygon: ActualPolygon, current: MapConductorFoundation::PolygonEntity<ActualPolygon>, prev: MapConductorFoundation::PolygonEntity<ActualPolygon>) async -> ActualPolygon?
  open func removePolygon(entity: MapConductorFoundation::PolygonEntity<ActualPolygon>) async
  public func onAdd(data: [MapConductorFoundation::PolygonOverlayAddParams]) async -> [ActualPolygon?]
  public func onChange(data: [MapConductorFoundation::PolygonOverlayChangeParams<ActualPolygon>]) async -> [ActualPolygon?]
  public func onRemove(data: [MapConductorFoundation::PolygonEntity<ActualPolygon>]) async
  @objc deinit
}
public struct PolygonOverlayAddParams {
  public let state: MapConductorFoundation::PolygonState
  public init(state: MapConductorFoundation::PolygonState)
}
public struct PolygonOverlayChangeParams<ActualPolygon> {
  public let current: MapConductorFoundation::PolygonEntity<ActualPolygon>
  public let prev: MapConductorFoundation::PolygonEntity<ActualPolygon>
  public init(current: MapConductorFoundation::PolygonEntity<ActualPolygon>, prev: MapConductorFoundation::PolygonEntity<ActualPolygon>)
}
public struct PolygonFingerPrint : Swift::Equatable, Swift::Hashable {
  public let id: Swift::Int
  public let strokeColor: Swift::Int
  public let strokeWidth: Swift::Int
  public let fillColor: Swift::Int
  public let geodesic: Swift::Int
  public let zIndex: Swift::Int
  public let points: Swift::Int
  public let holes: Swift::Int
  public let extra: Swift::Int
  public static func == (a: MapConductorFoundation::PolygonFingerPrint, b: MapConductorFoundation::PolygonFingerPrint) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct PolygonEvent {
  public let state: MapConductorFoundation::PolygonState
  public let clicked: any MapConductorFoundation::GeoPointProtocol
  public init(state: MapConductorFoundation::PolygonState, clicked: any MapConductorFoundation::GeoPointProtocol)
}
public typealias OnPolygonEventHandler = (MapConductorFoundation::PolygonEvent) -> Swift::Void
public typealias OnPolygonAddedHandler = (MapConductorFoundation::PolygonState) -> Swift::Void
final public class PolygonState : Combine::ObservableObject, Swift::Identifiable, Swift::Equatable, Swift::Hashable {
  final public let id: Swift::String
  final public let mutations: MapConductorFoundation::StateMutationSignal
  @Combine::Published<UIKit::UIColor> @_projectedValueProperty($strokeColor) final public var strokeColor: UIKit::UIColor {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $strokeColor: Combine::Published<UIKit::UIColor>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Double> @_projectedValueProperty($strokeWidth) final public var strokeWidth: Swift::Double {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $strokeWidth: Combine::Published<Swift::Double>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<UIKit::UIColor> @_projectedValueProperty($fillColor) final public var fillColor: UIKit::UIColor {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $fillColor: Combine::Published<UIKit::UIColor>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Bool> @_projectedValueProperty($geodesic) final public var geodesic: Swift::Bool {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $geodesic: Combine::Published<Swift::Bool>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Int> @_projectedValueProperty($zIndex) final public var zIndex: Swift::Int {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $zIndex: Combine::Published<Swift::Int>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<[any MapConductorFoundation::GeoPointProtocol]> @_projectedValueProperty($points) final public var points: [any MapConductorFoundation::GeoPointProtocol] {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $points: Combine::Published<[any MapConductorFoundation::GeoPointProtocol]>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<[[any MapConductorFoundation::GeoPointProtocol]]> @_projectedValueProperty($holes) final public var holes: [[any MapConductorFoundation::GeoPointProtocol]] {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $holes: Combine::Published<[[any MapConductorFoundation::GeoPointProtocol]]>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Any?> @_projectedValueProperty($extra) final public var extra: Any? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $extra: Combine::Published<Any?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnPolygonEventHandler?> @_projectedValueProperty($onClick) final public var onClick: MapConductorFoundation::OnPolygonEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onClick: Combine::Published<MapConductorFoundation::OnPolygonEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  final public var onAdded: MapConductorFoundation::OnPolygonAddedHandler?
  public init(points: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]] = [], id: Swift::String? = nil, strokeColor: UIKit::UIColor = .black, strokeWidth: Swift::Double = 1.0, fillColor: UIKit::UIColor = .clear, geodesic: Swift::Bool = false, zIndex: Swift::Int = 0, extra: Any? = nil, onClick: MapConductorFoundation::OnPolygonEventHandler? = nil, onAdded: MapConductorFoundation::OnPolygonAddedHandler? = nil)
  final public func copy(points: [any MapConductorFoundation::GeoPointProtocol]? = nil, holes: [[any MapConductorFoundation::GeoPointProtocol]]? = nil, id: Swift::String? = nil, strokeColor: UIKit::UIColor? = nil, strokeWidth: Swift::Double? = nil, fillColor: UIKit::UIColor? = nil, geodesic: Swift::Bool? = nil, zIndex: Swift::Int? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnPolygonEventHandler? = nil, onAdded: MapConductorFoundation::OnPolygonAddedHandler? = nil) -> MapConductorFoundation::PolygonState
  final public func fingerPrint() -> MapConductorFoundation::PolygonFingerPrint
  final public func asFlow() -> Combine::AnyPublisher<MapConductorFoundation::PolygonFingerPrint, Swift::Never>
  public static func == (lhs: MapConductorFoundation::PolygonState, rhs: MapConductorFoundation::PolygonState) -> Swift::Bool
  final public func hash(into hasher: inout Swift::Hasher)
  final public func hashCode() -> Swift::Int
  public typealias ID = Swift::String
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
  @objc deinit
  final public var hashValue: Swift::Int {
    get
  }
}
public protocol PolygonSyncHandler : AnyObject {
  func bindPolygonSync(_ polygonSync: @escaping @_Concurrency::MainActor ([MapConductorFoundation::PolygonState]) async -> Swift::Void)
}
public struct PolygonTilingOptions : Swift::Equatable {
  public let enabled: Swift::Bool
  public let minPolygonCount: Swift::Int
  public let minVertexCount: Swift::Int
  public static let Default: MapConductorFoundation::PolygonTilingOptions
  public static let Disabled: MapConductorFoundation::PolygonTilingOptions
  public init(enabled: Swift::Bool = true, minPolygonCount: Swift::Int = 2000, minVertexCount: Swift::Int = 50_000)
  public func shouldUseTiles(polygonCount: Swift::Int, vertexCount: Swift::Int) -> Swift::Bool
  public static func == (a: MapConductorFoundation::PolygonTilingOptions, b: MapConductorFoundation::PolygonTilingOptions) -> Swift::Bool
}
extension MapConductorFoundation::PolygonState {
  final public func unionHoles() -> MapConductorFoundation::PolygonState
  final public func unionHolesInBackground() async -> MapConductorFoundation::PolygonState
  @discardableResult
  final public func unionHolesInPlace() -> MapConductorFoundation::PolygonState
}
public func polygonSignedArea(_ ring: [any MapConductorFoundation::GeoPointProtocol]) -> Swift::Double
public func ensureCounterClockwise(_ ring: [any MapConductorFoundation::GeoPointProtocol]) -> [any MapConductorFoundation::GeoPointProtocol]
public func ensureClockwiseRing(_ ring: [any MapConductorFoundation::GeoPointProtocol]) -> [any MapConductorFoundation::GeoPointProtocol]
open class PolylineController<ActualPolyline, Renderer> : MapConductorFoundation::OverlayControllerProtocol, MapConductorFoundation::SlottedOverlayController where ActualPolyline == Renderer.ActualPolyline, Renderer : MapConductorFoundation::PolylineOverlayRendererProtocol {
  public typealias StateType = MapConductorFoundation::PolylineState
  public typealias EntityType = MapConductorFoundation::PolylineEntity<ActualPolyline>
  public typealias EventType = MapConductorFoundation::PolylineEvent
  final public let polylineManager: MapConductorFoundation::PolylineManager<ActualPolyline>
  open var renderer: Renderer
  final public let zIndex: Swift::Int
  public var clickListener: ((MapConductorFoundation::PolylineEvent) -> Swift::Void)?
  public init(polylineManager: MapConductorFoundation::PolylineManager<ActualPolyline>, renderer: Renderer, clickListener: ((MapConductorFoundation::PolylineEvent) -> Swift::Void)? = nil)
  public func dispatchClick(event: MapConductorFoundation::PolylineEvent)
  open func add(data: [MapConductorFoundation::PolylineState]) async
  open func update(state: MapConductorFoundation::PolylineState) async
  open func clear() async
  open func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::PolylineEntity<ActualPolyline>?
  public func findWithClosestPoint(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::PolylineHitResult<ActualPolyline>?
  public func setCurrentCameraPosition(_ cameraPosition: MapConductorFoundation::MapCameraPosition?)
  open func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  open func destroy()
  public var kind: MapConductorFoundation::OverlayKind {
    get
  }
  public func hasId(_ id: Swift::String) -> Swift::Bool
  public func resolveTap(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::OverlayHit?
  @objc deinit
}
public protocol PolylineEntityProtocol {
  associatedtype ActualPolyline
  var polyline: Self.ActualPolyline? { get set }
  var state: MapConductorFoundation::PolylineState { get }
  var fingerPrint: MapConductorFoundation::PolylineFingerPrint { get }
}
final public class PolylineEntity<ActualPolyline> : MapConductorFoundation::PolylineEntityProtocol {
  final public var polyline: ActualPolyline?
  final public let state: MapConductorFoundation::PolylineState
  final public let fingerPrint: MapConductorFoundation::PolylineFingerPrint
  public init(polyline: ActualPolyline?, state: MapConductorFoundation::PolylineState)
  @objc deinit
}
public struct PolylineHitResult<ActualPolyline> {
  public let entity: MapConductorFoundation::PolylineEntity<ActualPolyline>
  public let closestPoint: any MapConductorFoundation::GeoPointProtocol
}
public protocol PolylineManagerProtocol {
  associatedtype ActualPolyline
  func registerEntity(_ entity: MapConductorFoundation::PolylineEntity<Self.ActualPolyline>)
  func removeEntity(_ id: Swift::String) -> MapConductorFoundation::PolylineEntity<Self.ActualPolyline>?
  func getEntity(_ id: Swift::String) -> MapConductorFoundation::PolylineEntity<Self.ActualPolyline>?
  func hasEntity(_ id: Swift::String) -> Swift::Bool
  func allEntities() -> [MapConductorFoundation::PolylineEntity<Self.ActualPolyline>]
  func clear()
  func find(position: any MapConductorFoundation::GeoPointProtocol, cameraPosition: MapConductorFoundation::MapCameraPosition?) -> MapConductorFoundation::PolylineHitResult<Self.ActualPolyline>?
}
final public class PolylineManager<ActualPolyline> : MapConductorFoundation::PolylineManagerProtocol {
  public init()
  final public func registerEntity(_ entity: MapConductorFoundation::PolylineEntity<ActualPolyline>)
  final public func removeEntity(_ id: Swift::String) -> MapConductorFoundation::PolylineEntity<ActualPolyline>?
  final public func getEntity(_ id: Swift::String) -> MapConductorFoundation::PolylineEntity<ActualPolyline>?
  final public func hasEntity(_ id: Swift::String) -> Swift::Bool
  final public func allEntities() -> [MapConductorFoundation::PolylineEntity<ActualPolyline>]
  final public func clear()
  final public func destroy()
  final public var isDestroyed: Swift::Bool {
    get
  }
  final public func find(position: any MapConductorFoundation::GeoPointProtocol, cameraPosition: MapConductorFoundation::MapCameraPosition?) -> MapConductorFoundation::PolylineHitResult<ActualPolyline>?
  @objc deinit
}
public protocol PolylineOverlayRendererProtocol {
  associatedtype ActualPolyline
  func onAdd(data: [MapConductorFoundation::PolylineOverlayAddParams]) async -> [Self.ActualPolyline?]
  func onChange(data: [MapConductorFoundation::PolylineOverlayChangeParams<Self.ActualPolyline>]) async -> [Self.ActualPolyline?]
  func onRemove(data: [MapConductorFoundation::PolylineEntity<Self.ActualPolyline>]) async
  func onPostProcess() async
}
open class AbstractPolylineOverlayRenderer<ActualPolyline> : MapConductorFoundation::PolylineOverlayRendererProtocol {
  public init()
  open func onPostProcess() async
  open func createPolyline(state: MapConductorFoundation::PolylineState) async -> ActualPolyline?
  open func updatePolylineProperties(polyline: ActualPolyline, current: MapConductorFoundation::PolylineEntity<ActualPolyline>, prev: MapConductorFoundation::PolylineEntity<ActualPolyline>) async -> ActualPolyline?
  open func removePolyline(entity: MapConductorFoundation::PolylineEntity<ActualPolyline>) async
  public func onAdd(data: [MapConductorFoundation::PolylineOverlayAddParams]) async -> [ActualPolyline?]
  public func onChange(data: [MapConductorFoundation::PolylineOverlayChangeParams<ActualPolyline>]) async -> [ActualPolyline?]
  public func onRemove(data: [MapConductorFoundation::PolylineEntity<ActualPolyline>]) async
  @objc deinit
}
public struct PolylineOverlayAddParams {
  public let state: MapConductorFoundation::PolylineState
  public init(state: MapConductorFoundation::PolylineState)
}
public struct PolylineOverlayChangeParams<ActualPolyline> {
  public let current: MapConductorFoundation::PolylineEntity<ActualPolyline>
  public let prev: MapConductorFoundation::PolylineEntity<ActualPolyline>
  public init(current: MapConductorFoundation::PolylineEntity<ActualPolyline>, prev: MapConductorFoundation::PolylineEntity<ActualPolyline>)
}
public struct PolylineFingerPrint : Swift::Equatable, Swift::Hashable {
  public let id: Swift::Int
  public let strokeColor: Swift::Int
  public let strokeWidth: Swift::Int
  public let geodesic: Swift::Int
  public let points: Swift::Int
  public let zIndex: Swift::Int
  public let extra: Swift::Int
  public static func == (a: MapConductorFoundation::PolylineFingerPrint, b: MapConductorFoundation::PolylineFingerPrint) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct PolylineEvent {
  public let state: MapConductorFoundation::PolylineState
  public let clicked: any MapConductorFoundation::GeoPointProtocol
  public init(state: MapConductorFoundation::PolylineState, clicked: any MapConductorFoundation::GeoPointProtocol)
}
public typealias OnPolylineEventHandler = (MapConductorFoundation::PolylineEvent) -> Swift::Void
public typealias OnPolylineAddedHandler = (MapConductorFoundation::PolylineState) -> Swift::Void
final public class PolylineState : Combine::ObservableObject, Swift::Identifiable, Swift::Equatable, Swift::Hashable {
  final public let id: Swift::String
  final public let mutations: MapConductorFoundation::StateMutationSignal
  @Combine::Published<UIKit::UIColor> @_projectedValueProperty($strokeColor) final public var strokeColor: UIKit::UIColor {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $strokeColor: Combine::Published<UIKit::UIColor>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Double> @_projectedValueProperty($strokeWidth) final public var strokeWidth: Swift::Double {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $strokeWidth: Combine::Published<Swift::Double>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Bool> @_projectedValueProperty($geodesic) final public var geodesic: Swift::Bool {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $geodesic: Combine::Published<Swift::Bool>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<[any MapConductorFoundation::GeoPointProtocol]> @_projectedValueProperty($points) final public var points: [any MapConductorFoundation::GeoPointProtocol] {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $points: Combine::Published<[any MapConductorFoundation::GeoPointProtocol]>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Int> @_projectedValueProperty($zIndex) final public var zIndex: Swift::Int {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $zIndex: Combine::Published<Swift::Int>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Any?> @_projectedValueProperty($extra) final public var extra: Any? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $extra: Combine::Published<Any?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<MapConductorFoundation::OnPolylineEventHandler?> @_projectedValueProperty($onClick) final public var onClick: MapConductorFoundation::OnPolylineEventHandler? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $onClick: Combine::Published<MapConductorFoundation::OnPolylineEventHandler?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  final public var onAdded: MapConductorFoundation::OnPolylineAddedHandler?
  public init(points: [any MapConductorFoundation::GeoPointProtocol], id: Swift::String? = nil, strokeColor: UIKit::UIColor = .black, strokeWidth: Swift::Double = 1.0, geodesic: Swift::Bool = false, zIndex: Swift::Int = 0, extra: Any? = nil, onClick: MapConductorFoundation::OnPolylineEventHandler? = nil, onAdded: MapConductorFoundation::OnPolylineAddedHandler? = nil)
  final public func copy(points: [any MapConductorFoundation::GeoPointProtocol]? = nil, id: Swift::String? = nil, strokeColor: UIKit::UIColor? = nil, strokeWidth: Swift::Double? = nil, geodesic: Swift::Bool? = nil, zIndex: Swift::Int? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnPolylineEventHandler? = nil, onAdded: MapConductorFoundation::OnPolylineAddedHandler? = nil) -> MapConductorFoundation::PolylineState
  final public func fingerPrint() -> MapConductorFoundation::PolylineFingerPrint
  final public func asFlow() -> Combine::AnyPublisher<MapConductorFoundation::PolylineFingerPrint, Swift::Never>
  public static func == (lhs: MapConductorFoundation::PolylineState, rhs: MapConductorFoundation::PolylineState) -> Swift::Bool
  final public func hash(into hasher: inout Swift::Hasher)
  final public func hashCode() -> Swift::Int
  public typealias ID = Swift::String
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
  @objc deinit
  final public var hashValue: Swift::Int {
    get
  }
}
public struct PolylineTilingOptions : Swift::Equatable {
  public let enabled: Swift::Bool
  public let minPolylineCount: Swift::Int
  public let minVertexCount: Swift::Int
  public static let Default: MapConductorFoundation::PolylineTilingOptions
  public static let Disabled: MapConductorFoundation::PolylineTilingOptions
  public init(enabled: Swift::Bool = true, minPolylineCount: Swift::Int = 2000, minVertexCount: Swift::Int = 50_000)
  public func shouldUseTiles(polylineCount: Swift::Int, vertexCount: Swift::Int) -> Swift::Bool
  public static func == (a: MapConductorFoundation::PolylineTilingOptions, b: MapConductorFoundation::PolylineTilingOptions) -> Swift::Bool
}
public struct RasterHeaderRule : Swift::Equatable {
  public let host: Swift::String
  public let port: Swift::Int?
  public let userAgent: Swift::String?
  public let extraHeaders: [Swift::String : Swift::String]
  public init(host: Swift::String, port: Swift::Int?, userAgent: Swift::String?, extraHeaders: [Swift::String : Swift::String])
  public static func == (a: MapConductorFoundation::RasterHeaderRule, b: MapConductorFoundation::RasterHeaderRule) -> Swift::Bool
}
final public class RasterHeaderRuleSet : @unchecked Swift::Sendable {
  public static let shared: MapConductorFoundation::RasterHeaderRuleSet
  public init()
  final public var isEmpty: Swift::Bool {
    get
  }
  final public func setRules(_ rules: [MapConductorFoundation::RasterHeaderRule], owner: Swift::AnyObject)
  final public func removeRules(owner: Swift::AnyObject)
  final public func headers(for url: Foundation::URL) -> (userAgent: Swift::String?, extraHeaders: [Swift::String : Swift::String])?
  public static func makeRules(from states: [MapConductorFoundation::RasterLayerState]) -> [MapConductorFoundation::RasterHeaderRule]
  public static func warnUnsupported(provider: Swift::String, state: MapConductorFoundation::RasterLayerState, supportsUserAgent: Swift::Bool = false)
  @objc deinit
}
open class RasterLayerController<ActualLayer, Renderer> : MapConductorFoundation::OverlayControllerProtocol, MapConductorFoundation::SlottedOverlayController, MapConductorFoundation::RasterLayerMounting where ActualLayer == Renderer.ActualLayer, Renderer : MapConductorFoundation::RasterLayerOverlayRendererProtocol {
  public typealias StateType = MapConductorFoundation::RasterLayerState
  public typealias EntityType = MapConductorFoundation::RasterLayerEntity<ActualLayer>
  public typealias EventType = MapConductorFoundation::RasterLayerEvent
  final public let rasterLayerManager: MapConductorFoundation::RasterLayerManager<ActualLayer>
  open var renderer: Renderer
  final public let zIndex: Swift::Int
  public var clickListener: ((MapConductorFoundation::RasterLayerEvent) -> Swift::Void)?
  public init(rasterLayerManager: MapConductorFoundation::RasterLayerManager<ActualLayer>, renderer: Renderer, clickListener: ((MapConductorFoundation::RasterLayerEvent) -> Swift::Void)? = nil)
  public func dispatchClick(event: MapConductorFoundation::RasterLayerEvent)
  open func add(data: [MapConductorFoundation::RasterLayerState]) async
  open func update(state: MapConductorFoundation::RasterLayerState) async
  open func upsert(state: MapConductorFoundation::RasterLayerState) async
  open func removeById(_ id: Swift::String) async
  open func clear() async
  open func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::RasterLayerEntity<ActualLayer>?
  open func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  open func destroy()
  public var kind: MapConductorFoundation::OverlayKind {
    get
  }
  public func hasId(_ id: Swift::String) -> Swift::Bool
  public func resolveTap(position _: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::OverlayHit?
  @objc deinit
}
public protocol RasterLayerEntityProtocol {
  associatedtype ActualLayer
  var layer: Self.ActualLayer? { get set }
  var state: MapConductorFoundation::RasterLayerState { get }
  var fingerPrint: MapConductorFoundation::RasterLayerFingerPrint { get }
}
final public class RasterLayerEntity<ActualLayer> : MapConductorFoundation::RasterLayerEntityProtocol {
  final public var layer: ActualLayer?
  final public let state: MapConductorFoundation::RasterLayerState
  final public let fingerPrint: MapConductorFoundation::RasterLayerFingerPrint
  public init(layer: ActualLayer?, state: MapConductorFoundation::RasterLayerState)
  @objc deinit
}
public protocol RasterLayerManagerProtocol {
  associatedtype ActualLayer
  func registerEntity(_ entity: MapConductorFoundation::RasterLayerEntity<Self.ActualLayer>)
  func removeEntity(_ id: Swift::String) -> MapConductorFoundation::RasterLayerEntity<Self.ActualLayer>?
  func getEntity(_ id: Swift::String) -> MapConductorFoundation::RasterLayerEntity<Self.ActualLayer>?
  func hasEntity(_ id: Swift::String) -> Swift::Bool
  func allEntities() -> [MapConductorFoundation::RasterLayerEntity<Self.ActualLayer>]
  func clear()
  func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::RasterLayerEntity<Self.ActualLayer>?
}
final public class RasterLayerManager<ActualLayer> : MapConductorFoundation::RasterLayerManagerProtocol {
  public init()
  final public func registerEntity(_ entity: MapConductorFoundation::RasterLayerEntity<ActualLayer>)
  final public func removeEntity(_ id: Swift::String) -> MapConductorFoundation::RasterLayerEntity<ActualLayer>?
  final public func getEntity(_ id: Swift::String) -> MapConductorFoundation::RasterLayerEntity<ActualLayer>?
  final public func hasEntity(_ id: Swift::String) -> Swift::Bool
  final public func allEntities() -> [MapConductorFoundation::RasterLayerEntity<ActualLayer>]
  final public func clear()
  final public func destroy()
  final public var isDestroyed: Swift::Bool {
    get
  }
  final public func find(position: any MapConductorFoundation::GeoPointProtocol) -> MapConductorFoundation::RasterLayerEntity<ActualLayer>?
  @objc deinit
}
public protocol RasterLayerOverlayRendererProtocol {
  associatedtype ActualLayer
  func onAdd(data: [MapConductorFoundation::RasterLayerOverlayAddParams]) async -> [Self.ActualLayer?]
  func onChange(data: [MapConductorFoundation::RasterLayerOverlayChangeParams<Self.ActualLayer>]) async -> [Self.ActualLayer?]
  func onRemove(data: [MapConductorFoundation::RasterLayerEntity<Self.ActualLayer>]) async
  func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
  func onPostProcess() async
}
extension MapConductorFoundation::RasterLayerOverlayRendererProtocol {
  public func onCameraChanged(mapCameraPosition: MapConductorFoundation::MapCameraPosition) async
}
open class AbstractRasterLayerOverlayRenderer<ActualLayer> : MapConductorFoundation::RasterLayerOverlayRendererProtocol {
  public init()
  open func onPostProcess() async
  open func createLayer(state: MapConductorFoundation::RasterLayerState) async -> ActualLayer?
  open func updateLayerProperties(layer: ActualLayer, current: MapConductorFoundation::RasterLayerEntity<ActualLayer>, prev: MapConductorFoundation::RasterLayerEntity<ActualLayer>) async -> ActualLayer?
  open func removeLayer(entity: MapConductorFoundation::RasterLayerEntity<ActualLayer>) async
  public func onAdd(data: [MapConductorFoundation::RasterLayerOverlayAddParams]) async -> [ActualLayer?]
  public func onChange(data: [MapConductorFoundation::RasterLayerOverlayChangeParams<ActualLayer>]) async -> [ActualLayer?]
  public func onRemove(data: [MapConductorFoundation::RasterLayerEntity<ActualLayer>]) async
  @objc deinit
}
public struct RasterLayerOverlayAddParams {
  public let state: MapConductorFoundation::RasterLayerState
  public init(state: MapConductorFoundation::RasterLayerState)
}
public struct RasterLayerOverlayChangeParams<ActualLayer> {
  public let current: MapConductorFoundation::RasterLayerEntity<ActualLayer>
  public let prev: MapConductorFoundation::RasterLayerEntity<ActualLayer>
  public init(current: MapConductorFoundation::RasterLayerEntity<ActualLayer>, prev: MapConductorFoundation::RasterLayerEntity<ActualLayer>)
}
public enum TileScheme : Swift::String, Swift::Hashable {
  case XYZ
  case TMS
  public init?(rawValue: Swift::String)
  public typealias RawValue = Swift::String
  public var rawValue: Swift::String {
    get
  }
}
public enum RasterLayerSource : Swift::Hashable {
  case urlTemplate(template: Swift::String, tileSize: Swift::Int = RasterLayerSource.defaultTileSize, minZoom: Swift::Int? = nil, maxZoom: Swift::Int? = nil, attributionRules: [MapConductorFoundation::AttributionRule] = [], scheme: MapConductorFoundation::TileScheme = .XYZ)
  case tileJson(url: Swift::String)
  case arcGisService(serviceUrl: Swift::String)
  public static let defaultTileSize: Swift::Int
  public static func == (a: MapConductorFoundation::RasterLayerSource, b: MapConductorFoundation::RasterLayerSource) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct RasterLayerFingerPrint : Swift::Equatable, Swift::Hashable {
  public let id: Swift::Int
  public let source: Swift::Int
  public let opacity: Swift::Int
  public let visible: Swift::Int
  public let zIndex: Swift::Int
  public let debug: Swift::Int
  public let userAgent: Swift::Int
  public let extraHeaders: Swift::Int
  public static func == (a: MapConductorFoundation::RasterLayerFingerPrint, b: MapConductorFoundation::RasterLayerFingerPrint) -> Swift::Bool
  public func hash(into hasher: inout Swift::Hasher)
  public var hashValue: Swift::Int {
    get
  }
}
public struct RasterLayerEvent {
  public let state: MapConductorFoundation::RasterLayerState
  public init(state: MapConductorFoundation::RasterLayerState)
}
public typealias OnRasterLayerEventHandler = (MapConductorFoundation::RasterLayerEvent) -> Swift::Void
public typealias OnRasterLayerAddedHandler = (MapConductorFoundation::RasterLayerState) -> Swift::Void
final public class RasterLayerState : Combine::ObservableObject, Swift::Identifiable, Swift::Equatable, Swift::Hashable {
  public static let defaultUserAgent: Swift::String
  final public let id: Swift::String
  final public let mutations: MapConductorFoundation::StateMutationSignal
  @Combine::Published<MapConductorFoundation::RasterLayerSource> @_projectedValueProperty($source) final public var source: MapConductorFoundation::RasterLayerSource {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $source: Combine::Published<MapConductorFoundation::RasterLayerSource>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Double> @_projectedValueProperty($opacity) final public var opacity: Swift::Double {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $opacity: Combine::Published<Swift::Double>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Bool> @_projectedValueProperty($visible) final public var visible: Swift::Bool {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $visible: Combine::Published<Swift::Bool>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Int> @_projectedValueProperty($zIndex) final public var zIndex: Swift::Int {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $zIndex: Combine::Published<Swift::Int>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::Bool> @_projectedValueProperty($debug) final public var debug: Swift::Bool {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $debug: Combine::Published<Swift::Bool>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<Swift::String?> @_projectedValueProperty($userAgent) final public var userAgent: Swift::String? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $userAgent: Combine::Published<Swift::String?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  @Combine::Published<[Swift::String : Swift::String]?> @_projectedValueProperty($extraHeaders) final public var extraHeaders: [Swift::String : Swift::String]? {
    get
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    set
  }
  final public var $extraHeaders: Combine::Published<[Swift::String : Swift::String]?>.Combine::Publisher {
    get
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
    set
  }
  final public var onAdded: MapConductorFoundation::OnRasterLayerAddedHandler?
  public init(source: MapConductorFoundation::RasterLayerSource, opacity: Swift::Double = 1.0, visible: Swift::Bool = true, zIndex: Swift::Int = 0, debug: Swift::Bool = false, userAgent: Swift::String = RasterLayerState.defaultUserAgent, extraHeaders: [Swift::String : Swift::String]? = nil, id: Swift::String? = nil, onAdded: MapConductorFoundation::OnRasterLayerAddedHandler? = nil)
  final public func copy(source: MapConductorFoundation::RasterLayerSource? = nil, opacity: Swift::Double? = nil, visible: Swift::Bool? = nil, zIndex: Swift::Int? = nil, debug: Swift::Bool? = nil, userAgent: Swift::String? = nil, extraHeaders: [Swift::String : Swift::String]? = nil, id: Swift::String? = nil, onAdded: MapConductorFoundation::OnRasterLayerAddedHandler? = nil) -> MapConductorFoundation::RasterLayerState
  final public func fingerPrint() -> MapConductorFoundation::RasterLayerFingerPrint
  final public func asFlow() -> Combine::AnyPublisher<MapConductorFoundation::RasterLayerFingerPrint, Swift::Never>
  public static func == (lhs: MapConductorFoundation::RasterLayerState, rhs: MapConductorFoundation::RasterLayerState) -> Swift::Bool
  final public func hash(into hasher: inout Swift::Hasher)
  final public func hashCode() -> Swift::Int
  public typealias ID = Swift::String
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
  @objc deinit
  final public var hashValue: Swift::Int {
    get
  }
}
public protocol RasterTilePreference {
  var preferredTileSize: Swift::Int { get }
  var layoutInDevicePixels: Swift::Bool { get }
}
extension MapConductorFoundation::RasterTilePreference {
  public var layoutInDevicePixels: Swift::Bool {
    get
  }
}
public enum RasterTilePreferenceKey : MapConductorFoundation::MapServiceKey {
  public typealias Value = MapConductorFoundation::RasterTilePreference
}
public struct FixedRasterTilePreference : MapConductorFoundation::RasterTilePreference {
  public let preferredTileSize: Swift::Int
  public let layoutInDevicePixels: Swift::Bool
  public init(preferredTileSize: Swift::Int, layoutInDevicePixels: Swift::Bool = false)
}
public struct RectangleEvent {
  public let state: MapConductorFoundation::RectangleState
  public let clicked: any MapConductorFoundation::GeoPointProtocol
  public init(state: MapConductorFoundation::RectangleState, clicked: any MapConductorFoundation::GeoPointProtocol)
}
public typealias OnRectangleEventHandler = (MapConductorFoundation::RectangleEvent) -> Swift::Void
public typealias OnRectangleAddedHandler = (MapConductorFoundation::RectangleState) -> Swift::Void
@_hasMissingDesignatedInitializers final public class RectangleState : Combine::ObservableObject, Swift::Identifiable, Swift::Equatable, Swift::Hashable {
  final public let id: Swift::String
  final public var objectWillChange: Combine::ObservableObjectPublisher {
    get
  }
  public init(bounds: MapConductorFoundation::GeoRectBounds, id: Swift::String? = nil, strokeColor: UIKit::UIColor = .black, strokeWidth: Swift::Double = 1.0, fillColor: UIKit::UIColor = .clear, zIndex: Swift::Int = 0, extra: Any? = nil, onClick: MapConductorFoundation::OnRectangleEventHandler? = nil, onAdded: MapConductorFoundation::OnRectangleAddedHandler? = nil)
  final public var bounds: MapConductorFoundation::GeoRectBounds {
    get
    set
  }
  final public var strokeColor: UIKit::UIColor {
    get
    set
  }
  final public var strokeWidth: Swift::Double {
    get
    set
  }
  final public var fillColor: UIKit::UIColor {
    get
    set
  }
  final public var zIndex: Swift::Int {
    get
    set
  }
  final public var extra: Any? {
    get
    set
  }
  final public var onClick: MapConductorFoundation::OnRectangleEventHandler? {
    get
    set
  }
  final public var onAdded: MapConductorFoundation::OnRectangleAddedHandler? {
    get
    set
  }
  final public func copy(bounds: MapConductorFoundation::GeoRectBounds? = nil, id: Swift::String? = nil, strokeColor: UIKit::UIColor? = nil, strokeWidth: Swift::Double? = nil, fillColor: UIKit::UIColor? = nil, zIndex: Swift::Int? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnRectangleEventHandler? = nil, onAdded: MapConductorFoundation::OnRectangleAddedHandler? = nil) -> MapConductorFoundation::RectangleState
  public static func == (lhs: MapConductorFoundation::RectangleState, rhs: MapConductorFoundation::RectangleState) -> Swift::Bool
  final public func hash(into hasher: inout Swift::Hasher)
  public typealias ID = Swift::String
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
  @objc deinit
  final public var hashValue: Swift::Int {
    get
  }
}
public enum MarkerIconSize {
  public static let Small: CoreFoundation::CGFloat
  public static let Regular: CoreFoundation::CGFloat
  public static let Large: CoreFoundation::CGFloat
}
public struct Settings {
  public let tapTolerance: CoreFoundation::CGFloat
  public let markerDropAnimateDuration: Swift::Int
  public let markerBounceAnimateDuration: Swift::Int
  public let iconSize: CoreFoundation::CGFloat
  public let iconStroke: CoreFoundation::CGFloat
  public let composeEventDebounce: Swift::Int
  public init(tapTolerance: CoreFoundation::CGFloat, markerDropAnimateDuration: Swift::Int, markerBounceAnimateDuration: Swift::Int, iconSize: CoreFoundation::CGFloat, iconStroke: CoreFoundation::CGFloat, composeEventDebounce: Swift::Int)
  public static let Default: MapConductorFoundation::Settings
}
extension MapConductorFoundation::Settings {
  public var markerDropAnimateInterval: Foundation::TimeInterval {
    get
  }
  public var markerBounceAnimateInterval: Foundation::TimeInterval {
    get
  }
}
public func calculateMetersPerPixel(latitude: Swift::Double, zoom: Swift::Double, tileSize: Swift::Double = 256.0) -> Swift::Double
public func closestPointOnSegment(startPoint: CoreFoundation::CGPoint, endPoint: CoreFoundation::CGPoint, testPoint: CoreFoundation::CGPoint) -> CoreFoundation::CGPoint
public func expandBounds(bounds: MapConductorFoundation::GeoRectBounds, margin: Swift::Double) -> MapConductorFoundation::GeoRectBounds
public enum Planar {
  public static func interpolate(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol, fraction: Swift::Double) -> MapConductorFoundation::GeoPoint
  public static func createInterpolatePoints(_ points: [any MapConductorFoundation::GeoPointProtocol], maxSegmentLength: Swift::Double = 10_000.0) -> [any MapConductorFoundation::GeoPointProtocol]
  public static func pointOnLineOrNull(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol, position: any MapConductorFoundation::GeoPointProtocol, thresholdMeters: Swift::Double) -> (any MapConductorFoundation::GeoPointProtocol, Swift::Double)?
}
public enum Spherical {
  public static func computeDistanceBetween(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol) -> Swift::Double
  public static func computeHeading(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol) -> Swift::Double
  public static func computeOffset(origin: any MapConductorFoundation::GeoPointProtocol, distance: Swift::Double, heading: Swift::Double) -> MapConductorFoundation::GeoPoint
  public static func computeOffsetOrigin(to: any MapConductorFoundation::GeoPointProtocol, distance: Swift::Double, heading: Swift::Double) -> MapConductorFoundation::GeoPoint?
  public static func computeLength(_ path: [any MapConductorFoundation::GeoPointProtocol]) -> Swift::Double
  public static func computeArea(_ path: [any MapConductorFoundation::GeoPointProtocol]) -> Swift::Double
  public static func computeSignedArea(_ path: [any MapConductorFoundation::GeoPointProtocol]) -> Swift::Double
  public static func interpolate(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol, fraction: Swift::Double) -> MapConductorFoundation::GeoPoint
}
public func splitByMeridian(_ points: [any MapConductorFoundation::GeoPointProtocol], geodesic: Swift::Bool) -> [[any MapConductorFoundation::GeoPointProtocol]]
public enum WGS84Geodesic {
  public static func computeDistanceBetween(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol) -> Swift::Double
  public static func computeHeading(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol) -> Swift::Double
  public static func computeOffset(origin: any MapConductorFoundation::GeoPointProtocol, distance: Swift::Double, heading: Swift::Double) -> MapConductorFoundation::GeoPoint
  public static func computeOffsetOrigin(to: any MapConductorFoundation::GeoPointProtocol, distance: Swift::Double, heading: Swift::Double) -> MapConductorFoundation::GeoPoint?
  public static func computeLength(_ path: [any MapConductorFoundation::GeoPointProtocol]) -> Swift::Double
  public static func createInterpolatePoints(_ points: [any MapConductorFoundation::GeoPointProtocol], maxSegmentLength: Swift::Double = 10_000.0) -> [any MapConductorFoundation::GeoPointProtocol]
  public static func pointOnLineOrNull(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol, position: any MapConductorFoundation::GeoPointProtocol, thresholdMeters: Swift::Double) -> (any MapConductorFoundation::GeoPointProtocol, Swift::Double)?
  public static func computeSignedArea(_ path: [any MapConductorFoundation::GeoPointProtocol]) -> Swift::Double
  public static func computeArea(_ path: [any MapConductorFoundation::GeoPointProtocol]) -> Swift::Double
  public static func interpolate(from: any MapConductorFoundation::GeoPointProtocol, to: any MapConductorFoundation::GeoPointProtocol, fraction: Swift::Double) -> MapConductorFoundation::GeoPoint
}
public enum TilePngEncoder {
  public static func encode(_ image: UIKit::UIImage) -> Foundation::Data?
  public static func encode(rgba: Swift::UnsafeMutableRawPointer, width: Swift::Int, height: Swift::Int, premultiplied: Swift::Bool) -> Foundation::Data?
}
public enum AbstractZoomAltitudeConverter {
  public static let defaultZoom0Altitude: Swift::Double
  public static let zoomFactor: Swift::Double
  public static let minZoomLevel: Swift::Double
  public static let maxZoomLevel: Swift::Double
  public static let minAltitude: Swift::Double
  public static let maxAltitude: Swift::Double
  public static let minCosLat: Swift::Double
  public static let minCosTilt: Swift::Double
  public static let webMercatorInitialMpp256: Swift::Double
}
open class WebMercatorZoomAltitudeConverter : MapConductorFoundation::ZoomAltitudeConverterProtocol {
  final public let zoom0Altitude: Swift::Double
  public init(zoom0Altitude: Swift::Double = AbstractZoomAltitudeConverter.defaultZoom0Altitude, zoomOffset: Swift::Double = 0.0)
  open func zoomOffset(at _: Swift::Double) -> Swift::Double
  public func toUnifiedZoom(_ nativeZoom: Swift::Double, latitude: Swift::Double = 0.0) -> Swift::Double
  public func toNativeZoom(_ unifiedZoom: Swift::Double, latitude: Swift::Double = 0.0) -> Swift::Double
  public func cosLatitudeFactor(_ latitudeDeg: Swift::Double) -> Swift::Double
  public func cosTiltFactor(_ tiltDeg: Swift::Double) -> Swift::Double
  public func zoomLevelToAltitude(zoomLevel: Swift::Double, latitude: Swift::Double, tilt: Swift::Double) -> Swift::Double
  public func altitudeToZoomLevel(altitude: Swift::Double, latitude: Swift::Double, tilt: Swift::Double) -> Swift::Double
  @objc deinit
}
open class GroundScaleZoomAltitudeConverter : MapConductorFoundation::WebMercatorZoomAltitudeConverter {
  public init(zoom0Altitude: Swift::Double = AbstractZoomAltitudeConverter.defaultZoom0Altitude, baseZoomOffset: Swift::Double)
  override public func zoomOffset(at latitude: Swift::Double) -> Swift::Double
  @objc deinit
}
public protocol ZoomAltitudeConverterProtocol {
  var zoom0Altitude: Swift::Double { get }
  func zoomLevelToAltitude(zoomLevel: Swift::Double, latitude: Swift::Double, tilt: Swift::Double) -> Swift::Double
  func altitudeToZoomLevel(altitude: Swift::Double, latitude: Swift::Double, tilt: Swift::Double) -> Swift::Double
}
extension MapConductorFoundation::ZoomAltitudeConverterProtocol {
  public static var defaultZoom0Altitude: Swift::Double {
    get
  }
  public static var zoomFactor: Swift::Double {
    get
  }
  public static var minZoomLevel: Swift::Double {
    get
  }
  public static var maxZoomLevel: Swift::Double {
    get
  }
  public static var minAltitude: Swift::Double {
    get
  }
  public static var maxAltitude: Swift::Double {
    get
  }
  public static var minCosLat: Swift::Double {
    get
  }
  public static var minCosTilt: Swift::Double {
    get
  }
  public static var webMercatorInitialMpp256: Swift::Double {
    get
  }
}
extension MapConductorFoundation::MapGesture : Swift::Equatable {}
extension MapConductorFoundation::MapGesture : Swift::Hashable {}
extension MapConductorFoundation::MapGesture : Swift::RawRepresentable {}
extension MapConductorFoundation::OverlayKind : Swift::Equatable {}
extension MapConductorFoundation::OverlayKind : Swift::Hashable {}
extension MapConductorFoundation::OverlayKind : Swift::RawRepresentable {}
extension MapConductorFoundation::Direction6 : Swift::Equatable {}
extension MapConductorFoundation::Direction6 : Swift::Hashable {}
extension MapConductorFoundation::ProjectedUnit : Swift::Equatable {}
extension MapConductorFoundation::ProjectedUnit : Swift::Hashable {}
extension MapConductorFoundation::ProjectedUnit : Swift::RawRepresentable {}
extension MapConductorFoundation::MapCapability : Swift::Equatable {}
extension MapConductorFoundation::MapCapability : Swift::Hashable {}
extension MapConductorFoundation::MapCapability : Swift::RawRepresentable {}
extension MapConductorFoundation::MapDiagnosticLevel : Swift::Equatable {}
extension MapConductorFoundation::MapDiagnosticLevel : Swift::Hashable {}
extension MapConductorFoundation::MapDiagnosticLevel : Swift::RawRepresentable {}
extension MapConductorFoundation::MapServiceRegistryScope : Swift::Sendable {}
extension MapConductorFoundation::OverlayCollector : Swift::Sendable {}
extension MapConductorFoundation::MapViewCoordinatorBase : Swift::Sendable {}
extension MapConductorFoundation::MapViewScope : Swift::Sendable {}
extension MapConductorFoundation::InitState : Swift::Equatable {}
extension MapConductorFoundation::InitState : Swift::Hashable {}
extension MapConductorFoundation::DefaultMarkerEventController : Swift::Sendable {}
extension MapConductorFoundation::MarkerDragGestureState : Swift::Equatable {}
extension MapConductorFoundation::MarkerDragGestureState : Swift::Hashable {}
extension MapConductorFoundation::MarkerAnimationOverlayCoordinator : Swift::Sendable {}
extension MapConductorFoundation::MarkerAnimationStore : Swift::Sendable {}
extension MapConductorFoundation::AnyMarkerOverlayRenderer : Swift::Sendable {}
extension MapConductorFoundation::MarkerAnimation : Swift::Equatable {}
extension MapConductorFoundation::MarkerAnimation : Swift::Hashable {}
extension MapConductorFoundation::StrategyMarkerManager : Swift::Sendable {}
extension MapConductorFoundation::DeferredUntilReady : Swift::Sendable {}
extension MapConductorFoundation::TileScheme : Swift::RawRepresentable {}
