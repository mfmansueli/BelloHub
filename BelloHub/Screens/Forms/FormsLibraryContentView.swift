//
//  FormsLibraryContentView.swift
//  BelloHub
//

import SwiftUI

/// Mais › Formulários (D163, F2), on the mist: who answered and waits for her, then "Your forms" (the health form,
/// hers, the ones half-done and the archive) and the templates of her profession. New ones start from the + or a
/// template.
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
                toSee
                if viewModel.isLoading {
                    Skeleton(height: 160, cornerRadius: Radius.card)
                } else if viewModel.isEmpty {
                    emptyState
                    templates(title: "forms.section.startTemplates")
                    healthForm
                } else if viewModel.hasLoaded {
                    FormsLibraryList(viewModel: viewModel)
                    if viewModel.query.isEmpty { templates(title: "forms.section.templates") }
                } else {
                    // Her forms could not be read: the health form still opens.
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
        .toolbar { toolbar }
        .task { await viewModel.load() }
        .onChange(of: viewModel.revision) { Task { await viewModel.loadWaiting() } }
        .refreshable { await viewModel.load() }
        .belloSearch(text: $viewModel.query, isOn: viewModel.showsSearch)
        .formsHost(viewModel.host)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            if viewModel.access.canCreate {
                Menu {
                    Button { viewModel.host.create() } label: {
                        Label { Text("formsNew.blank") } icon: { Image(icon: .plus) }
                    }
                    .accessibilityIdentifier("formsNew.blank")
                    if !viewModel.templates.isEmpty {
                        FormTemplateMenuItems(templates: viewModel.templates) { viewModel.host.create($0) }
                    }
                } label: {
                    Image(icon: .plus)
                }
                .accessibilityLabel(Text("forms.create"))
                .accessibilityIdentifier("forms.createButton")
            } else {
                Button { viewModel.host.create() } label: { Image(icon: .plus) }
                    .accessibilityLabel(Text("forms.create"))
                    .accessibilityHint(Text("forms.pro.badge"))
                    .accessibilityIdentifier("forms.createButton")
            }
        }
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

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: Spacing.section) {
            EmptyState(
                icon: .document, title: "forms.empty.title", message: "forms.empty.message"
            )
            Button { viewModel.host.create() } label: {
                HStack(spacing: Spacing.sm) {
                    Text("forms.create")
                    if !viewModel.access.canCreate { LabelBadge(text: Text("forms.pro.badge"), isQuiet: true) }
                }
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("forms.empty.create")
        }
    }

    @ViewBuilder
    private func templates(title: LocalizedStringKey) -> some View {
        let templates = viewModel.templates
        if !templates.isEmpty {
            FormTemplateStrip(title: title, templates: templates, needsPro: !viewModel.access.canCreate) {
                viewModel.host.create($0)
            }
        }
    }

    /// With no form of hers, the health form stands alone under its own name.
    private var healthForm: some View {
        SettingsSection(title: "forms.section.health") {
            ListCard {
                FormsHealthRow(version: viewModel.healthVersion) { viewModel.host.route = .health }
                if viewModel.archivedCount > 0 {
                    FormsArchivedRow(count: viewModel.archivedCount) { viewModel.host.route = .archived }
                }
            }
            .environment(\.isOnMist, false)
        }
    }

    private var formatters: Formatters { .forms(profile: profile, locale: locale) }
}
