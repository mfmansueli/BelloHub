//
//  FormPageContentView.swift
//  BelloHub
//

import SwiftUI

/// The form's name and what it is, Send, its answers (to see first), its links, Test and Edit. Duplicate and Archive
/// are in the menu. Without Pro everything reads: Send says when it comes back and Test stays open.
struct FormPageContentView: View {
    @State private var viewModel: FormPageViewModel
    @Environment(\.locale) private var locale

    init(viewModel: @autoclosure () -> FormPageViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                if let form = viewModel.form {
                    header(form)
                    if let message = viewModel.errorMessage {
                        ErrorNotice(message: message, actionTitle: "health.retry", action: viewModel.reload)
                    }
                    FormAnswersList(viewModel: viewModel.answers, limit: 3) { viewModel.host.route = $0 }
                    rows(form)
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
        .background(Palette.bg)
        .navigationTitle(Text("forms.page.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
        .task(id: viewModel.answers.revision) { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .formsHost(viewModel.host)
    }

    // MARK: - Header

    private func header(_ form: CustomForm) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(verbatim: form.title)
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(verbatim: FormsWording.pageSummary(form, locale: locale))
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("formPage.header")
            if form.isArchived { archivedNotice } else { send(form) }
        }
    }

    private func send(_ form: CustomForm) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Button { viewModel.host.send(form) } label: {
                Label { Text("forms.page.send") } icon: { Image(icon: .send) }
            }
            .buttonStyle(.belloPrimary)
            .disabled(viewModel.access.hasEnded(ownsForms: true))
            .accessibilityIdentifier("formPage.send")
            if viewModel.access.hasEnded(ownsForms: true) {
                Text("forms.page.sendLocked")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("formPage.sendLocked")
                Button { viewModel.host.proReason = .send } label: { Text("formsPro.seePlans") }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier("formPage.seePlans")
            }
        }
    }

    private var archivedNotice: some View {
        FormNotice(
            style: .info, title: "forms.archived.notice", actionTitle: "forms.action.restore",
            actionIdentifier: "formPage.restore"
        ) { viewModel.setArchived(false) }
        .accessibilityIdentifier("formPage.archived")
    }

    // MARK: - Rows

    private func rows(_ form: CustomForm) -> some View {
        ListCard {
            row(icon: .link, title: "forms.page.links", detail: Text(verbatim: linksText), id: "formPage.links") {
                viewModel.host.route = .links(formID: form.formID)
            }
            row(
                icon: .play, title: "forms.action.test",
                detail: Text(viewModel.access.hasEnded(ownsForms: true) ? "forms.page.test.open" : "forms.page.test.hint"),
                id: "formPage.test"
            ) { viewModel.host.test(form) }
            if !viewModel.access.hasEnded(ownsForms: true), !form.isArchived {
                row(
                    icon: .pencil, title: "forms.action.edit",
                    detail: Text(viewModel.hasDraft ? "forms.page.edit.draft" : "forms.page.edit.hint"),
                    id: "formPage.edit"
                ) { viewModel.host.edit(form) }
            }
        }
    }

    private func row(
        icon: Icon, title: LocalizedStringKey, detail: Text, id: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            SettingsRow(icon: icon, tint: .neutral, title: Text(title), subtitle: detail, showsChevron: true)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }

    private var linksText: String {
        let waiting = viewModel.waitingLinks
        if waiting > 0 {
            return LocalizedStringResource("forms.page.links.waiting", defaultValue: "\(waiting) waiting for an answer")
                .resolved(in: locale)
        }
        return words(viewModel.linkCount > 0 ? "forms.page.links.noneWaiting" : "forms.page.links.none")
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
                    } else {
                        FormActionItems(actions: actions)
                    }
                } label: {
                    Image(icon: .more)
                }
                .accessibilityLabel(Text("forms.page.menu"))
                .accessibilityIdentifier("formPage.menu")
                .formArchiveDialog(
                    $viewModel.archiving, openLinks: { viewModel.openLinks(of: $0) },
                    onConfirm: { _ in viewModel.setArchived(true) }
                )
            }
        }
    }

    private func words(_ key: LocalizedStringResource) -> String {
        key.resolved(in: locale)
    }
}
