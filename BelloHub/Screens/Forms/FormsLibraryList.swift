//
//  FormsLibraryList.swift
//  BelloHub
//

import SwiftUI

/// Her forms, then what she left half-done. Holding a form gives its menu; a draft asks Continue or Discard.
struct FormsLibraryList: View {
    @Bindable var viewModel: FormsLibraryViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(title: "forms.section.yours") {
            ListCard {
                ForEach(viewModel.yours) { form in
                    Button { viewModel.open(form) } label: {
                        FormLibraryRow(
                            form: form, responses: viewModel.responses(for: form),
                            toSee: viewModel.newResponses(for: form)
                        )
                    }
                    .buttonStyle(.plain)
                    .contextMenu { FormActionItems(actions: viewModel.actions(for: form)) }
                    .confirmationRow(form.id)
                    .accessibilityIdentifier("forms.form.\(form.formID.uuidString)")
                }
                ForEach(viewModel.drafts) { draft in
                    Menu {
                        Button { viewModel.host.resume(draft) } label: {
                            Label { Text("forms.draft.continue") } icon: { Image(icon: .pencil) }
                        }
                        .accessibilityIdentifier("forms.draft.continue")
                        Button(role: .destructive) { viewModel.discarding = .delete(draft) } label: {
                            Label { Text("forms.draft.discard") } icon: { Image(icon: .trash) }
                        }
                        .accessibilityIdentifier("forms.draft.discard")
                    } label: {
                        FormDraftRow(draft: draft)
                    }
                    .buttonStyle(.plain)
                    .confirmationRow(draft.id)
                    .accessibilityIdentifier("forms.draft.\(draft.id.uuidString)")
                }
            }
            .formArchiveDialog(
                $viewModel.archiving, anchor: .row, openLinks: viewModel.openLinks, onConfirm: viewModel.archive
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
}
