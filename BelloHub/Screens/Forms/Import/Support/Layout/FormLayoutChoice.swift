//
//  FormLayoutChoice.swift
//  BelloHub
//

import Foundation

/// The answer type of a question with options (form import fidelity, C3), from what the document shows: radio buttons
/// allow one; yes and no (with "don't know" or "not applicable") are one answer; a scale is one number; options that
/// exclude each other by their words (skin types, how often, how strong) are one; seven options or more, or "which",
/// "where", "include", allow several; "Was it … or …?" and "what predominates" ask for one. When none of this says,
/// several are allowed (nothing she gets is lost) and the question is flagged for her to check. Pure.
enum FormLayoutChoice {
    struct Decision: Equatable {
        var kind: FormQuestionKind
        var isSure: Bool
    }

    /// Seven options or more are a checklist.
    static let checklistCount = 7

    static func decide(question: String, options: [String], isRadio: Bool) -> Decision {
        let folded = options.map { FormLayoutText.folded($0).trimmingCharacters(in: .whitespaces) }
        if isYesNo(folded) { return Decision(kind: .yesNo, isSure: true) }
        if isRadio || isYesNoAndMore(folded) || isScale(options) { return Decision(kind: .singleChoice, isSure: true) }
        if options.count >= checklistCount { return Decision(kind: .multipleChoice, isSure: true) }
        if excludeEachOther(folded) { return Decision(kind: .singleChoice, isSure: true) }
        let question = FormLayoutText.folded(question)
        if asksForOne(question) { return Decision(kind: .singleChoice, isSure: true) }
        if asksForSeveral(question) { return Decision(kind: .multipleChoice, isSure: true) }
        return Decision(kind: .multipleChoice, isSure: false)
    }

    /// Exactly yes and no, in any of the languages.
    static func isYesNo(_ folded: [String]) -> Bool {
        folded.count == 2 && FormImportVocabulary.yes.contains(folded[0]) && FormImportVocabulary.no.contains(folded[1])
    }

    private static func isYesNoAndMore(_ folded: [String]) -> Bool {
        let set = Set(folded)
        return !set.isDisjoint(with: FormImportVocabulary.yes) && !set.isDisjoint(with: FormImportVocabulary.no)
            && set.allSatisfy {
                FormImportVocabulary.yes.contains($0) || FormImportVocabulary.no.contains($0)
                    || FormImportVocabulary.besideYesNo.contains($0)
            }
    }

    /// "0 1 2 … 10": whole numbers, one after the other.
    static func isScale(_ options: [String]) -> Bool {
        let numbers = options.compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard numbers.count == options.count, numbers.count >= 3 else { return false }
        return zip(numbers, numbers.dropFirst()).allSatisfy { $1 == $0 + 1 }
    }

    /// Half the options or more name one of the sets that exclude each other.
    private static func excludeEachOther(_ folded: [String]) -> Bool {
        FormImportVocabulary.exclusiveSets.contains { set in
            let hits = folded.filter { option in
                set.contains(option) || FormLayoutText.words(of: option).contains { set.contains($0) }
            }
            return hits.count * 2 >= folded.count && hits.count >= 2
        }
    }

    private static func asksForOne(_ question: String) -> Bool {
        if FormImportVocabulary.singleAnywhere.contains(where: { question.contains($0) }) { return true }
        return FormLayoutText.sentences(question).contains { sentence in
            let start = String(sentence.drop { !$0.isLetter })
            return FormImportVocabulary.singleStarts.contains { start.hasPrefix($0) }
        }
    }

    private static func asksForSeveral(_ question: String) -> Bool {
        let words = Set(FormLayoutText.words(of: question))
        return FormImportVocabulary.severalWords.contains { words.contains($0) }
            || FormImportVocabulary.severalPhrases.contains { question.contains($0) }
    }

    // MARK: - Scales in words

    private static let range = try? NSRegularExpression(
        pattern: #"\b(?:de|from|of|del|da|dal|von)\s+(\d{1,2})\s+(?:a|to|al|à|bis|ao|até)\s+(\d{1,2})\b"#,
        options: [.caseInsensitive]
    )

    /// "De 0 a 10", "From 1 to 5", "Del 1 al 5": the scale's numbers, at most eleven.
    static func scale(in text: String) -> [String]? {
        let whole = NSRange(text.startIndex..., in: text)
        guard let match = range?.firstMatch(in: text, range: whole),
              let low = Range(match.range(at: 1), in: text).flatMap({ Int(text[$0]) }),
              let high = Range(match.range(at: 2), in: text).flatMap({ Int(text[$0]) }),
              high > low, high - low <= 10 else { return nil }
        return (low...high).map(String.init)
    }
}
