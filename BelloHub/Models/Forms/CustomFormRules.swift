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
    /// The caps of a published form, the server's `FORM` (contracts/forms.ts): change them together. Form import
    /// fidelity (C9): a real anamnesis fits, 150 questions (sections not counted) of up to 500 characters.
    static let maxQuestions = 150
    static let maxOptions = 30
    static let maxIndicators = 6
    static let maxRanges = 8
    static let titleLimit = 120
    static let detailsLimit = 1000
    static let questionLimit = 500
    static let optionLimit = 200
    static let indicatorNameLimit = 40
    static let rangeNameLimit = 60
    static let rangeNoteLimit = 400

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
        case .photoRequest, .fileRequest, .section, .signature:
            updated.options = []
        }
        if kind != .text { updated.input = nil }
        if !kind.hasOptions { updated.asksDetails = false }
        if kind == .section { updated.isRequired = false }
        return FormRequestRules.normalized(updated)
    }

    /// The question as it is saved: words trimmed, blank answers dropped.
    static func cleaned(_ question: CustomFormQuestion) -> CustomFormQuestion {
        var updated = FormRequestRules.normalized(question)
        updated.text = trimmed(question.text)
        if let details = updated.photo?.details { updated.photo?.details = FormRequestRules.cleanedDetails(details) }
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
        if cleaned.text.utf16.count > textLimit(of: cleaned.kind) { return .tooLong }
        if cleaned.options.contains(where: { $0.text.utf16.count > optionLimit }) { return .optionTooLong }
        switch cleaned.kind {
        case .singleChoice, .multipleChoice:
            if cleaned.options.count < 2 { return .tooFewOptions }
            if cleaned.options.count > maxOptions { return .tooManyOptions }
            let names = cleaned.options.map { $0.text.lowercased() }
            if Set(names).count != names.count { return .repeatedOption }
        case .yesNo:
            if Set(cleaned.options.map(\.id)) != [FormOption.yesID, FormOption.noID] { return .tooFewOptions }
        case .text, .number, .photoRequest, .fileRequest, .section, .signature:
            break
        }
        return nil
    }

    static func issue(of indicator: FormIndicator, maxPoints: Int) -> FormIssue.IndicatorProblem? {
        if trimmed(indicator.name).isEmpty { return .noName }
        if !rangesAreValid(indicator.ranges) { return .invalidRanges }
        if !unreachableRangeIDs(indicator.ranges, maxPoints: maxPoints).isEmpty { return .unreachableRange }
        return nil
    }

    /// The ranges nobody can land in: they start above the most the answers add up to. While no answer adds points
    /// yet there is nothing to say (she may name the ranges first).
    static func unreachableRangeIDs(_ ranges: [FormRange], maxPoints: Int) -> Set<UUID> {
        guard maxPoints > 0 else { return [] }
        return Set(ranges.filter { $0.start > maxPoints }.map(\.id))
    }

    /// The ranges no answers add up to exactly, though they start within reach: between two totals, or below the least
    /// the required questions give. Said, never a reason not to save.
    static func emptyRangeIDs(_ ranges: [FormRange], possiblePoints: Set<Int>?) -> Set<UUID> {
        guard let possiblePoints, let most = possiblePoints.max(), most > 0 else { return [] }
        let sorted = FormScoring.sortedRanges(ranges)
        let landed = Set(possiblePoints.compactMap { FormScoring.rangeIndex(for: $0, in: sorted) })
        return Set(sorted.enumerated().filter { !landed.contains($0.offset) && $0.element.start <= most }
            .map(\.element.id))
    }

    /// What to tell her about an indicator before she sends, without stopping the save.
    static func caution(about indicator: FormIndicator, in questions: [CustomFormQuestion]) -> FormIssue.Caution? {
        if FormScoring.maxPoints(for: indicator.id, in: questions) == 0 { return .noPoints }
        let possible = FormScoring.possiblePoints(for: indicator.id, in: questions)
        return emptyRangeIDs(indicator.ranges, possiblePoints: possible).isEmpty ? nil : .emptyRange
    }

    // MARK: - Save and send

    /// What stops a save, in the order the builder shows them. A saved form can always be sent; one with no question
    /// yet stays a draft.
    static func saveIssues(_ form: CustomForm) -> [FormIssue] {
        var issues: [FormIssue] = []
        if trimmed(form.title).isEmpty { issues.append(.noTitle) }
        // A consent is its words: no questions, no points (D188, G).
        if form.kind == .consent { return issues + consentIssues(form.consent) }
        issues += sizeIssues(form)
        if FormRequestRules.itemCount(of: form.questions) > FormRequestRules.maxItemsPerForm {
            issues.append(.tooManyItems)
        }
        for question in form.questions {
            if let problem = issue(of: question) { issues.append(.question(question.id, problem)) }
        }
        if form.scoresPoints { issues += pointsIssues(form) }
        return issues
    }

    private static func consentIssues(_ consent: FormConsentText?) -> [FormIssue] {
        guard let consent, !consent.isEmpty else { return [.noConsentText] }
        return consent.text.count > FormConsentText.maxCharacters ? [.consentTooLong] : []
    }

    private static func pointsIssues(_ form: CustomForm) -> [FormIssue] {
        var issues: [FormIssue] = form.indicators.isEmpty ? [.noIndicator] : []
        for indicator in form.indicators {
            let most = FormScoring.maxPoints(for: indicator.id, in: form.questions)
            if let problem = issue(of: indicator, maxPoints: most) {
                issues.append(.indicator(indicator.id, problem))
            }
        }
        return issues
    }

    /// The form as it is saved: title, description, questions, indicator and range words trimmed, ranges sorted.
    static func cleaned(_ form: CustomForm) -> CustomForm {
        var updated = form
        updated.title = trimmed(form.title)
        updated.details = trimmed(form.details)
        updated.questions = form.questions.map(cleaned)
        updated.consent = form.consent.map { FormConsentText(text: $0.text, asksSelfie: $0.asksSelfie) }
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
    /// place. Nothing changed returns `current`. A draft begun on an older version (`baseVersion`; another iPhone saved
    /// one meanwhile) never replaces what it has not seen: it is the next version.
    static func edited(
        _ current: CustomForm, to draft: CustomForm, basedOn baseVersion: Int? = nil, now: Date
    ) -> CustomForm {
        let cleanedDraft = cleaned(draft)
        let sameContent = cleanedDraft.content == current.content
        let sameWords = cleanedDraft.title == current.title && cleanedDraft.details == current.details
        if sameContent && sameWords { return current }
        if !isBehind(current, baseVersion), sameContent || !current.isUsed {
            var updated = current
            updated.title = cleanedDraft.title
            updated.details = cleanedDraft.details
            updated.questions = cleanedDraft.questions
            updated.scoresPoints = cleanedDraft.scoresPoints
            updated.indicators = cleanedDraft.indicators
            updated.kind = cleanedDraft.kind
            updated.consent = cleanedDraft.consent
            updated.updatedAt = now
            return updated
        }
        return CustomForm(
            formID: current.formID, version: current.version + 1, title: cleanedDraft.title,
            details: cleanedDraft.details, questions: cleanedDraft.questions, scoresPoints: cleanedDraft.scoresPoints,
            indicators: cleanedDraft.indicators, templateKey: current.templateKey,
            firstCreatedAt: current.firstCreatedAt, createdAt: now, archivedAt: current.archivedAt,
            archiveChangedAt: current.archiveChangedAt, kind: cleanedDraft.kind, consent: cleanedDraft.consent
        )
    }

    /// Whether the draft, as it would be saved, differs from `base` in its words or its content.
    static func differs(_ draft: CustomForm, from base: CustomForm) -> Bool {
        let lhs = cleaned(draft)
        let rhs = cleaned(base)
        return lhs.title != rhs.title || lhs.details != rhs.details || lhs.content != rhs.content
    }

    /// Whether this edit will save the next version (the builder says so before she saves).
    static func editCreatesVersion(
        _ current: CustomForm, to draft: CustomForm, basedOn baseVersion: Int? = nil
    ) -> Bool {
        if isBehind(current, baseVersion) { return differs(draft, from: current) }
        return current.isUsed && cleaned(draft).content != current.content
    }

    private static func isBehind(_ current: CustomForm, _ baseVersion: Int?) -> Bool {
        baseVersion.map { $0 < current.version } ?? false
    }

    /// The version a repository stores when `incoming` arrives over `existing` (the same form and version), or nil
    /// when it must refuse: a used version keeps its content for good. `usedAt` is never cleared, so an old copy
    /// saved from another phone cannot unlock it, and the archive state is the one that changed last. Both repository
    /// implementations ask this: one owner.
    static func merged(_ incoming: CustomForm, over existing: CustomForm?) -> CustomForm? {
        guard let existing else { return incoming }
        if existing.isUsed && existing.content != incoming.content { return nil }
        var merged = incoming
        merged.usedAt = [existing.usedAt, incoming.usedAt].compactMap(\.self).min()
        return takingArchive(of: existing, into: merged)
    }

    /// The version marked used (the first link for it was made). Already used keeps its first date.
    static func markingUsed(_ form: CustomForm, now: Date) -> CustomForm {
        guard form.usedAt == nil else { return form }
        var updated = form
        updated.usedAt = now
        return updated
    }

    /// The latest version of each form, in the order the forms were first made, archived as she last left the form:
    /// a version saved by an iPhone that did not know it was archived does not bring it back.
    static func currentVersions(of versions: [CustomForm]) -> [CustomForm] {
        Dictionary(grouping: versions, by: \.formID).values
            .compactMap { versions in
                let current = versions.max { $0.version < $1.version }
                return current.map { versions.reduce($0) { takingArchive(of: $1, into: $0) } }
            }
            .sorted { ($0.firstCreatedAt, $0.formID.uuidString) < ($1.firstCreatedAt, $1.formID.uuidString) }
    }

    /// One stored version, for reading an answer against the questions it was given on.
    static func version(_ version: Int, of formID: UUID, in versions: [CustomForm]) -> CustomForm? {
        versions.first { $0.formID == formID && $0.version == version }
    }

    // MARK: - Deleting

    /// Whether a form may be deleted: no version of it was ever sent, and no link and no answer points at it. What
    /// could not be read (nil) is never taken as none, so a form that may have been sent is only archived.
    static func canDelete(versions: [CustomForm], links: Int?, answers: Int?) -> Bool {
        !versions.isEmpty && versions.allSatisfy { !$0.isUsed } && links == 0 && answers == 0
    }

    // MARK: - Words

    static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
