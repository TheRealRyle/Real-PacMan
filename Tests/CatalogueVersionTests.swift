import Testing
import Foundation
@testable import ParcoursCore

struct CatalogueVersionTests {
    @Test("An empty server catalogue does not invent unpublished parcours")
    func namesOnly() {
        let entries = ParcoursCatalogue.entries(saved: [])
        #expect(entries.isEmpty)
    }

    @Test("Published listings appear without adding the old preview locations")
    func publishedListings() throws {
        let fixture = try ParcoursCatalogue.loadVerney(bundle: .module)
        let route = GameRoute(id: UUID(), name: "Published USMB", version: fixture.version,
                              coordinates: fixture.coordinates, pellets: fixture.pellets,
                              mapStyleURL: fixture.mapStyleURL)
        let entries = ParcoursCatalogue.entries(saved: [], listings: [RouteListing(route)])
        #expect(entries.count == 1)
        #expect(entries.first?.id == route.id)
        #expect(entries.first?.name == route.name)
        #expect(entries.first?.route == nil)
    }

    @Test("Downloaded maps remain listed without server metadata")
    func offlineListing() throws {
        let route = try ParcoursCatalogue.loadVerney(bundle: .module)
        let entries = ParcoursCatalogue.entries(saved: [route], listings: [RouteListing(route)])
        #expect(entries.count == 1)
        #expect(entries.first?.route == route)
    }

    @Test("Server catalogue uses the newest supplied version")
    func newerServer() throws {
        let route = try ParcoursCatalogue.loadVerney(bundle: .module)
        let newer = GameRoute(id: route.id, name: "New server version", version: route.version + 1,
                              coordinates: route.coordinates, pellets: route.pellets,
                              mapStyleURL: route.mapStyleURL)
        #expect(ParcoursCatalogue.entries(saved: [route, newer]).first?.route == newer)
    }
}

private final class RouteResponseProtocol: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        do {
            let route = try ParcoursCatalogue.loadVerney(bundle: .module)
            let data = try JSONEncoder().encode([route])
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch { client?.urlProtocol(self, didFailWithError: error) }
    }
    override func stopLoading() {}
}

@MainActor
struct MapAvailabilityTests {
    private func file() -> URL { URL.temporaryDirectory.appending(path: UUID().uuidString + ".json") }

    @Test("Fetching maps persists names but does not create offline downloads")
    func onlineIsNotDownload() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [RouteResponseProtocol.self]
        let url = file()
        let store = GameStore(fileURL: url, routeSession: URLSession(configuration: configuration))
        await store.fetchRoutes(server: "https://maps.example.com")
        let route = try #require(store.remoteRoutes.first)
        #expect(store.archive.routes.isEmpty)
        #expect(!store.isDownloaded(route))
        let restored = GameStore(fileURL: url)
        #expect(restored.availableRoutes.isEmpty)
        #expect(restored.archive.listings?.first?.name == route.name)
        // Even an in-memory route cannot bypass the server on the next launch.
        await #expect(throws: URLError.self) { try await store.loadRoute(id: route.id, server: "") }
    }

    @Test("Explicit downloads survive restart and load without a server")
    func downloadedMap() async throws {
        let url = file()
        let route = try ParcoursCatalogue.loadVerney(bundle: .module)
        let store = GameStore(fileURL: url)
        store.saveDownloadedRoute(route)
        let restored = GameStore(fileURL: url)
        #expect(restored.isDownloaded(route))
        #expect(try await restored.loadRoute(id: route.id, server: "") == route)
        await #expect(throws: URLError.self) {
            try await restored.loadRoute(id: route.id, server: "", allowDownload: false)
        }
    }

    @Test("Removing a download persists, preserves other versions and keeps walks and results")
    func removeDownload() async throws {
        let url = file()
        defer { try? FileManager.default.removeItem(at: url) }
        let route = try ParcoursCatalogue.loadVerney(bundle: .module)
        let newer = GameRoute(id: route.id, name: route.name, version: route.version + 1,
                              coordinates: route.coordinates, pellets: route.pellets,
                              mapStyleURL: route.mapStyleURL)
        let store = GameStore(fileURL: url)
        store.saveDownloadedRoute(route)
        store.saveDownloadedRoute(newer)
        store.start(route)
        store.finish()
        store.start(newer)
        store.pause()
        store.removeDownloadedRoute(route)

        let restored = GameStore(fileURL: url)
        #expect(!restored.isDownloaded(route))
        #expect(restored.isDownloaded(newer))
        #expect(restored.archive.results.count == 1)
        #expect(restored.archive.results.first?.route == route)
        #expect(restored.archive.activeSession?.route == newer)
        await #expect(throws: URLError.self) {
            try await restored.loadRoute(id: route.id, version: route.version, server: "")
        }
        restored.removeDownloadedRoute(newer)
        let withoutDownloads = GameStore(fileURL: url)
        #expect(withoutDownloads.archive.routes.isEmpty)
        #expect(withoutDownloads.archive.downloadedRouteKeys?.isEmpty == true)
        #expect(withoutDownloads.archive.activeSession?.route == newer)
        #expect(withoutDownloads.archive.results.first?.route == route)
        let entries = ParcoursCatalogue.entries(saved: withoutDownloads.availableRoutes,
                                               listings: withoutDownloads.archive.listings ?? [])
        #expect(entries.count == 1)
        #expect(entries.first?.id == route.id)
        #expect(entries.first?.route == nil)
        await #expect(throws: URLError.self) {
            try await withoutDownloads.loadRoute(id: route.id, server: "")
        }
        withoutDownloads.saveDownloadedRoute(newer)
        #expect(GameStore(fileURL: url).isDownloaded(newer))
    }

    @Test("Legacy automatic caches retain names but cannot grant offline play")
    func legacyCache() throws {
        let url = file()
        let route = try ParcoursCatalogue.loadVerney(bundle: .module)
        var archive = GameArchive()
        archive.downloadedRouteKeys = nil
        archive.routes = [route]
        try JSONEncoder().encode(archive).write(to: url)
        let restored = GameStore(fileURL: url)
        #expect(restored.archive.routes.isEmpty)
        #expect(restored.archive.listings?.first?.id == route.id)
        #expect(!restored.isDownloaded(route))
    }
}
