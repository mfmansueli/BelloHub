//
//  HomeViewModel+BeforeVisit.swift
//  BelloHub
//

import Foundation

extension HomeViewModel {
    /// What to read before `visit`: from its client as the vault has it now, and the visits read for it.
    func summary(
        for visit: AgendaDigest.Visit, template: RecordTemplate?, professions: [ProfessionID], formatters: Formatters,
        locale: Locale
    ) -> BeforeVisitSummary? {
        guard let client = visit.client, let visits = visits(for: visit.id) else { return nil }
        let important = ImportantToKnow(
            client, template: template, professions: professions, formatters: formatters, locale: locale
        )
        return BeforeVisitSummary(client: client, important: important, visits: visits, remembersToday: true)
    }

    /// Reads the visits before `visit`. A vault that cannot be read shows no summary, and the card stays as it was.
    func loadSummary(for visit: AgendaDigest.Visit?, now: Date, list: ([String]) -> String) async {
        guard let visit, let repository = vault?.repository else { return keep(nil, for: nil) }
        let visits = try? await BeforeVisitReader(repository: repository).visits(
            of: visit.appointment.clientID, before: visit.appointment.startsAt, appointmentID: visit.id, now: now,
            list: list
        )
        guard !Task.isCancelled else { return }
        keep(visits, for: visit.id)
    }
}
