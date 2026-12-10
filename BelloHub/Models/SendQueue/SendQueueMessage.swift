//
//  SendQueueMessage.swift
//  BelloHub
//

import Foundation

/// The words of one send-queue message, written at the moment she sends it (D176), in the business language: her own
/// quick reply for the kind (Confirm appointment for a reminder, Aftercare, Check-in, Come back soon), filled for this
/// client, with "today" or "tomorrow, Friday" written from the day it goes, so a late reminder never says "tomorrow".
/// The values are the ones every message may carry (first name, service, day and time, her link, address and name,
/// the service's aftercare text): never clinical data (docs/06-PRIVACY-SECURITY.md section 8). Pure.
enum SendQueueMessage {
    struct Context: Sendable {
        var replies: [QuickReply] = []
        /// The link `{link}` carries: the client's own or her booking page; nil drops it with its lead-in.
        var link: String?
        /// The link opens the client's check-in, so Aftercare keeps its invitation line.
        var hasCheckInLink = false
        var location: BusinessLocation?
        var business: String?
        /// The service's own aftercare text, for `{aftercare}`.
        var aftercare: String?
        /// The service of her last visit, for a message about no visit (a reaction, a return).
        var lastServiceName: String?
        var localization: AppLocalization
        /// In the business language and time zone.
        var formatters: Formatters
        var now: Date
    }

    static func text(for item: SendQueueItem, context: Context) -> String {
        let wording = template(for: item, context: context)
        let values = QuickReplyValues(
            name: item.client.firstName, service: item.serviceName ?? context.lastServiceName,
            startsAt: item.visitStart, link: context.link,
            address: BusinessLocationFormat.messageBlock(context.location), business: context.business,
            aftercare: AppointmentMessageComposer.aftercare(service: context.aftercare),
            // The visit's full date, as in every other message: "today" or "tomorrow" cannot follow the
            // template's own words in every language ("pour le aujourd'hui"), and she may have written her own text.
            dateText: nil
        )
        return QuickReplyRenderer.render(
            context.link == nil ? QuickReplyRenderer.withoutLink(wording) : wording, values: values,
            formatters: context.formatters, isolates: context.localization.isRightToLeft
        )
    }

    /// The wording with its words in braces, from her quick replies (the built-in text when she has none).
    static func template(for item: SendQueueItem, context: Context) -> String {
        let locale = context.localization.locale
        switch item.kind {
        case .reminder: return reply(.confirm, context: context).text
        case .aftercare:
            return AppointmentMessageComposer.template(
                of: reply(.aftercare, context: context), hasCheckInLink: context.hasCheckInLink
            ).text
        case .howDidItGo, .reactionFollowUp: return reply(.checkIn, context: context).text
        case .returnDue, .notBack: return reply(.comeBack, context: context).text
        case .noShow:
            return LocalizedStringResource("sendQueue.message.noShow", defaultValue: """
                Hi {name}! I missed you at your {service} today. Would you like to pick another day? {link}
                """).resolved(in: locale)
        case .cancelled:
            return LocalizedStringResource("sendQueue.message.cancelled", defaultValue: """
                Hi {name}! Your {service} was canceled, no problem. Would you like to book another time? {link}
                """).resolved(in: locale)
        case .formReminder, .followUpPhotos: return formWords(for: item, locale: locale)
        case .birthday:
            guard item.isBelated(now: context.now, calendar: context.formatters.calendar) else {
                return ClientMessageComposer.template(for: .birthday, comeBack: nil, localization: context.localization)
            }
            return LocalizedStringResource("sendQueue.message.birthdayBelated", defaultValue: """
                Happy belated birthday, {name}! I hope your day was lovely. Whenever you want a little care, I’m here.
                """).resolved(in: locale)
        }
    }

    /// The words about a form link: the reminder to answer, or the follow-up photos.
    private static func formWords(for item: SendQueueItem, locale: Locale) -> String {
        if item.kind == .followUpPhotos {
            // Its row sends her form's link from the send sheet, with the link's own sentence; this is only the words
            // for a chat opened without it.
            return LocalizedStringResource("sendQueue.message.followUpPhotos", defaultValue: """
                Hi {name}! How are things since your {service}? I'll send you a link to share a few photos with me.
                """).resolved(in: locale)
        }
        // The link is already in her chat with the client, above this message: the reminder only points to it.
        guard item.formLink?.isConsent == true else {
            return LocalizedStringResource("sendQueue.message.formReminder", defaultValue: """
                Hi {name}! A quick reminder about the form I sent you. It only takes a couple of minutes.
                """).resolved(in: locale)
        }
        return LocalizedStringResource("sendQueue.message.consentReminder", defaultValue: """
            Hi {name}! A quick reminder about the consent I sent you to read and sign.
            """).resolved(in: locale)
    }

    /// Her stored reply for a built-in message, else the built-in text in the business language.
    private static func reply(_ builtIn: BuiltInQuickReply, context: Context) -> QuickReply {
        context.replies.first { $0.builtInKey == builtIn.rawValue }
            ?? builtIn.reply(in: context.localization, now: context.now)
    }
}
