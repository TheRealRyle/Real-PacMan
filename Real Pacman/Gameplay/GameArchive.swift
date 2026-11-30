import Foundation

/// Groups the data needed to restore progress after the app closes.
struct GameArchive: Codable {
    var downloadedRouteKeys: Set<String>? = []
    var listings: [RouteListing]?
    var routes: [GameRoute] = []
    var activeSession: GameSession?
    var results: [GameSession] = []
}

/// Catalogue metadata can persist without retaining any map geometry or pellets.
struct RouteListing: Codable, Identifiable {
    let id: UUID
    let name: String
    let description: String

    init(_ route: GameRoute) {
        id = route.id
        name = route.name
        description = route.parcours?.description ?? "Published parcours"
    }
}
