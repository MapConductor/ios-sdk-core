// `import MapConductorCore` keeps bringing everything it always did: the
// UI-free core (MapConductorFoundation) and the SwiftUI layer
// (MapConductorSwiftUI). A driver's `@_spi(MapConductorDriver) import
// MapConductorCore` keeps reaching both modules' driver API.
@_spi(MapConductorDriver) @_exported import MapConductorFoundation
@_spi(MapConductorDriver) @_exported import MapConductorSwiftUI
