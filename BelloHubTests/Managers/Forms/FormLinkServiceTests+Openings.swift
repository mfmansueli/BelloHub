//
//  FormLinkServiceTests+Openings.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// P6 (D230): the time the client first opened a link, read from the server and kept in her vault.
extension FormLinkServiceTests {
    @Test("A load asks which sent links were opened and keeps the time, in memory and in the vault")
    func readsOpenings() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let link = try await rig.service.create(for: client, target: skin)
        let notSent = try await rig.service.create(for: makeID(501), target: skin)
        await rig.service.markShared(link, via: .whatsApp)
        let openedAt = formsNow.addingTimeInterval(-600)
        await rig.inbox.setOpenings([link.wireID: openedAt])

        await rig.service.load()

        #expect(rig.service.link(id: link.id)?.openedAt == openedAt)
        #expect(rig.service.link(id: notSent.id)?.openedAt == nil)
        #expect(try await rig.vault.repository?.formLinks().first { $0.id == link.id }?.openedAt == openedAt)
        let asked = await rig.inbox.reads.filter { $0.hasPrefix("getFormLinkOpens") }
        #expect(asked == ["getFormLinkOpens:\(link.wireID)"])
    }

    @Test("Asked at most once a minute; a link known to be opened is never asked again")
    func asksOnce() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let link = try await rig.service.create(for: client, target: skin)
        await rig.service.markShared(link, via: .whatsApp)

        await rig.service.load()
        await rig.service.load()

        #expect(await rig.inbox.reads.filter { $0.hasPrefix("getFormLinkOpens") }.count == 1)
        #expect(rig.service.link(id: link.id)?.openedAt == nil, "a server without the opening changes nothing")
    }
}
