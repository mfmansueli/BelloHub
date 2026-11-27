//
//  SetupAccountCheck.swift
//  BelloHub
//

/// How the setup asks the server whether this account is known (ENTRY-05): her region code and business language in,
/// the account (or nil offline) out. The app passes `PublishingService.setupAccount`; tests pass a closure.
typealias SetupAccountCheck = @MainActor (_ countryCode: String, _ locale: String) async -> AccountInfo?
