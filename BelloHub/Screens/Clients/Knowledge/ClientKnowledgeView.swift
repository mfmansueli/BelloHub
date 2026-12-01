//
//  ClientKnowledgeView.swift
//  BelloHub
//

import SwiftUI

/// 4.4 ClientKnowledge, "What to remember" (the approved prototype's editor, owner 2026-11-30, IMG_7885). The private
/// "Important to know" note on top, then each list (allergies, sensitivities, preferences, recurring requests) as one
/// row of chips: her saved answers, the ones on this client chosen with a check, and the dashed "+ New option" chip at
/// the end, which asks for a word and keeps it in her Saved answers (the kit's `OptionChipsPicker`, D126). One way
/// to add: no separate text field or pushed list. A word on this client that is not among her saved answers still
/// shows, chosen, so tapping it removes it. Nothing is saved until Done.
///
/// Pushed on the Clients stack with its back button replaced by Cancel, which asks before throwing changes away.
struct ClientKnowledgeView: View {
    let onFinish: () -> Void

    @State private var viewModel: ClientKnowledgeViewModel
    @State private var confirmsDiscard = false
    /// Her saved words' rename and delete from a long press on a chip (D137, the kit's `savedOptionEditing`).
    @State private var savedWords: PersonalizationViewModel?
    @State private var renaming: SavedOption?
    @State private var deleting: SavedOption?
    /// The list whose saved words are pushed (D108).
    @Environment(OptionCatalogService.self) private var options: OptionCatalogService?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        clientID: UUID, vault: VaultService, registrar: any ClientRegistering, toasts: ToastService? = nil,
        onFinish: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: ClientKnowledgeViewModel(
            clientID: clientID, registrar: registrar, vault: vault, toasts: toasts
        ))
        self.onFinish = onFinish
    }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("clientRecord.remember.title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            // Why: a form that ends with Cancel or Save is a task of its own; the tab bar would cover its last rows.
            .toolbarVisibility(.hidden, for: .tabBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel, action: cancel)
                        .accessibilityIdentifier("clientKnowledge.cancelButton")
                        .keyboardShortcut(.cancelAction)
                        .discardChangesDialog(
                            isPresented: $confirmsDiscard, identifier: "clientKnowledge.discardButton",
                            onDiscard: { dismiss() }
                        )
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { viewModel.done() }
                        .disabled(viewModel.original == nil || viewModel.isSaving)
                        .accessibilityIdentifier("clientKnowledge.doneButton")
                        .keyboardShortcut(.defaultAction)
                }
            }
            .task { await viewModel.load() }
            .task {
                await options?.loadIfNeeded()
                if savedWords == nil, let options {
                    savedWords = PersonalizationViewModel(options: options, toasts: nil)
                }
            }
            .savedOptionEditing(
                savedWords, renaming: $renaming, deleting: $deleting,
                onRenamed: { option, name in
                    guard let section = Self.section(of: option) else { return }
                    viewModel.savedWordRenamed(from: option.name, to: name, in: section)
                },
                onDeleted: { option in
                    guard let section = Self.section(of: option) else { return }
                    viewModel.savedWordDeleted(option.name, in: section)
                }
            )
            .alert(Text("clientForm.error.title"), isPresented: saveErrorShown) {
                Button(role: .cancel) { viewModel.dismissError() } label: { Text("common.close") }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .onChange(of: viewModel.isFinished) { _, finished in
                if finished { onFinish() }
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.original != nil {
            lists
        } else if viewModel.isMissing {
            EmptyState(
                icon: .user, title: Text("clientProfile.missing.title"), message: Text("clientProfile.missing.message")
            )
            .accessibilityIdentifier("clientKnowledge.missing")
            .centeredOnScreen()
        } else if viewModel.errorMessage != nil {
            EmptyState(
                icon: .alert, title: Text("clientProfile.error.title"), message: Text(viewModel.errorMessage ?? ""),
                actions: [
                    .primary(
                        Text("clientProfile.error.retry"), id: "clientKnowledge.retryButton", action: viewModel.retry
                    )
                ]
            )
            .accessibilityIdentifier("clientKnowledge.error")
            .centeredOnScreen()
        } else {
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("clientKnowledge.loading")
        }
    }

    // MARK: - Lists

    private var lists: some View {
        @Bindable var model = viewModel
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                BelloNoteField(
                    title: Text("clientForm.note"), text: $model.note, prompt: "clientForm.note.prompt",
                    isSensitive: true, identifier: "clientKnowledge.noteField"
                )
                ForEach(KnowledgeSection.allCases) { section in
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        savedChips(for: section)
                        if section == .allergies {
                            Text("clientKnowledge.allergies.footer")
                                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                Text(footer)
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("clientKnowledge.lists")
    }

    /// Her saved words for this list as chips, the ones on this client chosen, then this client's words that are not
    /// saved (still chosen, so a tap removes them), ending in "+ New option". Her saved words are renamed or deleted in
    /// Saved answers, where every list keeps them.
    private func savedChips(for section: KnowledgeSection) -> some View {
        let saved = options?.names(in: section.optionContext) ?? []
        let entries = viewModel.entries(in: section)
        let shown = saved + entries.filter { !saved.contains($0) }
        return OptionChipsPicker(
            title: Text(section.title), options: shown, isSelected: { entries.contains($0) },
            identifier: { "clientKnowledge.chip.\(section.rawValue).\($0)" },
            onTap: { word in
                let chosen = Set(shown.filter { entries.contains($0) })
                let next = chosen.contains(word) ? chosen.subtracting([word]) : chosen.union([word])
                viewModel.choose(next, among: shown, in: section)
            },
            manage: OptionChipsPicker.Manage(
                canManage: { saved.contains($0) },
                onRename: { renaming = savedOption($0, in: section) },
                onDelete: { deleting = savedOption($0, in: section) }
            ),
            newOption: OptionChipsPicker.NewOption(
                sheetTitle: Text(section.title), existing: saved, canSave: options != nil,
                identifier: "clientKnowledge.newOption.\(section.rawValue)"
            ) { name, save in
                viewModel.add(name, to: section)
                if save, let options { viewModel.saveOption(name, to: section.optionContext, in: options) }
            }
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientKnowledge.pick.\(section.rawValue)")
    }

    // MARK: - Helpers

    private var saveErrorShown: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil && viewModel.original != nil },
            set: { if !$0 { viewModel.dismissError() } }
        )
    }

    private var footer: LocalizedStringResource {
        LocalizedStringResource(
            "clientKnowledge.footer",
            defaultValue: """
            Shown to you before each appointment, never to \(BidiIsolate.wrap(viewModel.firstName)).
            """
        ).localized(in: locale)
    }

    private func savedOption(_ name: String, in section: KnowledgeSection) -> SavedOption? {
        options?.options(in: section.optionContext).first { $0.name == name }
    }

    private static func section(of option: SavedOption) -> KnowledgeSection? {
        KnowledgeSection.allCases.first { $0.optionContext == option.context }
    }

    private func cancel() {
        if viewModel.isDirty { confirmsDiscard = true } else { dismiss() }
    }
}

#if DEBUG
#Preview {
    ClientsPreviewHost { world in
        NavigationStack {
            ClientKnowledgeView(
                clientID: world.seeded.ana, vault: world.vault, registrar: world.registration, onFinish: {}
            )
        }
    }
}
#endif
