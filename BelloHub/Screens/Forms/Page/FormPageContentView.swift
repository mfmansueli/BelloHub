//
//  FormPageContentView.swift
//  BelloHub
//

import SwiftUI

/// The form's name and what it is, Send, its answers (to see first), its links, Test and Edit. Duplicate, Archive and
/// (never sent) Delete are in the menu. Without Pro everything reads: Send says when it comes back and Test stays open.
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
                    FormAnswersList(viewModel: viewModel.answers, limit: 3) { viewModel.host.route = $0 }
                    rows(form)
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
        .background(Palette.bg)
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
            if form.isArchived { archivedNotice } else { send(form) }
        }
    }

    private func send(_ form: CustomForm) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if viewModel.isLocked {
                Button { viewModel.host.proReason = .send } label: {
                    Label { Text("forms.page.send") } icon: { Image(icon: .lock) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("formPage.send")
                Text("forms.page.sendLocked")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("formPage.sendLocked")
            } else {
                Button { viewModel.host.send(form) } label: { Text("forms.page.send") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("formPage.send")
            }
        }
    }

    private var archivedNotice: some View {
        FormNotice(
            style: .info, title: "forms.archived.notice", icon: .archive, actionTitle: "forms.action.restore",
            actionIdentifier: "formPage.restore"
        ) { viewModel.setArchived(false) }
        .accessibilityIdentifier("formPage.archived")
    }

    // MARK: - Rows

    /// Links in one card and Test with Edit in another; with nothing to edit (her plan ended, or archived) all in one.
    private func rows(_ form: CustomForm) -> some View {
        VStack(spacing: Spacing.md) {
            if viewModel.isLocked || form.isArchived {
                ListCard {
                    linksRow
                    testRow(form)
                }
            } else {
                ListCard { linksRow }
                ListCard {
                    testRow(form)
                    editRow(form)
                }
            }
        }
    }

    private var linksRow: some View {
        Button { viewModel.host.route = .links(formID: viewModel.formID) } label: {
            row(.clock, tint: .peach, title: "forms.page.links", detail: linksText.map { Text(verbatim: $0) })
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("formPage.links")
    }

    private func testRow(_ form: CustomForm) -> some View {
        Button { viewModel.host.test(form) } label: {
            row(
                .play, tint: .sage, title: "forms.action.test",
                detail: Text(viewModel.isLocked ? "forms.page.test.open" : "forms.page.test.hint")
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("formPage.test")
    }

    private func editRow(_ form: CustomForm) -> some View {
        Button { viewModel.host.edit(form) } label: {
            row(
                .pencil, tint: .peach, title: "forms.action.edit",
                detail: Text(viewModel.hasDraft ? "forms.page.edit.draft" : "forms.page.edit.hint")
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("formPage.edit")
    }

    private func row(_ icon: Icon, tint: IconTile.Tint, title: LocalizedStringKey, detail: Text?) -> some View {
        SettingsRow(icon: icon, tint: tint, title: Text(title), subtitle: detail, showsChevron: true)
    }

    /// Nothing while the links are not known.
    private var linksText: String? {
        guard let waiting = viewModel.waitingLinks, let count = viewModel.linkCount else { return nil }
        if waiting > 0 {
            return LocalizedStringResource("forms.page.links.waiting", defaultValue: "\(waiting) waiting for an answer")
                .resolved(in: locale)
        }
        return words(count > 0 ? "forms.page.links.noneWaiting" : "forms.page.links.none")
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
                .formArchiveDialog(
                    $viewModel.archiving, openLinks: { viewModel.openLinks(of: $0) },
                    onConfirm: { _ in viewModel.setArchived(true) }
                )
                .formDeleteDialog($viewModel.deleting, onConfirm: viewModel.delete)
            }
        }
    }

    private func words(_ key: LocalizedStringResource) -> String {
        key.resolved(in: locale)
    }
}
