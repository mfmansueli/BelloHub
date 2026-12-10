//
//  FormLinkLine.swift
//  BelloHub
//

import Foundation

/// The line under a sent link (P6, D230, canvas A23a): "Sent yesterday · opened today, 9:12", or "Expired yesterday".
/// One owner, so the record, a form's page and the link's own screen say it the same way. Progress inside the form
/// ("3 of 8") is not shown: the client's draft never leaves her phone (W8d), so the app cannot know it. Pure.
enum FormLinkLine {
    /// The words for a link that waits or expired; nil for one answered or turned off (its answer row says it).
    static func line(of link: FormLink, formatters: Formatters, now: Date, locale: Locale) -> String? {
        switch FormLinkRules.state(of: link, now: now) {
        case .created:
            return LocalizedStringResource("linkStatus.notSent", defaultValue: "Not sent yet").resolved(in: locale)
        case .copied, .shared:
            let day = formatters.recentDay(link.sharedAt ?? link.createdAt, now: now, midSentence: true)
            let sent = LocalizedStringResource("linkStatus.sent", defaultValue: "Sent \(day)").resolved(in: locale)
            guard let openedAt = link.openedAt else { return sent }
            return sent + " · " + opened(openedAt, formatters: formatters, now: now, locale: locale)
        case .expired:
            let day = formatters.recentDay(link.expiresAt, now: now, midSentence: true)
            return LocalizedStringResource("linkStatus.expiredOn", defaultValue: "Expired \(day)").resolved(in: locale)
        case .answered, .ending, .ended:
            return nil
        }
    }

    /// "opened today, 9:12".
    static func opened(_ date: Date, formatters: Formatters, now: Date, locale: Locale) -> String {
        let moment = formatters.recentMoment(date, now: now, midSentence: true)
        return LocalizedStringResource("linkStatus.opened", defaultValue: "opened \(moment)").resolved(in: locale)
    }
}
