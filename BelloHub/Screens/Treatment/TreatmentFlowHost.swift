//
//  TreatmentFlowHost.swift
//  BelloHub
//

import SwiftUI

/// The flow's navigation stack. It owns the ViewModel (`@State`), maps every `TreatmentFlowStep` to its screen, and
/// closes the flow. The visit form is the root. Closing never loses anything: the draft is saved first, and she can
/// keep it for later or delete it; a change that could not be saved asks before it is dropped (WORK-10).
struct TreatmentFlowHost: View {
    @State private var viewModel: TreatmentFlowViewModel
    @State private var asksAboutDraft = false
    @State private var asksAboutUnsavedChange = false
    @State private var deleteRequest: RemovalRequest<DraftToDelete>?
    @State private var agendaSheet: AgendaSheet?
    @State private var recordSheet: RecordSheet?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(viewModel: TreatmentFlowViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            VisitFormStepView(viewModel: viewModel, onCancel: cancel, closeQuestions: closeQuestions(on: nil))
                .navigationDestination(for: TreatmentFlowStep.self) { step in
                    destination(for: step)
                }
        }
        .tint(Palette.selectionInk)
        .background(Palette.bg)
        .task {
            viewModel.locale = locale
            await viewModel.load()
        }
        .onChange(of: locale) { _, new in viewModel.useLocale(new) }
        .onDisappear { viewModel.tearDown() }
        // The camera covers the whole screen (VISIT-2 item 31): the photo frame needs the height, and closing it is
        // one tap back to the form, which stays as it was.
        .belloFullScreenCover(item: $viewModel.cameraKind) { kind in CameraStepView(viewModel: viewModel, kind: kind) }
        .agendaSheet(item: $agendaSheet)
        .recordSheet(item: $recordSheet)
        // A booking, a message or a reaction written from the Saved step checks its step when she comes back.
        .onChange(of: agendaSheet) { _, sheet in if sheet == nil { refreshSaved() } }
        .onChange(of: recordSheet) { _, sheet in if sheet == nil { refreshSaved() } }
    }

    // MARK: - Destinations

    @ViewBuilder
    private func destination(for step: TreatmentFlowStep) -> some View {
        switch step {
        case .listening: ListeningStepView(viewModel: viewModel)
        case .organizing: OrganizingStepView(viewModel: viewModel)
        case .review:
            // Her words are kept as notes before leaving, so cancelling the review never loses the dictation.
            ReviewStepView(viewModel: viewModel, closeQuestions: closeQuestions(on: .review), onCancel: {
                viewModel.applyTranscriptAsNotes()
                cancel()
            })
        case .saved:
            SavedStepView(
                viewModel: viewModel, onBook: { agendaSheet = $0 }, onRecordSheet: { recordSheet = $0 }, onDone: close
            )
        case .record: VisitDetailView(recordID: viewModel.recordID)
        }
    }

    // MARK: - Closing

    /// The questions for the close button of the screen `step` (nil: the form at the root). Only the screen on top
    /// asks: the form under a pushed review still holds its button, and two views presenting one question would race.
    private func closeQuestions(on step: TreatmentFlowStep?) -> CloseQuestions {
        let asks = viewModel.path.last == step
        return CloseQuestions(
            asksAboutDraft: asks ? $asksAboutDraft : .constant(false),
            asksAboutUnsavedChange: asks ? $asksAboutUnsavedChange : .constant(false),
            deleteRequest: asks ? $deleteRequest : .constant(nil), draftID: viewModel.recordID,
            onKeep: keepDraft, onDiscard: discard, onRetry: retryThenClose, onClose: close
        )
    }

    /// A draft with something in it is saved, then she chooses to keep it for later or delete it; an empty form or a
    /// finalized record closes at once. When that last save failed she chooses first (`TreatmentCloseRule`).
    private func cancel() {
        Task {
            await viewModel.autosaveNow()
            decideClose()
        }
    }

    private func decideClose() {
        switch TreatmentCloseRule.decide(isDraft: viewModel.savedRecord?.isDraft, autosave: viewModel.autosave) {
        case .askAboutUnsavedChange: asksAboutUnsavedChange = true
        case .askAboutDraft: asksAboutDraft = true
        case .close: close()
        }
    }

    /// "Try again" in the unsaved dialog: saved now, she closes as usual; still failing, the form stays open with the
    /// notice that says what to fix.
    private func retryThenClose() {
        Task {
            await viewModel.autosaveNow()
            if viewModel.autosave != .failed { decideClose() }
        }
    }

    /// W38: the flow closes and nothing beneath says the draft waits, so the pill does.
    private func keepDraft() {
        viewModel.toasts.showOnReturn(TreatmentToast.draftKept)
        close()
    }

    /// W39: confirmed twice (Delete draft, then the kit's removal question), and its photos go too, so the pill has
    /// no Undo.
    private func discard() {
        Task {
            guard await viewModel.discardDraft() else { return }
            viewModel.toasts.showOnReturn(TreatmentToast.draftDeleted)
            close()
        }
    }

    private func refreshSaved() {
        Task { await viewModel.refreshSaved() }
    }

    private func close() {
        viewModel.markClosingDone()
        viewModel.tearDown()
        dismiss()
    }
}

// MARK: - Close questions

extension TreatmentFlowHost {
    /// The draft a removal question asks about (the kit's `removalDialog` needs an identifiable item).
    struct DraftToDelete: Identifiable {
        let id: UUID
    }

    /// What closing asks (`TreatmentCloseRule`): keep or delete the draft, or drop a change that could not be saved.
    /// The screens put it on their own close button, so the question opens from the button she tapped; the host keeps
    /// the state and the answers. Deleting asks once more with the kit's removal question (D126), since the draft
    /// and its photos are gone for good.
    struct CloseQuestions: ViewModifier {
        @Binding var asksAboutDraft: Bool
        @Binding var asksAboutUnsavedChange: Bool
        @Binding var deleteRequest: RemovalRequest<DraftToDelete>?
        let draftID: UUID
        let onKeep: () -> Void
        let onDiscard: () -> Void
        let onRetry: () -> Void
        let onClose: () -> Void

        /// Delete from the form's menu: the same last question as from the close question.
        func askToDelete() {
            deleteRequest = .delete(DraftToDelete(id: draftID))
        }

        func body(content: Content) -> some View {
            content
                .anchoredConfirmation(Text("visitForm.leave.title"), isPresented: $asksAboutDraft) {
                    Button(action: onKeep) { Text("visitForm.leave.keep") }
                        .accessibilityIdentifier("treatmentFlow.keepButton")
                    Button(role: .destructive) { deleteRequest = .delete(DraftToDelete(id: draftID)) } label: {
                        Text("visitForm.leave.delete")
                    }
                    .accessibilityIdentifier("treatmentFlow.discardButton")
                    // No cancel role: anchored on the close button the question is a popover, and a popover leaves
                    // out its cancel button, so "Keep writing" was never drawn (owner, 2026-11-30). A plain button
                    // is always shown; it only closes the question.
                    Button {} label: { Text("visitForm.leave.stay") }
                        .accessibilityIdentifier("treatmentFlow.stayButton")
                } message: {
                    Text("visitForm.leave.message")
                }
                .anchoredConfirmation(Text("visitForm.unsaved.title"), isPresented: $asksAboutUnsavedChange) {
                    Button(action: onRetry) { Text("treatmentFlow.retry") }
                        .accessibilityIdentifier("treatmentFlow.unsaved.retryButton")
                    Button(role: .destructive, action: onClose) { Text("visitForm.unsaved.discard") }
                        .accessibilityIdentifier("treatmentFlow.unsaved.discardButton")
                    Button {} label: { Text("visitForm.leave.stay") }
                        .accessibilityIdentifier("treatmentFlow.unsaved.stayButton")
                } message: {
                    Text("visitForm.unsaved.message")
                }
                .removalDialog(
                    $deleteRequest, title: { _, _ in Text("visitForm.deleteDraft.title") },
                    message: { _, _ in Text("visitForm.deleteDraft.message") },
                    onConfirm: { _, _ in onDiscard() }
                )
        }
    }
}
