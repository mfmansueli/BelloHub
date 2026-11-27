//
//  AlertsToastLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("AlertsToastLine")
struct AlertsToastLineTests {
    @Test("Each card she resolves says where it went, and what a refusal says")
    func resolvedPairs() {
        let checkin = MailboxAlerts.Item.checkin(id: "c", feeling: .good, note: nil, photo: nil, who: nil)
        let handled = AlertsToastLine.resolved(checkin)
        #expect(handled.done == .handled && handled.failed == .handleFailed)
        let unopened = AlertsToastLine.resolved(.unopened(id: "u"))
        #expect(unopened.done == .removed && unopened.failed == .removeFailed)
        let unmatched = AlertsToastLine.resolved(.unmatched(id: "m", isForm: true))
        #expect(unmatched.done == .removed && unmatched.failed == .removeFailed)
    }

    @Test("No line carries an argument: nothing about the client reaches a toast")
    func plainWords() {
        let lines: [AlertsToastLine] = [
            .allSeen, .handled, .handleFailed, .kept, .answered, .removed, .removeFailed, .attached, .attachFailed
        ]
        for line in lines { #expect(!line.text.isEmpty && !line.text.contains("%")) }
        #expect(AlertsToastLine.allSeen.text == "All marked as seen")
    }
}
