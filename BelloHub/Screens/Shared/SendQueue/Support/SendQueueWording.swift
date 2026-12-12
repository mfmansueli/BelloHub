//
//  SendQueueWording.swift
//  BelloHub
//

import Foundation

/// What the send queue's rows and lines say to her, in the language of the app (D176): the one line under a client's
/// name, the small status beside it (late, waiting for days, chat opened), the summary line under Alerts' rows and the
/// calm line when nothing is due. One owner, so Alerts, "See all" and the sheet say the same thing. Pure.
struct SendQueueWording {
    let formatters: Formatters
    let now: Date

    private var locale: Locale { formatters.locale }
    private var calendar: Calendar { formatters.calendar }

    /// "Reminder · Fri, 14:00"; a merged item adds the other kinds ("… + Birthday"); no number says so first. Today's
    /// moment that made it due follows (MR-G3): "… · ready at 18:00", "… · ended at 11:00".
    func line(_ item: SendQueueItem) -> String {
        guard item.hasPhone else {
            return LocalizedStringResource("sendQueue.line.noPhone", defaultValue: "No phone on file")
                .resolved(in: locale)
        }
        let own = moment(of: item, after: reason(item))
        guard !item.mergedKinds.isEmpty else { return own }
        let others = formatters.list(item.mergedKinds.map { $0.label.resolved(in: locale) })
        return LocalizedStringResource("sendQueue.line.merged", defaultValue: "\(own) + \(others)").resolved(in: locale)
    }

    /// Why this message, in a few words.
    func reason(_ item: SendQueueItem) -> String {
        let service = BidiIsolate.wrap(item.serviceName ?? "")
        let resource: LocalizedStringResource
        switch item.kind {
        case .reminder:
            let when = item.visitStart.map(visitMoment) ?? ""
            resource = LocalizedStringResource("sendQueue.line.reminder", defaultValue: "Reminder · \(when)")
        case .aftercare:
            resource = LocalizedStringResource("sendQueue.line.aftercare", defaultValue: "Aftercare · \(service)")
        case .howDidItGo:
            resource = LocalizedStringResource(
                "sendQueue.line.howDidItGo", defaultValue: "Ask how it went · \(service)"
            )
        case .reactionFollowUp:
            resource = LocalizedStringResource("sendQueue.line.reaction", defaultValue: "Check in after a reaction")
        case .returnDue: resource = returnLine(item, service: service)
        case .notBack: resource = LocalizedStringResource("sendQueue.line.notBack", defaultValue: "Not back in a while")
        case .noShow, .cancelled: resource = rebookLine(item.kind)
        case .formReminder:
            return formReminderLine(item)
        case .followUpPhotos:
            resource = LocalizedStringResource(
                "sendQueue.line.followUpPhotos", defaultValue: "Follow-up photos · \(service)"
            )
        case .birthday:
            resource = item.isBelated(now: now, calendar: calendar)
                ? LocalizedStringResource("sendQueue.line.birthdayBelated", defaultValue: "Belated birthday")
                : LocalizedStringResource("sendQueue.line.birthday", defaultValue: "Happy birthday")
        }
        return resource.resolved(in: locale)
    }

    /// MR-G3: a reminder that became ready earlier today says when ("why is this here now?"); aftercare says when the
    /// visit ended today. Another day, or a time still ahead, adds nothing: the status line says late or waiting.
    private func moment(of item: SendQueueItem, after reason: String) -> String {
        switch item.kind {
        case .reminder:
            guard item.due <= now, calendar.isDate(item.due, inSameDayAs: now) else { return reason }
            let time = formatters.time(item.due)
            return LocalizedStringResource("sendQueue.row.readyAt", defaultValue: "\(reason) · ready at \(time)")
                .resolved(in: locale)
        case .aftercare:
            guard let end = item.visitEnd, end <= now, calendar.isDate(end, inSameDayAs: now) else { return reason }
            let time = formatters.time(end)
            return LocalizedStringResource("sendQueue.row.endedAt", defaultValue: "\(reason) · ended at \(time)")
                .resolved(in: locale)
        default:
            return reason
        }
    }

    /// A visit that did not happen: offer another day or time.
    private func rebookLine(_ kind: SendQueueKind) -> LocalizedStringResource {
        kind == .noShow
            ? LocalizedStringResource("sendQueue.line.noShow", defaultValue: "Missed visit · offer another day")
            : LocalizedStringResource("sendQueue.line.cancelled", defaultValue: "Canceled visit · offer another time")
    }

    /// "Late", "Waiting for 5 days", or nil while it is on time.
    func status(_ item: SendQueueItem) -> String? {
        let days = item.waitingDays(now: now, calendar: calendar)
        if days > 0 {
            return LocalizedStringResource("sendQueue.status.waiting", defaultValue: "Waiting for \(days) days")
                .resolved(in: locale)
        }
        guard item.isLate(now: now, calendar: calendar) else { return nil }
        return LocalizedStringResource("sendQueue.status.late", defaultValue: "Late").resolved(in: locale)
    }

    /// A done row: "Chat opened 10:32".
    func opened(_ item: SendQueueItem) -> String? {
        guard let openedAt = item.openedAt else { return nil }
        let time = formatters.time(openedAt)
        return LocalizedStringResource("sendQueue.status.opened", defaultValue: "Chat opened \(time)")
            .resolved(in: locale)
    }

    /// Alerts' line under its rows: "2 more now · 2 later today · next: 17:30"; nil when there is nothing more.
    func summary(_ queue: SendQueue, shown: Int) -> String? {
        let moreNow = max(0, queue.now.count - shown)
        var parts: [String] = []
        if moreNow > 0 {
            parts.append(LocalizedStringResource("sendQueue.summary.moreNow", defaultValue: "\(moreNow) more now")
                .resolved(in: locale))
        }
        let later = queue.laterToday.count
        if later > 0 {
            parts.append(LocalizedStringResource("sendQueue.summary.laterToday", defaultValue: "\(later) later today")
                .resolved(in: locale))
        }
        if let next = queue.next, !parts.isEmpty {
            let time = nextMoment(next.due)
            parts.append(LocalizedStringResource("sendQueue.summary.nextAt", defaultValue: "next: \(time)")
                .resolved(in: locale))
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// The one line when nothing is due now: "Nothing to send now. Next: 17:30."
    func calm(_ queue: SendQueue) -> String {
        guard let next = queue.next else {
            return LocalizedStringResource("sendQueue.calm.none", defaultValue: "Nothing to send now.")
                .resolved(in: locale)
        }
        let time = nextMoment(next.due)
        return LocalizedStringResource(
            "sendQueue.calm.next", defaultValue: "Nothing to send now. Next: \(time)."
        ).resolved(in: locale)
    }

    /// A day's title in "See all": "Tomorrow", else "Saturday, December 6".
    func dayTitle(_ day: Date) -> String {
        let tomorrow = SendQueuePlanner.day(1, from: now, calendar: calendar)
        if calendar.isDate(day, inSameDayAs: tomorrow) {
            return LocalizedStringResource("sendQueue.day.tomorrow", defaultValue: "Tomorrow").resolved(in: locale)
        }
        return formatters.weekdayDayMonth(day)
    }

    /// "17:30" today, "Fri, 10:00" on another day.
    func nextMoment(_ date: Date) -> String {
        calendar.isDate(date, inSameDayAs: now) ? formatters.time(date) : shortMoment(date)
    }

    /// When the visit is, as she says it: "today, 14:00", "tomorrow, 10:00", else "Fri, 14:00".
    func visitMoment(_ date: Date) -> String {
        let time = formatters.time(date)
        if calendar.isDate(date, inSameDayAs: now) {
            return LocalizedStringResource("sendQueue.moment.today", defaultValue: "today, \(time)")
                .resolved(in: locale)
        }
        if calendar.isDate(date, inSameDayAs: SendQueuePlanner.day(1, from: now, calendar: calendar)) {
            return LocalizedStringResource("sendQueue.moment.tomorrow", defaultValue: "tomorrow, \(time)")
                .resolved(in: locale)
        }
        return shortMoment(date)
    }

    /// "Fri, 14:00".
    func shortMoment(_ date: Date) -> String {
        let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: formatters.timeZone)
        return "\(date.formatted(style.weekday(.abbreviated))), \(formatters.time(date))"
    }

    /// P6 (A28): "Health form · sent Monday", or "Skin check · opened, not answered" once the client opened it ("not
    /// signed" for a consent).
    private func formReminderLine(_ item: SendQueueItem) -> String {
        guard let link = item.formLink else {
            return SendQueueKind.formReminder.label.resolved(in: locale)
        }
        let title = BidiIsolate.wrap(FormLinkWords.title(of: link, locale: locale))
        if link.openedAt != nil {
            let resource = link.isConsent
                ? LocalizedStringResource("sendQueue.line.consentOpened", defaultValue: "\(title) · opened, not signed")
                : LocalizedStringResource("sendQueue.line.formOpened", defaultValue: "\(title) · opened, not answered")
            return resource.resolved(in: locale)
        }
        let day = formatters.recentDay(link.sharedAt ?? link.createdAt, now: now, midSentence: true)
        return LocalizedStringResource("sendQueue.line.formSent", defaultValue: "\(title) · sent \(day)")
            .resolved(in: locale)
    }

    private func returnLine(_ item: SendQueueItem, service: String) -> LocalizedStringResource {
        if let plan = item.planName {
            let name = BidiIsolate.wrap(plan)
            return LocalizedStringResource("sendQueue.line.planSession", defaultValue: "Next session · \(name)")
        }
        return LocalizedStringResource("sendQueue.line.returnDue", defaultValue: "Time to come back · \(service)")
    }
}
