//
//  NewAppointmentViewModel+Clients.swift
//  BelloHub
//

import Foundation

extension NewAppointmentViewModel {
    /// How far back the recent clients look.
    static let recentDays = 120

    /// The clients the pushed client list offers, by name; archived ones are left out.
    var choosableClients: [Client] {
        clients.filter { !$0.isArchived }
    }

    /// The pushed list's rows (CV-NA2): her recent clients first, then everyone else by name, each once.
    var pickerClients: [Client] {
        let recent = RecentClients.pick(clients: choosableClients, appointments: recentVisits, now: now())
        let shown = Set(recent.map(\.id))
        return recent + choosableClients.filter { !shown.contains($0.id) }
    }

    /// The visit an overlap line names ("Overlaps Beatriz Moura at 14:30."), by its id.
    func neighbour(for appointmentID: UUID) -> SchedulingWarningText.Neighbour? {
        guard let visit = context.appointments.first(where: { $0.id == appointmentID }),
              let name = clients.first(where: { $0.id == visit.clientID })?.name else { return nil }
        return SchedulingWarningText.Neighbour(name: name, startsAt: visit.startsAt)
    }

    /// Her visits of the last months, for the recent clients; a failed read only loses their order.
    func loadRecentVisits() async {
        let end = now()
        let start = end.addingTimeInterval(-TimeInterval(Self.recentDays) * 86_400)
        recentVisits = (try? await appointmentService.appointments(in: DateInterval(start: start, end: end))) ?? []
    }
}
