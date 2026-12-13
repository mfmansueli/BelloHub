//
//  ReadyLinkSheet.swift
//  BelloHub
//

import SwiftUI

/// Change on Ready's link row (D115, MR-O5): the same field as Share your link (`LinkAddressField` with its checker,
/// which checks the address as the sheet opens), her names' suggestions, the line that says what clients open, and Save
/// in the corner (D271). Nothing changes until she saves.
struct ReadyLinkSheet: View {
    @State private var checker: LinkAddressChecker
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    let viewModel: OnboardingViewModel

    init(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
        _checker = State(initialValue: viewModel.makeLinkChecker(draft: viewModel.readySlug))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    // A sentence, not a bar subtitle: in the bar it was cut in most languages.
                    ScreenIntro("onb.ready.linkSheet.subtitle")
                    LinkAddressField(
                        checker: checker, host: BookingLink(slug: "").host,
                        suggestions: BookingSlug.suggestions(
                            displayName: viewModel.draft.displayName, businessName: viewModel.draft.businessName
                        ),
                        identifierPrefix: "onboarding.linkSheet"
                    )
                    if !checker.draft.isEmpty {
                        LiveResultLine(text: liveLine, identifier: "onboarding.linkSheet.live")
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text("onb.ready.linkSheet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .editorToolbar(
                hasChanges: checker.draft != viewModel.readySlug, canSave: checker.isUsable,
                idPrefix: "onboarding.linkSheet"
            ) {
                viewModel.chooseSlug(checker.draft)
                dismiss()
            }
        }
        .task { if !checker.draft.isEmpty { await checker.checkShown() } }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    /// "Clients open: bellohub.app/maria-silva", the link as it will be.
    private var liveLine: Text {
        let link = BidiIsolate.wrap(BookingLink(slug: checker.draft).display)
        return Text(spoken: LocalizedStringResource(
            "onb.ready.linkSheet.live", defaultValue: "Clients open: \(link)"
        ), locale: locale)
    }
}
