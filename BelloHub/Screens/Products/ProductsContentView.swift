//
//  ProductsContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 6.4: a native `List`; tap a product to change it, swipe to delete (asked first, `productDeletionDialog`,
/// the same words as the sheet and the visit form's list). Products stay in her records only:
/// sharing them with clients is hidden in v1 (D62-5).
struct ProductsContentView: View {
    @State private var viewModel: ProductsViewModel
    @State private var editor: ProductEditorMode?
    @State private var pendingDeletion: Product?

    init(repository: (any CatalogRepository)?, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: ProductsViewModel(repository: repository, toasts: toasts))
    }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("products.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { editor = .add } label: { Image(icon: .plus) }
                        .accessibilityLabel(Text("products.new"))
                        // Voice Control: the name as VoiceOver says it, then the short word she is likely to say (P4).
                        .accessibilityInputLabels([Text("products.new"), Text("voiceControl.add")])
                        .accessibilityIdentifier("products.addButton")
                }
            }
            .task { await viewModel.loadAsync() }
            .belloSheet(item: $editor) { mode in
                ProductEditorSheet(mode: mode, viewModel: viewModel)
            }
            .productDeletionDialog($pendingDeletion, anchor: .row) { product in
                Task { await viewModel.delete(product) }
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.showsEmptyState {
            EmptyState(
                icon: .box, title: "products.empty.title", message: "products.empty.message",
                actions: [.primary(Text("products.new"), id: "products.empty.addButton") { editor = .add }]
            )
            .accessibilityIdentifier("products.empty")
            .centeredOnScreen()
        } else {
            list
        }
    }

    private var list: some View {
        List {
            Section {
                ScreenIntro("products.subtitle")
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 0, leading: Spacing.sm, bottom: Spacing.sm, trailing: Spacing.sm))
            }
            notices
            productsSection
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .refreshable { await viewModel.loadAsync() }
    }

    @ViewBuilder
    private var notices: some View {
        // One slot (D125): a change that did not save first; a list that could not be read waits for it.
        if let message = viewModel.saveErrorMessage {
            Section {
                ErrorNotice(message: message, actionTitle: "products.dismiss", action: viewModel.dismissSaveError)
                    .accessibilityIdentifier("products.saveError")
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
        } else if let message = viewModel.errorMessage {
            Section {
                ErrorNotice(message: message, actionTitle: "products.retry", action: viewModel.load)
                    .accessibilityIdentifier("products.error")
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
        }
    }

    private var productsSection: some View {
        Section {
            if viewModel.showsSkeleton {
                ForEach(0..<3, id: \.self) { _ in Skeleton(height: 56).listRowBackground(Palette.surface) }
            }
            ForEach(viewModel.products) { product in
                ProductRow(product: product, onEdit: { editor = .edit(product) })
                .confirmationRow(product.id)
                .listRowBackground(Palette.surface)
                .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
                .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(product) }
                // The swipe's twin in the long-press menu: no swipe needed (AX-M).
                .contextMenu { deleteAction(product, place: .menu) }
            }
            if viewModel.hasLoaded { newRow }
        }
    }

    private func deleteAction(_ product: Product, place: SwipeDeleteButton.Place = .swipe) -> some View {
        SwipeDeleteButton(
            title: Text("products.delete.action"), place: place,
            identifier: "products.deleteAction.\(product.id.uuidString)"
        ) { pendingDeletion = product }
    }

    private var newRow: some View {
        Button { editor = .add } label: {
            AddRowLabel(title: "products.new")
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .accessibilityIdentifier("products.newButton")
    }
}
