//
//  NotePlaceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Where a note is read again (D278): every place has its own line, and the appointment's names its day.
@Suite("NotePlace")
struct NotePlaceTests {
    private let english = Locale(identifier: "en_US")

    @Test("Each place has its own line")
    func linesDiffer() {
        let lines = [NotePlace.importantToKnow, .appointmentDay("12 Dec"), .visit].map {
            String(localized: $0.appearsIn.localized(in: english))
        }
        #expect(Set(lines).count == lines.count)
        #expect(lines.allSatisfy { $0.hasPrefix("Shows in:") })
    }

    @Test("The appointment's note names its day")
    func appointmentDay() {
        let line = String(localized: NotePlace.appointmentDay("12 Dec").appearsIn.localized(in: english))
        #expect(line.contains("12 Dec"))
    }
}
