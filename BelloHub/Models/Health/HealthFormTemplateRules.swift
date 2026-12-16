//
//  HealthFormTemplateRules.swift
//  BelloHub
//

import Foundation

/// The rules of the health form, with no IO and no clock of their own (every date comes in as `now` or from the
/// form): which questions a profession is offered, what the first template is, when editing creates a new version,
/// and when a client's answers are due for review. One owner for each rule; the screens only call these.
enum HealthFormTemplateRules {
    /// "Ask again every" choices, in months.
    static let reviewOptions = [3, 6, 12, 24]
    /// D246: a health form older than 6 months suggests an update before the visit, unless she chose another length.
    static let defaultReviewMonths = 6

    // MARK: - Which questions

    /// A professional with no profession yet (it is chosen in the setup) is offered what `other` gets.
    private static func effective(_ professions: [ProfessionID]) -> [ProfessionID] {
        professions.isEmpty ? [.other] : professions
    }

    static func applies(_ question: HealthQuestion, to professions: [ProfessionID]) -> Bool {
        guard !question.professions.isEmpty else { return true }
        let own = effective(professions)
        return question.professions.contains { own.contains($0) }
    }

    /// The questions offered to a set of professions, in catalog order: what the editor lists.
    static func applicableQuestions(
        in catalog: HealthFormCatalog, for professions: [ProfessionID]
    ) -> [HealthQuestion] {
        catalog.questions.filter { applies($0, to: professions) }
    }

    /// The editor's list: what applies to her professions plus anything the template already asks, so a question she
    /// switched on never disappears because she later dropped a profession.
    static func offeredQuestions(
        in catalog: HealthFormCatalog, for professions: [ProfessionID], template: HealthFormTemplate?
    ) -> [HealthQuestion] {
        catalog.questions.filter { applies($0, to: professions) || template?.asks($0.key) == true }
    }

    /// The keys that start on for a set of professions.
    static func defaultKeys(in catalog: HealthFormCatalog, for professions: [ProfessionID]) -> [String] {
        applicableQuestions(in: catalog, for: professions).filter(\.isOnByDefault).map(\.key)
    }

    /// Version 1, built from her professions. It becomes a stored version the first time it is used.
    static func defaultTemplate(
        in catalog: HealthFormCatalog, for professions: [ProfessionID], now: Date
    ) -> HealthFormTemplate {
        HealthFormTemplate(
            version: 1, questionKeys: defaultKeys(in: catalog, for: professions),
            reviewEveryMonths: defaultReviewMonths, createdAt: now
        )
    }

    // MARK: - Versions

    /// The template after an edit. `keys` are the questions she asks, in the client's order (D364): the catalog's she
    /// switched on and hers, mixed as she put them. Changing which questions are on, their order, or her own questions
    /// (12.2) creates the **next version** (the old one stays, because forms signed on it refer to it); changing only
    /// "ask again every" updates the current version, which the clients' answers do not depend on. The same questions
    /// in the same order and the same months return `current`. `ownQuestions` nil keeps hers as they are.
    static func edited(
        _ current: HealthFormTemplate,
        asking keys: [String],
        reviewEveryMonths: Int,
        ownQuestions: [HealthOwnQuestion]? = nil,
        in catalog: HealthFormCatalog,
        now: Date
    ) -> HealthFormTemplate {
        let months = reviewOptions.contains(reviewEveryMonths) ? reviewEveryMonths : current.reviewEveryMonths
        let own = cleaned(ownQuestions ?? current.ownQuestions)
        let newKeys = ordered(keys, own: own, preserving: current, in: catalog)

        if newKeys == current.allQuestionKeys, own == current.ownQuestions {
            guard months != current.reviewEveryMonths else { return current }
            var updated = current
            updated.reviewEveryMonths = months
            updated.updatedAt = now
            return updated
        }
        return HealthFormTemplate(version: current.version + 1, questionKeys: newKeys,
                                  reviewEveryMonths: months, createdAt: now, ownQuestions: own)
    }

    /// `asked` with `key` asked again (D364): back in its place when the version she opened asked it (after the
    /// nearest question before it there that is still asked, so switching off and on again is no change), and last
    /// when it was off, where she sees it arrive and moves it from there.
    static func askingAgain(_ key: String, in asked: [String], opened: [String]) -> [String] {
        guard !asked.contains(key) else { return asked }
        var result = asked
        guard let index = opened.firstIndex(of: key) else {
            result.append(key)
            return result
        }
        let before = opened[..<index].reversed().first { asked.contains($0) }
        let position = before.flatMap { asked.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
        result.insert(key, at: position)
        return result
    }

    /// The keys a new version stores, in her order: a catalog key, a question of hers or a key this version of the app
    /// does not know (kept from `current`, where a newer build put it), each once. Every question of hers is asked: one
    /// the list does not place goes last, and so does a key from a newer build it left out.
    static func ordered(
        _ keys: [String], own: [HealthOwnQuestion], preserving current: HealthFormTemplate,
        in catalog: HealthFormCatalog
    ) -> [String] {
        let known = Set(catalog.questions.map(\.key))
        let ownKeys = own.map(\.key)
        let unknown = current.questionKeys.filter { !known.contains($0) && !HealthOwnQuestion.isOwnKey($0) }
        var seen = Set<String>()
        let placed = keys.filter { key in
            (known.contains(key) || ownKeys.contains(key) || unknown.contains(key)) && seen.insert(key).inserted
        }
        return placed + (ownKeys + unknown).filter { !seen.contains($0) }
    }

    /// Her own questions as they are kept: the words trimmed, an empty question dropped, a choices question with
    /// fewer than two choices asked as text, and the same key only once.
    static func cleaned(_ own: [HealthOwnQuestion]) -> [HealthOwnQuestion] {
        var seen = Set<String>()
        return own.compactMap { question in
            let prompt = question.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !prompt.isEmpty, seen.insert(question.key).inserted else { return nil }
            let options = question.options.compactMap { option -> HealthOption? in
                let name = option.name.trimmingCharacters(in: .whitespacesAndNewlines)
                return name.isEmpty ? nil : HealthOption(key: option.key, name: name)
            }
            let kind: HealthQuestionKind = question.kind == .choices && options.count < 2 ? .text : question.kind
            return HealthOwnQuestion(
                key: question.key, prompt: prompt, kind: kind, options: options, isRequired: question.isRequired,
                asksDetails: question.asksDetails
            )
        }
    }

    /// Whether a repository may store `incoming` when a version with the same number is already stored. A stored
    /// version keeps its questions for good: forms signed on it are read against them. Both implementations of
    /// `FormTemplateRepository` ask this, so the rule has one owner.
    static func accepts(_ incoming: HealthFormTemplate, over existing: HealthFormTemplate?) -> Bool {
        guard let existing else { return true }
        return existing.questionKeys == incoming.questionKeys && existing.ownQuestions == incoming.ownQuestions
    }

    /// The most recent version.
    static func current(of templates: [HealthFormTemplate]) -> HealthFormTemplate? {
        templates.max { $0.version < $1.version }
    }

    /// The version a form was signed on, if it is still stored.
    static func template(forVersion version: Int, in templates: [HealthFormTemplate]) -> HealthFormTemplate? {
        templates.first { $0.version == version }
    }

    // MARK: - Review

    /// `signedAt` plus `months` calendar months, counted on the wall clock of `calendar` (the business time zone), so
    /// a form signed at 10:00 is due at 10:00 even when a daylight-saving change falls in between. A month that is
    /// shorter clamps (Jan 31 plus one month is Feb 28).
    static func reviewDueDate(signedAt: Date, months: Int, calendar: Calendar) -> Date? {
        calendar.date(byAdding: .month, value: months, to: signedAt)
    }

    /// Due **at** the instant the period ends, not after it: one second before is still current.
    static func reviewStatus(signedAt: Date?, months: Int, now: Date, calendar: Calendar) -> HealthReviewStatus {
        guard let signedAt, let dueAt = reviewDueDate(signedAt: signedAt, months: months, calendar: calendar) else {
            return .undated
        }
        return now >= dueAt ? .due(dueAt: dueAt) : .current(dueAt: dueAt)
    }

    /// D246, F15a: the client's last health form is due for an update: older than "Ask again every" (6 months unless
    /// she chose another length). Only a suggestion before a visit, never a stop; no form at all is not an update (the
    /// first one is asked as it always was).
    static func suggestsUpdate(
        signedAt: Date?, months: Int = defaultReviewMonths, now: Date, calendar: Calendar
    ) -> Bool {
        reviewStatus(signedAt: signedAt, months: months, now: now, calendar: calendar).isDue
    }

    /// When the client last gave her health history: the latest signed health-form record (her paper, D60) or the
    /// latest form answered in the app before D60, whichever is later. Nil when there is neither, or none is dated.
    static func lastHealthFormDate(forms: [HealthForm], records: [ConsentRecord]) -> Date? {
        let paper = records.filter { $0.kind == .healthForm && $0.isSigned }.map(\.effectiveDate).max()
        let answered = latestForm(in: forms)?.signedAt
        return [paper, answered].compactMap(\.self).max()
    }

    /// The form the professional reads first: the one signed last. A form without a date comes after every dated one.
    static func latestForm(in forms: [HealthForm]) -> HealthForm? {
        forms.max { left, right in
            let leftDate = left.signedAt ?? .distantPast
            let rightDate = right.signedAt ?? .distantPast
            return (leftDate, left.formVersion) < (rightDate, right.formVersion)
        }
    }
}
