import SwiftUI

/// A catalogue name never grants access to map data by itself.
struct RouteAccessView: View {
    let id: UUID
    let name: String
    var resumeVersion: Int?
    @Environment(GameStore.self) private var game
    @Environment(GameSettings.self) private var settings
    @State private var route: GameRoute?
    @State private var error: String?
    @State private var attempt = 0
    @State private var offline = OfflineMapStore()

    var body: some View {
        Group {
            if let route {
                if resumeVersion != nil {
                    GameplayView()
                } else {
                    ParcoursModeView(route: route)
                }
            } else {
                ArcadePage(title: name.uppercased(), symbol: "map.fill") {
                    if let error {
                        Text(error).foregroundStyle(.white)
                        ArcadeActionButton { attempt += 1 } label: {
                            Label("RETRY", systemImage: "arrow.clockwise")
                        }.buttonStyle(ArcadeButtonStyle(color: .cyan))
                    } else {
                        ProgressView("Loading map…").tint(.yellow)
                    }
                }
            }
        }
        .task(id: attempt) {
            error = nil
            do {
                var hasOfflinePack = false
                if let saved = game.archive.routes.filter({ $0.id == id && (resumeVersion == nil || $0.version == resumeVersion) })
                    .max(by: { $0.version < $1.version }), game.isDownloaded(saved) {
                    await offline.refreshStatus(for: saved)
                    hasOfflinePack = offline.isDownloaded
                }
                let loaded = try await game.loadRoute(id: id, version: resumeVersion,
                                                       server: settings.serverURL, allowDownload: hasOfflinePack)
                try Task.checkCancellation()
                route = loaded
            } catch is CancellationError {
                return
            } catch {
                self.error = settings.serverURL.isEmpty
                    ? "Add a map server in Settings to load this map. Only downloaded maps are available offline."
                    : "This map could not be loaded from the server. Check your connection and try again. Only downloaded maps are available offline."
            }
        }
    }
}
