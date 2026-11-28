//
//  ServiceCategoriesView.swift
//  BelloHub
//

import SwiftUI

/// Categories (PICK-2), pushed from Services: every category her services use, with how many services are in it.
/// A tap or Rename gives it another name on every service in it; Delete asks first and leaves its services with no
/// category. A category is made where it is used, in the service form, so there is no "New" here. The rename alert
/// and the delete dialog are the ones of the form's category list, so both places say the same words. It shares the
/// Services screen's ViewModel, so the list there shows the change at once.
///
/// Identifiers: `serviceCategories.list`, rows `serviceCategories.<index>` with `.deleteAction` and
/// `.renameAction` (swipe and long press), `serviceCategories.empty`, `serviceCategories.saveError`, the alert's
/// `serviceCategories.renameField` and `.renameButton`, the dialog's `serviceCategories.deleteConfirmButton`.
struct ServiceCategoriesView: View {
    let viewModel: ServicesViewModel

    @State private var renaming: String?
    @State private var pendingDeletion: String?
    @Environment(\.locale) private var locale

    private let idPrefix = "serviceCategories"

    var body: some View {
        content
            .frame(maxHeight: .infinity, alignment: .top)
            .background(Palette.bg)
            .navigationTitle(Text("serviceCategories.title"))
            .navigationBarTitleDisplayMode(.inline)
            .serviceCategoryRenameAlert($renaming, idPrefix: idPrefix) { category, name in
                Task { await viewModel.renameCategory(category, to: name) }
            }
            .serviceCategoryDeletionDialog(
                $pendingDeletion, serviceCount: viewModel.serviceCount(in:),
                identifier: "\(idPrefix).deleteConfirmButton",
                onConfirm: { category in Task { await viewModel.deleteCategory(category) } }
            )
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.categories.isEmpty {
            EmptyState(icon: .tag, title: "serviceCategories.empty.title", message: "serviceCategories.empty.message")
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.xl)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("\(idPrefix).empty")
        } else {
            list
        }
    }

    private var list: some View {
        List {
            Section {
                Text("serviceCategories.subtitle")
                    .font(Typography.body).foregroundStyle(Palette.ink2)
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
                    row(category, identifier: "\(idPrefix).\(index)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .accessibilityIdentifier("\(idPrefix).list")
    }

    // MARK: - Rows

    private func row(_ category: String, identifier: String) -> some View {
        let count = viewModel.serviceCount(in: category)
        return Button { renaming = category } label: {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(spoken: category, locale: locale).font(Typography.body).foregroundStyle(Palette.ink)
                Text(spoken: LocalizedStringResource(
                    "serviceCategories.count", defaultValue: "\(count) services"
                ), locale: locale)
                .font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Palette.surface)
        // Rename and Delete by swipe, and the same two in the long-press menu: no swipe needed (AX-M).
        .swipeActions(edge: .trailing, allowsFullSwipe: false) { actions(for: category, identifier: identifier) }
        .contextMenu { actions(for: category, identifier: identifier) }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text("serviceCategories.row.hint"))
        .accessibilityIdentifier(identifier)
    }

    @ViewBuilder
    private func actions(for category: String, identifier: String) -> some View {
        Button(role: .destructive) { pendingDeletion = category } label: {
            Label { Text("choice.action.delete") } icon: { Image(icon: .trash) }
        }
        .tint(SwipePalette.destructive)
        .accessibilityIdentifier("\(identifier).deleteAction")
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
