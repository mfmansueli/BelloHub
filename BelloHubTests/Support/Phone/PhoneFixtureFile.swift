//
//  PhoneFixtureFile.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// The shared telephone fixtures: the same file the web and the server tests read (scripts/sync-phone-engine.sh copies
/// it), so the three agree on every number in it.
struct PhoneFixtureFile: Decodable {
    let engine: String
    let metadata: String
    let rules: Int
    let cases: [PhoneFixture]

    private final class BundleToken {}

    enum Failure: Error {
        case missingFile
    }

    static func load() throws -> PhoneFixtureFile {
        try JSONDecoder().decode(PhoneFixtureFile.self, from: data())
    }

    static func rows(_ kinds: String...) throws -> [PhoneFixture] {
        try load().cases.filter { kinds.contains($0.kind) }
    }

    /// The rows that say "no country", which is not the same as saying nothing; `Codable` cannot tell the two apart.
    static func idsWithNoCountry() throws -> Set<String> {
        let file = try JSONSerialization.jsonObject(with: data()) as? [String: Any]
        let rows = file?["cases"] as? [[String: Any]] ?? []
        return Set(rows.filter { $0["country"] is NSNull }.compactMap { $0["id"] as? String })
    }

    private static func data() throws -> Data {
        guard let url = Bundle(for: BundleToken.self).url(forResource: "phone-fixtures", withExtension: "json")
        else { throw Failure.missingFile }
        return try Data(contentsOf: url)
    }
}
