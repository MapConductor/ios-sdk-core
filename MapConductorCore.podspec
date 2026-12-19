Pod::Spec.new do |s|
  s.name = "MapConductorCore"
  s.version = "1.5.0"
  s.summary = "MapConductor's provider-agnostic core types and protocols."
  s.license = { :type => "Apache-2.0", :file => "LICENSE" }
  s.author = "MapConductor"
  s.homepage = "https://github.com/MapConductor/ios-sdk-core"
  s.source = { :git => "https://github.com/MapConductor/ios-sdk-core.git", :tag => s.version.to_s }
  s.platform = :ios, "15.1"
  s.swift_version = "5.9"
  # CocoaPods builds one module per pod, so the pod compiles the UI-free core
  # and the SwiftUI layer together as MapConductorCore, which is the module
  # SwiftPM's MapConductorCore re-exports them under. The SwiftUI layer's
  # `import MapConductorFoundation` is guarded by `canImport` for this.
  # Sources/MapConductorCore only holds SwiftPM's re-exports.
  s.source_files = "Sources/MapConductorFoundation/**/*.swift", "Sources/MapConductorSwiftUI/**/*.swift"
  # The two parts share `package` declarations, which need a package name.
  s.pod_target_xcconfig = { "OTHER_SWIFT_FLAGS" => "$(inherited) -package-name mapconductor_core" }
  # The C shim is its own pod so that `import CTilePng` resolves. See
  # CTilePng.podspec for why it cannot be source files in here.
  s.dependency "CTilePng", "~> 1.5"
  # The Rust PNG encoder. Marker tiles are rasterised in-process and the
  # platform encoder is several times slower; MarkerTileRenderer falls back to
  # it if this is missing, so the pod stays usable either way.
  s.vendored_frameworks = "TilePng.xcframework"
end
