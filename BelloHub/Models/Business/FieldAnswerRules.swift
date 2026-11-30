//
//  FieldAnswerRules.swift
//  BelloHub
//

import Foundation

/// The answers one field of her template offers, as "Respostas salvas" and the field editor change them (D130): add,
/// rename, reorder, archive, restore and delete. Pure functions from one `RecordTemplate` to the next; the one owner of
/// these rules, read by `SavedAnswersViewModel` and `RecordTemplateViewModel`.
///
/// A written field's answers are its quick answers (`RecordFieldSetting.quickAnswers`): the profession's until she
/// changes one, hers after (`replacesCatalogAnswers`). A choice field's answers are its options, and a choice needs at
/// least `RecordTemplateEditor.minimumOptions` active ones, so archiving or deleting past that is refused. Records keep
/// the words they were written with: nothing here touches a saved record.
enum FieldAnswerRules {
    /// Why a change to a field's answers was refused.
    enum Problem: Error, Equatable, Sendable {
        case empty
        case tooLong
        /// Another answer of the field has this name (ignoring case and accents); it carries that answer.
        case duplicate(String)
        /// A choice field would be left with fewer than two answers to pick from.
        case tooFew
        /// A choice field already has the most answers it can hold.
        case tooMany
        /// The field is not in the template (another device deleted it).
        case notFound
    }

    /// Which field of the template a change is for, and the profession's answers for it (a written catalog field
    /// offers those until she changes them).
    struct Target: Equatable, Sendable {
        let profession: ProfessionID
        let key: String
        var catalogTags: [String] = []
    }

    /// The answers offered now, in her order.
    static func active(_ field: RecordFieldSetting, catalogTags: [String]) -> [String] {
        switch field.kind {
        case .text: field.quickAnswers(catalogTags: catalogTags)
        case .choice, .multiChoice: field.options
        case .number, .yesNo: []
        }
    }

    /// Whether the field has a list of answers at all (a number is typed, yes or no is fixed).
    static func hasAnswers(_ kind: RecordFieldKind) -> Bool {
        kind == .text || kind.hasOptions
    }

    /// The longest answer: a choice keeps the editor's limit, a written field's quick answers the saved-word limit.
    static func maximumLength(of kind: RecordFieldKind) -> Int {
        kind.hasOptions ? RecordTemplateEditor.maximumOptionLength : OptionNameRules.maxLength
    }

    static func adding(
        _ name: String, to target: Target, in template: RecordTemplate, now: Date
    ) -> Result<RecordTemplate, Problem> {
        change(target, in: template, now: now) { field, active in
            let cleaned = try validated(name, kind: field.kind, among: active + field.archivedOptions)
            if field.kind.hasOptions, active.count >= RecordTemplateEditor.maximumOptions { throw Problem.tooMany }
            return active + [cleaned]
        }
    }

    static func renaming(
        _ old: String, to name: String, of target: Target, in template: RecordTemplate, now: Date
    ) -> Result<RecordTemplate, Problem> {
        change(target, in: template, now: now) { field, active in
            guard let index = active.firstIndex(of: old) else { throw Problem.notFound }
            let others = active.enumerated().filter { $0.offset != index }.map(\.element) + field.archivedOptions
            let cleaned = try validated(name, kind: field.kind, among: others)
            var next = active
            next[index] = cleaned
            return next
        }
    }

    static func moving(
        in target: Target, from source: IndexSet, to destination: Int, template: RecordTemplate, now: Date
    ) -> Result<RecordTemplate, Problem> {
        change(target, in: template, now: now) { _, active in
            active.movingElements(at: source, to: destination)
        }
    }

    /// The answer leaves what the visit offers and waits under "Arquivadas".
    static func archiving(
        _ answer: String, of target: Target, in template: RecordTemplate, now: Date
    ) -> Result<RecordTemplate, Problem> {
        change(target, in: template, now: now) { field, active in
            guard active.contains(answer) else { throw Problem.notFound }
            let next = active.filter { $0 != answer }
            if field.kind.hasOptions, next.count < RecordTemplateEditor.minimumOptions { throw Problem.tooFew }
            field.archivedOptions.append(answer)
            return next
        }
    }

    /// An archived answer offered again, at the end of the list.
    static func restoring(
        _ answer: String, of target: Target, in template: RecordTemplate, now: Date
    ) -> Result<RecordTemplate, Problem> {
        change(target, in: template, now: now) { field, active in
            guard field.archivedOptions.contains(answer) else { throw Problem.notFound }
            field.archivedOptions.removeAll { $0 == answer }
            if OptionNameRules.match(answer, in: active) != nil { return active }
            return active + [answer]
        }
    }

    /// The answer gone from the field, active or archived. What records hold stays.
    static func deleting(
        _ answer: String, of target: Target, in template: RecordTemplate, now: Date
    ) -> Result<RecordTemplate, Problem> {
        change(target, in: template, now: now) { field, active in
            if field.archivedOptions.contains(answer) {
                field.archivedOptions.removeAll { $0 == answer }
                return active
            }
            guard active.contains(answer) else { throw Problem.notFound }
            let next = active.filter { $0 != answer }
            if field.kind.hasOptions, next.count < RecordTemplateEditor.minimumOptions { throw Problem.tooFew }
            return next
        }
    }

    // MARK: - Helpers

    private static func validated(_ name: String, kind: RecordFieldKind, among existing: [String]) throws -> String {
        let cleaned = OnboardingRules.cleaned(name)
        guard !cleaned.isEmpty else { throw Problem.empty }
        guard cleaned.count <= maximumLength(of: kind) else { throw Problem.tooLong }
        if let match = OptionNameRules.match(cleaned, in: existing) { throw Problem.duplicate(match) }
        return cleaned
    }

    /// Applies `edit` to the field's active answers and writes them back the way its kind keeps them.
    private static func change(
        _ target: Target, in template: RecordTemplate, now: Date,
        _ edit: (inout RecordFieldSetting, [String]) throws -> [String]
    ) -> Result<RecordTemplate, Problem> {
        guard let index = template.fields.firstIndex(where: {
            $0.profession == target.profession && $0.key == target.key
        }),
              hasAnswers(template.fields[index].kind) else { return .failure(.notFound) }
        var field = template.fields[index]
        let before = active(field, catalogTags: target.catalogTags)
        do {
            let next = try edit(&field, before)
            if next != before {
                field.options = next
                if field.kind == .text { field.replacesCatalogAnswers = true }
            }
        } catch let problem as Problem {
            return .failure(problem)
        } catch {
            return .failure(.notFound)
        }
        guard field != template.fields[index] else { return .success(template) }
        var updated = template
        updated.fields[index] = field
        updated.updatedAt = now
        return .success(updated)
    }
}
