import SwiftUI

/// Each versioned selection card owns its download and refreshes from persistent packs.
struct ParcoursDownloadView: View {
    @Environment(GameStore.self) private var game
    let route: GameRoute
    @State private var offline = OfflineMapStore()
    // Changing this flag starts or cancels the view-owned download task.
    @State private var downloadRequested = false
    @State private var removalRequested = false
    @State private var showsRemoveConfirmation = false
    @State private var removalError: String?
    @State private var showsRemovalError = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(spacing: 10) {
            Label(offline.isDownloaded ? "DOWNLOADED · READY OFFLINE" : "OFFLINE MAP", systemImage: offline.isDownloaded ? "checkmark.circle.fill" : "arrow.down.circle")
                .font(.caption.weight(.heavy))
                .foregroundStyle(offline.isDownloaded ? Color.green : Color.white)
            Text(offline.status)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .accessibilityLabel("\(route.name): \(offline.status)")
            if offline.isRemoving {
                ProgressView("Removing download…").tint(.cyan)
            } else if offline.isDownloading {
                if let progress = offline.progress {
                    ProgressView(value: progress).tint(.cyan)
                        .accessibilityLabel("Offline map download progress")
                } else {
                    ProgressView().tint(.cyan).accessibilityLabel("Downloading offline map")
                }
                ArcadeActionButton { downloadRequested = false } label: {
                    Label("PAUSE DOWNLOAD", systemImage: "pause.fill")
                }.buttonStyle(ArcadeButtonStyle(color: .yellow))
            } else if !offline.isDownloaded {
                ArcadeActionButton { downloadRequested = true } label: {
                    Label(offline.canResume ? "RESUME DOWNLOAD" : "DOWNLOAD PARCOURS", systemImage: "arrow.down.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: .cyan))
                .disabled(offline.isChecking || downloadRequested || removalRequested)
            }
            if offline.isDownloaded || offline.canResume || game.isDownloaded(route) {
                ArcadeActionButton { showsRemoveConfirmation = true } label: {
                    Label("REMOVE DOWNLOAD", systemImage: "trash")
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ArcadeButtonStyle(color: .orange))
                .disabled(offline.isChecking || offline.isDownloading || offline.isRemoving || downloadRequested || removalRequested)
            }

        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 16))
        .confirmationDialog("Remove offline download?", isPresented: $showsRemoveConfirmation, titleVisibility: .visible) {
            Button("Remove download", role: .destructive) { removalRequested = true }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Remove \(route.name) version \(route.version) from offline downloads? Your saved walks, results and achievements will stay. You will need the server to load this version again.")
        }
        .alert("Download could not be removed", isPresented: $showsRemovalError) {
            Button("OK") {}
        } message: { Text(removalError ?? "Please try again.") }
        .task(id: removalRequested) {
            guard removalRequested else { return }
            defer { removalRequested = false }
            do {
                try await offline.removeDownload(for: route)
                // Change saved availability only after MapLibre confirms the pack is removed.
                game.removeDownloadedRoute(route)
            } catch is CancellationError { return }
            catch { removalError = error.localizedDescription; showsRemovalError = true }
        }
        .task {
            await offline.refreshStatus(for: route)
            if offline.isDownloaded { game.saveDownloadedRoute(route) }
        }
        .task(id: downloadRequested) {
            guard downloadRequested else { return }
            await offline.download(route)
            if offline.isDownloaded { game.saveDownloadedRoute(route) }
            downloadRequested = false
        }
        .onChange(of: scenePhase) {
            if scenePhase != .active { downloadRequested = false }
        }
        .onDisappear { downloadRequested = false }
    }
}
