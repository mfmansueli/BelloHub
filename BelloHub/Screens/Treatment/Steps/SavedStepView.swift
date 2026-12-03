//
//  SavedStepView.swift
//  BelloHub
//

import SwiftUI

/// "Visit saved", after "Finalize" (D163, S1): the seal with who and until when it can still be edited, the photos, one
/// line to remember about her, "What now" as a line of steps, and what she wrote folded under them. Open goes to the
/// visit's details and Done only closes the screen. After the 24 hours, changes are logged corrections on the visit's
/// details.
struct SavedStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onBook: (AgendaSheet) -> Void
    var onRecordSheet: (RecordSheet) -> Void = { _ in }
    let onDone: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale
    @State private var postRequest: PhotoPostRequest?
    /// "Always remember", for the visit just saved. Optional: it never stands between her and Done.
    @State private var remember: RememberAlwaysViewModel?
    @State private var showsAbout = false

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                SavedHeader(viewModel: viewModel)
                if viewModel.offersToCompleteBooking { SavedBookingCard(viewModel: viewModel) }
                if let before = viewModel.pair.before, let after = viewModel.pair.after {
                    SavedPhotos(before: before.data.thumbnail, after: after.data.thumbnail)
                }
                if let remember, let client = viewModel.client {
                    RememberAlwaysCard(
                        viewModel: remember, firstName: client.firstName, onSee: { showsAbout = true }
                    )
                }
                SavedStepsLine(
                    viewModel: viewModel, onBook: onBook, onRecordSheet: onRecordSheet, onPost: { postRequest = $0 }
                )
                SavedRecap(viewModel: viewModel)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.lg)
        }
        .onClientMist(viewModel.clientID)
        .navigationBarBackButtonHidden()
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("treatmentFlow.saved")
        .belloFullScreenCover(item: $postRequest) { request in
            PhotoPostView(request: request) { viewModel.savedProgress.savedPost = true }
        }
        .belloSheet(isPresented: $showsAbout) { ClientRecordSheet(clientID: viewModel.clientID, section: .info) }
        .onAppear(perform: startRemembering)
        .task { await viewModel.refreshSaved() }
        .safeAreaInset(edge: .bottom, spacing: 0) { bar }
    }

    // MARK: - Parts

    private var bar: some View {
        FloatingDock {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: Spacing.sm) { buttons }
            } else {
                HStack(spacing: Spacing.sm) { buttons }
            }
        }
    }

    @ViewBuilder
    private var buttons: some View {
        Button { viewModel.path.append(.record) } label: { Text("visitForm.saved.openShort") }
            .buttonStyle(.belloSecondary)
            .accessibilityLabel(Text("visitForm.saved.openVisit"))
            .accessibilityIdentifier("treatmentFlow.saved.historyButton")
        Button(action: onDone) { Text("treatmentFlow.saved.done") }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("treatmentFlow.saved.doneButton")
    }

    private func startRemembering() {
        guard remember == nil, viewModel.savedRecord?.isDraft == false else { return }
        remember = RememberAlwaysViewModel(
            recordID: viewModel.recordID, repository: viewModel.repository, formatters: viewModel.formatters,
            locale: locale, toasts: viewModel.toasts
        )
    }
}
