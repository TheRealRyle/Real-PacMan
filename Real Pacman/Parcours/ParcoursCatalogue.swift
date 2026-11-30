import Foundation

enum ParcoursCatalogue {
    static let verneyID = UUID(uuidString: "7DAB402C-797E-4B41-A47D-54D01D1CF361")!

    static func entries(saved: [GameRoute], listings: [RouteListing] = []) -> [ParcoursCandidate] {
        // Only server listings and real saved maps belong in the playable catalogue.
        var entries = listings.map {
            ParcoursCandidate(id: $0.id, name: $0.name, description: $0.description, route: nil)
        }
        for route in saved where !entries.contains(where: { $0.id == route.id }) {
            entries.append(ParcoursCandidate(id: route.id, name: route.name,
                description: route.parcours?.description ?? "Published parcours", route: nil))
        }
        return entries.map { entry in
            if let route = saved.filter({ $0.id == entry.id }).max(by: { $0.version < $1.version }) {
                return ParcoursCandidate(id: route.id, name: route.name,
                    description: route.parcours?.description ?? "Published parcours", route: route)
            }
            if let listing = listings.first(where: { $0.id == entry.id }) {
                return ParcoursCandidate(id: listing.id, name: listing.name, description: listing.description, route: nil)
            }
            return entry
        }
    }
}
