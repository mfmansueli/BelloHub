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

    /// Whether About you is waiting for her records from iCloud: she is a returning professional and the vault syncs.
    var looksForRecordsInICloud: Bool {
        returningAccount != nil && !recordsFromICloud && iCloudSync?() == true
    }

    /// D207: her records can arrive from iCloud after About you, while she is on a later step. Just before the setup
    /// writes, it looks once more: when they are there, nothing is written and About you offers to open them (D102).
    func foundRecordsBeforeSaving() async -> Bool {
        guard returningAccount != nil, !recordsFromICloud, iCloudSync?() == true else { return false }
        await profile.load()
        guard profile.profile != nil else { return false }
        recordsFromICloud = true
        return true
    }

    /// D102: on a new iPhone set up without a backup, her records arrive from iCloud while she is on About you. Looks
    /// for her profile now and every `interval` until it is there, while the step is open (the view's `.task`
    /// cancels it). A profile that cannot be read (this iPhone has another key) is not found, so the setup goes on.
    func watchForRecordsFromICloud(every interval: Duration = .seconds(3)) async {
        while !Task.isCancelled, !recordsFromICloud, returningAccount != nil, iCloudSync?() == true {
            await profile.load()
            if profile.profile != nil {
                recordsFromICloud = true
                return
            }
            try? await Task.sleep(for: interval)
        }
    }
}
