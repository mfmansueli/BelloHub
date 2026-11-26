//
//  OnboardingViewModel+Returning.swift
//  BelloHub
//

import Foundation

/// ENTRY-05: a setup on an iPhone with no records, for an account the server already knows (a reinstall, or a new
/// iPhone set up without her backup). About you says so, with her address, and the setup keeps that address.
extension OnboardingViewModel {
    /// Once per setup, as About you appears. Offline it says nothing: the setup is the same either way.
    func checkAccountAsync() async {
        guard !askedAccount, let accountCheck else { return }
        askedAccount = true
        let info = await accountCheck(draft.regionCode, draft.localization.rawValue)
        returningAccount = info?.isReturning == true ? info : nil
    }

    /// Her address as she reads it (`bellohub.app/ana`), when the server has one.
    var returningLink: String? {
        returningAccount?.slug.map { BookingLink(slug: $0).display }
    }
}
