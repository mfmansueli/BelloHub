//
//  TagsContentView.swift
//  BelloHub
//

import SwiftUI

/// 6.12 Tags (`TagsView` hands it the Services). The labels she puts on clients: each with its color and how many
/// people carry it. Tap a tag to rename, recolor or delete it; swipe to delete; Edit reorders. A native `List`, because
/// dragging, swipe actions and the edit-mode controls come with it and work with VoiceOver, Switch Control and Dynamic
/// Type for free.
struct TagsContentView: View {
    @State private var viewModel: TagsViewModel
    @State private var editor: TagEditorMode?
    @State private var pendingDeletion: Tag?
    @Environment(\.locale) private var locale

    init(
        profile: ProfileService, clients: (any ClientRepository)?, toasts: ToastService? = nil,
        merger: (any DuplicateMergeRepository)? = nil
    ) {
        _viewModel = State(initialValue: TagsViewModel(
            profile: profile, clients: clients, toasts: toasts, merger: merger
        ))
    }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("tags.title"))
            .navigationBarTitleDisplayMode(.inline)
            .task { await viewModel.loadAsync() }
            .belloSheet(item: $editor) { mode in
                TagEditorSheet(mode: mode, viewModel: viewModel)
            }
            .tagDeletionDialog(
                $pendingDeletion, anchor: .row, clientCount: viewModel.clientCount(for:),
                onConfirm: { tag in Task { await viewModel.delete(tag) } }
            )
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.showsEmptyState {
            EmptyState(
                icon: .tag, title: "tags.empty.title", message: "tags.empty.message",
                actions: [.primary(Text("tags.new"), id: "tags.empty.addButton") { editor = .add }]
            )
            .accessibilityIdentifier("tags.empty")
            .centeredOnScreen()
        } else {
            list
        }
    }

    // MARK: - Notices

    /// A problem the list shows; loading comes first, since without it the list is not what she has.
    private enum Notice: Identifiable {
        case load(String)
        case save(String)

        var id: String {
            switch self {
            case .load: "load"
            case .save: "save"
            }
        }
    }

    private var notices: [Notice] {
        [viewModel.errorMessage.map(Notice.load), viewModel.saveErrorMessage.map(Notice.save)].compactMap { $0 }
    }

    @ViewBuilder
    private func notice(_ notice: Notice) -> some View {
        switch notice {
        case .load(let message):
            ErrorNotice(message: message, actionTitle: "tags.retry", action: viewModel.load)
                .accessibilityIdentifier("tags.error")
        case .save(let message):
            ErrorNotice(message: message, actionTitle: "tags.dismiss", action: viewModel.dismissSaveError)
                .accessibilityIdentifier("tags.saveError")
        }
    }

    // MARK: - List

    private var list: some View {
        List {
            Section {
                EmptyView()
            } footer: {
                ScreenIntro("tags.intro").accessibilityIdentifier("tags.intro")
            }
            if !notices.isEmpty {
                Section {
                    // One problem at a time (D126): what blocks the list first, the rest behind "2 notices".
                    NoticeStack(notices: notices, identifier: "tags.notices") { notice($0) }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }
            if notices.isEmpty, !viewModel.duplicateGroups.isEmpty {
                Section {
                    DuplicateMergeLine(
                        line: Text(LocalizedStringResource(
                            "tags.duplicates.line", defaultValue: "Same tag twice: \(viewModel.duplicateNames)"
                        )),
                        message: Text("tags.duplicates.message"), identifier: "tags.duplicates",
                        onMerge: viewModel.mergeDuplicates, onKeep: viewModel.keepDuplicates
                    )
                    .listRowBackground(Palette.surface)
                }
            }
            tagsSection
            Section {
                FooterNote(text: "onb.tags.footer", icon: .lock)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .refreshable { await viewModel.loadAsync() }
        .toolbar {
            if !viewModel.tags.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    EditButton().accessibilityIdentifier("tags.editButton")
                }
            }
        }
    }

    /// The rows are 56 pt tall by themselves, so the list adds no vertical padding of its own.
    private var rowInsets: EdgeInsets {
        EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md)
    }

    /// "2 clientes", in her client term.
    private func countText(for tag: Tag) -> String? {
        viewModel.clientCount(for: tag).map { viewModel.clientTerm.countText($0, in: locale) }
    }

    private var tagsSection: some View {
        Section {
            if viewModel.showsSkeleton {
                ForEach(0..<3, id: \.self) { _ in Skeleton(height: 44).listRowBackground(Palette.surface) }
            }
            ForEach(Array(viewModel.tags.enumerated()), id: \.element.id) { index, tag in
                Button { editor = .edit(tag) } label: {
                    TagRow(tag: tag, countText: countText(for: tag))
                }
                .buttonStyle(.belloRow)
                .listRowBackground(Palette.surface)
                .listRowInsets(rowInsets)
                // Its own Delete swipe, on the readable red (`SwipePalette.destructive`); the system one took the tab
                // tint. `onDelete` below still serves the edit-mode minus.
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    SwipeDeleteButton(
                        title: Text("tags.editor.delete"), identifier: "tags.deleteAction.\(tag.id.uuidString)"
                    ) { pendingDeletion = tag }
                }
                // Delete (the swipe's twin, asked first) and Move up / down in the long-press menu (AX-M).
                .reorderActions(
                    index: index, count: viewModel.tags.count, move: { viewModel.move(from: $0, to: $1) },
                    rowActions: {
                        SwipeDeleteButton(title: Text("tags.editor.delete"), place: .menu) { pendingDeletion = tag }
                    }
                )
                .accessibilityIdentifier("tags.row.\(tag.id.uuidString)")
                .confirmationRow(tag.id)
                .accessibilityHint(Text("tags.row.hint"))
            }
            .onMove { source, destination in viewModel.move(from: source, to: destination) }
            .onDelete { offsets in
                // The swipe and the edit-mode minus both land here; she is asked before anything is deleted.
                pendingDeletion = offsets.first.map { viewModel.tags[$0] }
            }
        } header: {
            SectionHeader(
                "tags.section.yours",
                trailing: .add(identifier: "tags.newButton", hint: Text("tags.new")) { editor = .add },
                placement: .inline
            )
        }
    }
}

#Preview {
    NavigationStack {
        TagsContentView(profile: ProfileService(vault: VaultService(repository: nil)), clients: nil)
    }
}
