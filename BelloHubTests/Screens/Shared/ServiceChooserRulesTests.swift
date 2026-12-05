//
//  ServiceChooserRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceChooserRules")
struct ServiceChooserRulesTests {
    private let underarm = ServiceOption(name: "Underarm", minutes: 15, priceAmount: 60, position: 0)
    private let lip = ServiceOption(name: "Upper lip", minutes: 10, priceAmount: 40, position: 1)

    private func makeLaser(_ choice: OptionChoice) -> Service {
        Service(name: "Laser", durationMinutes: 10, options: [underarm, lip], optionChoice: choice)
    }

    @Test("With one or more a tap toggles, kept in her order")
    func oneOrMore() {
        let laser = makeLaser(.oneOrMore)
        let both = ServiceChooserRules.toggling(underarm.id, in: [lip.id], of: laser)
        #expect(both == [underarm.id, lip.id])
        #expect(ServiceChooserRules.toggling(lip.id, in: both, of: laser) == [underarm.id])
    }

    @Test("With just one a tap replaces the choice")
    func one() {
        let laser = makeLaser(.one)
        #expect(ServiceChooserRules.toggling(lip.id, in: [underarm.id], of: laser) == [lip.id])
    }

    @Test("The row shows the composed name, and packages are never offered")
    func summaryAndOffered() {
        let laser = makeLaser(.oneOrMore)
        #expect(ServiceChooserRules.summary(of: laser, options: [lip.id, underarm.id]) == "Laser: Underarm + Upper lip")
        let package = Service(name: "Laser", durationMinutes: 10, kind: .package)
        #expect(ServiceChooserRules.offered([laser, package]).map(\.id) == [laser.id])
    }
}
