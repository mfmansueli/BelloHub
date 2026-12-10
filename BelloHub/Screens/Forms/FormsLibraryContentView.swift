//
//  FormsLibraryContentView.swift
//  BelloHub
//

import SwiftUI

/// Mais › Forms and consents (F1, D218), on the mist, under an inline title (the large one would wrap: German is the
/// longest): "New form" and "New consent" side by side with the paper door under them, the answers that wait for her,
/// then the sections (`FormsLibraryList`). The search is the bar's button (F1s). The first time, the empty state
/// (F1e) says what a form and a consent are and the health form stands ready to send.
struct FormsLibraryContentView: View {
    @State private var viewModel: FormsLibraryViewModel
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?
    /// "See all": Clients on To see; nil where it cannot be opened.
    private let onSeeAll: (() -> Void)?

    init(viewModel: @autoclosure () -> FormsLibraryViewModel, onSeeAll: (() -> Void)? = nil) {
        _viewModel = State(initialValue: viewModel())
        self.onSeeAll = onSeeAll
    }

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.section) {
                // No intro line over the list: the empty state says once how forms work, as the canvas has it (FO-02).
                notices
                if viewModel.isLoading {
                    toSee
                    Skeleton(height: 160, cornerRadius: Radius.card)
                } else {
                    if viewModel.isEmpty {
                        newCard
                    } else if viewModel.hasLoaded, viewModel.query.isEmpty {
                        createButtons
                    }
                    toSee
                    // Her forms could not be read: the health form still opens.
                    FormsLibraryList(viewModel: viewModel)
                    if viewModel.isEmpty {
                        StatusLine(text: Text("forms.footer.send"), icon: .info)
                    }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("forms.scroll")
        .onClientMist(nil)
        .navigationTitle(Text("more.row.forms"))
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .onChange(of: viewModel.revision) { Task { await viewModel.loadWaiting() } }
        .refreshable { await viewModel.load() }
        .belloSearch(text: $viewModel.query, isOn: viewModel.showsSearch)
        .formsHost(viewModel.host)
    }

    // MARK: - Notices

    @ViewBuilder
    private var notices: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message, actionTitle: "health.retry", action: viewModel.reload)
        }
        if viewModel.planEnded {
            FormNotice(
                style: .info, title: "forms.ended.title", message: "forms.ended.message", icon: .lock,
                actionTitle: "formsPro.seePlans", actionIdentifier: "forms.ended.seePlans"
            ) { viewModel.host.proReason = .create }
            .accessibilityIdentifier("forms.ended")
        }
        if viewModel.countsFailed {
            FormNotice(
                style: .warning, title: "forms.counts.failed.title", message: "forms.counts.failed.message",
                actionTitle: "formSend.tryAgain", actionIdentifier: "forms.counts.retry", action: viewModel.recount
            )
            .accessibilityIdentifier("forms.counts.failed")
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var toSee: some View {
        if !viewModel.waiting.isEmpty {
            FormsToSeeSection(rows: viewModel.waiting, formatters: formatters, onSeeAll: onSeeAll) { row in
                viewModel.host.route = .review(clientID: row.clientID, responseID: row.id)
            }
        }
    }

    /// "New form" and "New consent" (F1), with the paper door under them.
    private var createButtons: some View {
        FormsCreateButtons(
            needsPro: !viewModel.access.canCreate, showsIntelligence: showsIntelligence,
            onForm: viewModel.createForm, onConsent: viewModel.createConsent, canScan: canScan,
            onPaper: viewModel.host.importOwnForm
        )
    }

    /// The empty state (F1e): what a form and a consent are, each with its own way in.
    private var newCard: some View {
        FormsNewCard(
            needsPro: !viewModel.access.canCreate, showsIntelligence: showsIntelligence,
            onForm: viewModel.createForm, onConsent: viewModel.createConsent, canScan: canScan,
            onPaper: viewModel.host.importOwnForm
        )
    }

    private var canScan: Bool { FormImportSourcePicker.canScan() }

    private var showsIntelligence: Bool {
        AppleIntelligenceFormDraftModel.make().availability(for: locale).showsIntelligence
    }

    private var formatters: Formatters { .forms(profile: profile, locale: locale) }
}
