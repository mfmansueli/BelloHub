//
//  FakeFormVersions.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Her own forms as the link service and the mailbox see them, with the plan the test sets and the versions it locks.
@MainActor
final class FakeFormVersions: FormVersionProviding {
    var currentAccess: FormsAccess
    var stored: [CustomForm]
    private(set) var used: [String] = []
    private(set) var loads = 0
    /// Her forms cannot be read (a locked iPhone).
    var loadError: (any Error)?
    /// The pages of her consent documents on this iPhone, by hash (D227).
    var pages: [String: ConsentPageImage] = [:]

    init(forms: [CustomForm] = [makeSkinForm()], hasPro: Bool = true) {
        stored = forms
        currentAccess = FormsAccess(hasPro: hasPro)
    }

    var forms: [CustomForm] {
        Dictionary(grouping: stored, by: \.formID).values.compactMap { $0.max { $0.version < $1.version } }
            .sorted { $0.title < $1.title }
    }

    func load() async throws {
        loads += 1
        if let loadError { throw loadError }
    }

    func version(_ version: Int, of formID: UUID) -> CustomForm? {
        stored.first { $0.formID == formID && $0.version == version }
    }

    func markUsed(formID: UUID, version: Int) async throws -> CustomForm {
        used.append("\(formID.uuidString)v\(version)")
        guard let index = stored.firstIndex(where: { $0.formID == formID && $0.version == version }) else {
            throw CancellationError()
        }
        if stored[index].usedAt == nil { stored[index].usedAt = formsNow }
        return stored[index]
    }

    func consentPage(sha256: String) async throws -> ConsentPageImage? {
        pages[sha256]
    }
}
