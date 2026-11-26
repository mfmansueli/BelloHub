//
//  RequestOutcomeAnnouncementTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("RequestOutcomeAnnouncement")
struct RequestOutcomeAnnouncementTests {
    @Test("Her approval landing is announced, naming the e-mail only when the client gave one")
    func approval() {
        #expect(RequestOutcomeAnnouncement.line(from: .sending, to: .accepted, request: .booking, clientHasEmail: true)
            == .approved(emailed: true))
        #expect(RequestOutcomeAnnouncement.line(from: .sending, to: .accepted, request: .booking, clientHasEmail: false)
            == .approved(emailed: false))
        #expect(RequestOutcomeAnnouncement.approved(emailed: true).text == "Approved · the client gets an email")
        #expect(RequestOutcomeAnnouncement.approved(emailed: false).text == "Request approved")
    }

    @Test("A reschedule accepted reads as a moved visit; a decline reads the same for both requests")
    func rescheduleAndDecline() {
        #expect(RequestOutcomeAnnouncement.line(
            from: .sending, to: .accepted, request: .reschedule, clientHasEmail: true
        ) == .moved(emailed: true))
        #expect(RequestOutcomeAnnouncement.line(
            from: .sending, to: .declined, request: .reschedule, clientHasEmail: false
        ) == .declined(emailed: false))
    }

    @Test("Nothing is said when it was not her answer landing, or when a suggested time declined it")
    func silentCases() {
        #expect(RequestOutcomeAnnouncement.line(from: .open, to: .accepted, request: .booking, clientHasEmail: true)
            == nil, "opened on an answered request, or answered elsewhere")
        #expect(RequestOutcomeAnnouncement.line(from: .sending, to: .open, request: .booking, clientHasEmail: true)
            == nil, "a failure keeps the request open; its error line says why")
        #expect(RequestOutcomeAnnouncement.line(
            from: .sending, to: .declined, request: .booking, clientHasEmail: true, suggested: true
        ) == nil)
    }
}
