//
//  SendQueuePlanner+Dates.swift
//  BelloHub
//

import Foundation

/// The messages a date calls for: a return or a plan's next session 3 days before it, a client not back since her
/// usual interval, a reaction she wants to follow up, a birthday.
extension SendQueuePlanner {
    static func dateItems(_ input: Input, clients: [UUID: Client]) -> [SendQueueItem] {
        let away = notBack(input, clients: clients)
        let awayIDs = Set(away.map(\.client.id))
        // Not back replaces the return of the same client (JOURNEY-09), as in the follow-up queue.
        let returning = returns(input, clients: clients).filter { !awayIDs.contains($0.client.id) }
        return returning + away + reactions(input, clients: clients) + birthdays(input, clients: clients)
    }

    /// `FollowUpPlanner.dueFollowUps` read 3 days ahead, so each return is due 3 days before its date; a client with
    /// a visit booked from now on is left out. A return that waited 2 weeks becomes "not back".
    static func returns(_ input: Input, clients: [UUID: Client]) -> [SendQueueItem] {
        let calendar = input.calendar
        // Far enough ahead for "See all" to show the next days' returns; `make` drops what is past its horizon.
        let ahead = calendar.date(byAdding: .day, value: returnLeadDays + horizonDays, to: input.now) ?? input.now
        let booked = Set(input.appointments.filter { $0.status.holdsTime && $0.startsAt >= input.now }.map(\.clientID))
        let due = FollowUpPlanner.dueFollowUps(
            clients: input.clients, appointments: input.appointments, services: input.services,
            marks: input.recordMarks, plans: input.plans, now: ahead, calendar: calendar
        )
        return due.filter { !booked.contains($0.clientID) }.compactMap { followUp -> SendQueueItem? in
            guard let client = clients[followUp.clientID] else { return nil }
            let date = placed(.returnDue, on: day(-returnLeadDays, from: followUp.dueSince, calendar: calendar),
                              input: input)
            let occurrence = followUp.plan
                .map { MessageOccurrence.planSession(planID: $0.planID, session: $0.session) }
                ?? MessageOccurrence.returnDue(clientID: followUp.clientID, lastVisit: followUp.lastVisit)
            let waited = calendar.dateComponents([.day], from: date, to: input.now).day ?? 0
            let kind: SendQueueKind = followUp.plan == nil && waited >= returnBecomesNotBackDays ? .notBack : .returnDue
            var item = SendQueueItem(kind: kind, client: client, occurrence: occurrence, due: date)
            item.serviceName = followUp.serviceName
            item.planName = followUp.plan?.planName
            return item
        }
    }

    /// `FollowUpPlanner.winBack`: due on the day her usual interval passed, at the kind's time.
    static func notBack(_ input: Input, clients: [UUID: Client]) -> [SendQueueItem] {
        let calendar = input.calendar
        let candidates = FollowUpPlanner.winBack(
            clients: input.clients, appointments: input.appointments, services: input.services,
            marks: input.recordMarks, now: input.now, calendar: calendar
        )
        return candidates.compactMap { candidate -> SendQueueItem? in
            guard let client = clients[candidate.clientID] else { return nil }
            let date = placed(.notBack, on: day(candidate.thresholdDays, from: candidate.lastVisit, calendar: calendar),
                              input: input)
            return SendQueueItem(
                kind: .notBack, client: client,
                occurrence: MessageOccurrence.notBack(clientID: candidate.clientID, lastVisit: candidate.lastVisit),
                due: date
            )
        }
    }

    /// A reaction note with "Follow up" on: due on its day, at the kind's time, until she turns it off.
    static func reactions(_ input: Input, clients: [UUID: Client]) -> [SendQueueItem] {
        input.reactionNotes.filter(\.needsFollowUp).compactMap { note -> SendQueueItem? in
            guard let client = clients[note.clientID], !client.isArchived else { return nil }
            return SendQueueItem(
                kind: .reactionFollowUp, client: client, occurrence: MessageOccurrence.reaction(noteID: note.id),
                due: placed(.reactionFollowUp, on: note.occurredAt, input: input), countsChatsSince: note.occurredAt
            )
        }
    }

    /// Birthdays from 2 days ago (a belated wish still goes) to the end of the horizon.
    static func birthdays(_ input: Input, clients: [UUID: Client]) -> [SendQueueItem] {
        let calendar = input.calendar
        let from = day(-2, from: input.now, calendar: calendar)
        return FollowUpPlanner.birthdays(
            clients: input.clients, now: from, calendar: calendar, daysAhead: horizonDays + 4
        ).compactMap { birthday -> SendQueueItem? in
            guard let client = clients[birthday.clientID] else { return nil }
            let date = placed(.birthday, on: birthday.date, input: input)
            let year = calendar.component(.year, from: birthday.date)
            var item = SendQueueItem(
                kind: .birthday, client: client,
                occurrence: MessageOccurrence.birthday(clientID: client.id, year: year), due: date,
                expires: expiry(of: .birthday, due: date, about: birthday.date, calendar: calendar),
                countsChatsSince: day(-7, from: birthday.date, calendar: calendar)
            )
            item.birthdayDate = birthday.date
            return item
        }
    }
}
