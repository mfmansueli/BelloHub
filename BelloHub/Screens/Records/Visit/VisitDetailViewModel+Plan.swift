//
//  VisitDetailViewModel+Plan.swift
//  BelloHub
//

import Foundation

/// The treatment plan session this visit is (D62-9), read with the rest of the details. A plan that cannot be read
/// only hides the line.
extension VisitDetailViewModel {
    func loadPlanSession() async {
        guard let record, let repository = vault.repository,
              record.sessionPlanID ?? appointment?.sessionPlanID != nil,
              let plans = try? await repository.sessionPlans(for: record.clientID) else {
            planSession = nil
            return
        }
        let appointments = (try? await repository.appointments(for: record.clientID)) ?? []
        let marks = ((try? await repository.recordMarks()) ?? []).filter { $0.clientID == record.clientID }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        planSession = VisitPlanSession.make(
            record: record, plans: plans, appointments: appointments, marks: marks, calendar: calendar
        )
    }
}
