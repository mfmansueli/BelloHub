//
//  ClientKnowledgeView.swift
//  BelloHub
//

import SwiftUI

/// 4.4 ClientKnowledge. What she wants to remember about a client, in her own words: the private "important to know"
/// note and four lists (allergies, sensitivities, preferences, recurring requests). A native `List` held in edit mode,
/// so removing and reordering entries are the system's own controls, always on screen and spoken by VoiceOver. Each
/// entry is its own text field, so a typo is fixed in place (CLI-17); an entry emptied is dropped on Done. Under each
/// list, "From your list" pushes her saved words to tick, "New …" first (D108, `KnowledgeChoiceList`).
/// Nothing is saved until Done.
///
/// Pushed on the Clients stack with its back button replaced by Cancel, which asks before throwing changes away.
struct ClientKnowledgeView: View {
    let onFinish: () -> Void

    @State private var viewModel: ClientKnowledgeViewModel
    @State private var confirmsDiscard = false
    /// The list whose saved words are pushed (D108).
    @State private var choosing: KnowledgeSection?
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
            .navigationTitle(Text("clientKnowledge.title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            // Why: a form that ends with Cancel or Save is a task of its own; the tab bar would cover its last rows.
            .toolbarVisibility(.hidden, for: .tabBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel, action: cancel)
                        .accessibilityIdentifier("clientKnowledge.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { viewModel.done() }
                        .disabled(viewModel.original == nil || viewModel.isSaving)
                        .accessibilityIdentifier("clientKnowledge.doneButton")
                        .keyboardShortcut(.defaultAction)
                }
            }
            .task { await viewModel.load() }
            .task { await options?.loadIfNeeded() }
            .navigationDestination(item: $choosing) { section in
                // The lists above are held in edit mode; the pushed list is a plain list of rows to tick.
                choiceList(for: section).environment(\.editMode, .constant(.inactive))
            }
            .confirmationDialog(
                Text("clientForm.discard.title"), isPresented: $confirmsDiscard, titleVisibility: .visible
            ) {
                Button(role: .destructive) { dismiss() } label: { Text("clientForm.discard.confirm") }
                    .accessibilityIdentifier("clientKnowledge.discardButton")
                Button(role: .cancel) {} label: { Text("clientForm.discard.keep") }
            }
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
            .frame(maxHeight: .infinity)
            .accessibilityIdentifier("clientKnowledge.missing")
        } else if viewModel.errorMessage != nil {
            EmptyState(
                icon: .alert, title: Text("clientProfile.error.title"), message: Text(viewModel.errorMessage ?? ""),
                actionTitle: "clientProfile.error.retry", action: viewModel.retry
            )
            .frame(maxHeight: .infinity)
            .accessibilityIdentifier("clientKnowledge.error")
        } else {
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("clientKnowledge.loading")
        }
    }

    // MARK: - Lists

    private var lists: some View {
        @Bindable var model = viewModel
        return List {
            Section {
                Text(intro)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .listRowBackground(Color.clear)
                    .moveDisabled(true)
            }
            Section {
                TextField(text: $model.note, prompt: .prompt("clientForm.note.prompt"), axis: .vertical) {
                    Text("clientForm.note")
                }
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .lineLimit(2...8)
                .autocorrectionDisabled()
                .listRowBackground(Palette.surface)
                .moveDisabled(true)
                .accessibilityIdentifier("clientKnowledge.noteField")
            } header: {
                header("clientForm.note")
            }
            ForEach(KnowledgeSection.allCases) { section in
                Section {
                    entries(of: section)
                    addRow(for: section)
                    pickRow(for: section)
                } header: {
                    header(section.title)
                } footer: {
                    if section == .allergies {
                        Text("clientKnowledge.allergies.footer").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    } else if section == .recurringRequests {
                        Text(footer).font(Typography.footnote).foregroundStyle(Palette.ink2)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        // Why: always in edit mode, so the delete and reorder handles are on screen without a separate Edit step.
        .environment(\.editMode, .constant(.active))
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("clientKnowledge.lists")
    }

    private func entries(of section: KnowledgeSection) -> some View {
        let count = viewModel.entries(in: section).count
        return ForEach(Array(viewModel.entries(in: section).enumerated()), id: \.offset) { index, _ in
            TextField(text: entry(index, in: section), axis: .vertical) { Text(section.title) }
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .autocorrectionDisabled()
                .frame(minHeight: Spacing.touchTarget)
                .listRowBackground(Palette.surface)
                .accessibilityIdentifier("clientKnowledge.entry.\(section.rawValue).\(index)")
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        viewModel.remove(at: IndexSet(integer: index), from: section)
                    } label: { Text("common.remove") }
                    .tint(SwipePalette.destructive)
                }
                // Move up / down as named actions only: a long press in a text field places the cursor (AX-M).
                .reorderActions(
                    index: index, count: count, showsMenu: false,
                    move: { viewModel.move(from: $0, to: $1, in: section) }
                )
        }
        .onDelete { viewModel.remove(at: $0, from: section) }
        .onMove { viewModel.move(from: $0, to: $1, in: section) }
    }

    private func addRow(for section: KnowledgeSection) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.sm) {
                TextField(text: pending(for: section), prompt: .prompt("clientKnowledge.add.prompt")) {
                    Text(section.title)
                }
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .submitLabel(.done)
                .onSubmit { viewModel.add(to: section) }
                .autocorrectionDisabled()
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier("clientKnowledge.addField.\(section.rawValue)")
                // An action, not a choice (D108 rule 7): the secondary button, as wide as its word.
                Button { viewModel.add(to: section) } label: { Text("clients.add") }
                    .buttonStyle(.belloSecondary)
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityIdentifier("clientKnowledge.addButton.\(section.rawValue)")
            }
            if viewModel.duplicateIn == section {
                Text("clientKnowledge.duplicate").font(Typography.footnote).foregroundStyle(Palette.coralText)
            }
        }
        .frame(minHeight: Spacing.touchTarget)
        .listRowBackground(Palette.surface)
        .deleteDisabled(true)
        .moveDisabled(true)
    }

    /// "From your list": the client's entries in short ("Latex + Nickel", "3 entries") and the chevron; it pushes her
    /// saved words for this list (D108). A button that pushes, not a `NavigationLink`: a link row does not answer
    /// while the list is held in edit mode.
    private func pickRow(for section: KnowledgeSection) -> some View {
        let value = ChoiceSummary.make(viewModel.entries(in: section)).text(locale: locale) { count in
            LocalizedStringResource("clientKnowledge.pick.count", defaultValue: "\(count) entries")
        }
        let none = LocalizedStringResource("choice.none", defaultValue: "None")
        return Button { choosing = section } label: {
            ChoiceRow(title: Self.pickTitle, value: value, placeholder: none, padsEdges: false) { EmptyView() }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: SpokenLabel.join(
            [Self.pickTitle.resolved(in: locale), value ?? none.resolved(in: locale)], locale: locale
        )))
        .accessibilityIdentifier("clientKnowledge.pick.\(section.rawValue)")
        .listRowBackground(Palette.surface)
        .deleteDisabled(true)
        .moveDisabled(true)
    }

    private static let pickTitle = LocalizedStringResource("clientKnowledge.pick.title", defaultValue: "From your list")

    private func header(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(Typography.metaStrong)
            .foregroundStyle(Palette.ink2)
            .textCase(nil)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Helpers

    private func entry(_ index: Int, in section: KnowledgeSection) -> Binding<String> {
        Binding(
            get: {
                let entries = viewModel.entries(in: section)
                return entries.indices.contains(index) ? entries[index] : ""
            },
            set: { viewModel.edit($0, at: index, in: section) }
        )
    }

    private func pending(for section: KnowledgeSection) -> Binding<String> {
        Binding(get: { viewModel.pending[section] ?? "" }, set: { viewModel.pending[section] = $0 })
    }

    private var saveErrorShown: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil && viewModel.original != nil },
            set: { if !$0 { viewModel.dismissError() } }
        )
    }

    private var intro: LocalizedStringResource {
        LocalizedStringResource(
            "clientKnowledge.intro",
            defaultValue: """
            What you want to remember about \(BidiIsolate.wrap(viewModel.firstName)), in your own words. \
            Only you see this.
            """
        ).localized(in: locale)
    }

    private var footer: LocalizedStringResource {
        LocalizedStringResource(
            "clientKnowledge.footer",
            defaultValue: """
            Shown to you before every appointment. Never shared with \(BidiIsolate.wrap(viewModel.firstName)).
            """
        ).localized(in: locale)
    }

    private func cancel() {
        if viewModel.isDirty { confirmsDiscard = true } else { dismiss() }
    }
}

// MARK: - Pushed list

extension ClientKnowledgeView {
    /// Her saved words of `section` to tick (D108). A saved word renamed or deleted there follows on this client.
    private func choiceList(for section: KnowledgeSection) -> some View {
        let saved = options?.names(in: section.optionContext) ?? []
        return KnowledgeChoiceList(
            section: section, entries: viewModel.entries(in: section), saved: saved, canSave: options != nil,
            onChoose: { viewModel.choose($0, among: $1, in: section) },
            onAdd: { name, save in
                viewModel.add(name, to: section)
                if save, let options { viewModel.saveOption(name, to: section.optionContext, in: options) }
            },
            onRenamed: { viewModel.savedWordRenamed(from: $0, to: $1, in: section) },
            onDeleted: { viewModel.savedWordDeleted($0, in: section) }
        )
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
