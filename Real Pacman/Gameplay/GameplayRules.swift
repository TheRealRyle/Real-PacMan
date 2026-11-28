import Foundation

/// Shared distances and zoom limits keep walking, demos and settings consistent.
enum GameplayRules {
    static let collectionRadiusMeters: Double = 8
    static let defaultZoom: Double = 17.5
    static let zoomRange: ClosedRange<Double> = 16...19
}
