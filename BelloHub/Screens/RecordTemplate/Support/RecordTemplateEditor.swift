//
//  RecordTemplateEditor.swift
//  BelloHub
//

import Foundation

/// Every change she can make to her record template (6.13), as pure functions from one `RecordTemplate` to the next.
/// The ViewModel only calls them and saves the result; the rules live here and nowhere else (CLAUDE.md section 2):
/// which names are accepted, how many fields of her own a profession can hold, how options are read, where a new
/// field goes, and how the template is topped up when the catalog has fields it does not yet know.
///
/// Nothing here deletes data a treatment record holds. The record keeps its own values keyed by the field's `key`;
/// switching a field off or deleting a custom one only changes what the form asks next time, and a `custom-<uuid>` key
/// is never reused for another field.
enum RecordTemplateEditor {
    static let maximumNameLength = 40
    /// Fields of her own, per profession.
    static let maximumCustomFields = 30
    static let minimumOptions = 2
    static let maximumOptions = 12
    static let maximumOptionLength = 40
    static let maximumUnitLength = 12

    /// Which profession a field belongs to, and the names of that profession's catalog fields (in the business
    /// language), which a field of hers may not repeat.
    struct Scope: Equatable, Sendable {
        let profession: ProfessionID
        let reservedNames: [String]
        /// Where a new field goes: on every visit or on the client's record (D130).
        var place = RecordFieldPlace.visit
    }

    // MARK: - Reading

    /// The catalog's fields of a profession, in the order they are asked.
    static func standardFields(in template: RecordTemplate, for profession: ProfessionID) -> [RecordFieldSetting] {
        template.fields(for: profession).filter { !$0.isCustom }
    }

    /// The visit fields she added to a profession, in the order she arranged them.
    static func customFields(in template: RecordTemplate, for profession: ProfessionID) -> [RecordFieldSetting] {
        template.fields(for: profession).filter(\.isCustom)
    }

    /// Her fields of one place for a profession: the visit fields she added, or her client fields (all hers).
    static func ownFields(
        in template: RecordTemplate, for profession: ProfessionID, place: RecordFieldPlace
    ) -> [RecordFieldSetting] {
        switch place {
        case .visit: customFields(in: template, for: profession)
        case .client: template.clientFields(for: profession)
        }
    }

    // MARK: - Switches

    /// A field switched on or off. A key the template does not have changes nothing.
    static func setting(
        _ key: String, on: Bool, for profession: ProfessionID, in template: RecordTemplate, now: Date
    ) -> RecordTemplate {
        var updated = template
        guard let index = updated.fields.firstIndex(where: { $0.profession == profession && $0.key == key }),
              updated.fields[index].isOn != on else { return template }
        updated.fields[index].isOn = on
        updated.updatedAt = now
        return updated
    }

    /// A field marked as needed (or not) to finalize a record. Drafts never need it.
    static func settingRequired(
        _ key: String, required: Bool, for profession: ProfessionID, in template: RecordTemplate, now: Date
    ) -> RecordTemplate {
        updatingField(key, for: profession, in: template, now: now) { $0.isRequired = required }
    }

    /// The services a field is asked for; empty means every service. Duplicates are dropped, her order kept.
    static func settingServices(
        _ key: String, serviceIDs: [UUID], for profession: ProfessionID, in template: RecordTemplate, now: Date
    ) -> RecordTemplate {
        var seen: Set<UUID> = []
        let unique = serviceIDs.filter { seen.insert($0).inserted }
        return updatingField(key, for: profession, in: template, now: now) { $0.serviceIDs = unique }
    }

    /// A written field's quick answers set to `answers` (SET-23): the profession's she keeps and any she added, in her
    /// order. An empty list means none at all, not the profession's again; `restoringAnswers` brings those back.
    static func settingAnswers(
        _ key: String, answers: [String], for profession: ProfessionID, in template: RecordTemplate, now: Date
    ) -> RecordTemplate {
        let unique = OptionNameRules.unique(answers.map(OnboardingRules.cleaned).filter { !$0.isEmpty })
        return updatingField(key, for: profession, in: template, now: now) {
            guard $0.kind == .text else { return }
            $0.options = unique
            $0.replacesCatalogAnswers = true
        }
    }

    /// A written field back on the profession's quick answers, as the catalog has them.
    static func restoringAnswers(
        _ key: String, for profession: ProfessionID, in template: RecordTemplate, now: Date
    ) -> RecordTemplate {
        updatingField(key, for: profession, in: template, now: now) {
            $0.options = []
            $0.replacesCatalogAnswers = false
        }
    }

    private static func updatingField(
        _ key: String, for profession: ProfessionID, in template: RecordTemplate, now: Date,
        _ change: (inout RecordFieldSetting) -> Void
    ) -> RecordTemplate {
        guard let index = template.fields.firstIndex(where: { $0.profession == profession && $0.key == key })
        else { return template }
        var updated = template
        change(&updated.fields[index])
        guard updated.fields[index] != template.fields[index] else { return template }
        updated.updatedAt = now
        return updated
    }

    /// An intake item switched on or off. An item the template has no entry for yet gets one.
    static func settingIntake(
        _ item: IntakeItem, on: Bool, for profession: ProfessionID, in template: RecordTemplate, now: Date
    ) -> RecordTemplate {
        var updated = template
        if let index = updated.intake.firstIndex(where: { $0.profession == profession && $0.item == item }) {
            guard updated.intake[index].isOn != on else { return template }
            updated.intake[index].isOn = on
        } else {
            updated.intake.append(IntakeSetting(profession: profession, item: item, isOn: on))
        }
        updated.updatedAt = now
        return updated
    }

    // MARK: - Fields of her own

    /// The options she typed: one per line, whitespace collapsed, blank lines dropped and a repeat (ignoring case and
    /// accents) dropped, so "Matte" and "matte" are one option.
    static func parseOptions(_ text: String) -> [String] {
        var options: [String] = []
        var seen: Set<String> = []
        for line in text.split(whereSeparator: \.isNewline) {
            let option = OnboardingRules.cleaned(String(line))
            guard !option.isEmpty, seen.insert(OnboardingRules.comparisonKey(option)).inserted else { continue }
            options.append(option)
        }
        return options
    }

    /// The first thing wrong with `draft`, or nil when it can be saved. `key` is the field being edited: its own name
    /// does not count as taken, and the limit only applies to a new field.
    static func issue(
        in draft: RecordFieldDraft, template: RecordTemplate, scope: Scope, editing key: String? = nil
    ) -> RecordFieldIssue? {
        let editedField = key.flatMap { key in
            template.fields.first { $0.profession == scope.profession && $0.key == key }
        }
        if key != nil, editedField == nil { return .notFound }
        let place = editedField?.place ?? scope.place
        if key == nil, ownFields(in: template, for: scope.profession, place: place).count >= maximumCustomFields {
            return .limitReached
        }

        // A catalog field keeps the catalog's name: only its answers, switches and services change.
        if editedField.map({ !$0.isCustom }) != true,
           let problem = nameIssue(draft.name, template: template, scope: scope, editing: key) {
            return problem
        }

        if draft.kind.hasOptions {
            let options = draft.options
            if options.contains(where: { $0.count > maximumOptionLength }) { return .optionTooLong }
            if options.count > maximumOptions { return .tooManyOptions }
            if options.count < minimumOptions { return .tooFewOptions }
        } else if draft.kind == .text, draft.options.contains(where: { $0.count > OptionNameRules.maxLength }) {
            return .optionTooLong
        }
        if draft.kind == .number, OnboardingRules.cleaned(draft.unit).count > maximumUnitLength { return .unitTooLong }
        return nil
    }

    private static func nameIssue(
        _ raw: String, template: RecordTemplate, scope: Scope, editing key: String?
    ) -> RecordFieldIssue? {
        let name = OnboardingRules.cleaned(raw)
        if name.isEmpty { return .nameEmpty }
        if name.count > maximumNameLength { return .nameTooLong }
        let hers = template.fields.filter { $0.profession == scope.profession && $0.isCustom && $0.key != key }
        let taken = scope.reservedNames + hers.compactMap(\.customName)
        if OnboardingRules.acceptedName(name, existing: taken) == nil { return .nameTaken }
        return nil
    }

    /// The template with a new field of hers added, switched on, after the last field of the profession. The key is
    /// `custom-<uuid>`, built from `makeID`, and stays the same for the life of the field.
    static func adding(
        _ draft: RecordFieldDraft, to template: RecordTemplate, scope: Scope, makeID: () -> UUID, now: Date
    ) -> Result<RecordTemplate, RecordFieldIssue> {
        if let problem = issue(in: draft, template: template, scope: scope) { return .failure(problem) }
        let isVisit = scope.place == .visit
        let field = RecordFieldSetting(
            profession: scope.profession,
            key: RecordFieldSetting.customKeyPrefix + makeID().uuidString.lowercased(),
            customName: OnboardingRules.cleaned(draft.name),
            isOn: isVisit ? draft.isOn : true,
            kind: draft.kind,
            options: FieldAnswerRules.hasAnswers(draft.kind) ? draft.options : [],
            unit: draft.kind == .number ? unit(of: draft) : nil,
            isRequired: isVisit && draft.isRequired,
            serviceIDs: isVisit ? unique(draft.serviceIDs) : [],
            place: scope.place,
            showsInImportant: !isVisit && draft.showsInImportant
        )
        var updated = template
        let ofProfession = updated.fields.indices.filter { updated.fields[$0].profession == scope.profession }
        updated.fields.insert(field, at: (ofProfession.last ?? updated.fields.indices.last ?? -1) + 1)
        updated.updatedAt = now
        return .success(updated)
    }

    /// A field of hers renamed, with new options or a new unit. Its kind and key stay: changing how a field is filled
    /// would make what saved records hold for it mean something else.
    ///
    /// A catalog field (D130) keeps its name and kind too; what changes is its answers (`catalogTags` are the
    /// profession's: keeping exactly those leaves the field on them), "Em uso", "Necessário" and "Aparece em". An
    /// answer she brings back by typing it again leaves "Arquivadas".
    static func updating(
        _ key: String, with draft: RecordFieldDraft, in template: RecordTemplate, scope: Scope, now: Date,
        catalogTags: [String] = []
    ) -> Result<RecordTemplate, RecordFieldIssue> {
        guard let index = template.fields.firstIndex(where: { $0.profession == scope.profession && $0.key == key })
        else { return .failure(.notFound) }
        let current = template.fields[index]
        var effective = draft
        effective.kind = current.kind
        if let problem = issue(in: effective, template: template, scope: scope, editing: key) {
            return .failure(problem)
        }
        var field = current
        if current.isCustom {
            field.customName = OnboardingRules.cleaned(draft.name)
            field.options = FieldAnswerRules.hasAnswers(current.kind) ? effective.options : []
            field.unit = current.kind == .number ? unit(of: effective) : nil
        } else if current.kind == .text, effective.options != current.quickAnswers(catalogTags: catalogTags) {
            field.options = effective.options
            field.replacesCatalogAnswers = true
        }
        field.archivedOptions.removeAll { OptionNameRules.match($0, in: effective.options) != nil }
        if current.place == .visit {
            field.isOn = draft.isOn
            field.isRequired = draft.isRequired
            field.serviceIDs = unique(draft.serviceIDs)
        } else {
            field.showsInImportant = draft.showsInImportant
        }
        guard field != current else { return .success(template) }
        var updated = template
        updated.fields[index] = field
        updated.updatedAt = now
        return .success(updated)
    }

    /// The template without one of her fields. The catalog's fields cannot be removed, only switched off.
    static func removing(
        _ key: String, for profession: ProfessionID, from template: RecordTemplate, now: Date
    ) -> RecordTemplate {
        var updated = template
        updated.fields.removeAll { $0.profession == profession && $0.key == key && $0.isCustom }
        guard updated.fields.count != template.fields.count else { return template }
        updated.updatedAt = now
        return updated
    }

    /// Her own fields rearranged. `source` and `destination` follow `onMove` over the list `customFields` returns; the
    /// catalog's fields keep their place.
    static func movingCustomFields(
        from source: IndexSet, to destination: Int, for profession: ProfessionID, in template: RecordTemplate,
        now: Date
    ) -> RecordTemplate {
        let custom = customFields(in: template, for: profession)
        let rearranged = custom.movingElements(at: source, to: destination)
        guard rearranged != custom else { return template }
        var updated = template
        var next = rearranged.makeIterator()
        for index in updated.fields.indices where updated.fields[index].profession == profession
            && updated.fields[index].isCustom {
            if let field = next.next() { updated.fields[index] = field }
        }
        updated.updatedAt = now
        return updated
    }

    /// Fields rearranged within one list the screen shows (`keys`, in its order: the visit fields in use, or her
    /// client fields). `source` and `destination` follow `onMove` over that list; every other field keeps its place,
    /// and the moved ones take the slots the list held, so the visit form asks them in the new order.
    static func movingFields(
        _ ids: [String], from source: IndexSet, to destination: Int, in template: RecordTemplate, now: Date
    ) -> RecordTemplate {
        let rearranged = ids.movingElements(at: source, to: destination)
        guard rearranged != ids else { return template }
        let slots = template.fields.indices.filter { ids.contains(template.fields[$0].id) }
        let byID = Dictionary(
            slots.map { (template.fields[$0].id, template.fields[$0]) }, uniquingKeysWith: { first, _ in first }
        )
        let moved = rearranged.compactMap { byID[$0] }
        guard moved.count == slots.count else { return template }
        var updated = template
        for (slot, field) in zip(slots, moved) { updated.fields[slot] = field }
        updated.updatedAt = now
        return updated
    }

    // MARK: - Completing

    /// The template completed with what the catalog added (`RecordTemplate.completed`, shared with the visit form).
    static func completed(
        _ template: RecordTemplate?, professions: [ProfessionID], catalog: ProfessionCatalog, now: Date
    ) -> RecordTemplate {
        RecordTemplate.completed(template, professions: professions, catalog: catalog, now: now)
    }

    // MARK: - Helpers

    /// Her services once each, in her order.
    private static func unique(_ ids: [UUID]) -> [UUID] {
        var seen: Set<UUID> = []
        return ids.filter { seen.insert($0).inserted }
    }

    /// The unit of a number field: cleaned, nil when she left it blank.
    private static func unit(of draft: RecordFieldDraft) -> String? {
        let cleaned = OnboardingRules.cleaned(draft.unit)
        return cleaned.isEmpty ? nil : cleaned
    }
}
