//
//  CustomFormRules+Copies.swift
//  BelloHub
//

import Foundation

extension CustomFormRules {
    // MARK: - New forms

    /// A blank form: version 1, no questions, no points.
    static func blank(formID: UUID = UUID(), now: Date) -> CustomForm {
        CustomForm(formID: formID, title: "", createdAt: now)
    }

    /// Her own copy of a template: new ids for the form and everything in it, version 1, unused. The template stays
    /// as it was ("Use makes a copy of yours to adjust").
    static func copy(of template: CustomForm, templateKey: String?, formID: UUID = UUID(), now: Date) -> CustomForm {
        var indicatorIDs: [UUID: UUID] = [:]
        let indicators = template.indicators.map { indicator in
            let newID = UUID()
            indicatorIDs[indicator.id] = newID
            return FormIndicator(id: newID, name: indicator.name, ranges: indicator.ranges.map {
                FormRange(start: $0.start, name: $0.name, note: $0.note)
            })
        }
        let questions = template.questions.map { question in
            CustomFormQuestion(
                text: question.text, kind: question.kind, isRequired: question.isRequired,
                options: question.options.map { option in
                    let values = option.values.compactMap { value in
                        indicatorIDs[value.indicatorID].map { FormOptionValue(indicatorID: $0, points: value.points) }
                    }
                    return FormOption(id: option.isYesNo ? option.id : UUID(), text: option.text, values: values)
                }
            )
        }
        return CustomForm(
            formID: formID, title: template.title, details: template.details, questions: questions,
            scoresPoints: template.scoresPoints, indicators: indicators, templateKey: templateKey, createdAt: now
        )
    }

    /// Her own copy of one of her forms, to change freely: new ids, version 1, no answers and no links. The name says
    /// it is another one ("Skin follow-up 2").
    static func duplicate(of form: CustomForm, existingTitles: [String], now: Date) -> CustomForm {
        var copy = copy(of: form, templateKey: form.templateKey, now: now)
        copy.title = duplicateTitle(form.title, existing: existingTitles)
        return copy
    }

    /// The title with the next free number, never longer than a title may be.
    static func duplicateTitle(_ title: String, existing: [String]) -> String {
        let words = title.split(separator: " ")
        let numbered = words.count > 1 && words.last.flatMap { Int($0) }.map { $0 > 1 && $0 < 100 } == true
        let base = numbered ? words.dropLast().joined(separator: " ") : trimmed(title)
        let taken = Set(existing.map { trimmed($0).lowercased() })
        var number = 2
        while true {
            let suffix = " \(number)"
            let candidate = String(base.prefix(titleLimit - suffix.count)) + suffix
            if !taken.contains(candidate.lowercased()) { return candidate }
            number += 1
        }
    }

    // MARK: - Order

    /// The questions with those at `offsets` moved to `destination` (the list's own contract). Ids are kept, so points,
    /// drafts and comparisons still find each question.
    static func movingQuestions(_ form: CustomForm, from offsets: IndexSet, to destination: Int) -> CustomForm {
        var updated = form
        updated.questions = form.questions.movingElements(at: offsets, to: destination)
        return updated
    }

    /// A copy of a question right after it, with ids of its own and the same words and points.
    static func duplicatingQuestion(_ id: UUID, in form: CustomForm) -> CustomForm {
        guard form.questions.count < maxQuestions,
              let index = form.questions.firstIndex(where: { $0.id == id }) else { return form }
        let source = form.questions[index]
        let options = source.options.map { option in
            FormOption(id: option.isYesNo ? option.id : UUID(), text: option.text, values: option.values)
        }
        var updated = form
        updated.questions.insert(
            CustomFormQuestion(
                text: source.text, kind: source.kind, isRequired: source.isRequired, options: options,
                photo: source.photo, file: source.file
            ),
            at: index + 1
        )
        return updated
    }

    // MARK: - Archive

    /// Archived. Content, versions, answers and links stay as they are.
    static func archived(_ form: CustomForm, at date: Date) -> CustomForm {
        var updated = form
        updated.archivedAt = date
        updated.archiveChangedAt = date
        return updated
    }

    /// Brought back. Never dated before the archiving it undoes, even when another iPhone's clock is ahead.
    static func restored(_ form: CustomForm, at date: Date) -> CustomForm {
        var updated = form
        updated.archivedAt = nil
        updated.archiveChangedAt = max(date, archiveDate(of: form))
        return updated
    }

    /// `form` with the archive state that changed last, its own or `other`'s: a copy made before she archived the form
    /// never brings it back, and one made before she brought it back never archives it again.
    static func takingArchive(of other: CustomForm, into form: CustomForm) -> CustomForm {
        guard archiveDate(of: other) > archiveDate(of: form) else { return form }
        var updated = form
        updated.archivedAt = other.archivedAt
        updated.archiveChangedAt = other.archiveChangedAt
        return updated
    }

    private static func archiveDate(of form: CustomForm) -> Date {
        form.archiveChangedAt ?? form.archivedAt ?? .distantPast
    }
}
