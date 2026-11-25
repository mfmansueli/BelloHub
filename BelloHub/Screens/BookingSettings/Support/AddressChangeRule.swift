//
//  AddressChangeRule.swift
//  BelloHub
//

/// When changing her booking address needs a word first (SET-05): her page has been published at the saved address, so
/// links and QR codes are already out there. They keep working for `redirectDays` (the server's redirect, D62-10),
/// then only the new address works. Before her first publish nobody has the old address, so no warning. Pure.
enum AddressChangeRule {
    /// `MOVED_SLUG_DAYS` in firebase/functions/src/config/limits.ts (D62-10; D66 keeps 365). Keep the two equal: the
    /// warning promises what the server does.
    static let redirectDays = 365

    static func needsWarning(savedSlug: String?, newSlug: String, state: PublishState) -> Bool {
        guard let savedSlug, !savedSlug.isEmpty, savedSlug != newSlug else { return false }
        return state.isLive || state == .stopped
    }
}
