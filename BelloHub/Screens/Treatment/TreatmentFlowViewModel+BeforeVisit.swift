//
//  TreatmentFlowViewModel+BeforeVisit.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    /// What is always true about the client and the last time, read only (`BeforeVisitSummary`).
    var summary: BeforeVisitSummary? {
        client.map { client in
            BeforeVisitSummary(
                client: client,
                important: ImportantToKnow(
                    client, template: profile.template, professions: professions, formatters: formatters, locale: locale
                ),
                visits: visitsBefore, remembersToday: true
            )
        }
    }

    /// The client's own fields with an answer, for About over the form.
    var answeredClientFields: [ClientFieldRows.Row] {
        guard let client else { return [] }
        return ClientFieldRows.rows(client: client, template: profile.template, professions: professions)
            .filter { $0.entry != nil }
    }

    /// Back from the client's record, opened over the form: what she changed there shows, and the draft is untouched.
    func refreshClient() {
        Task { await refreshClientAsync() }
    }

    func refreshClientAsync() async {
        guard let repository, let fresh = try? await repository.client(id: request.clientID) else { return }
        client = fresh
        await loadVisitsBefore()
    }

    /// A read that fails leaves the form as it is: it never stops her from writing the visit.
    func loadVisitsBefore() async {
        guard let repository else { return }
        let found = try? await BeforeVisitReader(repository: repository).visits(
            of: request.clientID, before: performedAt, appointmentID: appointment?.id, now: now(), list: formatters.list
        )
        if let found { visitsBefore = found }
    }

    private var professions: [ProfessionID] { profile.profile?.professions ?? [] }
}
