//
//  FormsLibraryContentView.swift
//  BelloHub
//

import SwiftUI

/// Mais › Formulários (D163, F2; D188, A), on the mist: "New form" on top with its three doors (Blank, From a template,
/// her own form), who answered and waits for her, then "Your forms" (the health form, hers with a Send on each row,
/// the ones half-done and the archive) and the templates of her profession, each showing its first questions. The first
/// time, the same card is the invitation and the health form stands ready to send.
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
                } else if viewModel.isEmpty {
                    newCard(isFirst: true)
                    toSee
                    healthForm
                    templates(title: "forms.section.startTemplates")
                } else if viewModel.hasLoaded {
                    if viewModel.query.isEmpty { newCard(isFirst: false) }
                    toSee
                    FormsLibraryList(viewModel: viewModel)
                    if viewModel.query.isEmpty { templates(title: "forms.section.templates") }
                } else {
                    // Her forms could not be read: the health form still opens.
                    toSee
                    healthForm
                }
                if viewModel.isEmpty, !viewModel.isLoading {
                    StatusLine(text: Text("forms.footer.send"), icon: .info)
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

    /// "New form" (D188, A1): Blank opens the builder, From a template the templates to look at first, her own form
    /// the import's door. The first time it is the invitation.
    private func newCard(isFirst: Bool) -> some View {
        FormsNewCard(
            isFirst: isFirst, needsPro: !viewModel.access.canCreate,
            onBlank: { viewModel.host.create() },
            onTemplate: { viewModel.host.preview(viewModel.templates) },
            onOwnForm: viewModel.host.importOwnForm,
            showsIntelligence: AppleIntelligenceFormDraftModel.make().availability(for: locale).showsIntelligence
        )
    }

    @ViewBuilder
    private func templates(title: LocalizedStringKey) -> some View {
        let templates = viewModel.templates
        if !templates.isEmpty {
            FormTemplateStrip(title: title, templates: templates, needsPro: !viewModel.access.canCreate) {
                viewModel.host.preview(templates, start: $0)
            }
        }
    }

    /// With no form of hers, the health form stands alone under its own name, with New consent under it.
    private var healthForm: some View {
        SettingsSection(title: "forms.section.health") {
            ListCard {
                FormsHealthRow(version: viewModel.healthVersion) { viewModel.host.route = .healthDetail }
                if viewModel.archivedCount > 0 {
                    FormsArchivedRow(count: viewModel.archivedCount) { viewModel.host.route = .archived }
                }
                FormsNewConsentRow(action: viewModel.host.createConsent)
            }
            .environment(\.isOnMist, false)
        }
    }

    private var formatters: Formatters { .forms(profile: profile, locale: locale) }
}
