//
//  FormLinkServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("FormLinkService")
struct FormLinkServiceTests {
    private struct Rig {
        let service: FormLinkService
        let inbox: FakeInboxRepository
        let vault: VaultService
        let forms: FakeFormVersions
        let queue: OutboundQueue
        let suite: String
    }

    private func makeRig(hasPro: Bool = true, health: Bool = true) async throws -> Rig {
        let inbox = FakeInboxRepository()
        await inbox.setFormLinkNow(formsNow)
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        if health { try await #require(vault.repository).save(makeHealthTemplate(version: 2)) }
        let suite = "test.formLinks.\(UUID().uuidString)"
        let queue = OutboundQueue(
            repository: inbox, defaults: UserDefaults(suiteName: suite) ?? .standard, now: { formsNow },
            retryDelays: [.seconds(600)], sleeper: { try await Task.sleep(for: $0) }
        )
        queue.start(userID: "pro-1")
        let forms = FakeFormVersions(hasPro: hasPro)
        let service = FormLinkService(vault: vault, inbox: inbox, queue: queue, now: { formsNow })
        service.forms = forms
        return Rig(service: service, inbox: inbox, vault: vault, forms: forms, queue: queue, suite: suite)
    }

    private let client = makeID(500)
    private let skin = FormLinkTarget.custom(formID: makeID(1), version: 1)

    @Test("Her own form: the version is locked, only its questions are published, and the link is kept")
    func createsCustom() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }

        let link = try await rig.service.create(for: client, target: skin)

        #expect(rig.forms.used == ["\(makeID(1).uuidString)v1"])
        let published = try #require(await rig.inbox.publishedForms[link.wireID] ?? nil)
        #expect(published == PublicForm(makeSkinForm()))
        #expect(link.title == "Skin follow-up" && link.questionCount == 5)
        #expect(try await rig.vault.repository?.formLinks() == [link])
        #expect(rig.service.state(of: link) == .created)
    }

    @Test("Asking twice for the same client and version gives the same link, published once")
    func reusesOpenLink() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let first = try await rig.service.create(for: client, target: skin)
        let again = try await rig.service.create(for: client, target: skin)
        #expect(first.id == again.id)
        #expect(await rig.inbox.writes.filter { $0.hasPrefix("createFormLink") }.count == 1)
    }

    @Test("Without Pro her own form is refused before anything is locked or published; the health form still goes")
    func proGate() async throws {
        let rig = try await makeRig(hasPro: false)
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        await #expect(throws: FormLinkError.needsPro) { try await rig.service.create(for: client, target: skin) }
        #expect(rig.forms.used.isEmpty)
        #expect(await rig.inbox.writes.isEmpty)

        let health = try await rig.service.create(for: client, target: .health(version: 0))
        #expect(health.target == .health(version: 2), "the link records the health form she has now")
        #expect(await rig.inbox.publishedForms[health.wireID] == .some(nil), "the health form publishes no questions")
    }

    @Test("No health form yet: the link is not made")
    func noHealthForm() async throws {
        let rig = try await makeRig(health: false)
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        await #expect(throws: FormLinkError.noHealthForm) {
            try await rig.service.create(for: client, target: .health(version: 1))
        }
    }

    @Test("Sharing records her channel; cancelling removes the link and asks the server to stop it")
    func shareAndCancel() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let link = try await rig.service.create(for: client, target: skin)

        await rig.service.markShared(link, via: .whatsApp)
        let shared = try #require(rig.service.link(id: link.id))
        #expect(rig.service.state(of: shared) == .shared)
        #expect(rig.service.status(for: client).waitingState == .shared)

        try await rig.service.cancel(shared)
        #expect(rig.service.links.isEmpty)
        #expect(try await rig.vault.repository?.formLinks().isEmpty == true)
        let inbox = rig.inbox
        #expect(await Wait.until { await inbox.writes.contains("cancelFormLink:\(link.wireID)") })
    }

    @Test("A server that refuses leaves nothing on her phone")
    func serverFailure() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        await rig.inbox.setWriteFailure(.unreachable)
        await #expect(throws: FormLinkError.server(.unreachable)) {
            try await rig.service.create(for: client, target: skin)
        }
        #expect(rig.service.links.isEmpty)
        #expect(try await rig.vault.repository?.formLinks().isEmpty == true)
    }
}
