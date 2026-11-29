//
//  TreatmentOptionActions.swift
//  BelloHub
//

import SwiftUI

/// Edit and Delete of her own options on a visit-form list (owner, 2026-11-28), each where the option is kept and with
/// that place's own editor and words, so every item has one rule wherever it is offered:
/// - a product: the product sheet (`ProductEditorSheet`) and Products' dialog (`productDeletionDialog`), through
///   `ProductsViewModel`;
/// - a saved word: Personalization's rename and delete (`savedOptionEditing`), through `PersonalizationViewModel`;
/// - a written field's answer: Suggested answers (`FieldAnswersSheet`, through `RecordTemplateViewModel`);
/// - a choice of one of her fields: the field's sheet (`FieldEditorSheet`).
/// The template's answers and choices ask with `fieldOptionDeletionDialog` and the form deletes them with Record
/// fields' rules (`TreatmentFlowViewModel+OptionEditing`). After every change this visit's answer follows. It sits on
/// the pushed list, so the sheets and dialogs show over the list she is looking at.
struct TreatmentOptionActions: ViewModifier {
    let editing: TreatmentOptionEditing?
    @Binding var editTarget: TreatmentOptionTarget?
    @Binding var deleteTarget: TreatmentOptionTarget?

    @State private var products: ProductsViewModel?
    @State private var savedWords: PersonalizationViewModel?
    /// Made fresh each time a template editor opens, so it never writes back an older copy of her template.
    @State private var template: RecordTemplateViewModel?
    @State private var productEditor: ProductEditorMode?
    @State private var productDeletion: Product?
    @State private var renaming: SavedOption?
    @State private var savedDeletion: SavedOption?
    @State private var answers: RecordFieldSetting?
    @State private var fieldEditor: FieldEditorMode?
    @State private var templateDeletion: TreatmentOptionTarget?
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(OptionCatalogService.self) private var options: OptionCatalogService?
    @Environment(ToastService.self) private var toasts: ToastService?

    func body(content: Content) -> some View {
        content
            .task { await prepare() }
            .onChange(of: editTarget) { _, target in if let target { edit(target) } }
            .onChange(of: deleteTarget) { _, target in if let target { delete(target) } }
            // Suggested answers and the field's sheet save through her template: the form's fields follow it.
            .onChange(of: profile?.template) { _, _ in editing?.form.buildFieldsKeepingAnswers() }
            .belloSheet(item: $productEditor, onDismiss: productsChanged) { mode in
                if let products { ProductEditorSheet(mode: mode, viewModel: products) }
            }
            // The list's rows are keyed by the option's words, so each question finds its row by name.
            .productDeletionDialog($productDeletion, anchor: .row(\Product.name), onConfirm: deleteProduct)
            .savedOptionEditing(
                savedWords, renaming: $renaming, deleting: $savedDeletion,
                onRenamed: { option, name in
                    guard let editing else { return }
                    editing.form.optionRenamed(from: option.name, to: name, field: editing.field)
                },
                onDeleted: { option in
                    guard let editing else { return }
                    editing.form.optionDeleted(option.name, field: editing.field)
                }
            )
            .belloSheet(item: $answers) { setting in answersSheet(setting) }
            .belloSheet(item: $fieldEditor) { mode in
                if let template { FieldEditorSheet(mode: mode, viewModel: template) }
            }
            .fieldOptionDeletionDialog(
                $templateDeletion, anchor: .row(\TreatmentOptionTarget.name), name: \.name,
                onConfirm: deleteFromTemplate
            )
    }

    // MARK: - Parts

    @ViewBuilder
    private func answersSheet(_ setting: RecordFieldSetting) -> some View {
        if let template {
            FieldAnswersSheet(
                fieldName: template.name(of: setting), answers: template.quickAnswers(of: setting),
                suggested: template.catalogTags(of: setting), isOwn: template.hasOwnAnswers(setting),
                onSave: { template.setAnswers(setting.key, $0) }, onRestore: { template.restoreAnswers(setting.key) }
            )
        }
    }

    // MARK: - Actions

    /// The models the list's rows need: her product list (read now, for the sheet's name check) and her saved words.
    /// Made by the field, not by its rows: the first product she makes with "New product" had no model to delete it
    /// with, so its Delete asked and then did nothing (seen 2026-11-28).
    private func prepare() async {
        guard let editing else { return }
        if editing.keepsSavedWords, savedWords == nil, let options {
            savedWords = PersonalizationViewModel(options: options, toasts: toasts)
        }
        if editing.keepsProducts, products == nil, let vault {
            let made = ProductsViewModel(repository: vault.repository, toasts: toasts)
            products = made
            await made.loadAsync()
        }
    }

    private func edit(_ target: TreatmentOptionTarget) {
        editTarget = nil
        switch target.owner {
        case .product(let product):
            guard let products else { return }
            // Read again first: a product made on this list since it opened is in the sheet's name check.
            Task {
                await products.loadAsync()
                productEditor = .edit(products.products.first { $0.id == product.id } ?? product)
            }
        case .saved(let option):
            renaming = option
        case .answer(let setting):
            if makeTemplate(for: setting) { answers = setting }
        case .choice(let setting):
            if makeTemplate(for: setting) { fieldEditor = .edit(setting) }
        }
    }

    private func delete(_ target: TreatmentOptionTarget) {
        deleteTarget = nil
        switch target.owner {
        case .product(let product): productDeletion = product
        case .saved(let option): savedDeletion = option
        case .answer, .choice: templateDeletion = target
        }
    }

    /// Record fields' model on her template as it is now, on the field's profession.
    private func makeTemplate(for setting: RecordFieldSetting) -> Bool {
        guard let profile, let editing else { return false }
        let localization = InterfaceLocale.localization
        let catalog = editing.form.formCatalog
            ?? ProfessionCatalog(localization: localization.rawValue, status: "needs_review", entries: [])
        let model = RecordTemplateViewModel(
            profile: profile, catalog: catalog, services: vault?.repository, toasts: toasts
        )
        model.select(setting.profession)
        template = model
        return true
    }

    private func deleteProduct(_ product: Product) {
        guard let products, let editing else { return }
        Task {
            guard await products.delete(product) else { return }
            await editing.form.refreshProducts(fieldKey: editing.field.key)
        }
    }

    /// The product sheet closed: a product renamed or deleted there is followed on this visit.
    private func productsChanged() {
        guard let editing else { return }
        Task { await editing.form.refreshProducts(fieldKey: editing.field.key) }
    }

    private func deleteFromTemplate(_ target: TreatmentOptionTarget) {
        guard let editing else { return }
        Task {
            switch target.owner {
            case .answer: await editing.form.deleteAnswer(target.name, field: editing.field)
            case .choice: await editing.form.deleteChoice(target.name, field: editing.field)
            case .product, .saved: break
            }
        }
    }
}
