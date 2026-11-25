//
//  AftercareMessageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Send aftercare" after the visit (RECORDS-TREATMENT-03): the service's own aftercare text, on lines of its own, and
/// the check-in link in one message.
@Suite("Aftercare message")
struct AftercareMessageTests {
    private let formatters = Formatters(
        locale: Locale(identifier: "en"), timeZone: TestClock.saoPaulo, currencyCode: "BRL"
    )

    private func reply(_ builtIn: BuiltInQuickReply) -> QuickReply {
        builtIn.reply(in: .en, now: TestClock.now)
    }

    @Test("{aftercare} stands on lines of its own, and goes with its line when there is nothing to say")
    func aftercareWord() {
        let template = "Hi {name}! After your {service}:\n{aftercare}\nSee you!"
        let filled = QuickReplyRenderer.render(
            template,
            values: QuickReplyValues(name: "Ana", service: "Peel", aftercare: "No sun for 48 hours.\nUse SPF."),
            formatters: formatters
        )
        #expect(filled == "Hi Ana! After your Peel:\nNo sun for 48 hours.\nUse SPF.\nSee you!")
        let empty = QuickReplyRenderer.render(
            template, values: QuickReplyValues(name: "Ana", service: "Peel", aftercare: "  "), formatters: formatters
        )
        #expect(empty == "Hi Ana! After your Peel:\nSee you!")
    }

    @Test("The built-in Aftercare carries {aftercare} and the link on lines of their own, in every localization",
          arguments: AppLocalization.allCases)
    func builtIn(localization: AppLocalization) {
        let text = BuiltInQuickReply.aftercare.text(in: localization)
        #expect(text.contains("\n{aftercare}\n"), "\(localization.rawValue)")
        #expect(text.hasSuffix("\n{link}"), "\(localization.rawValue)")
        let previous = BuiltInQuickReply.aftercare.previousText(in: localization)
        #expect(previous?.isEmpty == false && previous != text)
    }

    @Test("An Aftercare reply she never edited is brought up to the new wording")
    func upgrade() throws {
        var stored = reply(.aftercare)
        stored.text = try #require(BuiltInQuickReply.aftercare.previousText(in: .ptBR))
        let upgraded = QuickReplyUpgrade.upgraded([stored], localization: .ptBR, now: TestClock.now)
        #expect(upgraded.first?.text == BuiltInQuickReply.aftercare.text(in: .ptBR))
    }

    @Test("The service's own words fill {aftercare}; without them, the general advice")
    func aftercareText() {
        #expect(AppointmentMessageComposer.aftercare(service: " Ice for 10 min. ", in: .en) == "Ice for 10 min.")
        #expect(AppointmentMessageComposer.aftercare(service: nil, in: .en)
            == "Keep the area clean and avoid heat and direct sun today.")
    }

    @Test("After the visit her own link leads to the check-in page; other messages and the booking page stay")
    func checkInLink() {
        let own = ClientLinkChoice(source: .manageLink, link: "https://bellohub.app/m/abc")
        let page = "https://bellohub.app/maria"
        #expect(AppointmentMessageComposer.link(for: reply(.aftercare), choice: own, bookingPage: page)
            == "https://bellohub.app/m/abc/checkin")
        #expect(AppointmentMessageComposer.link(for: reply(.checkIn), choice: own, bookingPage: page)
            == "https://bellohub.app/m/abc/checkin")
        #expect(AppointmentMessageComposer.link(for: reply(.confirm), choice: own, bookingPage: page)
            == "https://bellohub.app/m/abc")
        let fallback = ClientLinkChoice(source: .bookingPage(.notActive), link: page)
        #expect(AppointmentMessageComposer.link(for: reply(.aftercare), choice: fallback, bookingPage: page) == page)
        #expect(AppointmentMessageComposer.link(for: reply(.aftercare), choice: nil, bookingPage: page) == page)
    }
}
