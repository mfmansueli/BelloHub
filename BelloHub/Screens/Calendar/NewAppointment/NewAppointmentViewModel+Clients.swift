//
//  NewAppointmentViewModel+Clients.swift
//  BelloHub
//

import Foundation

extension NewAppointmentViewModel {
    /// How far back the recent-client shortcuts look.
    static let recentDays = 120

    /// The clients the pushed client list offers, by name; archived ones are left out.
    var choosableClients: [Client] {
        clients.filter { !$0.isArchived }
    }

    /// The name of a client by id, for a warning that names the visit it clashes with.
    func clientName(for appointmentID: UUID) -> String? {
        guard let visit = context.appointments.first(where: { $0.id == appointmentID }) else { return nil }
        return clients.first { $0.id == visit.clientID }?.name
    }

    /// Up to three one-tap shortcuts above the Client row, only until a client is chosen (D110).
    var recentClients: [Client] {
        guard clientID == nil else { return [] }
        return RecentClients.pick(clients: clients, appointments: recentVisits, now: now())
    }

    /// Her visits of the last months, for the recent-client shortcuts; a failed read only loses the shortcuts.
    func loadRecentVisits() async {
        let end = now()
        let start = end.addingTimeInterval(-TimeInterval(Self.recentDays) * 86_400)
        recentVisits = (try? await appointmentService.appointments(in: DateInterval(start: start, end: end))) ?? []
    }
}
