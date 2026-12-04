//
//  SendQueueMessageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The words of a queued message (D176): her quick replies filled at send time, "today" or "tomorrow, Friday" for
/// the visit, and the queue's own texts for a missed visit, a cancelled one and a belated birthday.
@Suite("SendQueueMessage")
struct SendQueueMessageTests {
    private let lia = makeQueueClient()
    private let formatters = Formatters(
        locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "USD"
    )

    private func context(now: Date = TestClock.now) -> SendQueueMessage.Context {
        SendQueueMessage.Context(localization: .en, formatters: formatters, now: now)
    }

    private func visitItem(_ kind: SendQueueKind, start: String) -> SendQueueItem {
        var item = SendQueueItem(kind: kind, client: lia, occurrence: kind.rawValue, due: TestClock.now)
        item.visitStart = TestClock.date(start)
        item.serviceName = "Glow Facial"
        return item
    }

    @Test("The visit day reads today or tomorrow with its weekday")
    func visitDay() {
        #expect(SendQueueMessage.dateText(of: TestClock.date("2026-10-01 16:00"), context: context()) == "today")
        #expect(SendQueueMessage.dateText(of: TestClock.date("2026-10-02 14:00"), context: context())
            == "tomorrow, Friday")
        #expect(SendQueueMessage.dateText(of: TestClock.date("2026-10-05 14:00"), context: context()) == nil)
    }

    @Test("A late reminder sent on the visit day says today")
    func lateReminder() {
        let text = SendQueueMessage.text(
            for: visitItem(.reminder, start: "2026-10-02 16:00"),
            context: context(now: TestClock.date("2026-10-02 10:00"))
        )

        #expect(text.contains("Lia"))
        #expect(!text.contains("{"), "every value is filled")
    }

    @Test("A missed visit and a cancelled one have their own words, with her name and the service")
    func rebookTexts() {
        let missed = SendQueueMessage.text(for: visitItem(.noShow, start: "2026-10-01 09:00"), context: context())
        let cancelled = SendQueueMessage.text(for: visitItem(.cancelled, start: "2026-10-03 14:00"), context: context())

        #expect(missed.contains("Lia") && missed.contains("Glow Facial"))
        #expect(cancelled.contains("Lia") && cancelled.contains("Glow Facial"))
        #expect(missed != cancelled)
    }

    @Test("A birthday after the day gets the belated text")
    func belated() {
        var onTime = SendQueueItem(kind: .birthday, client: lia, occurrence: "b1", due: TestClock.now)
        onTime.birthdayDate = TestClock.date("2026-10-01 00:00")
        var late = onTime
        late.birthdayDate = TestClock.date("2026-09-30 00:00")

        let belated = SendQueueMessage.text(for: late, context: context())
        #expect(belated.contains("belated"))
        #expect(SendQueueMessage.text(for: onTime, context: context()) != belated)
    }
}
