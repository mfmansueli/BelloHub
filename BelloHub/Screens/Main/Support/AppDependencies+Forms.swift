//
//  AppDependencies+Forms.swift
//  BelloHub
//

import Foundation

extension AppDependencies {
    /// Her forms, with the answer counts read from the vault (FORMS-C, D133), for the live app and the UI tests alike.
    static func makeForms(vault: VaultService, subscription: SubscriptionService) -> FormsService {
        FormsService(vault: vault, subscription: subscription, responses: VaultFormResponseCounts(vault: vault))
    }
}
