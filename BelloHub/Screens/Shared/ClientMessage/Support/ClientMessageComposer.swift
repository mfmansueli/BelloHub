//
//  ClientMessageComposer.swift
//  BelloHub
//

import Foundation

/// Builds the text of a follow-up, win-back or birthday message, in the business language. Follow-ups and win-back use
/// **her own** "Come back soon" quick reply (she may have rewritten it), falling back to the built-in wording. The only
/// values a message can carry are the client's first name, a service name and her booking link, so it can never hold
/// clinical data (docs/06-PRIVACY-SECURITY.md section 8). Pure.
enum ClientMessageComposer {
    /// The wording with its `{name}`-style words still in it.
    static func template(for kind: ClientMessageRequest.Kind, comeBack: QuickReply?, localization: AppLocalization)
        -> String {
        switch kind {
        case .followUp, .winBack:
            return comeBack?.text ?? BuiltInQuickReply.comeBack.text(in: localization)
        case .birthday:
            return LocalizedStringResource(
                "clientMessage.birthday",
                defaultValue: """
                Happy birthday, {name}! Wishing you a lovely day. Whenever you want a little care, I am here.
                """
            ).resolved(in: localization.locale)
        case .general:
            return LocalizedStringResource("clientMessage.general", defaultValue: "Hi {name}!")
                .resolved(in: localization.locale)
        case .bookingLink:
            return LocalizedStringResource(
                "clientMessage.bookingLink", defaultValue: "Hi {name}! You can book your visits with me here:\n{link}"
            ).resolved(in: localization.locale)
        case .healthForm:
            return LocalizedStringResource(
                "clientMessage.healthForm",
                defaultValue: "Hi {name}! Before your visit, please fill in the health form here:\n{link}"
            ).resolved(in: localization.locale)
        }
    }

    /// What fills the words: the client's first name, the service (the follow-up's own, or the one of her last visit),
    /// her booking link when she has one, and the name the message signs with.
    static func values(
        for kind: ClientMessageRequest.Kind, client: Client, lastServiceName: String?, link: String?,
        location: BusinessLocation? = nil, business: String? = nil
    ) -> QuickReplyValues {
        let service: String? = if case .followUp(let name) = kind { name } else { lastServiceName }
        return QuickReplyValues(
            name: client.firstName, service: service, startsAt: nil, link: link,
            address: BusinessLocationFormat.messageBlock(location), business: business
        )
    }

    /// The finished text for one client. With no link (her page is not online, SET-08) `{link}` and the words
    /// leading to it go (`QuickReplyRenderer.withoutLink`).
    static func text(
        for kind: ClientMessageRequest.Kind, comeBack: QuickReply?, values: QuickReplyValues,
        localization: AppLocalization, formatters: Formatters
    ) -> String {
        let wording = template(for: kind, comeBack: comeBack, localization: localization)
        return QuickReplyRenderer.render(
            values.link == nil ? QuickReplyRenderer.withoutLink(wording) : wording, values: values,
            formatters: formatters, isolates: localization.isRightToLeft
        )
    }

    /// Her quick replies that read right with no visit (CLI-21): a message from the record has no day or time, and
    /// no service aftercare, so a reply that uses {date}, {time} or {aftercare} is left out. In her order.
    static func repliesWithoutVisit(_ replies: [QuickReply]) -> [QuickReply] {
        let visitOnly = [QuickReplyVariable.date, .time, .aftercare].map(\.token)
        return replies
            .filter { reply in !visitOnly.contains { reply.text.contains($0) } }
            .sorted { $0.position < $1.position }
    }

    /// One of her quick replies, filled in for this client the way the record's message fills its own words.
    static func text(
        of reply: QuickReply, values: QuickReplyValues, localization: AppLocalization, formatters: Formatters
    ) -> String {
        QuickReplyRenderer.render(
            reply.text, values: values, formatters: formatters, isolates: localization.isRightToLeft
        )
    }

    /// The service of her last completed visit, for a win-back message ("It has been a while since your Glow Facial").
    static func lastServiceName(in appointments: [Appointment]) -> String? {
        appointments.filter { $0.status == .completed }.max { $0.startsAt < $1.startsAt }?.serviceName
    }
}
