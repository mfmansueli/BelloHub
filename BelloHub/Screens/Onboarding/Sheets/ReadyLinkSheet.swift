//
//  ReadyLinkSheet.swift
//  BelloHub
//

import SwiftUI

/// Change on Ready's link row (D115): the same field as Share your link (`LinkAddressField` with its checker), her
/// names' suggestions, and one button that uses the address. Nothing changes until she taps it.
struct ReadyLinkSheet: View {
    @State private var checker: LinkAddressChecker
    @Environment(\.dismiss) private var dismiss
    let viewModel: OnboardingViewModel

    init(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
        _checker = State(initialValue: viewModel.makeLinkChecker(draft: viewModel.readySlug))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    LinkAddressField(
                        checker: checker, host: BookingLink(slug: "").host,
                        suggestions: BookingSlug.suggestions(
                            displayName: viewModel.draft.displayName, businessName: viewModel.draft.businessName
                        ),
                        identifierPrefix: "onboarding.linkSheet"
                    )
                }
                .padding(.horizontal, Spacing.gutter)
            }
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.lg)
        }
        .pinnedHeader {
            SheetHeader(
                title: "onb.ready.linkSheet.title", subtitle: "onb.ready.linkSheet.subtitle",
                closeLabel: "common.cancel", closeIdentifier: "onboarding.linkSheet.closeButton"
            ) { dismiss() }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.bg)
        .safeAreaInset(edge: .bottom) {
            Button {
                viewModel.chooseSlug(checker.draft)
                dismiss()
            } label: { Text("onb.ready.linkSheet.use") }
            .buttonStyle(.belloPrimary)
            .disabled(!checker.isUsable)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
            .accessibilityIdentifier("onboarding.linkSheet.useButton")
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
