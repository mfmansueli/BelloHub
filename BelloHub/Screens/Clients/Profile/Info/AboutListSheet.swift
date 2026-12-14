//
//  AboutListSheet.swift
//  BelloHub
//

import SwiftUI

/// One list of About in its own sheet (CV-SO3, CV-SO4, D308): allergies, sensitivities, preferences or recurring
/// requests, opened from its row, in the client's mist; nothing pushes or hides the tabs (I5). Her saved words with a
/// check on the ones this client has, and "New option" at the end, which asks for a word for this client only (D297;
/// the kit's `OptionCheckList`, D126). Allergies say live where they show (the ⚠ line on the record and the visit).
/// Save in the corner, Cancel that asks (D271); a failed save keeps what she checked and says so in one notice with Try
/// again (D275). A long press on a saved word renames or deletes it (D137, `savedOptionEditing`).
struct AboutListSheet: View {
    let section: KnowledgeSection
    let onSaved: () -> Void

    @State private var viewModel: AboutListViewModel
    @State private var savedWords: SavedWordsViewModel?
    @State private var renaming: SavedOption?
    @State private var deleting: SavedOption?
    @Environment(OptionCatalogService.self) private var options: OptionCatalogService?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        section: KnowledgeSection, clientID: UUID, vault: VaultService, registrar: any ClientRegistering,
        toasts: ToastService? = nil, onSaved: @escaping () -> Void
    ) {
        self.section = section
        _viewModel = State(initialValue: AboutListViewModel(
            clientID: clientID, registrar: registrar, vault: vault, toasts: toasts
        ))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            content
                .onClientMist(viewModel.clientID)
                .navigationTitle(Text(verbatim: title))
                .navigationBarTitleDisplayMode(.inline)
                .editorToolbar(
                    hasChanges: viewModel.isDirty, canSave: viewModel.original != nil && !viewModel.isSaving,
                    idPrefix: "clientKnowledge", onSave: viewModel.done
                )
                .failureNotice(failure, identifier: "clientKnowledge.error", retry: viewModel.done)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .task { await viewModel.load() }
        .task {
            await options?.loadIfNeeded()
            if savedWords == nil, let options { savedWords = SavedWordsViewModel(options: options, toasts: nil) }
        }
        .savedOptionEditing(
            savedWords, renaming: $renaming, deleting: $deleting,
            onRenamed: { option, name in viewModel.savedWordRenamed(from: option.name, to: name, in: section) },
            onDeleted: { option in viewModel.savedWordDeleted(option.name, in: section) }
        )
        .onChange(of: viewModel.isFinished) { _, finished in
            guard finished else { return }
            onSaved()
            dismiss()
        }
        .accessibilityIdentifier("clientKnowledge.sheet.\(section.rawValue)")
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.original != nil {
            list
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
            SkeletonList(rows: 4, rowHeight: 52)
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityIdentifier("clientKnowledge.loading")
        }
    }

    /// The failure once the list showed: allergies say what is kept (CV-SO4); the others the general words.
    private var failure: String? {
        guard viewModel.original != nil, let message = viewModel.errorMessage else { return nil }
        guard section == .allergies else { return message }
        return LocalizedStringResource("clientProfile.allergies.saveFailed").resolved(in: locale)
    }

    // MARK: - List

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                savedWordsList
                // Allergies: the live line alone says where they show (CV-SO3), so no footnote repeats it. The other
                // lists have no live line, and the footnote is what says where they show.
                if section == .allergies {
                    if !viewModel.entries(in: .allergies).isEmpty {
                        LiveResultLine(
                            text: Text(spoken: allergiesLive, locale: locale), identifier: "clientKnowledge.live"
                        )
                    }
                } else {
                    Text(spoken: footer, locale: locale)
                        .font(Typography.footnote).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("clientKnowledge.lists")
    }

    /// Her saved words for this list, the ones on this client chosen, then this client's words that are not saved
    /// (`KnowledgeChoice.offered`: one she unticks stays until the sheet closes), ending in "New option".
    private var savedWordsList: some View {
        let saved = options?.names(in: section.optionContext) ?? []
        let entries = viewModel.entries(in: section)
        let shown = KnowledgeChoice.offered(
            saved: saved, opened: viewModel.original.map { section.entries(of: $0) } ?? [], current: entries
        )
        return OptionCheckList(
            title: Text(section.title), options: shown, isSelected: { entries.contains($0) },
            identifier: { "clientKnowledge.chip.\(section.rawValue).\($0)" },
            onTap: { word in
                let chosen = Set(shown.filter { entries.contains($0) })
                let next = chosen.contains(word) ? chosen.subtracting([word]) : chosen.union([word])
                viewModel.choose(next, among: shown, in: section)
            },
            manage: OptionCheckList.Manage(
                canManage: { saved.contains($0) },
                onRename: { renaming = savedOption($0) },
                onDelete: { deleting = savedOption($0) }
            ),
            newOption: OptionCheckList.NewOption(
                sheetTitle: Text(section.title), existing: saved,
                identifier: "clientKnowledge.newOption.\(section.rawValue)"
            ) { name, _ in viewModel.add(name, to: section) }
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientKnowledge.pick.\(section.rawValue)")
    }

    // MARK: - Helpers

    /// "Ana's allergies", or the list's own name. The bar title is read as written, so it carries no isolate marks
    /// (VoiceOver and braille read them as noise, W8 audit); a first name is one short run, so the line still orders.
    private var title: String {
        guard section == .allergies else { return section.titleResource.resolved(in: locale) }
        let firstName = viewModel.firstName
        return BidiIsolate.strip(
            LocalizedStringResource("clientProfile.allergies.title", defaultValue: "\(firstName)'s allergies")
                .resolved(in: locale)
        )
    }

    /// "On the record and in the visit: ⚠ Allergy: Latex, Henna".
    private var allergiesLive: LocalizedStringResource {
        let words = BidiIsolate.wrap(viewModel.entries(in: .allergies).formatted(.list(type: .and).locale(locale)))
        return LocalizedStringResource(
            "clientProfile.allergies.live", defaultValue: "On the record and in the visit: ⚠ Allergy: \(words)"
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

    private func savedOption(_ name: String) -> SavedOption? {
        options?.options(in: section.optionContext).first { $0.name == name }
    }
}
