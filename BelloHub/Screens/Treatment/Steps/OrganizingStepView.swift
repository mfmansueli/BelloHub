//
//  OrganizingStepView.swift
//  BelloHub
//

import SwiftUI

/// 5.3 Organizing (CV-DT4, DT5): the transcript is being turned into the fields of her record. The progress is honest
/// (a line of steps, not a made-up percentage), she can cancel at any time and her words are kept as notes, and nothing
/// is saved from here: the review step comes next. A failure is one notice with Try again inside; the button under it
/// keeps its name (CV-R2): her words as a note, so nothing she said is lost.
struct OrganizingStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                Image(icon: .sparkle)
                    .iconFont(36, weight: .regular)
                    .foregroundStyle(Palette.roseDeepText)
                    .iconFrame(96)
                    .background(Palette.roseDeepWash, in: Circle())
                    .accessibilityHidden(true)
                VStack(spacing: Spacing.sm) {
                    Text("treatmentFlow.organizing.title").font(Typography.title).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text("treatmentFlow.organizing.message").font(Typography.body).foregroundStyle(Palette.ink2)
                        .multilineTextAlignment(.center)
                }
                if let failure = viewModel.failure {
                    TreatmentFailureNotice(failure: failure) { viewModel.organize() }
                } else {
                    progress
                }
                FooterNote(text: "treatmentFlow.organizing.promise", icon: .shield)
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
                Button(role: .cancel) { viewModel.cancelOrganizing() }
                    .accessibilityIdentifier("treatmentFlow.organizing.cancelButton")
                    .keyboardShortcut(.cancelAction)
            }
        }
        .accessibilityIdentifier("treatmentFlow.organizing")
        .safeAreaInset(edge: .bottom) { actions }
    }

    // MARK: - Parts

    /// What is done and what is being done, as a line.
    private var progress: some View {
        VStack(alignment: .leading, spacing: 0) {
            TimelineRow(dot: .area(.clients)) {
                Text("treatmentFlow.organizing.transcribed").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            }
            TimelineRow(dot: .open, isLast: true) {
                HStack(spacing: Spacing.row) {
                    Text("treatmentFlow.organizing.working").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    ProgressView().accessibilityHidden(true)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier("treatmentFlow.organizing.progress")
    }

    private var actions: some View {
        FloatingDock {
            Button { viewModel.cancelOrganizing() } label: { Text("treatmentFlow.organizing.keepAsNotes") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("treatmentFlow.organizing.keepButton")
        }
    }
}
