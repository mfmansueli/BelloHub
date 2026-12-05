//
//  BookingSyncService+PackagePlans.swift
//  BelloHub
//

import Foundation

extension BookingSyncService {
    /// Saves the treatment plans of packages booked for the first time (D184), before their first visits. A plan the
    /// vault already has (a sync repeated after a failed write) is hers now and is never overwritten.
    func savePackagePlans(_ plans: [SessionPlan], in repository: any ClientRecordRepository) async throws {
        for plan in plans {
            let known = try await repository.sessionPlans(for: plan.clientID).map(\.id)
            if !known.contains(plan.id) { try await repository.save(plan) }
        }
    }
}
