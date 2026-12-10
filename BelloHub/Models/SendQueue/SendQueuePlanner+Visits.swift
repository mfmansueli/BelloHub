//
//  SendQueuePlanner+Visits.swift
//  BelloHub
//

import Foundation

/// The messages one visit calls for: the reminder before it, aftercare and "how did it go" after it, and the offer of
/// another day after a no-show or a cancellation.
extension SendQueuePlanner {
    static func visitItems(_ input: Input, clients: [UUID: Client]) -> [SendQueueItem] {
        let since = day(-lookBackDays, from: input.now, calendar: input.calendar)
        let recent = input.appointments.filter { $0.endsAt >= since }
        return recent.flatMap { visit -> [SendQueueItem] in
            guard let client = clients[visit.clientID], !client.isArchived else { return [] }
            if visit.status.holdsTime, visit.startsAt > input.now {
                return reminder(visit, client: client, input: input).map { [$0] } ?? []
            }
            if visit.status == .noShow {
                return rebookOffer(.noShow, visit: visit, client: client, input: input).map { [$0] } ?? []
            }
            if visit.status == .cancelled {
                return rebookOffer(.cancelled, visit: visit, client: client, input: input).map { [$0] } ?? []
            }
            guard visit.status == .completed || (visit.status.holdsTime && visit.endsAt <= input.now),
                  client.remindersEnabled else { return [] }
            return afterVisit(visit, client: client, input: input)
        }
    }

    /// The evening before at her reminder hour (`RemindersReady.moment`); a day off before the visit moves it to the
    /// last day she works; booked after that moment, it is due at once; never at night.
    static func reminder(_ visit: Appointment, client: Client, input: Input) -> SendQueueItem? {
        let calendar = input.calendar
        guard isRemindable(visit, client: client, requiresPhone: false),
              let eve = RemindersReady.moment(forVisitAt: visit.startsAt, prefs: input.prefs, calendar: calendar)
        else { return nil }
        var due = eve
        if !input.workdays.isWorking(eve), let back = input.workdays.lastWorking(onOrBefore: eve) {
            due = at(minutesOfDay(eve, calendar: calendar), on: back, calendar: calendar)
        }
        due = outOfNight(max(due, visit.createdAt), calendar: calendar)
        let expires = expiry(of: .reminder, due: due, about: visit.startsAt, calendar: calendar)
        guard (expires ?? visit.startsAt) >= calendar.startOfDay(for: input.now) else { return nil }
        var item = SendQueueItem(
            kind: .reminder, client: client,
            occurrence: MessageOccurrence.reminder(visitID: visit.id, startsAt: visit.startsAt),
            due: due, expires: expires, countsChatsSince: visit.createdAt
        )
        item.attach(visit)
        return item
    }

    /// Aftercare 2 hours after the end, "how did it go" the next morning.
    static func afterVisit(_ visit: Appointment, client: Client, input: Input) -> [SendQueueItem] {
        let calendar = input.calendar
        let afterEnd = visit.endsAt.addingTimeInterval(
            TimeInterval(input.prefs.sendQueue.minutes(for: .aftercare) * 60)
        )
        let aftercareDue = placed(afterEnd, input: input)
        var aftercare = SendQueueItem(
            kind: .aftercare, client: client, occurrence: MessageOccurrence.aftercare(visitID: visit.id),
            due: aftercareDue,
            expires: expiry(of: .aftercare, due: aftercareDue, about: visit.startsAt, calendar: calendar),
            countsChatsSince: visit.startsAt
        )
        aftercare.attach(visit)
        let nextDay = day(1, from: visit.startsAt, calendar: calendar)
        let checkInDue = placed(.howDidItGo, on: nextDay, input: input)
        var checkIn = SendQueueItem(
            kind: .howDidItGo, client: client, occurrence: MessageOccurrence.checkIn(visitID: visit.id),
            due: checkInDue,
            expires: expiry(of: .howDidItGo, due: checkInDue, about: visit.startsAt, calendar: calendar),
            countsChatsSince: visit.endsAt
        )
        checkIn.attach(visit)
        return [aftercare, checkIn]
    }

    /// A no-show: an hour after the start, offer another day. A cancellation by the client: the next morning, "want to
    /// rebook?". Gone once she booked again.
    static func rebookOffer(
        _ kind: SendQueueKind, visit: Appointment, client: Client, input: Input
    ) -> SendQueueItem? {
        let calendar = input.calendar
        let happened = kind == .cancelled ? (visit.cancelledAt ?? visit.updatedAt) : visit.startsAt
        guard kind == .noShow || visit.cancelledBy != .professional,
              !isBookedAgain(visit, after: happened, input: input) else { return nil }
        let due = kind == .noShow
            ? placed(visit.startsAt.addingTimeInterval(TimeInterval(input.prefs.sendQueue.minutes(for: kind) * 60)),
                     input: input)
            : placed(kind, on: day(1, from: happened, calendar: calendar), input: input)
        var item = SendQueueItem(
            kind: kind, client: client, occurrence: MessageOccurrence.rebook(kind, visitID: visit.id), due: due,
            expires: expiry(of: kind, due: due, about: visit.startsAt, calendar: calendar), countsChatsSince: happened
        )
        item.attach(visit)
        return item
    }

    /// Another visit booked after it happened, or one still ahead.
    private static func isBookedAgain(_ visit: Appointment, after moment: Date, input: Input) -> Bool {
        input.appointments.contains { other in
            other.id != visit.id && other.clientID == visit.clientID
                && (other.status.holdsTime || other.status == .completed)
                && (other.createdAt > moment || (other.status.holdsTime && other.startsAt > input.now))
        }
    }
}

private extension SendQueueItem {
    mutating func attach(_ visit: Appointment) {
        appointmentID = visit.id
        visitStart = visit.startsAt
        visitEnd = visit.endsAt
        serviceName = visit.serviceName
    }
}
