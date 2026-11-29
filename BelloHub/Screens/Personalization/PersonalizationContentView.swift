//
//  PersonalizationContentView.swift
//  BelloHub
//

import SwiftUI

/// More → Personalization: the options she saved to reuse, list by list (techniques, preferences, sensitivities,
/// recurring requests). Rename, drag to reorder, archive and restore, and delete (asked first, owner 2026-11-28);
/// nothing already written in a record or on a client changes. Rename and Delete are `SavedOptionEditing`, which the
/// client knowledge lists and the visit form use too. Products and her fields' choices keep their own screens, linked
/// here.
struct PersonalizationContentView: View {
    @State private var viewModel: PersonalizationViewModel
    @State private var context = OptionContext.technique
    @State private var renaming: SavedOption?
    @State private var deleting: SavedOption?
    @State private var isAdding = false
    @Environment(\.locale) private var locale

    init(options: OptionCatalogService, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: PersonalizationViewModel(options: options, toasts: toasts))
    }

    var body: some View {
        List {
            Section {
                // The shared menu row (ROW-1): the list's name goes under "List" when both do not fit whole.
                MenuRow(
                    title: "personalization.list", selection: $context,
                    value: context.title.resolved(in: locale), minHeight: Spacing.touchTarget
                ) {
                    ForEach(OptionContext.allCases) { context in
                        Text(context.title.localized(in: locale)).tag(context)
                    }
                }
                .accessibilityIdentifier("personalization.context")
            } footer: {
                ScreenIntro("personalization.intro")
            }
            activeSection
            archivedSection
            Section {
                NavigationLink(value: MoreRoute.products) { Text("personalization.products") }
                    .accessibilityIdentifier("personalization.productsLink")
                NavigationLink(value: MoreRoute.recordTemplate) { Text("personalization.fields") }
                    .accessibilityIdentifier("personalization.fieldsLink")
            } header: {
                Text("personalization.elsewhere")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Palette.bg)
        .navigationTitle(Text("personalization.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // The system Edit button turns on the drag handles; swiping a row archives it.
            ToolbarItem(placement: .secondaryAction) { EditButton().accessibilityIdentifier("personalization.edit") }
            ToolbarItem(placement: .primaryAction) {
                Button { isAdding = true } label: { Image(icon: .plus) }
                    .accessibilityLabel(Text("optionAdd.chip"))
                    .accessibilityIdentifier("personalization.addButton")
            }
        }
        .task { await viewModel.load() }
        .belloSheet(isPresented: $isAdding) {
            OptionAddSheet(title: Text(context.title.localized(in: locale)),
                           existing: viewModel.names(in: context), canSave: false) { name, _ in
                viewModel.add(name, to: context)
            }
        }
        .savedOptionEditing(viewModel, renaming: $renaming, deleting: $deleting)
        .accessibilityIdentifier("personalization.list")
    }

    // MARK: - Sections

    private var activeSection: some View {
        let active = viewModel.active(in: context)
        return Section {
            if active.isEmpty {
                Text("personalization.empty").font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            ForEach(Array(active.enumerated()), id: \.element.id) { index, option in
                row(option)
                    // Delete asks from this row (`savedOptionEditing` keys its question by the word).
                    .confirmationRow(option.name)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        deleteAction(option)
                        archiveAction(option)
                    }
                    // The swipe's twins and Move up / down in the long-press menu: no swipe or drag needed (AX-M).
                    .reorderActions(
                        index: index, count: active.count,
                        move: { viewModel.move(in: context, from: $0, to: $1) },
                        rowActions: {
                            archiveAction(option)
                            deleteAction(option, place: .menu)
                        }
                    )
            }
            .onMove { source, destination in
                viewModel.move(in: context, from: source, to: destination)
            }
        } header: {
            Text(context.title.localized(in: locale))
        }
    }

    @ViewBuilder
    private var archivedSection: some View {
        let archived = viewModel.archived(in: context)
        if !archived.isEmpty {
            Section {
                ForEach(archived) { option in
                    // The name and Restore share the line only while both fit whole (ROW-1).
                    LabelValueLayout {
                        Text(verbatim: option.name).font(Typography.body).foregroundStyle(Palette.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                        Button { viewModel.restore(option.id) } label: { Text("personalization.restore") }
                            .buttonStyle(.belloLink)
                            .accessibilityIdentifier("personalization.restore.\(option.name)")
                    }
                    .accessibilityElement(children: .combine)
                    .confirmationRow(option.name)
                    // An archived word can go for good too; the swipe's twin is in the long-press menu (AX-M).
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(option) }
                    .contextMenu { deleteAction(option, place: .menu) }
                }
            } header: {
                Text("personalization.archived")
            } footer: {
                Text("personalization.archived.footer").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    private func archiveAction(_ option: SavedOption) -> some View {
        Button { viewModel.archive(option.id) } label: { Text("personalization.archive") }
            .tint(SwipePalette.neutral)
    }

    /// Delete, asked first (`SavedOptionEditing`), on the readable red (`SwipePalette.destructive`).
    private func deleteAction(_ option: SavedOption, place: SwipeDeleteButton.Place = .swipe) -> some View {
        SwipeDeleteButton(
            title: Text(LocalizedStringResource("personalization.delete", defaultValue: "Delete")), place: place,
            identifier: "personalization.deleteAction.\(option.name)"
        ) { deleting = option }
    }

    private func row(_ option: SavedOption) -> some View {
        Button {
            renaming = option
        } label: {
            Text(verbatim: option.name)
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        }
        .accessibilityHint(Text("personalization.rename.hint"))
        .accessibilityIdentifier("personalization.option.\(option.name)")
    }
}
