//
//  AppointmentMessageComposer.swift
//  BelloHub
//

import Foundation

/// Builds the text of a message to a client, in the business language, from the wording of its kind and the visit's
/// own day, time and service. **Never any clinical data** (docs/06-PRIVACY-SECURITY.md section 8): the only values it
/// can fill are the client's first name, the service name, the day and time, the link, her own address and the
/// service's standard aftercare text (business text, the same for every client of the service; never her record's).
enum AppointmentMessageComposer {
    /// The wording with its `{name}`-style words still in it, in the business language.
    static func template(
        for kind: AppointmentMessageKind, localization: AppLocalization, formatters: Formatters
    ) -> String {
        let locale = localization.locale
        switch kind {
        case .cancelled:
            return LocalizedStringResource(
                "appointment.message.cancelled",
                defaultValue: """
                Hi {name}, I am sorry, I need to cancel your {service} on {date} at {time}. \
                Let me know which new time suits you.
                """
            ).resolved(in: locale)
        case .noShow:
            return LocalizedStringResource(
                "appointment.message.noShow",
                defaultValue: """
                Hi {name}, I hope all is well! I was sorry to miss you at your {service} on {date}. If you ever \
                can't make it, a quick message helps me offer the time to someone else. Let me know if you'd like \
                a new time.
                """
            ).resolved(in: locale)
        case .runningLate(let minutes):
            let delay = isolated(formatters.minutes(minutes), localization)
            return LocalizedStringResource(
                "appointment.message.runningLate",
                defaultValue: "Hi {name}, I am running about \(delay) behind. Thank you for your patience!"
            ).resolved(in: locale)
        case .quickReply(let reply):
            return reply.text
        }
    }

    /// The finished text for one client. With no link (her page is not online, SET-08) `{link}` and the words
    /// leading to it go (`QuickReplyRenderer.withoutLink`).
    static func text(
        for kind: AppointmentMessageKind, values: QuickReplyValues, localization: AppLocalization,
        formatters: Formatters
    ) -> String {
        let wording = template(for: kind, localization: localization, formatters: formatters)
        return QuickReplyRenderer.render(
            values.link == nil ? QuickReplyRenderer.withoutLink(wording) : wording, values: values,
            formatters: formatters, isolates: localization.isRightToLeft
        )
    }

    /// What fills the words of the message for this visit: the client's first name, the service, the day and time,
    /// the link (her client's own or her booking page) and where she works. Nothing else, so no message can carry
    /// clinical data.
    static func values(
        client: Client, appointment: Appointment, link: String?, location: BusinessLocation? = nil,
        businessName: String? = nil
    ) -> QuickReplyValues {
        let first = client.name.split(separator: " ").first.map(String.init) ?? client.name
        return QuickReplyValues(
            name: first, service: appointment.serviceName, startsAt: appointment.startsAt, link: link,
            address: BusinessLocationFormat.messageBlock(location), business: businessName
        )
    }

    /// `{aftercare}`: the aftercare text she wrote for the service, or nothing (D66): Bello Hub gives no care advice of
    /// its own, so without her words the message carries no care tips and the word goes with its line.
    static func aftercare(service template: String?) -> String? {
        let own = template?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return own.isEmpty ? nil : own
    }

    /// The Aftercare reply's `{link}` is the check-in invitation (the client tells how they feel in one tap). A visit
    /// with no check-in link drops that whole line, so the message never invites a check-in it cannot open.
    static func template(of reply: QuickReply, hasCheckInLink: Bool) -> QuickReply {
        guard reply.builtIn == .aftercare, !hasCheckInLink else { return reply }
        var trimmed = reply
        trimmed.text = QuickReplyRenderer.withoutLines(of: .link, in: reply.text)
        return trimmed
    }

    private static func isolated(_ value: String, _ localization: AppLocalization) -> String {
        localization.isRightToLeft ? BidiIsolate.wrap(value) : value
    }
}
