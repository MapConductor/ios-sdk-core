import Combine
import CoreGraphics
import Foundation
import MapConductorFoundation
import QuartzCore
import Swift
import SwiftUI
import UIKit
import _Concurrency
import _StringProcessing
import _SwiftConcurrencyShims
public struct Markers : MapConductorSwiftUI::MapOverlayItemProtocol {
  public init(_ states: [MapConductorFoundation::MarkerState], onAddStart: ((_ total: Swift::Int) -> Swift::Void)? = nil, onAddProgress: ((_ added: Swift::Int, _ total: Swift::Int) -> Swift::Void)? = nil, onAddEnd: ((_ total: Swift::Int) -> Swift::Void)? = nil, fileID: Swift::StaticString = #fileID, line: Swift::UInt = #line, column: Swift::UInt = #column)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct Circles : MapConductorSwiftUI::MapOverlayItemProtocol {
  public init(_ states: [MapConductorFoundation::CircleState], onAddStart: ((_ total: Swift::Int) -> Swift::Void)? = nil, onAddProgress: ((_ added: Swift::Int, _ total: Swift::Int) -> Swift::Void)? = nil, onAddEnd: ((_ total: Swift::Int) -> Swift::Void)? = nil, fileID: Swift::StaticString = #fileID, line: Swift::UInt = #line, column: Swift::UInt = #column)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct CircleTiling : MapConductorSwiftUI::MapOverlayItemProtocol {
  public init(_ options: MapConductorFoundation::CircleTilingOptions)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct Polylines : MapConductorSwiftUI::MapOverlayItemProtocol {
  public init(_ states: [MapConductorFoundation::PolylineState], onAddStart: ((_ total: Swift::Int) -> Swift::Void)? = nil, onAddProgress: ((_ added: Swift::Int, _ total: Swift::Int) -> Swift::Void)? = nil, onAddEnd: ((_ total: Swift::Int) -> Swift::Void)? = nil, fileID: Swift::StaticString = #fileID, line: Swift::UInt = #line, column: Swift::UInt = #column)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct PolylineTiling : MapConductorSwiftUI::MapOverlayItemProtocol {
  public init(_ options: MapConductorFoundation::PolylineTilingOptions)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct Polygons : MapConductorSwiftUI::MapOverlayItemProtocol {
  public init(_ states: [MapConductorFoundation::PolygonState], onAddStart: ((_ total: Swift::Int) -> Swift::Void)? = nil, onAddProgress: ((_ added: Swift::Int, _ total: Swift::Int) -> Swift::Void)? = nil, onAddEnd: ((_ total: Swift::Int) -> Swift::Void)? = nil, fileID: Swift::StaticString = #fileID, line: Swift::UInt = #line, column: Swift::UInt = #column)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct Rectangles : MapConductorSwiftUI::MapOverlayItemProtocol {
  public init(_ states: [MapConductorFoundation::RectangleState], onAddStart: ((_ total: Swift::Int) -> Swift::Void)? = nil, onAddProgress: ((_ added: Swift::Int, _ total: Swift::Int) -> Swift::Void)? = nil, onAddEnd: ((_ total: Swift::Int) -> Swift::Void)? = nil, fileID: Swift::StaticString = #fileID, line: Swift::UInt = #line, column: Swift::UInt = #column)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct GroundImages : MapConductorSwiftUI::MapOverlayItemProtocol {
  public init(_ states: [MapConductorFoundation::GroundImageState])
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct ForArray<Data> : MapConductorSwiftUI::MapOverlayItemProtocol where Data : Swift::RandomAccessCollection {
  public init(_ data: Data, @MapConductorSwiftUI::MapViewContentBuilder content: (Data.Element) -> MapConductorSwiftUI::MapViewContent)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public struct GroundImage : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public let state: MapConductorFoundation::GroundImageState
  public init(state: MapConductorFoundation::GroundImageState)
  public init(bounds: MapConductorFoundation::GeoRectBounds, image: UIKit::UIImage, opacity: Swift::Double = 1.0, tileSize: Swift::Int = 512, id: Swift::String? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnGroundImageEventHandler? = nil)
  public init(bounds: MapConductorFoundation::GeoRectBounds, imageUrl: Foundation::URL, opacity: Swift::Double = 1.0, tileSize: Swift::Int = 512, id: Swift::String? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnGroundImageEventHandler? = nil)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
public struct RasterLayer : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public let state: MapConductorFoundation::RasterLayerState
  public init(state: MapConductorFoundation::RasterLayerState)
  public init(source: MapConductorFoundation::RasterLayerSource, opacity: Swift::Double = 1.0, visible: Swift::Bool = true, zIndex: Swift::Int = 0, userAgent: Swift::String = RasterLayerState.defaultUserAgent, id: Swift::String? = nil, extraHeaders: [Swift::String : Swift::String]? = nil)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
public struct Marker : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public let state: MapConductorFoundation::MarkerState
  public init(state: MapConductorFoundation::MarkerState)
  public init(position: MapConductorFoundation::GeoPoint, id: Swift::String? = nil, extra: Any? = nil, icon: (any MapConductorFoundation::MarkerIconProtocol)? = nil, animation: MapConductorFoundation::MarkerAnimation? = nil, clickable: Swift::Bool = true, draggable: Swift::Bool = false, zIndex: Swift::Int? = nil, onClick: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onDrag: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragEnd: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateEnd: MapConductorFoundation::OnMarkerEventHandler? = nil)
  public init(position: MapConductorFoundation::GeoPoint, id: Swift::String? = nil, extra: Any? = nil, icon: MapConductorFoundation::DefaultMarkerIcon, animation: MapConductorFoundation::MarkerAnimation? = nil, clickable: Swift::Bool = true, draggable: Swift::Bool = false, zIndex: Swift::Int? = nil, onClick: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onDrag: MapConductorFoundation::OnMarkerEventHandler? = nil, onDragEnd: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateStart: MapConductorFoundation::OnMarkerEventHandler? = nil, onAnimateEnd: MapConductorFoundation::OnMarkerEventHandler? = nil)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
public struct InfoBubble : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public let marker: MapConductorFoundation::MarkerState
  public let tailOffset: CoreFoundation::CGPoint
  public let useIconMetrics: Swift::Bool
  public var swiftUIContent: SwiftUICore::AnyView? {
    get
  }
  public var uiViewContent: UIKit::UIView? {
    get
  }
  public init<Content>(marker: MapConductorFoundation::MarkerState, bubbleColor: SwiftUICore::Color = .white, borderColor: SwiftUICore::Color = .black, borderWidth: CoreFoundation::CGFloat = 2.0, contentPadding: CoreFoundation::CGFloat = 8.0, cornerRadius: CoreFoundation::CGFloat = 4.0, tailSize: CoreFoundation::CGFloat = 8.0, @SwiftUICore::ViewBuilder content: () -> Content) where Content : SwiftUICore::View
  public init<Content>(position: MapConductorFoundation::GeoPoint, id: Swift::String? = nil, bubbleColor: SwiftUICore::Color = .white, borderColor: SwiftUICore::Color = .black, borderWidth: CoreFoundation::CGFloat = 2.0, contentPadding: CoreFoundation::CGFloat = 8.0, cornerRadius: CoreFoundation::CGFloat = 4.0, tailSize: CoreFoundation::CGFloat = 8.0, @SwiftUICore::ViewBuilder content: () -> Content) where Content : SwiftUICore::View
  public init(marker: MapConductorFoundation::MarkerState, tailOffset: CoreFoundation::CGPoint = CGPoint(x: 0.5, y: 1.0), uiViewContent: UIKit::UIView)
  public init(position: MapConductorFoundation::GeoPoint, id: Swift::String? = nil, tailOffset: CoreFoundation::CGPoint = CGPoint(x: 0.5, y: 1.0), uiViewContent: UIKit::UIView)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
public struct InfoBubbleCustom : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public init<Content>(marker: MapConductorFoundation::MarkerState, tailOffset: CoreFoundation::CGPoint, @SwiftUICore::ViewBuilder content: () -> Content) where Content : SwiftUICore::View
  public init(marker: MapConductorFoundation::MarkerState, tailOffset: CoreFoundation::CGPoint, uiViewContent: UIKit::UIView)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
public struct Polyline : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public let state: MapConductorFoundation::PolylineState
  public init(state: MapConductorFoundation::PolylineState)
  public init(points: [any MapConductorFoundation::GeoPointProtocol], id: Swift::String? = nil, strokeColor: UIKit::UIColor = .black, strokeWidth: Swift::Double = 1.0, geodesic: Swift::Bool = false, zIndex: Swift::Int = 0, extra: Any? = nil, onClick: MapConductorFoundation::OnPolylineEventHandler? = nil)
  public init(bounds: MapConductorFoundation::GeoRectBounds, id: Swift::String? = nil, strokeColor: UIKit::UIColor = .black, strokeWidth: Swift::Double = 1.0, geodesic: Swift::Bool = false, zIndex: Swift::Int = 0, extra: Any? = nil, onClick: MapConductorFoundation::OnPolylineEventHandler? = nil)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
public struct Polygon : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public let state: MapConductorFoundation::PolygonState
  public init(state: MapConductorFoundation::PolygonState)
  public init(points: [any MapConductorFoundation::GeoPointProtocol], holes: [[any MapConductorFoundation::GeoPointProtocol]] = [], id: Swift::String? = nil, strokeColor: UIKit::UIColor = .black, strokeWidth: Swift::Double = 1.0, fillColor: UIKit::UIColor = .clear, geodesic: Swift::Bool = false, zIndex: Swift::Int = 0, extra: Any? = nil, onClick: MapConductorFoundation::OnPolygonEventHandler? = nil)
  public init(bounds: MapConductorFoundation::GeoRectBounds, id: Swift::String? = nil, strokeColor: UIKit::UIColor = .black, strokeWidth: Swift::Double = 1.0, fillColor: UIKit::UIColor = .clear, geodesic: Swift::Bool = false, zIndex: Swift::Int = 0, extra: Any? = nil, onClick: MapConductorFoundation::OnPolygonEventHandler? = nil)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
public struct Rectangle : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public let state: MapConductorFoundation::RectangleState
  public init(state: MapConductorFoundation::RectangleState)
  public init(bounds: MapConductorFoundation::GeoRectBounds, id: Swift::String? = nil, strokeColor: UIKit::UIColor = .black, strokeWidth: Swift::Double = 1.0, fillColor: UIKit::UIColor = .clear, zIndex: Swift::Int = 0, extra: Any? = nil, onClick: MapConductorFoundation::OnRectangleEventHandler? = nil)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
public struct Circle : MapConductorSwiftUI::MapOverlayItemProtocol, Swift::Identifiable {
  public let id: Swift::String
  public let state: MapConductorFoundation::CircleState
  public init(state: MapConductorFoundation::CircleState)
  public init(center: any MapConductorFoundation::GeoPointProtocol, radiusMeters: Swift::Double, geodesic: Swift::Bool = true, clickable: Swift::Bool = true, strokeColor: UIKit::UIColor = .red, strokeWidth: Swift::Double = 1.0, fillColor: UIKit::UIColor = UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.5), id: Swift::String? = nil, zIndex: Swift::Int? = nil, extra: Any? = nil, onClick: MapConductorFoundation::OnCircleEventHandler? = nil)
  public func append(to content: inout MapConductorSwiftUI::MapViewContent)
  public typealias ID = Swift::String
}
@_Concurrency::MainActor @preconcurrency public struct MapViewBase<MapContent, TopContent> : SwiftUICore::View where MapContent : SwiftUICore::View, TopContent : SwiftUICore::View {
  @_Concurrency::MainActor @preconcurrency public init(attributionRules: [MapConductorFoundation::AttributionRule], camera: any MapConductorFoundation::MapCameraPositionProtocol, content: MapConductorSwiftUI::MapViewContent, @SwiftUICore::ViewBuilder mapContent: @escaping () -> MapContent, @SwiftUICore::ViewBuilder topContent: @escaping () -> TopContent)
  @_Concurrency::MainActor @preconcurrency public var body: some SwiftUICore::View {
    get
  }
  public typealias Body = @_opaqueReturnTypeOf("$s19MapConductorSwiftUI0A8ViewBaseV4bodyQrvp", 0) __<MapContent, TopContent>
}
extension MapConductorSwiftUI::MapViewBase where TopContent == SwiftUICore::EmptyView {
  @_Concurrency::MainActor @preconcurrency public init(attributionRules: [MapConductorFoundation::AttributionRule], camera: any MapConductorFoundation::MapCameraPositionProtocol, content: MapConductorSwiftUI::MapViewContent, @SwiftUICore::ViewBuilder mapContent: @escaping () -> MapContent)
}
public protocol MapOverlayItemProtocol {
  func append(to content: inout MapConductorSwiftUI::MapViewContent)
}
public protocol ViewBasedMapOverlay : MapConductorSwiftUI::MapOverlayItemProtocol, SwiftUICore::View {
}
public struct MapViewContent {
  public var markers: [MapConductorSwiftUI::Marker]
  public var infoBubbles: [MapConductorSwiftUI::InfoBubble]
  public var polylines: [MapConductorSwiftUI::Polyline]
  public var polygons: [MapConductorSwiftUI::Polygon]
  public var circles: [MapConductorSwiftUI::Circle]
  public var groundImages: [MapConductorSwiftUI::GroundImage]
  public var rasterLayers: [MapConductorSwiftUI::RasterLayer]
  public var views: [SwiftUICore::AnyView]
  public var markerTilingOptions: MapConductorFoundation::MarkerTilingOptions {
    get
    set
  }
  public var polylineTilingOptions: MapConductorFoundation::PolylineTilingOptions {
    get
    set
  }
  public var circleTilingOptions: MapConductorFoundation::CircleTilingOptions {
    get
    set
  }
  public var polygonSyncHandlers: [any MapConductorFoundation::PolygonSyncHandler]
  public init()
}
@_functionBuilder public enum MapViewContentBuilder {
  public static func buildBlock() -> MapConductorSwiftUI::MapViewContent
  public static func buildBlock(_ components: MapConductorSwiftUI::MapViewContent...) -> MapConductorSwiftUI::MapViewContent
  public static func buildOptional(_ component: MapConductorSwiftUI::MapViewContent?) -> MapConductorSwiftUI::MapViewContent
  public static func buildEither(first component: MapConductorSwiftUI::MapViewContent) -> MapConductorSwiftUI::MapViewContent
  public static func buildEither(second component: MapConductorSwiftUI::MapViewContent) -> MapConductorSwiftUI::MapViewContent
  public static func buildArray(_ components: [MapConductorSwiftUI::MapViewContent]) -> MapConductorSwiftUI::MapViewContent
  public static func buildExpression<T>(_ expression: T) -> MapConductorSwiftUI::MapViewContent where T : MapConductorSwiftUI::ViewBasedMapOverlay
  @_disfavoredOverload public static func buildExpression(_ expression: any MapConductorSwiftUI::MapOverlayItemProtocol) -> MapConductorSwiftUI::MapViewContent
  public static func buildExpression(_ expression: MapConductorSwiftUI::MapViewContent) -> MapConductorSwiftUI::MapViewContent
}
@_Concurrency::MainActor @preconcurrency public struct DefaultInfoBubbleView : SwiftUICore::View {
  @_Concurrency::MainActor @preconcurrency public init(bubbleColor: SwiftUICore::Color = .white, borderColor: SwiftUICore::Color = .black, borderWidth: CoreFoundation::CGFloat = 2.0, contentPadding: CoreFoundation::CGFloat = 8.0, cornerRadius: CoreFoundation::CGFloat = 4.0, tailSize: CoreFoundation::CGFloat = 8.0, content: SwiftUICore::AnyView)
  @_Concurrency::MainActor @preconcurrency public var body: some SwiftUICore::View {
    get
  }
  public typealias Body = @_opaqueReturnTypeOf("$s19MapConductorSwiftUI21DefaultInfoBubbleViewV4bodyQrvp", 0) __
}
public struct MarkerIconMetrics {
  public let size: CoreFoundation::CGSize
  public let anchor: CoreFoundation::CGPoint
  public let infoAnchor: CoreFoundation::CGPoint
  public init(size: CoreFoundation::CGSize, anchor: CoreFoundation::CGPoint, infoAnchor: CoreFoundation::CGPoint)
}
@_Concurrency::MainActor final public class InfoBubbleOverlayCoordinator {
  public typealias Projection = (any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?
  public typealias MarkerStateResolver = (_ markerId: Swift::String, _ bubbleMarker: MapConductorFoundation::MarkerState) -> MapConductorFoundation::MarkerState
  public typealias IconMetricsProvider = (_ markerState: MapConductorFoundation::MarkerState) -> MapConductorSwiftUI::MarkerIconMetrics
  @_Concurrency::MainActor public init(container: UIKit::UIView, project: @escaping MapConductorSwiftUI::InfoBubbleOverlayCoordinator.MapConductorSwiftUI::Projection, projectionGate: @escaping () -> Swift::Bool = { true }, resolveMarkerStateForIcon: @escaping MapConductorSwiftUI::InfoBubbleOverlayCoordinator.MapConductorSwiftUI::MarkerStateResolver = { _, bubbleMarker in bubbleMarker }, iconMetrics: @escaping MapConductorSwiftUI::InfoBubbleOverlayCoordinator.MapConductorSwiftUI::IconMetricsProvider)
  @_Concurrency::MainActor final public func syncInfoBubbles(_ bubbles: [MapConductorSwiftUI::InfoBubble])
  @_Concurrency::MainActor final public func removeInfoBubbleView(for id: Swift::String)
  @_Concurrency::MainActor final public func updateAllLayouts()
  @_Concurrency::MainActor final public func updateInfoBubblePosition(for id: Swift::String)
  @_Concurrency::MainActor final public func updateInfoBubblePosition(for id: Swift::String, screenPoint: CoreFoundation::CGPoint)
  @_Concurrency::MainActor final public func unbind()
  @objc deinit
}
@_Concurrency::MainActor @preconcurrency public struct MapAttributionOverlay : SwiftUICore::View {
  @_Concurrency::MainActor @preconcurrency public init(designRules: [MapConductorFoundation::AttributionRule], rasterLayers: [MapConductorSwiftUI::RasterLayer], camera: any MapConductorFoundation::MapCameraPositionProtocol)
  @_Concurrency::MainActor @preconcurrency public var body: some SwiftUICore::View {
    get
  }
  public typealias Body = @_opaqueReturnTypeOf("$s19MapConductorSwiftUI0A18AttributionOverlayV4bodyQrvp", 0) __
}
@available(*, deprecated, message: "Pass the layers' states: rasterLayers.map(\\.state)")
public func resolveMapAttributions(designRules: [MapConductorFoundation::AttributionRule], rasterLayers: [MapConductorSwiftUI::RasterLayer], camera: any MapConductorFoundation::MapCameraPositionProtocol) -> [Swift::String]
@_hasMissingDesignatedInitializers @_Concurrency::MainActor final public class MapHostView<Map> : UIKit::UIView where Map : UIKit::UIView {
  @_Concurrency::MainActor final public let map: Map
  @_Concurrency::MainActor public init<State>(map: Map, coordinator: MapConductorFoundation::MapViewCoordinatorBase<State>) where State : MapConductorFoundation::MapViewStateProtocol
  @objc deinit
}
@_Concurrency::MainActor @preconcurrency public struct MapViewStyleApplier : SwiftUI::UIViewRepresentable {
  @_Concurrency::MainActor @preconcurrency public init(host: MapConductorFoundation::MapViewStyleHost, style: (any MapConductorFoundation::MapViewStyle)?, onDiagnostics: (([Swift::String]) -> Swift::Void)? = nil)
  @_Concurrency::MainActor @preconcurrency public func makeUIView(context _: MapConductorSwiftUI::MapViewStyleApplier.SwiftUI::Context) -> UIKit::UIView
  @_Concurrency::MainActor @preconcurrency public func updateUIView(_: UIKit::UIView, context _: MapConductorSwiftUI::MapViewStyleApplier.SwiftUI::Context)
  public typealias Body = Swift::Never
  public typealias Coordinator = Swift::Void
  public typealias UIViewType = UIKit::UIView
}
@_Concurrency::MainActor final public class MarkerAnimationOverlayCoordinator : MapConductorFoundation::MarkerAnimationOverlayHost {
  public typealias Projection = (any MapConductorFoundation::GeoPointProtocol) -> CoreFoundation::CGPoint?
  @_Concurrency::MainActor final public let store: MapConductorFoundation::MarkerAnimationStore
  @_Concurrency::MainActor public init(container: UIKit::UIView, project: @escaping MapConductorSwiftUI::MarkerAnimationOverlayCoordinator.MapConductorSwiftUI::Projection, projectionGate: @escaping () -> Swift::Bool = { true }, store: MapConductorFoundation::MarkerAnimationStore? = nil)
  @_Concurrency::MainActor final public func start(_ entry: MapConductorFoundation::MarkerAnimationOverlayEntry)
  @_Concurrency::MainActor final public func unbind()
  @objc deinit
}
extension MapConductorSwiftUI::MapViewBase : Swift::Sendable {}
extension MapConductorSwiftUI::DefaultInfoBubbleView : Swift::Sendable {}
extension MapConductorSwiftUI::InfoBubbleOverlayCoordinator : Swift::Sendable {}
extension MapConductorSwiftUI::MapAttributionOverlay : Swift::Sendable {}
extension MapConductorSwiftUI::MapViewStyleApplier : Swift::Sendable {}
extension MapConductorSwiftUI::MarkerAnimationOverlayCoordinator : Swift::Sendable {}
