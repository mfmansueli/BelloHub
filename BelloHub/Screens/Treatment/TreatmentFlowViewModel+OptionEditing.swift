//
//  TreatmentFlowViewModel+OptionEditing.swift
//  BelloHub
//

import Foundation

/// Edit and Delete of her own options on the visit form's pushed lists (owner, 2026-11-28: anything she can create can
/// be deleted). Each option is kept in one place (`TreatmentOptionOwner`). Her products and saved words are changed
/// from the list through their own screens' models (`TreatmentOptionActions`); her template's answers and choices are
/// deleted here, with the rules Record fields uses (`RecordTemplateEditor`) and the same save
/// (`ProfileService.saveTemplate`). Whatever changed, this visit follows: a deleted option leaves the answer and a
/// renamed one is renamed in it (`TreatmentOptionEdits`). Records already saved keep their words.
extension TreatmentFlowViewModel {
    // MARK: - Owners

    /// Who keeps each of her own options of `field`'s list, by `OptionNameRules.key`. Empty once the record is locked:
    /// nothing on it changes then.
    func optionOwners(for field: TreatmentFormField) -> [String: TreatmentOptionOwner] {
        guard !isLocked else { return [:] }
        let saved = savedContext(for: field).map { options?.options(in: $0) ?? [] } ?? []
        return TreatmentOptionEdits.owners(
            of: field, products: products, setting: profile.template?.fields.first { $0.key == field.key },
            saved: saved
        )
    }

    // MARK: - This visit follows

    /// One of her options was deleted where it is kept: it leaves this visit's answer of `field`.
    func optionDeleted(_ name: String, field: TreatmentFormField) {
        newWords.words[field.key]?.removeAll { OptionNameRules.key($0) == OptionNameRules.key(name) }
        let value = draft.value(for: field.key)
        let updated = TreatmentOptionEdits.removing(name, from: value, input: field.input)
        if updated != value { set(updated, for: field.key) }
    }

    /// One of her options was renamed where it is kept: this visit's answer says the new name.
    func optionRenamed(from old: String, to new: String, field: TreatmentFormField) {
        let value = draft.value(for: field.key)
        let updated = TreatmentOptionEdits.renaming(old, to: new, in: value, input: field.input)
        if updated != value { set(updated, for: field.key) }
    }

    /// Her product list read again, after the product sheet closed or a product was deleted from the list: a product
    /// that is gone leaves this visit's products, a renamed one is renamed in them.
    func refreshProducts(fieldKey: String) async {
        guard let repository, let fresh = try? await repository.products() else { return }
        let before = products
        products = fresh
        productNames = fresh.map(\.name)
        let value = draft.value(for: fieldKey)
        let followed = TreatmentOptionEdits.following(products: before, to: fresh, in: value)
        if followed != value { set(followed, for: fieldKey) }
    }

    // MARK: - Her template

    /// Deletes one quick answer of a written field from her template, as Suggested answers does when she takes it out
    /// (`RecordTemplateEditor.settingAnswers`), then takes its line out of this visit. Returns whether it was saved; a
    /// failure is a toast and changes nothing.
    @discardableResult
    func deleteAnswer(_ name: String, field: TreatmentFormField) async -> Bool {
        let current = fields.first { $0.key == field.key } ?? field
        let template = completedTemplate
        guard let setting = template.fields.first(where: { $0.key == field.key }), setting.kind == .text
        else { return false }
        let updated = RecordTemplateEditor.settingAnswers(
            setting.key, answers: TreatmentOptionEdits.removing(name, from: current.tags), for: setting.profession,
            in: template, now: now()
        )
        guard await writeTemplate(updated) else { return false }
        optionDeleted(name, field: current)
        return true
    }

    /// Deletes one choice of her own field from her template, as the field's sheet does when she takes its line out
    /// (`RecordTemplateEditor.updating`), then unticks it on this visit. A field keeps at least two choices: the last
    /// two stay, and a toast says why.
    @discardableResult
    func deleteChoice(_ name: String, field: TreatmentFormField) async -> Bool {
        let template = completedTemplate
        guard let setting = template.fields.first(where: { $0.key == field.key }), setting.isCustom
        else { return false }
        var edited = RecordFieldDraft(editing: setting)
        edited.optionsText = TreatmentOptionEdits.removing(name, from: setting.options).joined(separator: "\n")
        switch RecordTemplateEditor.updating(
            setting.key, with: edited, in: template, scope: scope(for: setting, in: template), now: now()
        ) {
        case .success(let updated):
            guard await writeTemplate(updated) else { return false }
            optionDeleted(name, field: field)
            return true
        case .failure(let issue):
            toasts.show(
                issue == .tooFewOptions ? TreatmentToast.optionKeepsTwo : RecordTemplateViewModel.saveFailure,
                kind: .problem
            )
            return false
        }
    }

    // MARK: - Private

    /// Her template with what the catalog adds, as Record fields shows and saves it.
    private var completedTemplate: RecordTemplate {
        guard let formCatalog else {
            return profile.template ?? RecordTemplate(fields: [], updatedAt: now())
        }
        return RecordTemplate.completed(
            profile.template, professions: profile.profile?.professions ?? [], catalog: formCatalog, now: now()
        )
    }

    /// The names a field of hers may not take (the catalog's own fields of the profession), as Record fields checks.
    private func scope(for setting: RecordFieldSetting, in template: RecordTemplate) -> RecordTemplateEditor.Scope {
        let names = RecordTemplateEditor.standardFields(in: template, for: setting.profession).compactMap { field in
            formCatalog?.entry(for: field.profession)?.fields.first { $0.key == field.key }?.name
        }
        return RecordTemplateEditor.Scope(profession: setting.profession, reservedNames: names)
    }

    private func writeTemplate(_ template: RecordTemplate) async -> Bool {
        do {
            try await profile.saveTemplate(template)
            buildFieldsKeepingAnswers()
            toasts.announce(TreatmentToast.optionDeleted, haptic: true)
            return true
        } catch {
            toasts.show(RecordTemplateViewModel.saveFailure, kind: .problem)
            return false
        }
    }
}
