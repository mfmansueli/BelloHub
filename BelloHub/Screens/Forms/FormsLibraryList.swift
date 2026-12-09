//
//  FormsLibraryList.swift
//  BelloHub
//

import SwiftUI

/// The sections of Forms and consents (F1, D218): the health form, her forms, her consents, what she left half-done
/// with Continue, and the archive as the last row (collapsed: one row that opens it). Each form opens its detail
/// (F6), where Send is; holding a form or a draft gives its menu. A search (F1s) keeps only what matches, in its
/// section, and says so when nothing does (`FormsLibrarySections`).
struct FormsLibraryList: View {
    @Bindable var viewModel: FormsLibraryViewModel

    var body: some View {
        let sections = viewModel.sections
        VStack(alignment: .leading, spacing: Spacing.section) {
            if sections.hasNoMatch { noMatch }
            if sections.showsFixedRows { health }
            if !sections.forms.isEmpty {
                SettingsSection(title: "forms.section.forms", subtitle: "forms.section.forms.note") {
                    formCard(sections.forms)
                }
            }
            if !sections.consents.isEmpty {
                SettingsSection(title: "forms.section.consents", subtitle: "forms.section.consents.note") {
                    formCard(sections.consents)
                }
            }
            if !sections.drafts.isEmpty {
                SettingsSection(title: "forms.section.drafts") {
                    ListCard { ForEach(sections.drafts) { draftRow($0) } }
                        .environment(\.isOnMist, false)
                }
            }
            if sections.showsFixedRows, viewModel.archivedCount > 0 {
                ListCard {
                    FormsArchivedRow(count: viewModel.archivedCount) { viewModel.host.route = .archived }
                }
                .environment(\.isOnMist, false)
            }
        }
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

    // MARK: - Sections

    /// The health form (A19-detalhe): fixed and free, every new client can get it.
    private var health: some View {
        SettingsSection(title: "forms.section.health", subtitle: "forms.section.health.note") {
            ListCard {
                FormsHealthRow(version: viewModel.healthVersion) { viewModel.host.route = .healthDetail }
            }
            .environment(\.isOnMist, false)
        }
    }

    private func formCard(_ forms: [CustomForm]) -> some View {
        ListCard {
            ForEach(forms) { form in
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
                .accessibilityIdentifier("forms.form.\(form.formID.uuidString)")
                .confirmationRow(form.id)
            }
        }
        .environment(\.isOnMist, false)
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
            .accessibilityIdentifier("forms.noMatch")
    }
}
