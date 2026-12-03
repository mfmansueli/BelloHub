//
//  ClientRecordSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The client record's cards and rows (D128) in every snapshot cell (`ComponentSnapshot`): the lines of History,
/// "What changed in your records", and the "Para ver" line with one and with several new things.
@MainActor
@Suite("Client record snapshots")
struct ClientRecordSnapshotTests {
    /// A visit, a draft, a visit with no record yet, a check-in to see and a reaction.
    private static var lines: [RecordTimelineItem] {
        let record = TreatmentRecord(
            clientID: UUID(), serviceName: "Deep cleansing facial", createdAt: TestClock.days(-20)
        )
        let day = RecordVisitDate(date: TestClock.days(-20), source: .recorded)
        let visit = VisitSummary(
            record: record, visitDate: day, photos: [], incidents: [], state: .locked,
            summary: "Extraction, LED · Mandelic acid, Niacinamide · Calmer skin · Mild stinging"
        )
        let unfinished = TreatmentRecord(
            clientID: UUID(), serviceName: "Deep cleansing facial", createdAt: TestClock.days(-20), status: .draft
        )
        let draft = VisitSummary(
            record: unfinished, visitDate: day, photos: [], incidents: [], state: .draft, summary: nil
        )
        let booking = Appointment(
            id: UUID(), clientID: UUID(), serviceID: UUID(), serviceName: "Glow Facial",
            startsAt: TestClock.days(-30), endsAt: TestClock.days(-30).addingTimeInterval(3_600), status: .completed,
            createdAt: TestClock.days(-40)
        )
        let reaction = Incident(
            id: UUID(), clientID: UUID(), recordID: nil, occurredAt: TestClock.days(-3), severity: .mild,
            lockedAt: TestClock.days(-2), needsFollowUp: true, symptoms: "Redness on the cheeks", area: nil,
            actionTaken: nil, followUp: nil
        )
        let contents: [RecordTimelineItem.Content] = [
            .visit(visit), .visit(draft), .pendingRecord(booking), .incident(reaction),
            .waitingCheckin(id: "a", feeling: .irritated, note: "A little red in the evening", sentAt: TestClock.now)
        ]
        return contents.map { RecordTimelineItem(content: $0, isNew: false, date: TestClock.days(-3)) }
    }

    @Test("The lines of History fit in every language, theme, text size and width")
    func historyLines() async {
        await ComponentSnapshot("RecordTimelineRow")
            .state("every kind of line") { context in
                ListCard {
                    ForEach(Self.lines) { item in
                        RecordTimelineLine(
                            item: item, formatters: context.formatters, now: TestClock.now,
                            actions: RecordTimelineActions(), loadThumbnail: { _ in nil }
                        )
                    }
                }
            }
            .sweep()
    }

    @Test("What changed in your records fits in every language, theme, text size and width")
    func changes() async {
        let first = RecordFieldEntry(key: "skin", name: "Skin type", kind: .text, value: "Oily")
        let last = RecordFieldEntry(key: "skin", name: "Skin type", kind: .text, value: "Combination, less shine")
        let change = RecordChange(
            key: "skin", name: "Skin type", from: .init(date: TestClock.days(-84), entry: first),
            to: .init(date: TestClock.days(-1), entry: last)
        )
        var kept = change
        kept.isFromAnswer = true
        await ComponentSnapshot("RecordChangesCard")
            .state("one change") { context in RecordChangesCard(changes: [change], formatters: context.formatters) }
            .state("kept from an answer") { context in
                RecordChangesCard(changes: [kept], formatters: context.formatters)
            }
            .sweep()
    }

    @Test("The client's card keeps every label and the form link inside it, however long")
    func hero() async {
        var client = makeListedClient(name: "Maria Aparecida dos Santos Oliveira")
        client.phoneE164 = "+5511955550001"
        let labels: [ClientProfileChip] = [
            .tag("Prefers appointments in the late afternoon"), .cancelsOften, .noShows(3), .onlineBookingStopped,
            .archived
        ]
        let link = ClientFormLinkStatus(
            id: "link", formTitle: "Skin follow-up after the third session of the treatment", isShared: true,
            at: TestClock.now
        )
        await ComponentSnapshot("ClientProfileHero")
            .state("labels and a form link") { context in
                ClientProfileHero(
                    client: client, chips: labels, canCall: true, canMessage: true, onCall: {}, onMessage: {},
                    onEdit: {}, visits: 12, formatters: context.formatters, link: link, onOpenLink: {}
                )
            }
            .sweep()
    }

    @Test("The Para ver line fits in every language, theme, text size and width")
    func newsLine() async {
        let item = ClientNewsItem(id: "a", kind: .healthForm, at: TestClock.days(-1),
                                  target: .formAnswer(id: UUID()))
        await ComponentSnapshot("ClientNewsLine")
            .state("one") { context in
                ClientNewsLine(line: .one(item), formatters: context.formatters, now: TestClock.now, onOpen: {})
            }
            .state("several") { context in
                ClientNewsLine(line: .several(count: 3, kinds: [.checkin, .healthForm, .formAnswer]),
                               formatters: context.formatters, now: TestClock.now, onOpen: {})
            }
            .sweep()
    }
}
