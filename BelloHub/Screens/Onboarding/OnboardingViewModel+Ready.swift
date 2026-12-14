//
//  OnboardingViewModel+Ready.swift
//  BelloHub
//

import Foundation

/// The Ready step (D115): her link, checked live, and the same readiness checklist Booking page shows afterwards.
/// The link is the first suggestion from her business name (`BookingSlug.suggestions`), the one she chose with
/// Change, or, for an account the server already knows, the link she has (ENTRY-05).
extension OnboardingViewModel {
    /// The link Ready offers, without the host.
    var readySlug: String {
        if let slug = returningAccount?.slug { return slug }
        if let chosen = draft.chosenSlug { return chosen }
        return BookingSlug.suggestions(displayName: draft.displayName, businessName: draft.businessName).first ?? ""
    }

    /// Her own link from before: nothing to check, and Change is not offered (it is hers on the server).
    var keepsReturningLink: Bool { returningAccount?.slug != nil }

    /// Ready's link, checked against the server (`LinkAddressChecker`, the same as Share your link).
    var linkChecker: LinkAddressChecker {
        if let linkCheckerStore { return linkCheckerStore }
        let checker = makeLinkChecker(draft: readySlug)
        linkCheckerStore = checker
        return checker
    }

    /// A checker for the Change sheet, starting from Ready's link; nothing changes until she uses it.
    func makeLinkChecker(draft: String) -> LinkAddressChecker {
        LinkAddressChecker(draft: draft) { [slugCheck] slug in
            guard let slugCheck else { throw BookingRepositoryError.notPublishedYet }
            return try await slugCheck(slug)
        }
    }

    /// Checks Ready's link as the step appears and after a change. Offline it stays "not checked": the server decides
    /// when she goes online (S8).
    func checkReadyLinkAsync() async {
        let checker = linkChecker
        if checker.draft != readySlug { checker.show(readySlug) }
        guard !keepsReturningLink, !readySlug.isEmpty else { return }
        await checker.checkShown()
    }

    /// The link she chose in the Change sheet.
    func chooseSlug(_ slug: String) {
        guard BookingSlug.validate(slug) == nil else { return }
        updateDraft { $0.chosenSlug = slug }
        linkChecker.show(slug)
    }

    var readyLinkCheck: BookingReadiness.LinkCheck {
        if keepsReturningLink { return .available }
        guard linkChecker.draft == readySlug else { return .unknown }
        switch linkChecker.status {
        case .available: return .available
        case .taken, .reserved, .invalid: return .taken
        case .checking: return .checking
        case .idle, .unchecked: return .unknown
        }
    }

    /// The booking setup the workspace will start with, as far as the checklist needs it.
    var readySetup: BookingSetup {
        var setup = BookingSetup.starter(now: now())
        setup.workplaceMode = draft.workplaceMode
        setup.location = workplaceMode.hasPlace ? draft.location : nil
        setup.serviceArea = workplaceMode.visitsHomes ? cleanedServiceArea : nil
        return setup
    }

    /// The checklist of Ready: the link, where she sees clients, her services, the suggested hours and the WhatsApp
    /// number. The hours are always the suggested week here: she has not set any yet. Services that only wait for
    /// their values read as the next step, not as missing (O4): Ready never blocks.
    var readyReadiness: BookingReadiness {
        BookingReadiness.evaluate(
            slug: readySlug, linkCheck: readyLinkCheck, setup: readySetup, services: readyServices,
            hoursAreStarter: true,
            hasName: GoOnlineMinimums.hasName(displayName: draft.displayName, businessName: draft.businessName),
            whatsAppShown: ClientWhatsApp.isShown(stored: clientWhatsAppChoice, signInPhone: signInPhone),
            pricesAreNextStep: true
        )
    }

    /// The services the workspace starts with, as they will be saved (`OnboardingBuilder`), so the row asks the same
    /// rule as Booking page (`ServiceValue`, `GoOnlineMinimums`).
    var readyServices: ServicesReadiness {
        ServicesReadiness(services: OnboardingBuilder.services(draft: draft, catalog: catalog, makeID: UUID.init))
    }

    /// The link stored at the end: hers from the server, else Ready's unless the server said it is taken.
    var slugToStore: String? {
        if let slug = returningAccount?.slug { return slug }
        return BookingReadiness.linkState(slug: readySlug, check: readyLinkCheck) == .done ? readySlug : nil
    }

    var cleanedServiceArea: String? {
        let area = OnboardingRules.cleaned(draft.serviceArea ?? "")
        return area.isEmpty ? nil : area
    }
}
