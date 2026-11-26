//
//  CheckinKeepingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CheckinKeeping (FT-10)")
struct CheckinKeepingTests {
    private func makeMessage(
        feeling: String = "reaction", note: String? = "  Red near the brows ", submittedAt: Date? = TestClock.days(-1)
    ) -> MailboxMessage {
        MailboxMessage(
            id: "ck-1", bookingId: "bk-1", content: .checkin(feeling: feeling, note: note, photo: nil),
            receivedAt: TestClock.now, submittedAt: submittedAt
        )
    }

    @Test("The record keeps the client's words, trimmed, dated when the client sent them")
    func checkin() throws {
        let clientID = UUID()
        let kept = try #require(CheckinKeeping.checkin(
            from: makeMessage(), placement: CheckinKeeping.Placement(clientID: clientID), id: UUID()
        ))
        #expect(kept.feeling == .reaction)
        #expect(kept.note == "Red near the brows")
        #expect(kept.sentAt == TestClock.days(-1))
        #expect(kept.sourceID == "ck-1")
        #expect(kept.clientID == clientID)
    }

    @Test("A send time after the server received it reads as the time it was received")
    func sentAtNeverLater() {
        #expect(CheckinKeeping.sentAt(makeMessage(submittedAt: TestClock.days(2))) == TestClock.now)
        #expect(CheckinKeeping.sentAt(makeMessage(submittedAt: nil)) == TestClock.now)
    }

    @Test("A blank note is not kept, an unknown feeling reads as all normal")
    func blanks() throws {
        let kept = try #require(CheckinKeeping.checkin(
            from: makeMessage(feeling: "weird", note: "   "), placement: CheckinKeeping.Placement(clientID: UUID()),
            id: UUID()
        ))
        #expect(kept.note == nil)
        #expect(kept.feeling == .okay)
    }

    @Test("The check-in names its visit's record when the visit has one")
    func recordOfTheVisit() {
        let appointmentID = UUID()
        let record = TreatmentRecord(
            clientID: UUID(), appointmentID: appointmentID, serviceName: "Glow", createdAt: TestClock.now,
            status: .finalized
        )
        #expect(CheckinKeeping.recordID(appointmentID: appointmentID, in: [record]) == record.id)
        #expect(CheckinKeeping.recordID(appointmentID: UUID(), in: [record]) == nil)
        #expect(CheckinKeeping.recordID(appointmentID: nil, in: [record]) == nil)
    }

    @Test("Log a reaction starts from the option tapped and the note, never from a symptom")
    func prefill() throws {
        let prefill = try #require(CheckinKeeping.prefill(makeMessage()) { "Skin: \($0.rawValue)" })
        #expect(prefill.notes == "Skin: reaction\n“Red near the brows”")
        #expect(prefill.occurredAt == TestClock.days(-1))
        let noNote = try #require(CheckinKeeping.prefill(makeMessage(note: nil)) { _ in "Skin" })
        #expect(noNote.notes == "Skin")
    }

    @Test("The kept photo is private to her")
    func photo() {
        let photo = CheckinKeeping.photo(id: UUID(), clientID: UUID(), recordID: nil, takenAt: TestClock.now)
        #expect(photo.visibility == .professionalOnly)
    }
}
