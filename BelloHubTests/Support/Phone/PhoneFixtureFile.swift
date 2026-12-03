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
        guard let url = Bundle(for: BundleToken.self).url(forResource: "phone-fixtures", withExtension: "json")
        else { throw Failure.missingFile }
        return try JSONDecoder().decode(PhoneFixtureFile.self, from: Data(contentsOf: url))
    }

    static func rows(_ kinds: String...) throws -> [PhoneFixture] {
        try load().cases.filter { kinds.contains($0.kind) }
    }
}
