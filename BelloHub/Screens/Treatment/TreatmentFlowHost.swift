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
    @State private var agendaSheet: AgendaSheet?
    @State private var recordSheet: RecordSheet?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(viewModel: TreatmentFlowViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            VisitFormStepView(viewModel: viewModel, onCancel: cancel)
                .navigationDestination(for: TreatmentFlowStep.self) { step in
                    destination(for: step)
                }
        }
        .tint(Palette.accent)
        .background(Palette.bg)
        .task {
            viewModel.locale = locale
            await viewModel.load()
        }
        .onChange(of: locale) { _, new in viewModel.useLocale(new) }
        .onDisappear { viewModel.tearDown() }
        .agendaSheet(item: $agendaSheet)
        .recordSheet(item: $recordSheet)
        .confirmationDialog(
            Text("visitForm.leave.title"), isPresented: $asksAboutDraft, titleVisibility: .visible
        ) {
            Button { keepDraft() } label: { Text("visitForm.leave.keep") }
                .accessibilityIdentifier("treatmentFlow.keepButton")
            Button(role: .destructive) { discard() } label: { Text("visitForm.leave.delete") }
                .accessibilityIdentifier("treatmentFlow.discardButton")
            Button(role: .cancel) {} label: { Text("visitForm.leave.stay") }
                .accessibilityIdentifier("treatmentFlow.stayButton")
        } message: {
            Text("visitForm.leave.message")
        }
        .confirmationDialog(
            Text("visitForm.unsaved.title"), isPresented: $asksAboutUnsavedChange, titleVisibility: .visible
        ) {
            Button { retryThenClose() } label: { Text("treatmentFlow.retry") }
                .accessibilityIdentifier("treatmentFlow.unsaved.retryButton")
            Button(role: .destructive) { close() } label: { Text("visitForm.unsaved.discard") }
                .accessibilityIdentifier("treatmentFlow.unsaved.discardButton")
            Button(role: .cancel) {} label: { Text("visitForm.leave.stay") }
                .accessibilityIdentifier("treatmentFlow.unsaved.stayButton")
        } message: {
            Text("visitForm.unsaved.message")
        }
    }

    // MARK: - Destinations

    @ViewBuilder
    private func destination(for step: TreatmentFlowStep) -> some View {
        switch step {
        case .listening: ListeningStepView(viewModel: viewModel)
        case .organizing: OrganizingStepView(viewModel: viewModel)
        case .review:
            // Her words are kept as notes before leaving, so cancelling the review never loses the dictation.
            ReviewStepView(viewModel: viewModel, onCancel: {
                viewModel.applyTranscriptAsNotes()
                cancel()
            })
        case .saved:
            SavedStepView(
                viewModel: viewModel, onBook: { agendaSheet = $0 }, onRecordSheet: { recordSheet = $0 }, onDone: close
            )
        case .camera(let kind): CameraStepView(viewModel: viewModel, kind: kind)
        case .record: VisitDetailView(recordID: viewModel.recordID)
        }
    }

    // MARK: - Closing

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

    /// W39: confirmed in the dialog, and its photos go too, so the pill has no Undo.
    private func discard() {
        Task {
            guard await viewModel.discardDraft() else { return }
            viewModel.toasts.showOnReturn(TreatmentToast.draftDeleted)
            close()
        }
    }

    private func close() {
        viewModel.markClosingDone()
        viewModel.tearDown()
        dismiss()
    }
}
