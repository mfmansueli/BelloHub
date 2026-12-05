//
//  AppointmentEditOptionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Edit visit with a service that has options (D183): other options are a change of service, and the name, the
/// options and the length follow.
@Suite("AppointmentEditRules options")
struct AppointmentEditOptionsTests {
    private let underarm = ServiceOption(name: "Underarm", minutes: 15, priceAmount: 60, position: 0)
    private let lip = ServiceOption(name: "Upper lip", minutes: 10, priceAmount: 40, position: 1)

    private func makeLaser() -> Service {
        Service(name: "Laser", durationMinutes: 10, options: [underarm, lip], optionChoice: .oneOrMore)
    }

    private func makeVisit(_ laser: Service) -> Appointment {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        return AppointmentBuilder.appointment(from: AppointmentBuilder.Choice(
            clientID: UUID(), service: laser, visitType: .treatment, addOns: [], guestNames: [], startsAt: start,
            options: [underarm]
        ), now: start)
    }

    @Test("Adding an option renames the visit and makes it longer")
    func moreOptions() {
        let laser = makeLaser()
        let visit = makeVisit(laser)
        let edited = AppointmentEditRules.edited(visit, change: AppointmentEditRules.Change(
            service: laser, options: [underarm, lip], addOns: [], guests: [], note: ""
        ))
        #expect(edited.serviceName == "Laser: Underarm + Upper lip")
        #expect(edited.totalMinutes == 25)
        #expect(edited.serviceOptions?.map(\.optionID) == [underarm.id, lip.id])
    }

    @Test("The same options change nothing")
    func sameOptions() {
        let laser = makeLaser()
        let visit = makeVisit(laser)
        #expect(!AppointmentEditRules.changes(visit, change: AppointmentEditRules.Change(
            service: laser, options: [underarm], addOns: [], guests: [], note: ""
        )))
    }
}
