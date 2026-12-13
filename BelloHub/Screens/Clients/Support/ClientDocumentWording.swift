//
//  ClientDocumentWording.swift
//  BelloHub
//

import Foundation

/// What a row of Documents says (A23a, CV-DO1, #11): its title and one line that says how it came, never a chip on
/// file. "Signed here · Nov 12", "Signed paper · Dec 8", "Answered yesterday · review in Jun", "Gel polish · no
/// reaction", "File · Dec 2". A waiting link keeps the link's own line (`FormLinkLine`). Pure.
enum ClientDocumentWording {
    static func title(of document: ClientDocument, locale: Locale) -> String {
        switch document {
        case .link(let link): link.formTitle
        case .healthForm: resolve("clientRecord.documents.healthForm", locale)
        case .answer(let answer): answer.formTitle
        case .consent(let consent):
            consent.displayLabel(kindTitle: String(localized: consent.kind.title.localized(in: locale)))
        case .patchTest(let test):
            test.isWaiting ? test.product : resolve("clientRecord.documents.patchTest", locale)
        case .file(let file): ClientFileRules.displayName(file) ?? resolve("clientRecord.documents.file", locale)
        }
    }

    /// The line under the title. `review` is the client's health form review (only the health form row reads it).
    static func line(
        of document: ClientDocument, formatters: Formatters, locale: Locale, review: HealthReviewStatus?, now: Date
    ) -> String {
        switch document {
        case .link(let link):
            return FormLinkLine.line(of: link.link, formatters: formatters, now: now, locale: locale) ?? ""
        case .healthForm(let form): return healthFormLine(form, formatters: formatters, locale: locale, review: review)
        case .answer(let answer):
            return "\(formatters.shortDate(answer.at)) · \(FormLinkWords.version(answer.version, locale: locale))"
        case .consent(let consent): return consentLine(consent, formatters: formatters, locale: locale)
        case .patchTest(let test): return patchLine(test, formatters: formatters, locale: locale)
        case .file(let file):
            let date = BidiIsolate.wrap(formatters.shortDate(file.createdAt))
            return LocalizedStringResource("clientRecord.documents.file.detail", defaultValue: "File · \(date)")
                .resolved(in: locale)
        }
    }

    // MARK: - Kinds

    /// "Answered yesterday · review in Jun" (CV-DO1, decision 3): the review date lives on the form's own row. Once
    /// the review is due the row says so instead.
    static func healthFormLine(
        _ form: HealthForm, formatters: Formatters, locale: Locale, review: HealthReviewStatus?
    ) -> String {
        guard let signedAt = form.signedAt else {
            let who: LocalizedStringResource = form.filledBy == .client
                ? "clientRecord.documents.healthForm.byClient" : "clientRecord.documents.healthForm.byYou"
            return who.resolved(in: locale)
        }
        switch review {
        case .due(let dueAt)?:
            let date = formatters.shortDate(dueAt)
            return LocalizedStringResource(
                "clientRecord.documents.reviewDue", defaultValue: "Health form: review was due on \(date)"
            ).resolved(in: locale)
        case .current(let dueAt)?:
            let answered = BidiIsolate.wrap(formatters.shortDate(signedAt))
            let month = BidiIsolate.wrap(monthName(dueAt, locale: locale))
            return LocalizedStringResource(
                "clientRecord.documents.answered", defaultValue: "Answered \(answered) · review in \(month)"
            ).resolved(in: locale)
        case .undated?, nil:
            return formatters.shortDate(signedAt)
        }
    }

    /// "Jun", or "Jun 2027" when it is not this year's.
    static func monthName(_ date: Date, locale: Locale, now: Date = Date()) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        let style = sameYear ? Date.FormatStyle.dateTime.month(.abbreviated)
            : Date.FormatStyle.dateTime.month(.abbreviated).year()
        return date.formatted(style.locale(locale))
    }

    /// How it came (#11): signed here, by link or on paper; a consent not signed says so.
    static func consentLine(_ consent: ConsentRecord, formatters: Formatters, locale: Locale) -> String {
        let date = BidiIsolate.wrap(formatters.shortDate(consent.effectiveDate))
        guard consent.isSigned else {
            return LocalizedStringResource("health.consent.notedOn", defaultValue: "Not signed · noted \(date)")
                .resolved(in: locale)
        }
        switch consent.source {
        case .link:
            return LocalizedStringResource("health.consent.signedByLinkOn", defaultValue: "Signed by link · \(date)")
                .resolved(in: locale)
        case .inPerson:
            return LocalizedStringResource("health.consent.signedHereOn", defaultValue: "Signed here · \(date)")
                .resolved(in: locale)
        case .paper:
            return "\(resolve("clientRecord.documents.signedPaper", locale)) · \(date)"
        }
    }

    /// "Gel polish · no reaction"; a test still waiting says when it can be read.
    static func patchLine(_ test: PatchTest, formatters: Formatters, locale: Locale) -> String {
        if test.isWaiting {
            let when = formatters.dateTime(test.checkAt)
            return LocalizedStringResource("health.patch.detailWaiting", defaultValue: "Ready to check on \(when)")
                .resolved(in: locale)
        }
        let product = BidiIsolate.wrap(test.product)
        switch test.result {
        case .noReaction:
            return LocalizedStringResource(
                "clientRecord.documents.patchNoReaction", defaultValue: "\(product) · no reaction"
            ).resolved(in: locale)
        case .mildReaction, .reaction, nil: return "\(product) · \(patchResult(test, locale: locale))"
        }
    }

    /// The result in her words: "No reaction", "Mild reaction", "Reaction", or "Check later" while it waits.
    static func patchResult(_ test: PatchTest, locale: Locale) -> String {
        switch test.result {
        case .noReaction: resolve("health.patch.result.none", locale)
        case .mildReaction: resolve("health.patch.result.mild", locale)
        case .reaction: resolve("health.patch.result.reaction", locale)
        case nil: resolve("health.patch.result.later", locale)
        }
    }

    private static func resolve(_ key: String.LocalizationValue, _ locale: Locale) -> String {
        LocalizedStringResource(key).resolved(in: locale)
    }
}
