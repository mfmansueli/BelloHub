//
//  ReviewStepView.swift
//  BelloHub
//

import SwiftUI

/// 5.4 "Check what I understood" (CV-DT6–DT8): what the dictation filled, one row per field with a check (checked =
/// use). "Add to visit" puts what she uses into the visit form as a draft; she edits there, and finalizing and the lock
/// happen there (docs/12 section 4, D129d). The button never dims or renames (CV-R2): with nothing checked the line
/// above it says she fills the visit herself, and it goes back there (CV-DT7). What was not dictated stays empty, not
/// guessed.
struct ReviewStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    /// What closing asks, put on Cancel so the question opens from it.
    let closeQuestions: TreatmentFlowHost.CloseQuestions
    let onCancel: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                header
                if viewModel.rejectedCount > 0 {
                    StatusLine(text: Text("treatmentFlow.review.rejected"), icon: .info)
                        .accessibilityIdentifier("treatmentFlow.review.rejected")
                }
                if !viewModel.proposals.isEmpty {
                    ListCard {
                        ForEach(viewModel.proposals) { proposal in
                            ReviewRow(proposal: proposal) { viewModel.setUse(proposal.field.key, $0) }
                        }
                    }
                    .environment(\.isOnMist, false)
                }
                if viewModel.nothingChecked {
                    StatusLine(text: Text("treatmentFlow.review.nothingChecked"), icon: .info)
                        .accessibilityIdentifier("treatmentFlow.review.nothingChecked")
                }
                notDictated
                StatusLine(text: Text("treatmentFlow.review.organizedHere"), icon: .lock)
                if let failure = viewModel.failure {
                    TreatmentFailureNotice(failure: failure) { viewModel.saveReviewTapped() }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .onClientMist(viewModel.clientID)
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
            Text(spoken: reviewMeta, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
            Text("treatmentFlow.review.title").font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
        }
    }

    /// "Marina Costa · Deep cleansing".
    private var reviewMeta: String {
        [viewModel.client?.name, viewModel.serviceName].compactMap { $0 }.map(BidiIsolate.wrap).joined(separator: " · ")
    }

    @ViewBuilder
    private var notDictated: some View {
        let names = viewModel.notMentioned.filter { $0.role != .nextSession }.map(\.name)
        if !names.isEmpty {
            let list = names.formatted(.list(type: .and, width: .narrow).locale(locale))
            Text(spoken: LocalizedStringResource(
                "treatmentFlow.review.notDictated", defaultValue: "Not dictated, left empty: \(list)."
            ), locale: locale)
            .font(Typography.footnote).foregroundStyle(Palette.ink2)
            .accessibilityIdentifier("treatmentFlow.review.notDictated")
        }
    }

    private var saveBar: some View {
        FloatingDock {
            Button { viewModel.saveReviewTapped() } label: { saveLabel }
            .buttonStyle(.belloPrimary)
            // The label is drawn smaller than her size when it would wrap; a long press shows it large.
            .accessibilityShowsLargeContentViewer()
            .disabled(!viewModel.canSaveReview)
            .accessibilityIdentifier("treatmentFlow.review.saveButton")
        }
    }

    /// One line at the largest size that holds it (CV-DT8): at the accessibility sizes the label wrapped into a
    /// two-line button that covered half of the list above it.
    private var saveLabel: some View {
        // Explicit children in order: `ViewThatFits` shows the first that fits and, none fitting, the last.
        ViewThatFits(in: .horizontal) {
            // One `ForEach` with one id per try: two children with one id stop the app inside `ViewThatFits`.
            ForEach(dynamicTypeSize.stepsDown, id: \.self) { size in
                Text("treatmentFlow.review.addToVisit")
                    .lineLimit(1)
                    .fixedSize()
                    .dynamicTypeSize(...size)
            }
        }
    }
}
