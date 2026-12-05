//
//  ServiceCategoriesView.swift
//  BelloHub
//

import SwiftUI

/// Categories (PICK-2, D182), pushed from Services: every category, in her order, with how many services are in it.
/// The order here is the order of the blocks on the Services list and on her booking page: Edit (or Move up / down in
/// the long-press menu) changes it. A tap or Rename gives a category another name on every service in it; Delete asks
/// first and leaves its services with no category. "New category" adds one at the end, which waits for its first
/// service. The rename alert and the delete dialog are the ones of the form's category list, so both places say the
/// same words. It shares the Services screen's ViewModel, so the list there shows the change at once.
///
/// Identifiers: `serviceCategories.list`, rows `serviceCategories.<index>` with `.deleteAction` and
/// `.renameAction` (swipe and long press), `serviceCategories.newButton`, `serviceCategories.editButton`,
/// `serviceCategories.empty`, `serviceCategories.saveError`, the alerts' `serviceCategories.renameField`,
/// `.renameButton`, `.nameField` and `.addButton`, the dialog's `serviceCategories.deleteConfirmButton`.
struct ServiceCategoriesView: View {
    let viewModel: ServicesViewModel

    @State private var renaming: String?
    @State private var pendingDeletion: String?
    @State private var asksName = false
    @Environment(\.locale) private var locale

    private let idPrefix = "serviceCategories"

    var body: some View {
        content
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Palette.bg)
            .navigationTitle(Text("serviceCategories.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.categories.count > 1 {
                    ToolbarItem(placement: .topBarTrailing) {
                        EditButton().accessibilityIdentifier("\(idPrefix).editButton")
                    }
                }
            }
            .serviceCategoryRenameAlert($renaming, idPrefix: idPrefix) { category, name in
                Task { await viewModel.renameCategory(category, to: name) }
            }
            .newServiceCategoryAlert(isPresented: $asksName, idPrefix: idPrefix) { name in
                Task { await viewModel.addCategory(name) }
            }
            .serviceCategoryDeletionDialog(
                $pendingDeletion, anchor: .row, serviceCount: viewModel.serviceCount(in:),
                identifier: "\(idPrefix).deleteConfirmButton",
                onConfirm: { category in Task { await viewModel.deleteCategory(category) } }
            )
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.categories.isEmpty {
            EmptyState(
                icon: .tag, title: "serviceCategories.empty.title", message: "serviceCategories.empty.message",
                actions: [.primary(Text("services.category.name"), id: "\(idPrefix).empty.newButton") {
                    asksName = true
                }]
            )
            .accessibilityIdentifier("\(idPrefix).empty")
            .centeredOnScreen()
        } else {
            list
        }
    }

    private var list: some View {
        List {
            Section {
                ScreenIntro("serviceCategories.intro")
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    // A little inset: at none the first letter of a wrapped line is clipped by the list's edge.
                    .listRowInsets(EdgeInsets(top: 0, leading: Spacing.sm, bottom: Spacing.sm, trailing: Spacing.sm))
            }
            if let message = viewModel.saveErrorMessage {
                Section {
                    ErrorNotice(message: message, actionTitle: "services.dismiss", action: viewModel.dismissSaveError)
                        .accessibilityIdentifier("\(idPrefix).saveError")
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }
            Section {
                ForEach(Array(viewModel.categories.enumerated()), id: \.element) { index, category in
                    row(category, index: index)
                }
                .onMove { source, destination in viewModel.moveCategory(from: source, to: destination) }
                newRow
            } footer: {
                Text("serviceCategories.subtitle").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .accessibilityIdentifier("\(idPrefix).list")
    }

    // MARK: - Rows

    private func row(_ category: String, index: Int) -> some View {
        let identifier = "\(idPrefix).\(index)"
        return Button { renaming = category } label: {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(spoken: category, locale: locale).font(Typography.body).foregroundStyle(Palette.ink)
                Text(spoken: count(of: category), locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .confirmationRow(category)
        .listRowBackground(Palette.surface)
        // Rename and Delete by swipe, and the same two after Move up / down in the long-press menu: no swipe or drag
        // needed (AX-M).
        .swipeActions(edge: .trailing, allowsFullSwipe: false) { actions(for: category, identifier: identifier) }
        .reorderActions(
            index: index, count: viewModel.categories.count,
            move: { viewModel.moveCategory(from: $0, to: $1) },
            rowActions: { actions(for: category, identifier: identifier, place: .menu) }
        )
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text("serviceCategories.row.hint"))
        .accessibilityIdentifier(identifier)
    }

    private var newRow: some View {
        Button { asksName = true } label: {
            Label { Text("services.category.name") } icon: { Image(icon: .plus) }
                .font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .moveDisabled(true)
        .accessibilityIdentifier("\(idPrefix).newButton")
    }

    /// "6 services", or "No services yet" for one she made that waits for its first service.
    private func count(of category: String) -> LocalizedStringResource {
        let count = viewModel.serviceCount(in: category)
        return count == 0 ? LocalizedStringResource("serviceCategories.noServices", defaultValue: "No services yet")
            : LocalizedStringResource("serviceCategories.count", defaultValue: "\(count) services")
    }

    @ViewBuilder
    private func actions(
        for category: String, identifier: String, place: SwipeDeleteButton.Place = .swipe
    ) -> some View {
        SwipeDeleteButton(
            title: Text("choice.action.delete"), icon: .trash, place: place, identifier: "\(identifier).deleteAction"
        ) { pendingDeletion = category }
        Button { renaming = category } label: {
            Label { Text("services.category.rename.action") } icon: { Image(icon: .pencil) }
        }
        .tint(SwipePalette.neutral)
        .accessibilityIdentifier("\(identifier).renameAction")
    }
}

#if DEBUG
#Preview {
    let viewModel = ServicesViewModel(repository: InMemoryClientRecordRepository())
    return NavigationStack { ServiceCategoriesView(viewModel: viewModel) }
        .environment(ToastService())
}
#endif
