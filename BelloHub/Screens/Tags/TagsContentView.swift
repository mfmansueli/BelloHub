//
//  TagsContentView.swift
//  BelloHub
//

import SwiftUI

/// 6.12 Tags on the mist (MR-C6, D328; `TagsView` hands it the Services). The labels she puts on clients: each with
/// its color and how many people carry it ("No one yet" for none). Add is the word in the corner (R4); tap a tag to
/// rename, recolor or delete it; swipe to delete; reorder in the long-press menu. A native `List`, because swipe
/// actions and the menus come with it and work with VoiceOver, Switch Control and Dynamic Type for free.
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
            .screenMist()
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
            ToolbarItem(placement: .topBarTrailing) {
                AddMenu.single(identifier: "tags.newButton") { editor = .add }
            }
        }
    }

    /// The rows are 56 pt tall by themselves, so the list adds no vertical padding of its own.
    private var rowInsets: EdgeInsets {
        EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md)
    }

    /// "2 clientes", in her client term; "No one yet" for a tag nobody has.
    /// D363: Edit opens the tag's sheet; Delete asks first.
    private func actions(for tag: Tag) -> SwipeRowActions {
        SwipeRowActions(
            edit: .init(identifier: "tags.editAction.\(tag.id.uuidString)") { editor = .edit(tag) },
            delete: .init(title: Text("tags.editor.delete"), identifier: "tags.deleteAction.\(tag.id.uuidString)") {
                pendingDeletion = tag
            }
        )
    }

    private func countText(for tag: Tag) -> String? {
        viewModel.clientCount(for: tag).map { count in
            count == 0
                ? LocalizedStringResource("tags.row.noOne", defaultValue: "No one yet").resolved(in: locale)
                : viewModel.clientTerm.countText(count, in: locale)
        }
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
                // D363: Edit and Delete (asked first, on the readable red) on the trailing swipe; Move up / down and
                // the swipe's twins in the long-press menu (AX-M).
                .swipeRowSwipes(actions(for: tag))
                .reorderActions(
                    index: index, count: viewModel.tags.count, move: { viewModel.move(from: $0, to: $1) },
                    rowActions: { SwipeRowActionButtons(actions: actions(for: tag), place: .menu) }
                )
                .accessibilityIdentifier("tags.row.\(tag.id.uuidString)")
                .confirmationRow(tag.id)
                .accessibilityHint(Text("tags.row.hint"))
            }
        } header: {
            SectionHeader("tags.section.yours", placement: .inline)
        }
    }
}

#Preview {
    NavigationStack {
        TagsContentView(profile: ProfileService(vault: VaultService(repository: nil)), clients: nil)
    }
}
