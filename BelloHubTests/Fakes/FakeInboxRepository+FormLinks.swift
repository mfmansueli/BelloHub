//
//  FakeInboxRepository+FormLinks.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Form links like the server: made, turned off, and (P6) the time each one was first opened.
extension FakeInboxRepository {
    func setFormLinkNow(_ now: Date) { formLinkNow = now }

    /// `https://bellohub.app/f/Form<linkId>…`, valid 30 days; a write failure makes it fail like the server.
    func createFormLink(
        linkId: String, content: FormLinkContent, visit: FormLinkVisit?, asksWhatChanged: Bool
    ) async throws -> FormLinkAddress {
        try write("createFormLink:\(linkId):\(Self.target(of: content))")
        await formLinkGate?.wait()
        publishedForms[linkId] = content.form
        publishedVisits[linkId] = visit
        let token = String(("Form" + linkId.filter { $0.isLetter || $0.isNumber } + String(repeating: "0", count: 22))
            .prefix(22))
        let url = URL(string: "https://bellohub.app/f/\(token)") ?? URL(filePath: "/")
        return FormLinkAddress(url: url, expiresAt: formLinkNow.addingTimeInterval(FormLinkRules.lifetime))
    }

    func cancelFormLink(linkId: String) async throws {
        try write("cancelFormLink:\(linkId)")
    }

    func formLinkOpenings(linkIds: [String]) async throws -> [String: Date] {
        if let readFailure { throw readFailure }
        reads.append("getFormLinkOpens:\(linkIds.joined(separator: ","))")
        return openings.filter { linkIds.contains($0.key) }
    }

    /// P6: the links the server says the client opened, by lowercased id.
    func setOpenings(_ openings: [String: Date]) {
        self.openings = openings
    }
}
