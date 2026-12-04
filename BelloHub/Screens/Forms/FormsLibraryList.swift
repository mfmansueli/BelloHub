//
//  FormsLibraryList.swift
//  BelloHub
//

import SwiftUI

/// "Your forms" (D163, F2): the health form first, then hers, then what she left half-done with Continue, and what she
/// archived as the last row. A search that finds none says so. Holding a form or a draft gives its menu.
struct FormsLibraryList: View {
    @Bindable var viewModel: FormsLibraryViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(title: "forms.section.yours") {
            ListCard {
                if viewModel.query.isEmpty {
                    FormsHealthRow(version: viewModel.healthVersion) { viewModel.host.route = .health }
                }
                if viewModel.hasNoMatch { noMatch }
                ForEach(viewModel.shownForms) { form in
                    Button { viewModel.open(form) } label: {
                        FormLibraryRow(
                            form: form, responses: viewModel.responses(for: form),
                            toSee: viewModel.newResponses(for: form), isReadOnly: viewModel.isReadOnly
                        )
                    }
                    .buttonStyle(.belloRow)
                    .contextMenu { FormActionItems(actions: viewModel.actions(for: form)) }
                    .accessibilityActions {
                        if let delete = viewModel.actions(for: form).delete { FormDeleteItem(action: delete) }
                    }
                    .confirmationRow(form.id)
                    .accessibilityIdentifier("forms.form.\(form.formID.uuidString)")
                }
                ForEach(viewModel.shownDrafts) { draftRow($0) }
                if viewModel.query.isEmpty, viewModel.archivedCount > 0 {
                    FormsArchivedRow(count: viewModel.archivedCount) { viewModel.host.route = .archived }
                }
            }
            .environment(\.isOnMist, false)
            .formDeleteDialog(
                $viewModel.deleting, anchor: .row { (request: RemovalRequest<CustomForm>) in request.item.id },
                onConfirm: viewModel.delete
            )
            .removalDialog(
                $viewModel.discarding, anchor: .row { (request: RemovalRequest<CustomFormDraft>) in request.item.id },
                title: { _, _ in Text("forms.draft.discardTitle") },
                message: { _, _ in Text("forms.draft.discardMessage") },
                identifier: "forms.draft.discard.confirm",
                onConfirm: { draft, _ in viewModel.discard(draft) }
            )
        }
    }

    private func draftRow(_ draft: CustomFormDraft) -> some View {
        Button { viewModel.host.resume(draft) } label: { FormDraftRow(draft: draft) }
            .buttonStyle(.belloRow)
            .contextMenu { draftItems(draft) }
            .accessibilityActions {
                Button("forms.draft.discard") { viewModel.discarding = .delete(draft) }
            }
            .confirmationRow(draft.id)
            .accessibilityIdentifier("forms.draft.\(draft.id.uuidString)")
    }

    @ViewBuilder
    private func draftItems(_ draft: CustomFormDraft) -> some View {
        Button { viewModel.host.resume(draft) } label: {
            Label { Text("forms.draft.continue") } icon: { Image(icon: .pencil) }
        }
        .accessibilityIdentifier("forms.draft.continue")
        Button(role: .destructive) { viewModel.discarding = .delete(draft) } label: {
            Label { Text("forms.draft.discard") } icon: { Image(icon: .trash) }
        }
        .accessibilityIdentifier("forms.draft.discard")
    }

    private var noMatch: some View {
        Text("clients.noMatches.search")
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("forms.noMatch")
    }
}
