//
//  SendQueueFormReminderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// P6 (D230, canvas A28): a form, consent or health form sent 2 days ago and still not answered enters "To send" as
/// "Reminder to answer", at the kind's time, while the link works.
@Suite("SendQueuePlanner form reminders")
struct SendQueueFormReminderTests {
    private let lia = makeQueueClient()

    private func link(sharedAt text: String, createdDaysAgo: Double = 3) -> FormLink {
        var link = makeFormLink(
            clientID: lia.id, createdAt: TestClock.now.addingTimeInterval(-createdDaysAgo * 86_400),
            sharedAt: TestClock.date(text)
        )
        link.sharedVia = .whatsApp
        return link
    }

    private func fixture(_ links: [FormLink]) -> SendQueueFixture {
        SendQueueFixture(clients: [lia], formLinks: links)
    }

    @Test("Sent Tuesday, still not answered: due Thursday at 10:00, for 3 days")
    func dueTwoDaysLater() throws {
        let sent = link(sharedAt: "2026-09-29 15:00")
        let item = try #require(fixture([sent]).items(.formReminder).first)

        #expect(item.due == TestClock.date("2026-10-01 10:00"))
        #expect(item.expires == TestClock.date("2026-10-04 10:00"))
        #expect(item.occurrence == MessageOccurrence.formReminder(linkID: sent.id))
        #expect(item.formLink == sent)
    }

    @Test("Never past the link's own end")
    func endsWithTheLink() throws {
        let sent = link(sharedAt: "2026-09-29 15:00", createdDaysAgo: 28.5)
        let item = try #require(fixture([sent]).items(.formReminder).first)

        #expect(item.expires == sent.expiresAt)
    }

    @Test("Answered, not sent yet, or for an archived client: no reminder")
    func none() {
        var answered = link(sharedAt: "2026-09-29 15:00")
        answered.answeredAt = TestClock.now
        answered.answerID = makeID(9)
        let notSent = makeFormLink(clientID: lia.id, createdAt: TestClock.days(-3))
        var archived = lia
        archived.isArchived = true

        #expect(fixture([answered, notSent]).items(.formReminder).isEmpty)
        #expect(SendQueueFixture(clients: [archived], formLinks: [link(sharedAt: "2026-09-29 15:00")])
            .items(.formReminder).isEmpty)
    }

    @Test("The line says when it was sent, or that the client opened it; the message points to the link")
    func words() throws {
        let formatters = Formatters(
            locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "USD"
        )
        var item = try #require(fixture([link(sharedAt: "2026-09-29 15:00")]).items(.formReminder).first)
        let wording = SendQueueWording(formatters: formatters, now: TestClock.now)

        let title = BidiIsolate.wrap("Skin follow-up")
        #expect(wording.line(item).hasPrefix("\(title) · sent"))
        item.formLink?.openedAt = TestClock.date("2026-09-30 09:12")
        #expect(wording.line(item) == "\(title) · opened, not answered")
        let text = SendQueueMessage.text(
            for: item, context: SendQueueMessage.Context(localization: .en, formatters: formatters, now: TestClock.now)
        )
        #expect(text == "Hi Lia! A quick reminder about the form I sent you. It only takes a couple of minutes.")
    }
}
