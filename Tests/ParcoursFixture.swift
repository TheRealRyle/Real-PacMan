import Foundation
@testable import ParcoursCore

extension ParcoursCatalogue {
    static func loadVerney(bundle: Bundle) throws -> GameRoute {
        let url = bundle.url(forResource: "verney-draft", withExtension: "json")!
        let route = try JSONDecoder().decode(GameRoute.self, from: Data(contentsOf: url))
        try route.validate()
        return route
    }
}
