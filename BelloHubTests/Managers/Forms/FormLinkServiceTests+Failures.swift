//
//  FormLinkServiceTests+Failures.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What she is told, and what stays right, when the server or the vault says no.
extension FormLinkServiceTests {
    @Test("The server refuses to turn it off: said, still ending, and Try again turns it off")
    func cancelRefused() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let link = try await rig.service.create(for: client, target: skin)
        await rig.inbox.setWriteFailure(.rejected)
        try await rig.service.cancel(link)
        let service = rig.service
        #expect(await Wait.untilMain { service.refusedCancellations == [link.id] })
        let ending = try #require(service.link(id: link.id))
        #expect(service.state(of: ending) == .ending, "it still opens")

        await rig.inbox.setWriteFailure(nil)
        service.retryCancel(ending)
        #expect(await Wait.untilMain { service.link(id: link.id)?.cancelledAt != nil })
        #expect(service.refusedCancellations.isEmpty)
    }

    @Test("A form edited since the first try is asked for anew, and the first one is let go")
    func editedBeforeTheRetry() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        await rig.inbox.setWriteFailure(.unreachable)
        await #expect(throws: FormLinkError.server(.unreachable)) {
            try await rig.service.create(for: client, target: skin)
        }
        let first = try #require(try await rig.vault.repository?.formLinks().first)
        rig.forms.stored[0].questions[0].text = "How does it feel now?"
        rig.forms.stored[0].updatedAt = formsNow.addingTimeInterval(60)

        await rig.inbox.setWriteFailure(nil)
        let made = try await rig.service.create(for: client, target: skin)
        #expect(made.id != first.id)
        #expect(try await rig.vault.repository?.formLinks() == [made])
        let inbox = rig.inbox
        #expect(await Wait.until { await inbox.writes.contains("cancelFormLink:\(first.wireID)") })
    }

    @Test("Sharing that cannot be kept says so to the screen")
    func shareNotKept() async {
        let service = FormLinkService(
            vault: VaultService(repository: nil), inbox: FakeInboxRepository(), queue: nil, now: { formsNow }
        )
        #expect(await !service.markShared(makeFormLink(clientID: client), via: .whatsApp))
    }
}
