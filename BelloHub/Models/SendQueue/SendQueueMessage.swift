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
            dateText: item.visitStart.flatMap { dateText(of: $0, context: context) }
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
        case .birthday:
            guard item.isBelated(now: context.now, calendar: context.formatters.calendar) else {
                return ClientMessageComposer.template(for: .birthday, comeBack: nil, localization: context.localization)
            }
            return LocalizedStringResource("sendQueue.message.birthdayBelated", defaultValue: """
                Happy belated birthday, {name}! I hope your day was lovely. Whenever you want a little care, I’m here.
                """).resolved(in: locale)
        }
    }

    /// "today" or "tomorrow, Friday" for a visit on one of those days; nil keeps the visit's full date.
    static func dateText(of visitStart: Date, context: Context) -> String? {
        let calendar = context.formatters.calendar
        let locale = context.localization.locale
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: context.now), to: calendar.startOfDay(for: visitStart)
        ).day
        switch days {
        case 0: return LocalizedStringResource("sendQueue.message.today", defaultValue: "today").resolved(in: locale)
        case 1:
            let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: context.formatters.timeZone)
            let weekday = visitStart.formatted(style.weekday(.wide))
            return LocalizedStringResource("sendQueue.message.tomorrow", defaultValue: "tomorrow, \(weekday)")
                .resolved(in: locale)
        default: return nil
        }
    }

    /// Her stored reply for a built-in message, else the built-in text in the business language.
    private static func reply(_ builtIn: BuiltInQuickReply, context: Context) -> QuickReply {
        context.replies.first { $0.builtInKey == builtIn.rawValue }
            ?? builtIn.reply(in: context.localization, now: context.now)
    }
}
