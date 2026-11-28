import Foundation

struct GameSession: Codable, Identifiable {
    let id: UUID
    // The session keeps its original map, including pellet values, even if a newer version is published.
    let route: GameRoute
    let startedAt: Date
    var rules: ModeProgress? = nil
    var mode: ParcoursMode? = .explore
    var collectedPelletIDs: Set<UUID> = []
    var distanceMeters: Double = 0
    var finishedAt: Date?
    var syncedAt: Date?
    var playerID: UUID?
    var playerServer: String?
    // Derive the score from collected pellets rather than keeping a separate total that could drift.
    var score: Int { route.pellets.filter { collectedPelletIDs.contains($0.id) }.reduce(0) { $0 + $1.value } }
}
