//
//  BeforeVisitSummaryTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BeforeVisitSummary")
struct BeforeVisitSummaryTests {
    private let locale = Locale(identifier: "en")

    private func makeVisit(_ day: Int, reaction: String? = nil, next: String? = nil, appointmentID: UUID? = nil)
        -> VisitSummary {
        var record = makeRecord(clientID: UUID(), createdAt: TestClock.days(day))
        record.appointmentID = appointmentID
        record.reaction = reaction
        record.nextVisitReminder = next
        return VisitSummary(
            record: record, visitDate: .resolve(record, appointmentStart: nil), photos: [], incidents: [],
            state: .locked, summary: nil
        )
    }

    private func makeBooking(_ day: Int, clientID: UUID = UUID(), status: AppointmentStatus = .completed)
        -> Appointment {
        Appointment(
            clientID: clientID, serviceName: "Glow Facial", startsAt: TestClock.days(day),
            endsAt: TestClock.days(day).addingTimeInterval(3_600), status: status, createdAt: TestClock.now
        )
    }

    private func make(_ client: Client, visits: BeforeVisitSummary.Visits = .init(), today: Bool = true)
        -> BeforeVisitSummary {
        BeforeVisitSummary(client: client, important: ImportantToKnow(client), visits: visits, remembersToday: today)
    }

    @Test("Allergies and sensitivities are whole, however many; the rest shows two lines and counts what is left")
    func allergiesAlwaysWhole() {
        var client = makeClient(name: "Marina Costa")
        client.allergies = ["Fragrance", "Latex", "Nickel", "Parabens", "Propolis"]
        client.sensitivities = ["Acids over 20%"]
        client.importantNote = "Warm water\nNo steam\nNo perfume"
        client.recurringRequests = ["T zone only", "Quiet room"]
        client.preferences = ["Late afternoon"]
        let shown = make(client).shown()
        #expect(shown.important.first == .allergies(client.allergies))
        #expect(shown.important == [
            .allergies(client.allergies), .sensitivities(client.sensitivities), .note("Warm water"), .note("No steam")
        ])
        #expect(shown.remember == ["T zone only", "Quiet room"])
        #expect(shown.hidden == 2)
    }

    @Test("In her record what to remember is neither shown nor counted: About has it")
    func recordTop() {
        var client = makeClient(name: "Marina Costa")
        client.allergies = ["Fragrance"]
        client.preferences = ["One", "Two", "Three"]
        let shown = make(client).shown(includesRemember: false)
        #expect(shown.remember.isEmpty && shown.hidden == 0)
    }

    @Test("The newest dated line comes first, so what she has just asked to remember is always read")
    func newestLineFirst() {
        var client = makeClient(name: "Marina Costa")
        client.importantNote = "Warm water"
        client.rememberedLines = ["First", "Second", "Third"].map { RememberedLine(text: $0, since: TestClock.now) }
        #expect(make(client).shown().important == [.note("Third"), .note("Second")])
        #expect(make(client).shown().hidden == 2)
        #expect(make(client).shown(limit: .max).hidden == 0)
    }

    @Test("The note left for this visit is the first thing to remember, and only for a visit ahead")
    func rememberToday() {
        var client = makeClient(name: "Marina Costa")
        client.preferences = ["Late afternoon"]
        let visits = BeforeVisitSummary.Visits(previousVisit: makeVisit(-20, next: " Lighter pressure "))
        #expect(make(client, visits: visits).remember == ["Lighter pressure", "Late afternoon"])
        #expect(make(client, visits: visits, today: false).remember == ["Late afternoon"])
    }

    @Test("The same line is never read twice")
    func noLineTwice() {
        var client = makeClient(name: "Marina Costa")
        client.recurringRequests = ["Quiet room"]
        client.preferences = ["quiet ROOM", "Late afternoon"]
        #expect(make(client).remember == ["Quiet room", "Late afternoon"])
    }

    @Test("With no visit before it, it is the first time; with one, it never says so")
    func firstTime() {
        let client = makeClient(name: "Renata Alves")
        #expect(make(client).isFirstTime && make(client).important.isEmpty && make(client).remember.isEmpty)
        let visits = BeforeVisitSummary.Visits(lastBooking: makeBooking(-30))
        #expect(!make(client, visits: visits).isFirstTime)
    }

    @Test("A last visit with nothing written is said as it is, with the last written one after it")
    func unwrittenLastVisit() {
        let client = makeClient(name: "Júlia Mendes")
        let written = makeVisit(-60)
        let booking = makeBooking(-20)
        let both = BeforeVisitSummary.Visits(previousVisit: written, lastBooking: booking)
        #expect(make(client, visits: both).last == [.unwritten(booking), .written(written)])
        let older = BeforeVisitSummary.Visits(previousVisit: written, lastBooking: makeBooking(-90))
        #expect(make(client, visits: older).last == [.written(written)])
        let own = makeVisit(-60, appointmentID: booking.id)
        #expect(make(client, visits: .init(previousVisit: own, lastBooking: booking)).last == [.written(own)])
        #expect(make(client, visits: .init(lastBooking: booking)).last == [.unwritten(booking)])
    }

    @Test("Only this client's completed bookings before the visit count as the last one")
    func lastBooking() {
        let client = UUID()
        let expected = makeBooking(-20, clientID: client)
        let all = [
            makeBooking(-40, clientID: client), expected, makeBooking(-10, clientID: client, status: .cancelled),
            makeBooking(-5), makeBooking(3, clientID: client)
        ]
        #expect(BeforeVisitSummary.lastBooking(of: client, before: TestClock.now, in: all) == expected)
    }

    @Test("The short version starts with the allergies whole and stops at its limit")
    func brief() {
        var client = makeClient(name: "Marina Costa")
        client.allergies = ["Fragrance", "Latex"]
        client.sensitivities = ["Acids over 20%"]
        client.recurringRequests = ["T zone only", "Quiet room"]
        let lines = make(client).brief(limit: 3, in: locale)
        #expect(lines.count == 3)
        #expect(lines.first?.contains("Fragrance") == true && lines.first?.contains("Latex") == true)
        #expect(lines.last?.contains("T zone only") == true)
        #expect(make(client).startsWithAlert)
    }

    @Test("Home's line about the last time is how the client felt; with nothing written there is no line")
    func lastWords() {
        let client = makeClient(name: "Marina Costa")
        let felt = BeforeVisitSummary.Visits(previousVisit: makeVisit(-20, reaction: "Mild stinging\nGone in an hour"))
        #expect(make(client, visits: felt).lastWords(in: locale) { $0.joined(separator: ", ") } == "Mild stinging")
        let unwritten = BeforeVisitSummary.Visits(lastBooking: makeBooking(-20))
        #expect(make(client, visits: unwritten).lastWords(in: locale) { $0.joined(separator: ", ") } == nil)
    }
}
