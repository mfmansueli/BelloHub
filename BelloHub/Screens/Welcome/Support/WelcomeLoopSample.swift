//
//  WelcomeLoopSample.swift
//  BelloHub
//

import Foundation

/// The made-up day the welcome loop shows, in the reader's language (D194): the professional's agenda with three
/// clients, the one who books (Ana Costa in the English and Portuguese drafts; each localization may pick a name its
/// market knows), her page, the health form, the consent, the follow-up and the WhatsApp message. Dates and times
/// come from `Formatters` in the reader's locale; the names and words from the catalog. Built once per language.
struct WelcomeLoopSample: Equatable {
    /// Saturday, 9 January 2027, 10:00 (the canvas's day), in a fixed zone so every iPhone shows the same day.
    static let day = Date(timeIntervalSince1970: 1_799_488_800)
    /// The visits of the agenda: 9:00, the booking at 10:00, 11:30; and the times on her page.
    static let agendaMinutes = [540, 600, 690]
    static let slotMinutes = [570, 600, 660, 870, 900, 990]
    /// The booked slot on her page.
    static let bookedSlot = 1

    let today: String
    let agendaDay: String
    let agendaTimes: [String]
    let free: String
    let freeLength: String
    let client: String
    let otherClients: [String]
    let service: String
    let otherServices: [String]
    let viaLink: String
    let business: String
    let chooseTime: String
    let serviceLine: String
    let dayLong: String
    let slots: [String]
    let questionStep: String
    let question: String
    let options: [String]
    let consentTitle: String
    let consentLine: String
    let fullName: String
    let agree: String
    let signHint: String
    let visitLine: String
    let remember: String
    let allergy: String
    let signed: String
    let before: String
    let after: String
    let illustration: String
    let followUp: String
    let messageReady: String
    let messageSent: String
    let linedUp: String
    let clientMessage: String
    let followUpMessage: String
    let sentByYou: String
    let messageField: String

    init(locale: Locale) {
        func text(_ key: String.LocalizationValue) -> String {
            LocalizedStringResource(key).resolved(in: locale)
        }
        let formatters = Formatters(locale: locale, timeZone: .gmt, currencyCode: "USD")
        let midnight = Self.day.addingTimeInterval(-10 * 3600)
        func time(_ minutes: Int) -> String {
            formatters.time(midnight.addingTimeInterval(Double(minutes) * 60))
        }
        today = text("onb.welcome.loop.sample.today")
        agendaDay = formatters.weekdayShortDate(Self.day)
        agendaTimes = Self.agendaMinutes.map(time)
        free = text("onb.welcome.loop.sample.free")
        freeLength = formatters.minutes(45)
        client = text("onb.welcome.loop.sample.client")
        otherClients = [text("onb.welcome.loop.sample.client2"), text("onb.welcome.loop.sample.client3")]
        service = text("onb.welcome.loop.sample.service")
        otherServices = [text("onb.welcome.loop.sample.service2"), text("onb.welcome.loop.sample.service3")]
        viaLink = text("onb.welcome.loop.sample.viaLink")
        business = text("onb.welcome.loop.sample.business")
        chooseTime = text("onb.welcome.loop.sample.chooseTime")
        serviceLine = Self.dotted(service, freeLength)
        dayLong = formatters.weekdayDayMonth(Self.day)
        slots = Self.slotMinutes.map(time)
        questionStep = text("onb.welcome.loop.sample.questionStep")
        question = text("onb.welcome.loop.sample.question")
        options = [
            text("onb.welcome.loop.sample.optionFragrance"), text("onb.welcome.loop.sample.optionLatex"),
            text("onb.welcome.loop.sample.optionNone")
        ]
        consentTitle = text("onb.welcome.loop.sample.consentTitle")
        consentLine = Self.dotted(service, business)
        fullName = text("onb.welcome.loop.sample.fullName")
        agree = text("onb.welcome.loop.sample.agree")
        signHint = text("onb.welcome.loop.sample.signHint")
        visitLine = Self.dotted("\(agendaDay), \(time(Self.agendaMinutes[1]))", service)
        remember = text("onb.welcome.loop.sample.remember")
        allergy = text("onb.welcome.loop.sample.allergy")
        signed = text("onb.welcome.loop.sample.signed")
        before = text("onb.welcome.loop.sample.before")
        after = text("onb.welcome.loop.sample.after")
        illustration = text("onb.welcome.loop.sample.illustration")
        followUp = text("onb.welcome.loop.sample.followUp")
        messageReady = text("onb.welcome.loop.sample.messageReady")
        messageSent = text("onb.welcome.loop.sample.messageSent")
        linedUp = text("onb.welcome.loop.sample.linedUp")
        clientMessage = text("onb.welcome.loop.sample.clientMessage")
        followUpMessage = Self.followUpMessage(to: client, locale: locale)
        sentByYou = text("onb.welcome.loop.sample.sentByYou")
        messageField = text("onb.welcome.loop.sample.messageField")
    }

    /// The follow-up she sends, with the client's first name.
    private static func followUpMessage(to client: String, locale: Locale) -> String {
        let firstName = client.split(separator: " ").first.map(String.init) ?? client
        return LocalizedStringResource(
            "onb.welcome.loop.sample.followUpMessage",
            defaultValue: "Hi \(firstName)! It’s been 4 weeks since your facial treatment. Shall we book your next one?"
        ).resolved(in: locale)
    }

    /// Two parts of one line, as the app shows them ("Facial treatment · 45 min"). The stage is hidden from VoiceOver,
    /// so the dot is never read.
    private static func dotted(_ first: String, _ second: String) -> String {
        "\(first) \(SpokenLabel.visualSeparator) \(second)"
    }
}
