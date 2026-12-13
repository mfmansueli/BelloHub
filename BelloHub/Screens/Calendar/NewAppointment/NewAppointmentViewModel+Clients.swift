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

    /// Her latest clients, the pushed list's first part ("Recent", CV-NA2).
    var recentPickerClients: [Client] {
        RecentClients.pick(clients: choosableClients, appointments: recentVisits, now: now())
    }

    /// The pushed list's rows (CV-NA2): her recent clients first, then everyone else by name, each once.
    var pickerClients: [Client] {
        let recent = recentPickerClients
        let shown = Set(recent.map(\.id))
        return recent + choosableClients.filter { !shown.contains($0.id) }
    }

    /// "Recent" over her latest clients and "Everyone" over the rest (CV-NA2); none while nobody is recent, so the
    /// list is one plain part.
    var pickerGroups: [ChoiceGroup<UUID>] {
        let recent = recentPickerClients.map(\.id)
        guard !recent.isEmpty else { return [] }
        let shown = Set(recent)
        return [
            ChoiceGroup(title: LocalizedStringResource("clientPicker.recent"), ids: recent),
            ChoiceGroup(
                title: LocalizedStringResource("clientPicker.all"),
                ids: choosableClients.map(\.id).filter { !shown.contains($0) }
            )
        ]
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
