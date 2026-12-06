//
//  FormPageContentView.swift
//  BelloHub
//

import SwiftUI

/// The form's name and what it is, Send, Test and Edit as round actions, and one line of its answers and links (D163,
/// F3). Duplicate, Archive and (never sent) Delete are in the menu. Without Pro everything reads: Send says when it
/// comes back and Test stays open.
struct FormPageContentView: View {
    @State private var viewModel: FormPageViewModel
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
            if form.isArchived { archivedNotice }
            RoundActionRow(actions: roundActions(form))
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

    /// Send, Test, Edit: the next step first. Archived, only Test; without Pro, Send has its lock and Edit is not
    /// offered.
    private func roundActions(_ form: CustomForm) -> [RoundAction] {
        var actions: [RoundAction] = []
        if !form.isArchived {
            actions.append(RoundAction(
                id: "formPage.send", icon: viewModel.isLocked ? .lock : .send,
                title: Text(form.kind == .consent ? "consentSend.short" : "forms.page.sendShort"),
                isMain: !viewModel.isLocked,
                hint: Text(form.kind == .consent ? "consentSend.row.send" : "forms.page.send")
            ) { viewModel.host.send(form) })
        }
        // A consent has no questions to try: its editor shows its words (D188 G).
        if form.kind == .questions {
            actions.append(RoundAction(
                id: "formPage.test", icon: .play, title: Text("forms.action.test"),
                hint: Text(viewModel.isLocked ? "forms.page.test.open" : "forms.page.test.hint")
            ) { viewModel.host.test(form) })
        }
        if !form.isArchived, !viewModel.isLocked {
            actions.append(RoundAction(
                id: "formPage.edit", icon: .pencil, title: Text("forms.action.edit"),
                hint: Text(viewModel.hasDraft ? "forms.page.edit.draft" : "forms.page.edit.hint")
            ) { viewModel.host.edit(form) })
        }
        return actions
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
