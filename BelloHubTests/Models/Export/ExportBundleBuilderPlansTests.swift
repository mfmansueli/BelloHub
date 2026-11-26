//
//  ExportBundleBuilderPlansTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// FT-02: Export all lists every treatment plan, ended ones too, with the sessions done, the interval and her notes.
@Suite("ExportBundleBuilder plans")
struct ExportBundleBuilderPlansTests {
    private let builder = ExportBundleBuilder(
        formatters: Formatters(
            locale: Locale(identifier: "en_US"), timeZone: TimeZone(identifier: "America/Sao_Paulo") ?? .current,
            currencyCode: "BRL"
        ),
        locale: Locale(identifier: "en"), now: TestClock.now
    )

    @Test("Each plan is a row with the client's name, sessions done of the total, the interval, the ending and notes")
    func plansTable() throws {
        let ana = Client(name: "Ana Costa", createdAt: TestClock.days(-90))
        let running = SessionPlan(
            clientID: ana.id, name: "Legs", serviceName: "Laser", totalSessions: 6, intervalWeeks: 4,
            startDate: TestClock.days(-60), remindToRebook: true, sessionsBefore: 1, notes: "Sensitive on the left"
        )
        let ended = SessionPlan(
            clientID: ana.id, name: "Face", totalSessions: 3, intervalWeeks: 2, startDate: TestClock.days(-80),
            remindToRebook: false, endedAt: TestClock.days(-40), ending: .stopped
        )
        var visit = makeAppointment(clientID: ana.id, daysFromNow: -30, status: .completed)
        visit.sessionPlanID = running.id
        var snapshot = ExportSnapshot()
        snapshot.clients = [ana]
        snapshot.plans = [running, ended]
        snapshot.appointments = [visit]

        let table = builder.plansTable(snapshot)

        #expect(table.header.first == "Client")
        #expect(table.rows.count == 2)
        let face = try #require(table.rows.first)
        #expect(face[0] == "Ana Costa" && face[1] == "Face")
        #expect(face[7] == "Stopped")
        let legs = try #require(table.rows.last)
        #expect(legs[2] == "Laser")
        #expect(legs[3] == "2" && legs[4] == "6", "one before the app and one completed visit")
        #expect(legs[9] == "Sensitive on the left")
    }
}
