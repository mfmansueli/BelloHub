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
        #expect(text.hasSuffix("{link}"), "\(localization.rawValue)")
        let lastLine = text.components(separatedBy: "\n").last ?? ""
        #expect(lastLine.count > "{link}".count, "the check-in invitation and its link share the last line")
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

    @Test("The service's own words fill {aftercare}; without them, no care tips at all (D66)")
    func aftercareText() {
        #expect(AppointmentMessageComposer.aftercare(service: " Ice for 10 min. ") == "Ice for 10 min.")
        #expect(AppointmentMessageComposer.aftercare(service: nil) == nil)
        #expect(AppointmentMessageComposer.aftercare(service: "  \n ") == nil)
    }

    @Test("Without a check-in link the Aftercare reply drops its check-in line; other replies keep their link")
    func noCheckInLine() {
        let aftercare = AppointmentMessageComposer.template(of: reply(.aftercare), hasCheckInLink: false)
        #expect(!aftercare.text.contains("{link}") && !aftercare.text.contains("tell me how you feel"))
        #expect(aftercare.text.contains("If anything feels off, message me."))
        let filled = QuickReplyRenderer.render(
            aftercare.text, values: QuickReplyValues(name: "Ana", service: "Peel", link: "https://bellohub.app/maria"),
            formatters: formatters
        )
        #expect(filled == "Hi Ana! After your Peel:\nIf anything feels off, message me.")
        #expect(AppointmentMessageComposer.template(of: reply(.aftercare), hasCheckInLink: true) == reply(.aftercare))
        #expect(AppointmentMessageComposer.template(of: reply(.confirm), hasCheckInLink: false) == reply(.confirm))
    }

    @Test("Only the client's own link after the visit opens the check-in page")
    func checkInLink() {
        let end = TestClock.now
        let own = ClientLinkChoice(source: .manageLink, link: "https://bellohub.app/m/abc")
        let page = ClientLinkChoice(source: .bookingPage(.addedByHand), link: "https://bellohub.app/maria")
        #expect(ClientLinkPlan.linksToCheckIn(own, endsAt: end, now: end.addingTimeInterval(60)))
        #expect(!ClientLinkPlan.linksToCheckIn(own, endsAt: end, now: end.addingTimeInterval(-60)))
        #expect(!ClientLinkPlan.linksToCheckIn(page, endsAt: end, now: end.addingTimeInterval(60)))
    }

    @Test("A reply on the second wording is brought up to the current one")
    func upgradeFromSecondWording() throws {
        var stored = reply(.aftercare)
        stored.text = BuiltInQuickReply.aftercare.previousTexts(in: .en)[0]
        #expect(stored.text.contains("one tap:\n{link}"))
        let upgraded = QuickReplyUpgrade.upgraded([stored], localization: .en, now: TestClock.now)
        #expect(upgraded.first?.text == BuiltInQuickReply.aftercare.text(in: .en))
    }
}
