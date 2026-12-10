//
//  TreatmentFlowViewModel+Consents.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    /// The client signed a consent here (P4): read her consents again, so "Sign here" leaves that one out.
    func reloadConsents() async {
        guard let repository, let client else { return }
        guard let fresh = try? await repository.consents(for: client.id) else { return }
        consents = fresh
        hasPhotoConsent = PhotoConsentRules.latestPhotoConsent(fresh) != nil
        await loadCare(from: repository, clientID: client.id)
    }
}
