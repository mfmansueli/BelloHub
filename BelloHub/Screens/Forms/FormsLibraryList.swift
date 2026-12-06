//
//  FormsLibraryList.swift
//  BelloHub
//

import SwiftUI

/// "Your forms" (D163, F2): the health form first, then hers, each with its own Send (D188, A2), then what she left
/// half-done with Continue, and what she archived as the last row. A search that finds none says so. Holding a form or
/// a draft gives its menu.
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
                    HStack(spacing: 0) {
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
                        sendButton(form)
                    }
                    .confirmationRow(form.id)
                }
                ForEach(viewModel.shownDrafts) { draftRow($0) }
                if viewModel.query.isEmpty, viewModel.archivedCount > 0 {
                    FormsArchivedRow(count: viewModel.archivedCount) { viewModel.host.route = .archived }
                }
                if viewModel.query.isEmpty { newConsentRow }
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

    /// Send on the row itself (D188, A2): the send sheet with this form chosen, asking who it is for. Without Pro it
    /// opens the Pro sheet. On a consent it is "Ask for a signature" (G): the same sheet, for consents.
    private func sendButton(_ form: CustomForm) -> some View {
        Button { viewModel.host.send(form) } label: {
            Image(icon: .send)
                .iconFont(17, weight: .semibold)
                .foregroundStyle(IconTile.Area.forms.icon)
                .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.trailing, Spacing.sm)
        .accessibilityLabel(Text(form.kind == .consent ? "consentSend.row.send" : "forms.row.send"))
        .accessibilityIdentifier("forms.send.\(form.formID.uuidString)")
    }

    /// A consent signed by link from her own words (D188 G). The import (F5) brings one from her paper too.
    private var newConsentRow: some View {
        Button { viewModel.host.createConsent() } label: {
            SettingsRow(
                icon: .signature, area: .forms, title: Text("consentEditor.new"),
                subtitle: Text("consentEditor.new.hint"), showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("forms.newConsent")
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
