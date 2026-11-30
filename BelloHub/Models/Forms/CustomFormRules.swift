//
//  CustomFormRules.swift
//  BelloHub
//

import Foundation

/// The rules of her forms, with no IO and no clock of their own: limits, what a form needs before it is saved or sent,
/// how a question's kind changes its answers, how ranges are edited without gaps, and when an edit saves the next
/// version. One owner for each rule; the builder, the editors, the service and the repositories only call these.
enum CustomFormRules {
    // MARK: - Limits

    /// Whole numbers from 0 up to this per answer and indicator.
    static let maxOptionPoints = 999
    static let maxQuestions = 50
    static let maxOptions = 20
    static let maxIndicators = 6
    static let maxRanges = 8
    static let titleLimit = 80
    static let detailsLimit = 400
    static let questionLimit = 240
    static let optionLimit = 120
    static let indicatorNameLimit = 40
    static let rangeNameLimit = 60
    static let rangeNoteLimit = 400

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

    // MARK: - Points

    /// "Result by points" on. A form that never had an indicator gets one named `firstIndicatorName` ("Total")
    /// with one range from 0; turning it on again keeps what she had.
    static func enablingPoints(_ form: CustomForm, firstIndicatorName: String) -> CustomForm {
        var updated = form
        updated.scoresPoints = true
        if updated.indicators.isEmpty {
            updated.indicators = [FormIndicator(name: firstIndicatorName)]
        }
        return updated
    }

    /// "Result by points" off. Indicators and values stay, so turning it on again restores them.
    static func disablingPoints(_ form: CustomForm) -> CustomForm {
        var updated = form
        updated.scoresPoints = false
        return updated
    }

    static func addingIndicator(_ indicator: FormIndicator, to form: CustomForm) -> CustomForm {
        guard form.indicators.count < maxIndicators, form.indicator(indicator.id) == nil else { return form }
        var updated = form
        updated.indicators.append(indicator)
        return updated
    }

    static func replacingIndicator(_ indicator: FormIndicator, in form: CustomForm) -> CustomForm {
        guard let index = form.indicators.firstIndex(where: { $0.id == indicator.id }) else {
            return addingIndicator(indicator, to: form)
        }
        var updated = form
        updated.indicators[index] = indicator
        return updated
    }

    /// Deletes an indicator and the values every answer gave it. The last indicator of a points form stays: turn
    /// "Result by points" off instead.
    static func canRemoveIndicator(from form: CustomForm) -> Bool {
        form.indicators.count > 1
    }

    static func removingIndicator(_ indicatorID: UUID, from form: CustomForm) -> CustomForm {
        guard canRemoveIndicator(from: form) else { return form }
        var updated = form
        updated.indicators.removeAll { $0.id == indicatorID }
        updated.questions = updated.questions.map { question in
            var question = question
            question.options = question.options.map { option in
                var option = option
                option.removeValues(for: indicatorID)
                return option
            }
            return question
        }
        return updated
    }

    // MARK: - Ranges

    /// Ranges are valid when there is at least one, the first starts at 0 and each starts after the one before. Stored
    /// by starts, they can never leave a gap; the last is "or more".
    static func rangesAreValid(_ ranges: [FormRange]) -> Bool {
        guard let first = ranges.first, first.start == 0, ranges.count <= maxRanges else { return false }
        return zip(ranges, ranges.dropFirst()).allSatisfy { $0.start < $1.start }
    }

    /// "+ Add range": a new last range, starting halfway between the last start and the most the answers can reach
    /// today (at least one point after the last start).
    static func addingRange(to ranges: [FormRange], maxPoints: Int) -> [FormRange] {
        guard ranges.count < maxRanges else { return ranges }
        let lastStart = ranges.last?.start ?? -1
        guard lastStart >= 0 else { return [FormRange(start: 0)] }
        let room = maxPoints - lastStart
        let step = room > 1 ? (room + 1) / 2 : 1
        return ranges + [FormRange(start: lastStart + step)]
    }

    /// Moves where a range starts by `delta` points. The first range always starts at 0, and a start stays after the
    /// one before and before the one after, so ranges never overlap or leave a gap. Out of bounds returns `ranges`.
    static func movingStart(ofRangeAt index: Int, by delta: Int, in ranges: [FormRange]) -> [FormRange] {
        guard index > 0, ranges.indices.contains(index) else { return ranges }
        let start = ranges[index].start + delta
        let afterPrevious = start > ranges[index - 1].start
        let beforeNext = index + 1 >= ranges.count || start < ranges[index + 1].start
        guard afterPrevious, beforeNext else { return ranges }
        var updated = ranges
        updated[index].start = start
        return updated
    }

    /// Whether a start can move by `delta` (the stepper's `-` and `+`).
    static func canMoveStart(ofRangeAt index: Int, by delta: Int, in ranges: [FormRange]) -> Bool {
        movingStart(ofRangeAt: index, by: delta, in: ranges) != ranges
    }

    /// Deletes a range; the one that becomes first starts at 0, so the points it covered go to its neighbour. The
    /// last range left stays.
    static func removingRange(at index: Int, from ranges: [FormRange]) -> [FormRange] {
        guard ranges.count > 1, ranges.indices.contains(index) else { return ranges }
        var updated = ranges
        updated.remove(at: index)
        updated[0].start = 0
        return updated
    }

    // MARK: - Questions

    /// A question after she picks another answer type. Text and number have no answers; yes/no gets the fixed pair,
    /// keeping values it had; a choice coming from text, number or yes/no starts with two empty answers; single and
    /// multiple keep her answers.
    static func withKind(_ kind: FormQuestionKind, _ question: CustomFormQuestion) -> CustomFormQuestion {
        var updated = question
        updated.kind = kind
        switch kind {
        case .text, .number:
            updated.options = []
        case .yesNo:
            updated.options = [FormOption.yesID, FormOption.noID].map { id in
                question.option(id) ?? FormOption(id: id, text: "")
            }
        case .singleChoice, .multipleChoice:
            if !question.kind.hasOwnOptions {
                updated.options = [FormOption(text: ""), FormOption(text: "")]
            }
        }
        return updated
    }

    /// The question as it is saved: words trimmed, blank answers dropped.
    static func cleaned(_ question: CustomFormQuestion) -> CustomFormQuestion {
        var updated = question
        updated.text = trimmed(question.text)
        if question.kind.hasOwnOptions {
            updated.options = question.options.compactMap { option in
                var option = option
                option.text = trimmed(option.text)
                return option.text.isEmpty ? nil : option
            }
        }
        return updated
    }

    static func issue(of question: CustomFormQuestion) -> FormIssue.QuestionProblem? {
        let cleaned = cleaned(question)
        if cleaned.text.isEmpty { return .noText }
        switch cleaned.kind {
        case .singleChoice, .multipleChoice:
            if cleaned.options.count < 2 { return .tooFewOptions }
            if cleaned.options.count > maxOptions { return .tooManyOptions }
            let names = cleaned.options.map { $0.text.lowercased() }
            if Set(names).count != names.count { return .repeatedOption }
        case .yesNo:
            if Set(cleaned.options.map(\.id)) != [FormOption.yesID, FormOption.noID] { return .tooFewOptions }
        case .text, .number:
            break
        }
        return nil
    }

    static func issue(of indicator: FormIndicator) -> FormIssue.IndicatorProblem? {
        if trimmed(indicator.name).isEmpty { return .noName }
        if !rangesAreValid(indicator.ranges) { return .invalidRanges }
        return nil
    }

    // MARK: - Save and send

    /// What stops a save, in the order the builder shows them. A form may be saved with no questions yet.
    static func saveIssues(_ form: CustomForm) -> [FormIssue] {
        var issues: [FormIssue] = []
        if trimmed(form.title).isEmpty { issues.append(.noTitle) }
        if form.questions.count > maxQuestions { issues.append(.tooManyQuestions) }
        for question in form.questions {
            if let problem = issue(of: question) { issues.append(.question(question.id, problem)) }
        }
        if form.scoresPoints {
            if form.indicators.isEmpty { issues.append(.noIndicator) }
            for indicator in form.indicators {
                if let problem = issue(of: indicator) { issues.append(.indicator(indicator.id, problem)) }
            }
        }
        return issues
    }

    /// What stops sending: everything that stops a save, plus a form with no question.
    static func sendIssues(_ form: CustomForm) -> [FormIssue] {
        saveIssues(form) + (form.questions.isEmpty ? [.noQuestions] : [])
    }

    /// The form as it is saved: title, description, questions, indicator and range words trimmed, ranges sorted.
    static func cleaned(_ form: CustomForm) -> CustomForm {
        var updated = form
        updated.title = trimmed(form.title)
        updated.details = trimmed(form.details)
        updated.questions = form.questions.map(cleaned)
        updated.indicators = form.indicators.map { indicator in
            var indicator = indicator
            indicator.name = trimmed(indicator.name)
            indicator.ranges = FormScoring.sortedRanges(indicator.ranges).map { range in
                var range = range
                range.name = trimmed(range.name)
                range.note = trimmed(range.note)
                return range
            }
            return indicator
        }
        return updated
    }

    // MARK: - Versions

    /// The version to store after an edit. The same content (questions, values, ranges) updates the current
    /// version, even a used one (a new title or description). Changed content on a **used** version saves the next
    /// version, unused and dated `now`; the old one stays for the answers given on it. An unused version is edited in
    /// place. Nothing changed returns `current`.
    static func edited(_ current: CustomForm, to draft: CustomForm, now: Date) -> CustomForm {
        let cleanedDraft = cleaned(draft)
        let sameContent = cleanedDraft.content == current.content
        let sameWords = cleanedDraft.title == current.title && cleanedDraft.details == current.details
        if sameContent && sameWords { return current }
        if sameContent || !current.isUsed {
            var updated = current
            updated.title = cleanedDraft.title
            updated.details = cleanedDraft.details
            updated.questions = cleanedDraft.questions
            updated.scoresPoints = cleanedDraft.scoresPoints
            updated.indicators = cleanedDraft.indicators
            updated.updatedAt = now
            return updated
        }
        return CustomForm(
            formID: current.formID, version: current.version + 1, title: cleanedDraft.title,
            details: cleanedDraft.details, questions: cleanedDraft.questions, scoresPoints: cleanedDraft.scoresPoints,
            indicators: cleanedDraft.indicators, templateKey: current.templateKey,
            firstCreatedAt: current.firstCreatedAt, createdAt: now
        )
    }

    /// Whether this edit will save the next version (the builder says so before she saves).
    static func editCreatesVersion(_ current: CustomForm, to draft: CustomForm) -> Bool {
        current.isUsed && cleaned(draft).content != current.content
    }

    /// The version a repository stores when `incoming` arrives over `existing` (the same form and version), or nil
    /// when it must refuse: a used version keeps its content for good. `usedAt` is never cleared, so an old copy
    /// saved from another phone cannot unlock it. Both repository implementations ask this: one owner.
    static func merged(_ incoming: CustomForm, over existing: CustomForm?) -> CustomForm? {
        guard let existing else { return incoming }
        if existing.isUsed && existing.content != incoming.content { return nil }
        var merged = incoming
        merged.usedAt = [existing.usedAt, incoming.usedAt].compactMap(\.self).min()
        return merged
    }

    /// The version marked used (the first link for it was made). Already used keeps its first date.
    static func markingUsed(_ form: CustomForm, now: Date) -> CustomForm {
        guard form.usedAt == nil else { return form }
        var updated = form
        updated.usedAt = now
        return updated
    }

    /// The latest version of each form, in the order the forms were first made.
    static func currentVersions(of versions: [CustomForm]) -> [CustomForm] {
        Dictionary(grouping: versions, by: \.formID).values
            .compactMap { $0.max { $0.version < $1.version } }
            .sorted { ($0.firstCreatedAt, $0.formID.uuidString) < ($1.firstCreatedAt, $1.formID.uuidString) }
    }

    /// One stored version, for reading an answer against the questions it was given on.
    static func version(_ version: Int, of formID: UUID, in versions: [CustomForm]) -> CustomForm? {
        versions.first { $0.formID == formID && $0.version == version }
    }

    // MARK: - Private

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
