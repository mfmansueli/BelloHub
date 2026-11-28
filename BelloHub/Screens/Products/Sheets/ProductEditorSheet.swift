//
//  ProductEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet for one product: "New product" (name, brand, kind, a note, whether clients see it) or an existing one
/// (change it or delete it). The name is checked while she types by the same rule that decides on save
/// (`ProductRules`).
struct ProductEditorSheet: View {
    let mode: ProductEditorMode
    let viewModel: ProductsViewModel

    @State private var draft: ProductDraft
    /// The form as it opened, so Cancel asks before dropping what changed (SET-14).
    private let initialDraft: ProductDraft
    @State private var asksDiscard = false
    @State private var isSaving = false
    @State private var pendingDeletion: Product?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var isFocused: Bool

    init(mode: ProductEditorMode, viewModel: ProductsViewModel) {
        self.mode = mode
        self.viewModel = viewModel
        let start = viewModel.draft(for: mode.product)
        initialDraft = start
        _draft = State(initialValue: start)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let message = viewModel.saveErrorMessage {
                        ErrorNotice(message: message).accessibilityIdentifier("productEditor.saveError")
                    }
                    fields
                    categoryMenu
                    BelloNoteField(
                        title: Text("products.editor.note"), text: $draft.note, prompt: "products.editor.notePrompt",
                        identifier: "productEditor.noteField"
                    )
                    if let product = mode.product { deleteButton(for: product) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text(mode.product == nil ? "products.editor.addTitle" : "products.editor.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: cancel) { Text("common.cancel") }
                        .accessibilityIdentifier("productEditor.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .safeAreaInset(edge: .bottom) { saveButton }
            .onAppear { isFocused = mode.product == nil }
            .onDisappear { viewModel.dismissSaveError() }
        }
        // Saved and Deleted wait for the sheet to close (`showOnReturn`), so they land on the list.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
        .discardChangesDialog(
            isPresented: $asksDiscard, hasChanges: draft != initialDraft, identifier: "productEditor.discardButton",
            onDiscard: { dismiss() }
        )
        .deletionDialog(
            $pendingDeletion,
            title: { product in
                Text(spoken: LocalizedStringResource(
                    "products.delete.title", defaultValue: "Delete “\(product.name)”?"
                ), locale: locale)
            },
            message: { _ in Text("products.delete.message") },
            confirm: DeletionConfirm(title: "products.delete.confirm", identifier: "productEditor.deleteConfirmButton"),
            onConfirm: delete
        )
    }

    // MARK: - Parts

    private var fields: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md) {
                LabeledFieldRow(label: "onb.service.name") {
                    TextField(text: $draft.name, prompt: .prompt("products.editor.namePrompt")) {
                        Text("onb.service.name")
                    }
                    .focused($isFocused)
                    .accessibilityIdentifier("productEditor.nameField")
                }
                LabeledFieldRow(label: "products.editor.brand") {
                    TextField(text: $draft.brand, prompt: .prompt("onb.service.pricePrompt")) {
                        Text("products.editor.brand")
                    }
                    .accessibilityIdentifier("productEditor.brandField")
                }
            }
            if let nameError {
                Text(nameError).font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("productEditor.nameError")
            }
        }
    }

    /// Five fixed kinds: the native menu on one row (D108).
    private var categoryMenu: some View {
        ListCard(dividerInset: Spacing.md) {
            MenuRow(
                title: "products.editor.category", selection: $draft.category,
                value: draft.category.label.resolved(in: locale)
            ) {
                ForEach(ProductCategory.allCases) { category in
                    Text(category.label.localized(in: locale)).tag(category)
                }
            }
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("productEditor.categoryMenu")
        }
    }

    private func deleteButton(for product: Product) -> some View {
        Button { pendingDeletion = product } label: { Text("products.editor.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("productEditor.deleteButton")
    }

    private var saveButton: some View {
        Button(action: save) {
            if isSaving {
                ProgressView()
            } else {
                Text(mode.product == nil ? "products.editor.add" : "products.editor.save")
            }
        }
        .buttonStyle(.belloPrimary)
        .disabled(!canSave || isSaving)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("productEditor.saveButton")
    }

    // MARK: - Rules

    private var issues: [ProductFormIssue] { viewModel.issues(in: draft, editing: mode.product?.id) }

    private var canSave: Bool { issues.isEmpty }

    /// Shown only for a name that is wrong, not for an empty field she has not typed in yet.
    private var nameError: LocalizedStringKey? {
        if issues.contains(.nameTaken) { return "products.error.nameTaken" }
        if issues.contains(.nameTooLong) { return "services.error.nameTooLong" }
        return nil
    }

    // MARK: - Actions

    private func cancel() {
        if draft != initialDraft { asksDiscard = true } else { dismiss() }
    }

    private func save() {
        guard canSave, !isSaving else { return }
        isSaving = true
        Task {
            let saved = await viewModel.save(draft, editing: mode.product)
            isSaving = false
            if saved { dismiss() }
        }
    }

    private func delete(_ product: Product) {
        Task {
            if await viewModel.delete(product, closingEditor: true) { dismiss() }
        }
    }
}
