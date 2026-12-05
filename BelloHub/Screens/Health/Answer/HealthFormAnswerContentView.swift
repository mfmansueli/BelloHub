//
//  HealthFormAnswerContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of the health form answer page (D173, canvas saude-resposta-2026-12): who answered and when, one quiet line
/// with a way to note the guardian's consent when the form is for someone under 18, then the answers on their line.
/// Nothing else: the papers, the consents, the patch tests and the review live on the record's Documents. The tab bar
/// stays, as on the record it came from.
struct HealthFormAnswerContentView: View {
    @State private var viewModel: ClientHealthViewModel

    init(viewModel: @autoclosure () -> ClientHealthViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var model = viewModel
        content
            .onClientMist(viewModel.clientID)
            .navigationBarTitleDisplayMode(.inline)
            .task { await viewModel.load() }
            .belloSheet(item: $model.consentSheet, onDismiss: viewModel.reload) { sheet in
                ConsentRecordSheet(viewModel: sheet)
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.hasLoaded {
            if let form = viewModel.shownForm { page(form) } else { missingState }
        } else if let message = viewModel.errorMessage {
            ErrorNotice(message: message, actionTitle: "health.retry", action: viewModel.reload)
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityIdentifier("healthAnswer.error")
        } else {
            loadingState
        }
    }

    private var loadingState: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Skeleton(height: 72, cornerRadius: Radius.card)
            Skeleton(height: 220, cornerRadius: Radius.card)
        }
        .padding(Spacing.gutter)
        .frame(maxHeight: .infinity, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("clientRecord.documents.healthForm"))
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier("healthAnswer.loading")
    }

    /// The form was deleted with the client's data while she had the record open.
    private var missingState: some View {
        EmptyState(
            icon: .document, title: Text("healthAnswer.missing.title"), message: Text("healthAnswer.missing.message")
        )
        .accessibilityIdentifier("healthAnswer.missing")
        .centeredOnScreen()
    }

    // MARK: - Page

    private func page(_ form: HealthForm) -> some View {
        ScrollView {
            StaggeredStack(spacing: 0) {
                ClientAnswerHeader(
                    clientID: viewModel.clientID, clientName: viewModel.client?.name ?? "",
                    line: viewModel.headerLine, identifier: "healthAnswer.header"
                )
                if form.isForMinor {
                    HealthMinorLine(onRecordConsent: viewModel.startGuardianConsent)
                        .padding(.top, Spacing.row)
                }
                if let message = viewModel.errorMessage {
                    // A problem after the page was showing (a sheet could not reload it): the answers stay.
                    ErrorNotice(message: message, actionTitle: "health.retry", action: viewModel.reload)
                        .padding(.top, Spacing.row)
                }
                HealthAnswersLine(viewModel: viewModel, form: form)
                    .padding(.top, Spacing.lg)
                FooterNote(text: "health.private", icon: .lock)
                    .padding(.top, Spacing.md)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
        .refreshable { await viewModel.load() }
        .accessibilityIdentifier("healthAnswer.page")
    }
}
