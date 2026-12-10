//
//  FormPageContentView.swift
//  BelloHub
//

import SwiftUI

/// The detail of one form or consent (F6, D219): its name and what it is, Send as the main action, its usage, then
/// Edit and "See it as your client does", and one line of its answers and links (D163, F3). Duplicate, Archive and
/// (never sent) Delete are in the ··· menu (A25). Without Pro everything reads: Send says when it comes back and the
/// client's view stays open. "Fill in here" sits beside Send: client mode on her iPhone (P4).
struct FormPageContentView: View {
    @State private var viewModel: FormPageViewModel
    /// The service she tapped under "Suggested in services": its editor opens (`serviceChoiceActions`).
    @State private var serviceRequest: CatalogChoiceRequest?
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss

    init(viewModel: @autoclosure () -> FormPageViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.section) {
                if let form = viewModel.form {
                    header(form)
                    if let message = viewModel.errorMessage {
                        ErrorNotice(message: message, actionTitle: "health.retry", action: viewModel.reload)
                    }
                    if let usage = viewModel.usage { FormUsageSection(usage: usage, isConsent: form.kind == .consent) }
                    moreRows(form)
                    if form.kind == .consent, !viewModel.suggestingServices.isEmpty { suggestedServices }
                    FormPageLine(answers: viewModel.answers, links: viewModel.linkList) { row in
                        viewModel.host.route = .review(clientID: row.clientID, responseID: row.id)
                    } openLink: { link in
                        viewModel.host.open(link, formID: viewModel.formID)
                    }
                } else if viewModel.isDeleted {
                    EmptyView()
                } else if viewModel.hasLoaded || viewModel.errorMessage != nil {
                    ErrorNotice(
                        message: viewModel.errorMessage ?? words("forms.page.gone"), actionTitle: "health.retry",
                        action: viewModel.reload
                    )
                } else {
                    Skeleton(height: 120, cornerRadius: Radius.card)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formPage.scroll")
        .onClientMist(nil)
        .navigationTitle(Text("forms.page.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
        .task(id: viewModel.answers.revision) { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .onChange(of: viewModel.isDeleted) { _, isDeleted in if isDeleted { dismiss() } }
        .formsHost(viewModel.host)
        .serviceChoiceActions($serviceRequest, idPrefix: "formPage.services") {
            Task { await viewModel.loadServices() }
        }
    }

    // MARK: - Header

    private func header(_ form: CustomForm) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                WordFitTitle(text: form.title)
                Text(verbatim: FormsWording.pageSummary(form, locale: locale))
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("formPage.header")
            if form.isArchived {
                archivedNotice
            } else {
                FormDetailActions(
                    sendTitle: form.kind == .consent ? "consentSend.short" : "forms.page.sendShort",
                    sendHint: form.kind == .consent ? "consentSend.row.send" : "forms.page.send",
                    isLocked: viewModel.isLocked, identifier: "formPage",
                    onSend: { viewModel.host.send(form) }, onFillHere: { viewModel.host.fillHere(form) }
                )
            }
            if viewModel.isLocked, !form.isArchived {
                Text("forms.page.sendLocked")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("formPage.sendLocked")
            }
            if viewModel.hasDraft, !form.isArchived, !viewModel.isLocked {
                StatusLine(text: Text("forms.page.edit.draft"), icon: .pencil)
                    .accessibilityIdentifier("formPage.draft")
            }
        }
    }

    /// Edit and "See it as your client does" (F6). Archived or without Pro, Edit is not offered; a consent has no
    /// questions to try, its editor shows its words (D188 G).
    @ViewBuilder
    private func moreRows(_ form: CustomForm) -> some View {
        let edits = !form.isArchived && !viewModel.isLocked
        if edits || form.kind == .questions || form.kind == .consent {
            ListCard {
                if edits {
                    Button { viewModel.host.edit(form) } label: {
                        SettingsRow(
                            icon: .pencil, area: .forms, title: Text("forms.action.edit"), showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityHint(Text("forms.page.edit.hint"))
                    .accessibilityIdentifier("formPage.edit")
                }
                if form.kind == .consent {
                    Button { viewModel.host.showVersions(form) } label: {
                        SettingsRow(
                            icon: .history, area: .forms, title: Text("consentVersions.title"), showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityHint(Text("consentVersions.hint"))
                    .accessibilityIdentifier("formPage.versions")
                }
                if form.kind == .questions {
                    Button { viewModel.host.test(form) } label: {
                        SettingsRow(
                            icon: .play, area: .forms, title: Text("forms.detail.seeAsClient"), showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityHint(Text(viewModel.isLocked ? "forms.page.test.open" : "forms.page.test.hint"))
                    .accessibilityIdentifier("formPage.test")
                }
            }
            .environment(\.isOnMist, false)
        }
    }

    /// F6 "Suggested in services" (D251): each service whose "Suggested" consent is this one opens its editor, where
    /// she changes the suggestion.
    private var suggestedServices: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "formPage.suggestedIn")
            ListCard {
                ForEach(viewModel.suggestingServices) { service in
                    Button { serviceRequest = .edit(service.id) } label: {
                        SettingsRow(
                            icon: .scissors, area: .rest, title: Text(verbatim: service.name),
                            subtitle: service.isActive ? nil : Text("formPage.suggestedIn.off"), showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityHint(Text("formPage.suggestedIn.hint"))
                    .accessibilityIdentifier("formPage.suggestedIn.\(service.id.uuidString)")
                }
            }
            .environment(\.isOnMist, false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formPage.suggestedIn")
    }

    private var archivedNotice: some View {
        FormNotice(
            style: .info, title: "forms.archived.notice", icon: .archive, actionTitle: "forms.action.restore",
            actionIdentifier: "formPage.restore"
        ) { viewModel.setArchived(false) }
        .accessibilityIdentifier("formPage.archived")
    }

    // MARK: - Bar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if let form = viewModel.form, let actions = viewModel.actions {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    if form.isArchived {
                        Button { viewModel.setArchived(false) } label: {
                            Label { Text("forms.action.restore") } icon: { Image(icon: .restore) }
                        }
                        .accessibilityIdentifier("forms.action.restore")
                        if let delete = actions.delete { FormDeleteItem(action: delete) }
                    } else {
                        FormActionItems(actions: actions)
                    }
                } label: {
                    Image(icon: .ellipsis)
                }
                .accessibilityLabel(Text("forms.page.menu"))
                .accessibilityIdentifier("formPage.menu")
                .formDeleteDialog($viewModel.deleting, onConfirm: viewModel.delete)
            }
        }
    }

    private func words(_ key: LocalizedStringResource) -> String {
        key.resolved(in: locale)
    }
}
