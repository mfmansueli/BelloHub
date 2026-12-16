//
//  FormImportHealthRules.swift
//  BelloHub
//

import Foundation

/// Importing her paper health form into the health form (canvas 12.1, plan section F2): a line that matches a
/// question the health form already has switches that question on; every other question becomes her own question
/// (12.2); name, date and signature lines stay out. Pure, tested with lines in five languages.
enum FormImportHealthRules {
    /// The question of the catalog a line asks, or nil. The line matches by the question's topic words
    /// (`FormImportHealthWords`) or by every significant word of its name in the catalog's language. The best match
    /// wins; on a tie the earlier question in the catalog.
    static func matchKey(for line: String, in catalog: HealthFormCatalog) -> String? {
        let folded = " " + FormImportRules.words(of: line).joined(separator: " ") + " "
        let lineWords = FormImportRules.words(of: line)
        var best: (key: String, score: Int)?
        for question in catalog.questions where !HealthOwnQuestion.isOwnKey(question.key) {
            var score = 0
            for word in FormImportHealthWords.byKey[question.key] ?? [] where matches(word, folded, lineWords) {
                score += 1
            }
            if namesMatch(question.name, lineWords) { score += 2 }
            if score > 0, score > (best?.score ?? 0) { best = (question.key, score) }
        }
        return best?.key
    }

    /// The draft of her paper split for the health form: each catalog question at most once, in the paper's order;
    /// name, date and signature lines left out, headings and her own office block dropped.
    static func split(_ draft: FormImportDraft, catalog: HealthFormCatalog) -> FormHealthImport {
        var result = FormHealthImport(matches: [], own: [], leftOut: draft.leftOut)
        for item in draft.questions {
            // The health form has its own name, date and signature, and no headings.
            if item.question.kind == .signature {
                result.leftOut.append(FormImportLeftOut(line: item.line, text: item.source, reason: .personalDetails))
                continue
            }
            guard item.question.kind != .section, !item.question.isForProfessional else { continue }
            if let key = matchKey(for: item.source, in: catalog) {
                guard !result.matches.contains(where: { $0.key == key }) else { continue }
                result.matches.append(FormHealthImport.Match(key: key, line: item.line, source: item.source))
            } else {
                result.own.append(item)
            }
        }
        return result
    }

    /// One of her questions as a health form question: yes or no stays yes or no; one or several choices are
    /// choices; text and number are text (the health form has no number answer).
    static func ownQuestion(from question: CustomFormQuestion) -> HealthOwnQuestion {
        switch question.kind {
        case .yesNo:
            return HealthOwnQuestion(prompt: question.text, kind: .yesNo)
        case .singleChoice, .multipleChoice:
            let options = question.options.enumerated().map { index, option in
                HealthOption(key: "o\(index + 1)", name: option.text)
            }
            return HealthOwnQuestion(prompt: question.text, kind: options.count >= 2 ? .choices : .text,
                                     options: options)
        case .text, .number, .photoRequest, .fileRequest, .section, .signature:
            return HealthOwnQuestion(prompt: question.text, kind: .text)
        }
    }

    /// The health form after the import: the matched questions switched on, after the ones she already asks, and her
    /// new questions added last. Goes through `HealthFormTemplateRules.edited`, so it is the next version and every
    /// form already answered keeps its own. A question she already has with the same words is not added twice.
    static func template(
        after imported: FormHealthImport, current: HealthFormTemplate, catalog: HealthFormCatalog, now: Date
    ) -> HealthFormTemplate {
        let asked = current.allQuestionKeys
        let keys = asked + imported.matches.map(\.key).filter { !asked.contains($0) }
        let existing = Set(current.ownQuestions.map { FormImportRules.folded($0.prompt) })
        let added = imported.own.map { ownQuestion(from: $0.question) }
            .filter { !existing.contains(FormImportRules.folded($0.prompt)) }
        return HealthFormTemplateRules.edited(
            current, asking: keys, reviewEveryMonths: current.reviewEveryMonths,
            ownQuestions: current.ownQuestions + added, in: catalog, now: now
        )
    }

    // MARK: - Matching

    private static func matches(_ word: String, _ folded: String, _ lineWords: [String]) -> Bool {
        if word.hasPrefix("=") { return lineWords.contains(String(word.dropFirst())) }
        if word.contains(" ") { return folded.contains(" " + word) }
        return lineWords.contains { $0.hasPrefix(word) }
    }

    /// Every word of four letters or more in the question's name starts a word of the line (by its first five
    /// letters, so "Alergias" finds "alergia" and "Condições de pele" finds "condição de pele").
    private static func namesMatch(_ name: String, _ lineWords: [String]) -> Bool {
        let significant = FormImportRules.words(of: name).filter { $0.count >= 4 }
        guard !significant.isEmpty else { return false }
        return significant.allSatisfy { word in
            let stem = String(word.prefix(5))
            return lineWords.contains { $0.hasPrefix(stem) }
        }
    }
}
