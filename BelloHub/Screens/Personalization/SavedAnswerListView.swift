//
//  SavedAnswerListView.swift
//  BelloHub
//

import SwiftUI

/// One list of "Respostas salvas" (D130): the answers offered, each with how many records use it, then the archived
/// ones to restore. Tap an answer to rename it (records keep the old words, said before saving); swipe to archive or
/// delete (asked first); Edit reorders; "Nova opção" ends the list. Empty, it says how answers get here.
struct SavedAnswerListView: View {
    let list: SavedAnswerList
    let viewModel: SavedAnswersViewModel

    @State private var editing: SavedAnswerItem?
    @State private var removal: RemovalRequest<SavedAnswerItem>?
    @State private var isAdding = false
    @Environment(\.locale) private var locale

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text(verbatim: viewModel.name(of: list)))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.active(in: list).count > 1 {
                    ToolbarItem(placement: .primaryAction) {
                        EditButton().accessibilityIdentifier("savedAnswers.editButton")
                    }
                }
            }
            .task {
                await viewModel.load()
                await viewModel.loadUsage(of: list)
            }
            .belloSheet(isPresented: $isAdding) {
                OptionAddSheet(
                    title: Text(verbatim: viewModel.name(of: list)),
                    existing: viewModel.active(in: list) + viewModel.archived(in: list), canSave: false
                ) { name, _ in
                    Task {
                        // The counts were read when the list opened; a new word may already be in her records.
                        if await viewModel.add(name, to: list) { await viewModel.loadUsage(of: list) }
                    }
                }
            }
            .belloSheet(item: $editing) { item in
                SavedAnswerEditSheet(
                    listName: viewModel.name(of: list), answer: item.name, uses: viewModel.uses(of: item.name),
                    countsClients: list.countsClients, canRemove: viewModel.canRemove(from: list),
                    onSave: { name in
                        guard await viewModel.rename(item.name, to: name, in: list) else { return false }
                        Task { await viewModel.loadUsage(of: list) }
                        return true
                    },
                    onArchive: { await viewModel.archive(item.name, in: list) },
                    onDelete: { await viewModel.delete(item.name, in: list) }
                )
            }
            .removalDialog(
                $removal, anchor: .removalRow { (item: SavedAnswerItem) in item.name },
                title: { item, kind in Self.removalTitle(item.name, kind: kind, locale: locale) },
                message: { _, kind in Self.removalMessage(kind) },
                onConfirm: { item, kind in
                    Task {
                        switch kind {
                        case .archive: _ = await viewModel.archive(item.name, in: list)
                        case .delete: _ = await viewModel.delete(item.name, in: list)
                        }
                    }
                }
            )
            .alert(Text("personalization.error.title"), isPresented: hasError) {
                Button(role: .cancel) {} label: { Text("common.close") }
            } message: {
                Text(verbatim: viewModel.errorMessage ?? "")
            }
    }

    @ViewBuilder
    private var content: some View {
        let active = viewModel.active(in: list)
        let archived = viewModel.archived(in: list)
        if active.isEmpty, archived.isEmpty {
            EmptyState(
                icon: .list, title: "savedAnswers.empty.title", message: "savedAnswers.empty.message",
                actions: [.primary(Text("savedAnswers.new"), id: "savedAnswers.empty.addButton") { isAdding = true }]
            )
            .accessibilityIdentifier("savedAnswers.empty")
            .centeredOnScreen()
        } else {
            List {
                activeSection(active)
                if !archived.isEmpty { archivedSection(archived) }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
    }

    // MARK: - Sections

    private func activeSection(_ active: [String]) -> some View {
        Section {
            ForEach(Array(active.enumerated()), id: \.element) { index, answer in
                Button { editing = SavedAnswerItem(name: answer) } label: {
                    SavedAnswerRow(name: answer, detail: usageText(answer))
                }
                .buttonStyle(.belloRow)
                .listRowBackground(Palette.surface)
                .confirmationRow(answer)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    deleteAction(answer)
                    archiveAction(answer)
                }
                .reorderActions(
                    index: index, count: active.count, move: { viewModel.move(in: list, from: $0, to: $1) },
                    rowActions: {
                        archiveAction(answer)
                        deleteAction(answer, place: .menu)
                    }
                )
                .accessibilityHint(Text("personalization.rename.hint"))
                .accessibilityIdentifier("personalization.option.\(answer)")
            }
            .onMove { viewModel.move(in: list, from: $0, to: $1) }
            Button { isAdding = true } label: { AddRowLabel(title: "savedAnswers.new") }
                .buttonStyle(.belloRow)
                .listRowBackground(Palette.surface)
                .accessibilityIdentifier("personalization.addButton")
        } header: {
            sectionTitle("savedAnswers.section.active")
        }
    }

    private func archivedSection(_ archived: [String]) -> some View {
        Section {
            ForEach(archived, id: \.self) { answer in
                // The name and Restore share the line only while both fit whole (ROW-1).
                LineWithAction(action: .button(
                    Text("personalization.restore"), identifier: "personalization.restore.\(answer)"
                ) { Task { await viewModel.restore(answer, in: list) } }) {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(verbatim: answer).font(Typography.body).foregroundStyle(Palette.ink)
                        Text("savedAnswers.archived.detail").font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .listRowBackground(Palette.surface)
                .confirmationRow(answer)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(answer) }
                .contextMenu { deleteAction(answer, place: .menu) }
            }
        } header: {
            sectionTitle("personalization.archived")
        } footer: {
            Text("savedAnswers.footer").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    // MARK: - Parts

    @ViewBuilder
    private func archiveAction(_ answer: String) -> some View {
        if viewModel.canRemove(from: list) {
            Button { removal = .archive(SavedAnswerItem(name: answer)) } label: { Text("personalization.archive") }
                .tint(SwipePalette.neutral)
                .accessibilityIdentifier("personalization.archiveAction.\(answer)")
        }
    }

    @ViewBuilder
    private func deleteAction(_ answer: String, place: SwipeDeleteButton.Place = .swipe) -> some View {
        if viewModel.canRemove(from: list) || viewModel.archived(in: list).contains(answer) {
            SwipeDeleteButton(
                title: Text("personalization.delete"), place: place,
                identifier: place == .swipe ? "personalization.deleteAction.\(answer)" : nil
            ) { removal = .delete(SavedAnswerItem(name: answer)) }
        }
    }

    /// "Usada em 2 registros" / "Ainda não usada"; nothing while the count is not known.
    private func usageText(_ answer: String) -> String? {
        guard let uses = viewModel.uses(of: answer) else { return nil }
        return SavedAnswerEditSheet.usageText(uses, countsClients: list.countsClients, locale: locale)
    }

    /// "Arquivar “Vitamina C”?" / "Excluir “Vitamina C”?", shared with the edit sheet.
    static func removalTitle(_ name: String, kind: RemovalRequest<SavedAnswerItem>.Kind, locale: Locale) -> Text {
        switch kind {
        case .archive:
            Text(spoken: LocalizedStringResource(
                "savedAnswers.archive.title", defaultValue: "Archive “\(name)”?"
            ), locale: locale)
        case .delete:
            Text(spoken: LocalizedStringResource(
                "personalization.delete.title", defaultValue: "Delete “\(name)”?"
            ), locale: locale)
        }
    }

    /// What stays: records keep their words either way; an archived answer can come back.
    static func removalMessage(_ kind: RemovalRequest<SavedAnswerItem>.Kind) -> Text {
        kind == .archive ? Text("savedAnswers.archive.message") : Text("personalization.delete.message")
    }

    private var hasError: Binding<Bool> {
        Binding(get: { viewModel.errorMessage != nil }, set: { if !$0 { viewModel.errorMessage = nil } })
    }

    private func sectionTitle(_ key: LocalizedStringKey) -> some View {
        SectionHeader(title: Text(key), placement: .inline)
    }
}
