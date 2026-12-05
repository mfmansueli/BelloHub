//
//  ProfileService+CategoryOrder.swift
//  BelloHub
//

import Foundation

extension ProfileService: CategoryOrderStore {
    var categoryOrder: [String]? { profile?.categoryOrder }

    /// Writes the order on her profile; the booking page follows on the next publish, as for any profile change.
    func saveCategoryOrder(_ order: [String]) async throws {
        guard var updated = profile else { throw CategoryOrderError.noProfile }
        updated.categoryOrder = order
        updated.updatedAt = Date()
        try await saveProfile(updated)
    }
}
