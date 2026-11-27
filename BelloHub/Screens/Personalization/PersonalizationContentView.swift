//
//  PersonalizationContentView.swift
//  BelloHub
//

import SwiftUI

/// More → Personalization: the options she saved to reuse, list by list (techniques, preferences, sensitivities,
/// recurring requests). Rename, drag to reorder, archive and restore; nothing is deleted, and nothing already written
/// in a record or on a client changes. Products and her fields' choices keep their own screens, linked here.
struct PersonalizationContentView: View {
    @State private var viewModel: PersonalizationViewModel
    @State private var context = OptionContext.technique
    @State private var renaming: SavedOption?
    @State private var newName = ""
    @State private var isAdding = false
    @Environment(\.locale) private var locale

    init(options: OptionCatalogService, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: PersonalizationViewModel(options: options, toasts: toasts))
    }

    var body: some View {
        List {
            Section {
                Picker(selection: $context) {
                    ForEach(OptionContext.allCases) { context in
                        Text(context.title.localized(in: locale)).tag(context)
                    }
                } label: {
                    Text("personalization.list")
                }
                .pickerStyle(.menu)
                .tint(Palette.roseText)
                .accessibilityIdentifier("personalization.context")
            } footer: {
                Text("personalization.intro").font(Typography.footnote).foregroundStyle(Palette.ink2)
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
        .sheet(isPresented: $isAdding) {
            OptionAddSheet(title: Text(context.title.localized(in: locale)),
                           existing: viewModel.names(in: context), canSave: false) { name, _ in
                viewModel.add(name, to: context)
            }
        }
        .alert(Text("personalization.rename"), isPresented: isRenaming) {
            TextField(text: $newName) { Text("personalization.rename") }
            Button(role: .cancel) {} label: { Text("common.cancel") }
            Button { rename() } label: { Text("personalization.rename.save") }
        } message: {
            Text("personalization.rename.message")
        }
        .alert(Text("personalization.error.title"), isPresented: hasError) {
            Button(role: .cancel) {} label: { Text("common.close") }
        } message: {
            Text(verbatim: viewModel.errorMessage ?? "")
        }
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
                    .swipeActions { archiveAction(option) }
                    // The swipe's twin and Move up / down in the long-press menu: no swipe or drag needed (AX-M).
                    .reorderActions(
                        index: index, count: active.count,
                        move: { viewModel.move(in: context, from: $0, to: $1) }, rowActions: { archiveAction(option) }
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
                    HStack {
                        Text(verbatim: option.name).font(Typography.body).foregroundStyle(Palette.ink2)
                        Spacer(minLength: Spacing.sm)
                        Button { viewModel.restore(option.id) } label: {
                            Text("personalization.restore").font(Typography.metaStrong)
                                .foregroundStyle(Palette.roseText)
                                .padding(.horizontal, Spacing.row)
                                .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .buttonShapeOutline()
                        .accessibilityIdentifier("personalization.restore.\(option.name)")
                    }
                    .accessibilityElement(children: .combine)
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

    private func row(_ option: SavedOption) -> some View {
        Button {
            newName = option.name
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

    // MARK: - Actions

    private var isRenaming: Binding<Bool> {
        Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })
    }

    private var hasError: Binding<Bool> {
        Binding(get: { viewModel.errorMessage != nil }, set: { if !$0 { viewModel.errorMessage = nil } })
    }

    private func rename() {
        guard let option = renaming else { return }
        let name = newName
        viewModel.rename(option.id, to: name)
    }
}
