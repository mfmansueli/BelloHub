//
//  ClientLinkPlanTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientLinkPlan")
struct ClientLinkPlanTests {
    private func visit(
        bookingID: String? = "bk-1", status: AppointmentStatus = .booked, startsIn hours: Double = 24
    ) -> Appointment {
        let start = TestClock.now.addingTimeInterval(hours * 3600)
        var appointment = Appointment(
            clientID: UUID(), serviceName: "Facial", startsAt: start, endsAt: start.addingTimeInterval(3600),
            totalMinutes: 60, status: status, createdAt: TestClock.days(-3)
        )
        appointment.bookingID = bookingID
        return appointment
    }

    @Test("A visit from the booking page that still holds its time asks for the client's own link")
    func manageLink() {
        #expect(ClientLinkPlan.request(for: visit(), now: TestClock.now) == .manageLink(bookingID: "bk-1"))
        // Still in progress: the visit has started but not ended.
        let started = visit(startsIn: -0.5)
        #expect(ClientLinkPlan.request(for: started, now: TestClock.now) == .manageLink(bookingID: "bk-1"))
    }

    @Test("A visit she added herself uses her booking page")
    func addedByHand() {
        #expect(ClientLinkPlan.request(for: visit(bookingID: nil), now: TestClock.now) == .bookingPage(.addedByHand))
        #expect(ClientLinkPlan.request(for: visit(bookingID: ""), now: TestClock.now) == .bookingPage(.addedByHand))
    }

    @Test("A cancelled or missed visit has nothing to change: booking page", arguments: [
        AppointmentStatus.cancelled, .noShow
    ])
    func notActive(status: AppointmentStatus) {
        #expect(ClientLinkPlan.request(for: visit(status: status), now: TestClock.now) == .bookingPage(.notActive))
        let ended = visit(status: status, startsIn: -2)
        #expect(ClientLinkPlan.request(for: ended, now: TestClock.now) == .bookingPage(.notActive))
    }

    @Test("A visit that took place keeps the client's own link for six days (WEB-03)", arguments: [
        AppointmentStatus.booked, .confirmed, .completed
    ])
    func afterTheVisit(status: AppointmentStatus) {
        let ended = visit(status: status, startsIn: -2)
        #expect(ClientLinkPlan.request(for: ended, now: TestClock.now) == .manageLink(bookingID: "bk-1"))
        let almostSixDays = visit(status: status, startsIn: -(6 * 24 - 0.5))
        #expect(ClientLinkPlan.request(for: almostSixDays, now: TestClock.now) == .manageLink(bookingID: "bk-1"))
        let older = visit(status: status, startsIn: -(6 * 24 + 2))
        #expect(ClientLinkPlan.request(for: older, now: TestClock.now) == .bookingPage(.notActive))
    }

    @Test("After the visit the check-in and aftercare replies open the check-in page; others the client's own page")
    func checkInLink() {
        let own = ClientLinkChoice(source: .manageLink, link: "https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv")
        let ended = TestClock.now.addingTimeInterval(-3600)
        let checkIn = BuiltInQuickReply.checkIn.rawValue
        #expect(ClientLinkPlan.messageLink(own, builtInKey: checkIn, endsAt: ended, now: TestClock.now)
            == "https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv/checkin")
        let aftercare = BuiltInQuickReply.aftercare.rawValue
        #expect(ClientLinkPlan.messageLink(own, builtInKey: aftercare, endsAt: ended, now: TestClock.now)
            == "https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv/checkin")
        let confirm = BuiltInQuickReply.confirm.rawValue
        #expect(ClientLinkPlan.messageLink(own, builtInKey: confirm, endsAt: ended, now: TestClock.now) == own.link)
        // Before the visit ends the check-in page is closed: the client's own page instead.
        let ahead = TestClock.now.addingTimeInterval(3600)
        #expect(ClientLinkPlan.messageLink(own, builtInKey: checkIn, endsAt: ahead, now: TestClock.now) == own.link)
        // Her booking page never gets a path.
        let page = ClientLinkChoice(source: .bookingPage(.addedByHand), link: "https://bellohub.app/maria")
        #expect(ClientLinkPlan.messageLink(page, builtInKey: checkIn, endsAt: ended, now: TestClock.now) == page.link)
    }

    @Test("A hand-added visit the site does not know is registered for a link while the link still makes sense")
    func registersOnDemand() {
        var fromLink = visit(bookingID: nil)
        fromLink.origin = .bookingLink
        var completed = visit(bookingID: nil, status: .completed, startsIn: -48)
        #expect(ClientLinkPlan.registersOnDemand(visit(bookingID: nil), now: TestClock.now))
        #expect(ClientLinkPlan.registersOnDemand(completed, now: TestClock.now), "the check-in after the visit")
        completed.endsAt = TestClock.days(-7)
        #expect(!ClientLinkPlan.registersOnDemand(completed, now: TestClock.now), "too long after the visit")
        #expect(!ClientLinkPlan.registersOnDemand(visit(bookingID: "bk-1"), now: TestClock.now))
        #expect(!ClientLinkPlan.registersOnDemand(visit(bookingID: nil, status: .cancelled), now: TestClock.now))
        #expect(!ClientLinkPlan.registersOnDemand(fromLink, now: TestClock.now))
    }

    @Test("The health form link travels with her next visit from the booking site (D62-6)")
    func formVisit() {
        let later = visit(bookingID: "bk-later", startsIn: 72)
        let next = visit(bookingID: "bk-next", startsIn: 24)
        let byHand = visit(bookingID: nil, startsIn: 2)
        let cancelled = visit(bookingID: "bk-gone", status: .cancelled, startsIn: 4)
        let past = visit(bookingID: "bk-past", startsIn: -48)
        let all = [later, byHand, cancelled, past, next]
        #expect(ClientLinkPlan.formVisit(among: all, now: TestClock.now)?.bookingID == "bk-next")
        // With none from the site, her next visit added by hand carries it (registered for it).
        #expect(ClientLinkPlan.formVisit(among: [byHand, cancelled, past], now: TestClock.now)?.id == byHand.id)
        #expect(ClientLinkPlan.formVisit(among: [cancelled, past], now: TestClock.now) == nil)
        #expect(ClientLinkPlan.formVisit(among: [], now: TestClock.now) == nil)
        #expect(ClientLinkPlan.formLink("https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv")
            == "https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv/form")
        #expect(ClientLinkPlan.formLink("https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv/")
            == "https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv/form")
    }

    @Test("A minted link is reused for 25 minutes and never after it expired")
    func reuse() throws {
        let url = try #require(URL(string: "https://bellohub.app/m/AbCdEfGhIjKlMnOpQrStUv"))
        let link = ClientManageLink(url: url, expiresAt: TestClock.now.addingTimeInterval(3600))
        let fetched = TestClock.now
        #expect(ClientLinkPlan.canReuse(link, fetchedAt: fetched, now: fetched.addingTimeInterval(24 * 60)))
        #expect(!ClientLinkPlan.canReuse(link, fetchedAt: fetched, now: fetched.addingTimeInterval(25 * 60)))
        #expect(!ClientLinkPlan.canReuse(link, fetchedAt: fetched, now: fetched.addingTimeInterval(-60)))
        let expiring = ClientManageLink(url: url, expiresAt: TestClock.now.addingTimeInterval(60))
        #expect(!ClientLinkPlan.canReuse(expiring, fetchedAt: fetched, now: fetched.addingTimeInterval(120)))
    }

    @Test("Only a link that could exist but was not obtained is worth asking again")
    func retry() {
        #expect(ClientLinkChoice(source: .bookingPage(.offline), link: nil).canRetry)
        #expect(ClientLinkChoice(source: .bookingPage(.failed), link: nil).canRetry)
        #expect(!ClientLinkChoice(source: .bookingPage(.addedByHand), link: nil).canRetry)
        #expect(!ClientLinkChoice(source: .bookingPage(.notActive), link: nil).canRetry)
        #expect(!ClientLinkChoice(source: .manageLink, link: "https://x").canRetry)
    }
}
