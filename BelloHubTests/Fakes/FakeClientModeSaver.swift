//
//  FakeClientModeSaver.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Client mode's filing without a vault: it records what was saved, and fails on demand.
@MainActor
final class FakeClientModeSaver: ClientModeSaving {
    struct Failure: Error {}

    var failsSave = false
    var failsPrepare = false
    private(set) var consents: [ConsentRecord] = []
    private(set) var filings: [ClientModeFiling.FormFiling] = []
    private(set) var healthForms: [HealthForm] = []

    func prepareSelfie(_ source: Data) async throws -> Data {
        if failsPrepare { throw Failure() }
        return source
    }

    func preparePhoto(_ source: Data) async throws -> PhotoData {
        if failsPrepare { throw Failure() }
        return PhotoData(image: source, thumbnail: source)
    }

    func preparePaperPhoto(_ source: Data) async throws -> ConsentDocument {
        if failsPrepare { throw Failure() }
        return ConsentDocument(kind: .photo, fileName: nil, contentType: "public.jpeg", data: source, thumbnail: nil)
    }

    func prepareFile(at url: URL) async throws -> ConsentDocument {
        if failsPrepare { throw Failure() }
        return ConsentDocument(
            kind: .file, fileName: url.lastPathComponent, contentType: "com.adobe.pdf", data: Data([1]), thumbnail: nil
        )
    }

    func consentPage(sha256: String) async -> Data? { nil }

    func save(_ consent: ConsentRecord) async throws {
        if failsSave { throw Failure() }
        consents.append(consent)
    }

    func save(_ filing: ClientModeFiling.FormFiling) async throws {
        if failsSave { throw Failure() }
        filings.append(filing)
    }

    func save(_ health: HealthForm) async throws {
        if failsSave { throw Failure() }
        healthForms.append(health)
    }
}
