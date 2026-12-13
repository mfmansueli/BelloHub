//
//  ReadyLinkSheet.swift
//  BelloHub
//

import SwiftUI

/// Change on Ready's link row (D115, MR-O5): the shared "Your link" sheet (`LinkAddressSheet`, the same as Share your
/// link's, MR-B7) on a checker of its own, with the sentence that says what the link is for. Nothing changes until she
/// saves.
struct ReadyLinkSheet: View {
    @State private var checker: LinkAddressChecker
    let viewModel: OnboardingViewModel

    init(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
        _checker = State(initialValue: viewModel.makeLinkChecker(draft: viewModel.readySlug))
    }

    var body: some View {
        LinkAddressSheet(
            checker: checker, host: BookingLink(slug: "").host,
            suggestions: BookingSlug.suggestions(
                displayName: viewModel.draft.displayName, businessName: viewModel.draft.businessName
            ),
            savedSlug: viewModel.readySlug, identifierPrefix: "onboarding.linkSheet",
            intro: ScreenIntro("onb.ready.linkSheet.subtitle")
        ) { slug in
            viewModel.chooseSlug(slug)
            return true
        }
    }
}
