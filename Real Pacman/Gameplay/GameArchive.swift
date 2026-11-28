import Foundation

/// Groups the data needed to restore progress after the app closes.
struct GameArchive: Codable {
    var routes: [GameRoute] = []
    var activeSession: GameSession?
    var results: [GameSession] = []
}
