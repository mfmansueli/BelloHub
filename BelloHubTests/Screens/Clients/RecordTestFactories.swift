//
//  RecordTestFactories.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A check-in message in the mailbox, matched to `clientID` (nil: nobody yet).
func makeCheckinMessage(
    id: String = UUID().uuidString, clientID: UUID?, receivedAt: Date = TestClock.days(-1),
    feeling: String = "okay", note: String? = nil
) -> MailboxMessage {
    var message = MailboxMessage(
        id: id, bookingId: "b-\(id)", content: .checkin(feeling: feeling, note: note, photo: nil),
        receivedAt: receivedAt, submittedAt: nil
    )
    message.match = clientID.map { MailboxClientMatch(clientID: $0) }
    return message
}

func makeKeptCheckin(clientID: UUID = UUID(), sentAt: Date = TestClock.days(-2)) -> ClientCheckin {
    ClientCheckin(
        id: UUID(), clientID: clientID, appointmentID: nil, recordID: nil, sentAt: sentAt, photoID: nil,
        sourceID: UUID().uuidString, feeling: .good, note: nil
    )
}

/// A field of hers that says something else now.
func makeChange(
    key: String = "routine", name: String = "Home routine", from: String = "Gentle soap",
    to value: String = "Gentle soap; sunscreen", at date: Date = TestClock.now, isFromAnswer: Bool = false
) -> RecordChange {
    RecordChange(
        key: key, name: name,
        from: .init(
            date: date.addingTimeInterval(-86_400),
            entry: RecordFieldEntry(key: key, name: name, kind: .text, value: from)
        ),
        to: .init(date: date, entry: RecordFieldEntry(key: key, name: name, kind: .text, value: value)),
        isFromAnswer: isFromAnswer
    )
}

/// A visit of the client's timeline with her own field answers.
func makeVisitSummary(
    performedAt: Date, fields: [String: String] = [:], state: VisitRecordState = .locked,
    photos: [Photo] = []
) -> VisitSummary {
    var record = TreatmentRecord(
        clientID: UUID(), serviceName: "Glow", createdAt: performedAt, performedAt: performedAt
    )
    record.fieldEntries = fields.sorted { $0.key < $1.key }.map {
        RecordFieldEntry(key: $0.key, name: "Name \($0.key)", kind: .text, value: $0.value)
    }
    return VisitSummary(
        record: record, visitDate: RecordVisitDate(date: performedAt, source: .recorded), photos: photos,
        incidents: [], state: state, summary: nil
    )
}
