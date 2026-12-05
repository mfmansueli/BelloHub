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
    struct Rig {
        let service: FormLinkService
        let inbox: FakeInboxRepository
        let vault: VaultService
        let forms: FakeFormVersions
        let queue: OutboundQueue
        let suite: String
    }

    func makeRig(hasPro: Bool = true, health: Bool = true) async throws -> Rig {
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

    let client = makeID(500)
    let skin = FormLinkTarget.custom(formID: makeID(1), version: 1)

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

    @Test("Sharing records her channel; turning it off keeps it as ending until the server confirms, then ended")
    func shareAndCancel() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let link = try await rig.service.create(for: client, target: skin)

        await rig.service.markShared(link, via: .whatsApp)
        let shared = try #require(rig.service.link(id: link.id))
        #expect(rig.service.state(of: shared) == .shared)

        await rig.inbox.setWriteFailure(.unreachable)
        try await rig.service.cancel(shared)
        let ending = try #require(rig.service.link(id: link.id))
        #expect(rig.service.state(of: ending) == .ending, "offline, the link still opens and the app says so")
        #expect(rig.service.openLink(for: client, target: skin) == nil, "it is not offered again")

        await rig.inbox.setWriteFailure(nil)
        await rig.queue.flushAsync()
        let service = rig.service
        #expect(await Wait.untilMain { service.link(id: link.id)?.cancelledAt != nil })
        #expect(rig.service.links.count == 1, "kept in the list as ended")
        #expect(try await rig.vault.repository?.formLinks().first?.cancelledAt == formsNow)
    }

    @Test("A request to turn a link off that was lost is sent again at the next load, once")
    func cancelSurvivesRelaunch() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        var ending = makeFormLink(clientID: client)
        ending.cancelRequestedAt = formsNow
        try await rig.vault.repository?.save(ending)
        await rig.inbox.setWriteFailure(.unreachable)

        await rig.service.load()
        await rig.service.load()
        #expect(rig.queue.pending.map(\.kind) == [.cancelFormLink(linkId: ending.wireID)])
    }

    @Test("An answer that raced the request to turn it off is kept on the link")
    func answerRacesCancel() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let link = try await rig.service.create(for: client, target: skin)
        // The mailbox filed the answer; this screen still holds the link as it was.
        try await rig.vault.repository?.save(FormLinkRules.answered(link, answerID: makeID(7), at: formsNow))
        try await rig.service.cancel(link)
        await rig.service.load()

        let kept = try #require(rig.service.link(id: link.id))
        #expect(rig.service.state(of: kept) == .answered && kept.answerID == makeID(7))
    }

    @Test("No answer from the server: the retry asks for the same link, also after a relaunch, and it is one link")
    func retryIsTheSameLink() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        await rig.inbox.setWriteFailure(.unreachable)
        for _ in 0..<2 {
            await #expect(throws: FormLinkError.server(.unreachable)) {
                try await rig.service.create(for: client, target: skin)
            }
        }
        #expect(rig.service.links.isEmpty, "not a link until the server confirms")
        let attempts = try #require(try await rig.vault.repository?.formLinks())
        #expect(attempts.count == 1 && attempts.first?.isPending == true)

        // Relaunch: another Service over the same vault, online again.
        await rig.inbox.setWriteFailure(nil)
        let relaunched = FormLinkService(vault: rig.vault, inbox: rig.inbox, queue: rig.queue, now: { formsNow })
        relaunched.forms = rig.forms
        await relaunched.load()
        #expect(relaunched.links.isEmpty)
        let made = try await relaunched.create(for: client, target: skin)

        #expect(made.id == attempts.first?.id)
        #expect(!made.isPending)
        #expect(Set(await rig.inbox.publishedForms.keys) == [made.wireID], "one link on the server")
        #expect(try await rig.vault.repository?.formLinks() == [made])
    }

    @Test("Never confirmed for a day: the server is asked to forget it and nothing stays")
    func staleAttempt() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        var attempt = makeFormLink(clientID: client, createdAt: formsNow.addingTimeInterval(-90_000))
        attempt.pendingSince = attempt.createdAt
        try await rig.vault.repository?.save(attempt)
        await rig.service.load()
        #expect(try await rig.vault.repository?.formLinks().isEmpty == true)
        let inbox = rig.inbox
        let asked = "cancelFormLink:\(attempt.wireID)"
        #expect(await Wait.until { await inbox.writes.contains(asked) })
    }

    @Test("A server that refuses leaves nothing on her phone")
    func serverRefusal() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        await rig.inbox.setWriteFailure(.rejected)
        await #expect(throws: FormLinkError.server(.rejected)) {
            try await rig.service.create(for: client, target: skin)
        }
        #expect(rig.service.links.isEmpty)
        #expect(try await rig.vault.repository?.formLinks().isEmpty == true)
        #expect(rig.forms.used.isEmpty, "the version stays hers to edit")
    }

    @Test("After a lock the link already open is found in the vault: never a second one for the same client")
    func openLinkSurvivesTheLock() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let first = try await rig.service.create(for: client, target: skin)
        rig.service.clear()
        #expect(await rig.service.hasOpenLink(for: client, target: skin), "read from the vault, not from memory")

        let again = try await rig.service.create(for: client, target: skin)
        #expect(again.id == first.id && rig.service.link(id: first.id) != nil)
        #expect(try await rig.vault.repository?.formLinks().count == 1)
        #expect(Set(await rig.inbox.publishedForms.keys) == [first.wireID])
    }

    @Test("Sharing from a screen that holds an older copy keeps the answer that arrived meanwhile")
    func sharedAfterTheAnswer() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let link = try await rig.service.create(for: client, target: skin)
        try await rig.vault.repository?.save(FormLinkRules.answered(link, answerID: makeID(7), at: formsNow))
        await rig.service.load()

        await rig.service.markShared(link, via: .whatsApp)
        let kept = try #require(rig.service.link(id: link.id))
        #expect(rig.service.state(of: kept) == .answered && kept.answerID == makeID(7))
    }

    @Test("A reading that a lock interrupted brings nothing back into memory, and the next one works")
    func lockDuringTheReading() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        try await rig.vault.repository?.save(makeFormLink(clientID: client))
        let service = rig.service
        let reading = Task.immediate { await service.load() }
        service.clear()
        await reading.value
        #expect(service.links.isEmpty && !service.hasLoaded)

        await service.load()
        #expect(service.links.count == 1 && service.hasLoaded)
    }

    @Test("A caller that comes while the list is being read goes on only once it is read")
    func secondCallerWaits() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        try await rig.vault.repository?.save(makeFormLink(clientID: client))
        let service = rig.service
        let first = Task.immediate { await service.load() }
        await service.load()
        #expect(service.hasLoaded && service.links.count == 1)
        await first.value
    }

    @Test("Correcting a sent form's title keeps asking the server for what the link was made with")
    func correctedTitleKeepsTheLink() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let link = try await rig.service.create(for: client, target: skin)
        let published = try #require(await rig.inbox.publishedForms[link.wireID] ?? nil)

        rig.forms.stored[0].title = "Skin follow-up, corrected"
        rig.forms.stored[0].details = "Corrected"
        _ = try await rig.service.address(of: link)

        #expect(await rig.inbox.publishedForms[link.wireID] == published)
    }
}
