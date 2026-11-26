//
//  ClientListBuilder.swift
//  BelloHub
//

import Foundation

/// Turns the vault's clients and appointments into the entries of the Clients list. Every rule that says something
/// about a client's history is asked of its owner (`HabitsCalculator` for "cancels often" and its four-visit
/// threshold, `FollowUpPlanner` for "due to return" and "haven't been back"); nothing is re-implemented here.
///
/// The owners filter the appointments they get by client, so each client is handed only her own: the work grows with
/// the number of appointments, not with clients times appointments (2,000 clients stay fast).
enum ClientListBuilder {
    static func build(
        clients: [Client], appointments: [Appointment], services: [Service], marks: [RecordMark] = [],
        plans: [SessionPlan] = [], now: Date, calendar: Calendar
    ) -> ClientList {
        let appointmentsByClient = Dictionary(grouping: appointments, by: \.clientID)
        let marksByClient = Dictionary(grouping: marks, by: \.clientID)
        let plansByClient = Dictionary(grouping: plans, by: \.clientID)
        var entries: [ClientListEntry] = []
        entries.reserveCapacity(clients.count)
        var winBack: [WinBackCandidate] = []
        for client in clients {
            let own = appointmentsByClient[client.id] ?? []
            let ownMarks = marksByClient[client.id] ?? []
            let habits = HabitsCalculator.habits(for: client.id, appointments: own, now: now, calendar: calendar)
            // A plan's session due counts like a return due (FT-02), as in Follow-ups and the "returns due" alert.
            let isDue = !FollowUpPlanner.dueFollowUps(
                clients: [client], appointments: own, services: services, marks: ownMarks,
                plans: plansByClient[client.id] ?? [], now: now, calendar: calendar
            ).isEmpty
            winBack += FollowUpPlanner.winBack(
                clients: [client], appointments: own, services: services, marks: ownMarks, now: now,
                calendar: calendar
            )
            let walkIns = ownMarks.filter(\.isWalkInVisit)
            // A client seen only as a walk-in has been seen: she is not "New".
            entries.append(ClientListEntry(
                client: client, habits: habits, summary: .make(appointments: own, walkIns: walkIns, now: now),
                isDueToReturn: isDue, isNew: habits.visits == 0 && walkIns.isEmpty
            ))
        }
        return ClientList(
            entries: ClientSort.sorted(entries),
            winBack: winBack.sorted { $0.daysSinceLastVisit > $1.daysSinceLastVisit }
        )
    }
}
