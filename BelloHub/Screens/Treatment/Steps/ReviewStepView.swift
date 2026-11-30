//
//  ReviewStepView.swift
//  BelloHub
//

import SwiftUI

/// 5.4 Tx-4-Review, "Check what I understood" (the approved prototype): what the dictation filled, one row per field
/// in one card, each with "Use" or "Don't use". "Add to the record" puts what she uses into the visit form as a draft;
/// she edits there, and finalizing and the lock happen there (docs/12 section 4, D129d). The fields that were not
/// mentioned are listed as empty: they are not guessed.
struct ReviewStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    /// What closing asks, put on Cancel so the question opens from it.
    let closeQuestions: TreatmentFlowHost.CloseQuestions
    let onCancel: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                header
                if viewModel.rejectedCount > 0 {
                    InlineNotice(style: .info, title: "treatmentFlow.review.rejected")
                        .accessibilityIdentifier("treatmentFlow.review.rejected")
                }
                if !viewModel.proposals.isEmpty {
                    ListCard(dividerInset: Spacing.md) {
                        ForEach(viewModel.proposals) { proposal in
                            ReviewCard(proposal: proposal) { viewModel.setUse(proposal.field.key, $0) }
                        }
                    }
                }
                Text("treatmentFlow.review.footer").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                notMentioned
                if viewModel.reviewIsEmptyAfterDecisions {
                    InlineNotice(style: .warning, title: "treatmentFlow.review.nothingKept")
                        .accessibilityIdentifier("treatmentFlow.review.nothingKept")
                }
                if let failure = viewModel.failure {
                    TreatmentFailureNotice(failure: failure) { viewModel.saveReviewTapped() }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .background(Palette.bg)
        .navigationBarBackButtonHidden()
        .navigationTitle(Text("visitForm.dictate"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel, action: onCancel)
                    .accessibilityIdentifier("treatmentFlow.review.cancelButton")
                    .keyboardShortcut(.cancelAction)
                    .modifier(closeQuestions)
            }
        }
        .accessibilityIdentifier("treatmentFlow.review")
        .safeAreaInset(edge: .bottom) { saveBar }
    }

    // MARK: - Parts

    private var header: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(verbatim: reviewMeta).font(Typography.meta).foregroundStyle(Palette.ink2)
            Text("treatmentFlow.review.title").font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
        }
    }

    /// "Marina Costa · Deep cleansing".
    private var reviewMeta: String {
        [viewModel.client?.name, viewModel.serviceName].compactMap { $0 }.map(BidiIsolate.wrap).joined(separator: " · ")
    }

    @ViewBuilder
    private var notMentioned: some View {
        let names = viewModel.notMentioned.filter { $0.role != .nextSession }.map(\.name)
        if !names.isEmpty {
            let list = names.formatted(.list(type: .and, width: .narrow).locale(locale))
            Text(spoken: LocalizedStringResource(
                "treatmentFlow.review.notMentioned",
                defaultValue: "Not mentioned, so they stay empty instead of guessed: \(list)."
            ), locale: locale)
            .font(Typography.footnote).foregroundStyle(Palette.ink2)
            .accessibilityIdentifier("treatmentFlow.review.notMentioned")
        }
    }

    private var saveBar: some View {
        FlowBottomBar {
            Button { viewModel.saveReviewTapped() } label: {
                Text("treatmentFlow.review.toRecord")
            }
            .buttonStyle(.belloPrimary)
            .disabled(!viewModel.canSaveReview)
            .accessibilityIdentifier("treatmentFlow.review.saveButton")
        }
    }
}
