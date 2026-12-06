//
//  FormImportRules.swift
//  BelloHub
//

import Foundation

/// The plain rule that turns the lines read from her paper, PDF or Word form into questions (D189, plan section F4):
/// works on every iPhone, with no Apple Intelligence, and is what the AI path falls back to. Pure and tested with
/// examples in five languages (`FormImportRulesTests`).
///
/// - A line that ends in "?" or ":" is a question; its kind is text unless the line says otherwise.
/// - "Yes / No" (or "( ) Sim ( ) Não", on the line or on the next one) makes it yes or no.
/// - Choices after the question ("Skin type: dry, oily, combination", or boxes "( ) dry ( ) oily") make it one choice.
/// - "How many" makes it a number.
/// - Name, date, signature and contact lines are left out: the app already asks for them.
/// - A heading becomes the title (the first one) or is left out; a declaration or a long paragraph is left out.
///
/// It never invents: every question and every choice is words from the paper (`keepsToSource` holds the AI to the
/// same).
enum FormImportRules {
    /// A line longer than this with no "?" is a paragraph (a declaration, a note), not a question.
    static let paragraphLength = 140
    /// A choice longer than this is not a choice but a sentence.
    static let maxOptionLength = 40
    /// More lines than this are not read: a form, not a book.
    static let maxLines = 200

    // MARK: - Whole form

    /// The draft of the lines read, in order.
    static func draft(from lines: [String]) -> FormImportDraft {
        var draft = FormImportDraft.empty
        for (index, raw) in lines.prefix(maxLines).enumerated() {
            let number = index + 1
            let line = cleaned(raw)
            guard !line.isEmpty, containsLetters(line) else { continue }
            // Boxes or "Yes / No" alone on a line answer the question above it.
            if let last = draft.questions.indices.last, attach(line, to: &draft.questions[last].question) { continue }
            if isPersonalDetail(line) {
                draft.leftOut.append(FormImportLeftOut(line: number, text: line, reason: .personalDetails))
            } else if isHeading(line) {
                if draft.title == nil, draft.questions.isEmpty {
                    draft.title = titled(line)
                } else {
                    draft.leftOut.append(FormImportLeftOut(line: number, text: line, reason: .notAQuestion))
                }
            } else if let question = question(from: line) {
                draft.questions.append(FormImportQuestion(question: question, line: number, source: line))
            } else {
                draft.leftOut.append(FormImportLeftOut(line: number, text: line, reason: .notAQuestion))
            }
        }
        return draft
    }

    // MARK: - One line

    /// The question one line asks, or nil when the line is not a question (a paragraph, a declaration).
    static func question(from line: String) -> CustomFormQuestion? {
        let line = cleaned(line)
        guard containsLetters(line), !isDeclaration(line) else { return nil }
        if let yesNo = yesNoQuestion(line) {
            return CustomFormQuestion(text: yesNo, kind: .yesNo, options: [.yes, .no])
        }
        if let listed = choices(in: line) {
            return CustomFormQuestion(
                text: listed.question, kind: .singleChoice, options: listed.options.map { FormOption(text: $0) }
            )
        }
        let asks = line.hasSuffix("?") || line.hasSuffix("？") || line.hasSuffix("؟") || line.hasSuffix(":")
        guard asks || line.count <= paragraphLength else { return nil }
        let text = withoutTrailingColon(line)
        guard containsLetters(text) else { return nil }
        let kind: FormQuestionKind = startsWithAny(folded(text), FormImportWords.howMany) ? .number : .text
        return CustomFormQuestion(text: text, kind: kind)
    }

    /// Whether a line asks for a personal detail the app already has (name, date, signature, contact).
    static func isPersonalDetail(_ line: String) -> Bool {
        let line = cleaned(line)
        guard !isQuestionMark(line.last) else { return false }
        let label = folded(line.split(separator: ":", maxSplits: 1).first.map(String.init) ?? line)
            .trimmingCharacters(in: .whitespaces)
        let words = label.split(whereSeparator: \.isWhitespace)
        guard words.count <= 5 else { return false }
        return FormImportWords.personalDetails.contains { detail in
            label == detail || label.hasPrefix(detail + " ")
        }
    }

    // MARK: - Holding the AI to the paper

    /// The questions whose words come from the paper. A question the model wrote with words that are not on her form
    /// is dropped, and so is a choice it made up, so the AI only copies her form and never adds to it (D9, D189).
    static func keepsToSource(_ questions: [CustomFormQuestion], lines: [String]) -> [CustomFormQuestion] {
        let source = Set(lines.flatMap { words(of: $0) })
        func fromSource(_ text: String) -> Bool {
            let own = words(of: text).filter { $0.count >= 3 }
            guard !own.isEmpty else { return !words(of: text).isEmpty }
            let found = own.filter { source.contains($0) }.count
            return Double(found) / Double(own.count) >= 0.6
        }
        return questions.compactMap { question in
            guard fromSource(question.text) else { return nil }
            var kept = question
            if question.kind.hasOwnOptions {
                kept.options = question.options.filter { fromSource($0.text) }
                if kept.options.count < 2 {
                    kept.kind = .text
                    kept.options = []
                }
            }
            return kept
        }
    }

    /// Each question with the line it came from: the line that shares most of its words, in reading order.
    static func located(_ questions: [CustomFormQuestion], in lines: [String]) -> [FormImportQuestion] {
        let cleanedLines = lines.map(cleaned)
        let lineWords = cleanedLines.map { Set(words(of: $0)) }
        var from = 0
        return questions.map { question in
            let own = Set(words(of: question.text))
            var best = (index: min(from, max(cleanedLines.count - 1, 0)), score: -1)
            for index in lineWords.indices {
                let score = lineWords[index].intersection(own).count - (index < from ? 1 : 0)
                if score > best.score { best = (index, score) }
            }
            from = best.index
            let source = cleanedLines.indices.contains(best.index) ? cleanedLines[best.index] : question.text
            return FormImportQuestion(question: question, line: best.index + 1, source: source)
        }
    }

    // MARK: - Pieces

    /// The line without list numbers or bullets at its start, without fill-in blanks at its end, on one space.
    static func cleaned(_ raw: String) -> String {
        var line = raw.replacingOccurrences(of: "\t", with: " ")
        line = line.replacingOccurrences(of: #"[_\.…]{3,}"#, with: " ", options: .regularExpression)
        line = line.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        line = line.trimmingCharacters(in: .whitespacesAndNewlines)
        line = line.replacingOccurrences(
            of: #"^(?:[\-–—•·*▪►]|\d{1,2}[\.\)]|[a-zA-Z][\)])\s+"#, with: "", options: .regularExpression
        )
        return line.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Lowercase and without accents, for comparing words in any language.
    static func folded(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }

    /// The folded words of a text, letters and digits only.
    static func words(of text: String) -> [String] {
        folded(text).split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    private static func containsLetters(_ text: String) -> Bool {
        text.contains { $0.isLetter }
    }

    private static func isQuestionMark(_ character: Character?) -> Bool {
        character == "?" || character == "？" || character == "؟"
    }

    /// Whether the text opens with one of `openings`, after any opening punctuation ("¿Cuántos…").
    private static func startsWithAny(_ folded: String, _ openings: [String]) -> Bool {
        let text = String(folded.drop { !$0.isLetter })
        return openings.contains { text == $0 || text.hasPrefix($0 + " ") }
    }

    private static func isDeclaration(_ line: String) -> Bool {
        !isQuestionMark(line.last) && startsWithAny(folded(line), FormImportWords.declarations)
    }

    /// A heading: no question mark and no colon, short, and written in capitals (or the paper's first line saying
    /// "form" in its words is left to `draft`).
    private static func isHeading(_ line: String) -> Bool {
        guard !isQuestionMark(line.last), !line.hasSuffix(":") else { return false }
        let letters = line.filter(\.isLetter)
        guard letters.count >= 3, words(of: line).count <= 8 else { return false }
        return letters == letters.uppercased() && letters != letters.lowercased()
    }

    /// "FICHA DE ANAMNESE" as "Ficha de anamnese".
    private static func titled(_ heading: String) -> String {
        let lower = heading.lowercased()
        return lower.prefix(1).uppercased() + lower.dropFirst()
    }

    private static func withoutTrailingColon(_ line: String) -> String {
        var text = line
        while text.hasSuffix(":") { text.removeLast() }
        return text.trimmingCharacters(in: .whitespaces)
    }

    // MARK: - Yes or no

    /// A box a paper puts before or after a choice: "( )", "[ ]", "(x)" or a box character.
    private static let box = #"(?:\(\s*[xX✓✔]?\s*\)|\[\s*[xX✓✔]?\s*\]|[☐□○◯❏▢⬜☑☒])"#
    private static let answerWord = #"(?:yes|sim|sí|si|sì|oui|ja|evet|ya|no|não|nao|non|nein|hayır|hayir|tidak)"#
    /// The trailing run of answer words, boxes and separators: "( ) Yes ( ) No", "Sim / Não", "Oui ☐ Non ☐".
    private static let answerBlock = try? NSRegularExpression(
        pattern: #"(?:[\s/|,;:\-–]*"# + box + #"?[\s/|,;:\-–]*\b"# + answerWord + #"\b[\s]*"# + box
            + #"?[\s/|,;.\-–]*)+$"#,
        options: [.caseInsensitive]
    )

    /// The question before a trailing yes/no block, or nil when the line does not end in one holding both answers.
    /// An empty string when the line is only the block.
    private static func yesNoSplit(_ line: String) -> String? {
        if let split = trailingYesNoSplit(line) { return split }
        // "Any medication? ( ) Yes ( ) No  Which?": a short follow-up after the last answer word asks for details she
        // will read in the text; the block before it still makes the question yes or no.
        let whole = NSRange(line.startIndex..., in: line)
        guard let last = answerWordPattern?.matches(in: line, range: whole).last,
              let range = Range(last.range, in: line) else { return nil }
        let rest = String(line[range.upperBound...]).trimmingCharacters(in: .whitespaces)
        let followUp = rest.drop { !$0.isLetter }
        guard !followUp.isEmpty, isQuestionMark(followUp.last), words(of: String(followUp)).count <= 3 else {
            return nil
        }
        return trailingYesNoSplit(String(line[..<range.upperBound]))
    }

    private static let answerWordPattern = try? NSRegularExpression(
        pattern: #"\b"# + answerWord + #"\b"#, options: [.caseInsensitive]
    )

    private static func trailingYesNoSplit(_ line: String) -> String? {
        let whole = NSRange(line.startIndex..., in: line)
        guard let match = answerBlock?.firstMatch(in: line, range: whole),
              let range = Range(match.range, in: line) else { return nil }
        let answers = Set(words(of: String(line[range])))
        guard !answers.isDisjoint(with: FormImportWords.yes), !answers.isDisjoint(with: FormImportWords.no) else {
            return nil
        }
        return withoutTrailingColon(String(line[..<range.lowerBound]).trimmingCharacters(in: .whitespaces))
    }

    /// The question of a line ending in a yes/no answer block ("Any allergies? ( ) Yes ( ) No"), or nil.
    private static func yesNoQuestion(_ line: String) -> String? {
        guard let text = yesNoSplit(line), containsLetters(text) else { return nil }
        return text
    }

    /// Whether the whole line is only an answer block ("( ) Sim ( ) Não").
    private static func isOnlyYesNo(_ line: String) -> Bool {
        yesNoSplit(line).map { !containsLetters($0) } ?? false
    }

    // MARK: - Choices

    /// The question and its choices, from boxes ("Skin: ( ) dry ( ) oily") or a list after the question ("Skin type:
    /// dry, oily, combination"). Nil when the line holds fewer than two short choices.
    private static func choices(in line: String) -> (question: String, options: [String])? {
        if let boxed = boxedChoices(in: line), containsLetters(boxed.question) {
            return boxed
        }
        guard let colon = line.firstIndex(where: { $0 == ":" || isQuestionMark($0) }) else { return nil }
        let question = String(line[...colon]).trimmingCharacters(in: .whitespaces)
        let options = listedOptions(String(line[line.index(after: colon)...]))
        guard options.count >= 2, containsLetters(question) else { return nil }
        return (isQuestionMark(question.last) ? question : withoutTrailingColon(question), options)
    }

    /// Splits a line on its boxes. Boxes after the words ("Dry ( ) Oily ( )") make every part a choice; boxes before
    /// them ("Skin: ( ) dry ( ) oily") leave the first part as the question. Nil with fewer than two short choices.
    private static func boxedChoices(in line: String) -> (question: String, options: [String])? {
        let marker = "\u{1F}"
        let marked = line.replacingOccurrences(of: box, with: marker, options: .regularExpression)
        let parts = marked.components(separatedBy: marker)
            .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " ,;/|")) }
        guard parts.count >= 3 else { return nil }
        let boxesAfter = parts.last?.isEmpty == true && parts.first?.isEmpty == false
        let question = boxesAfter ? "" : withoutTrailingColon(parts[0])
        let options = (boxesAfter ? parts : Array(parts.dropFirst())).filter { !$0.isEmpty }
        guard options.count >= 2, options.allSatisfy(isShortOption) else { return nil }
        return (question, options)
    }

    /// "dry, oily, combination" or "dry / oily / combination".
    private static func listedOptions(_ text: String) -> [String] {
        let items = text.components(separatedBy: CharacterSet(charactersIn: ",;/|"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ".()"))) }
            .filter { !$0.isEmpty }
        guard items.count >= 2, items.allSatisfy(isShortOption) else { return [] }
        return items
    }

    private static func isShortOption(_ text: String) -> Bool {
        containsLetters(text) && !text.contains("?") && text.count <= maxOptionLength && words(of: text).count <= 4
    }

    // MARK: - Lines that answer the question above

    /// Folds a line of boxes or "Yes / No" into the question above it. True when it did.
    private static func attach(_ line: String, to question: inout CustomFormQuestion) -> Bool {
        guard question.kind == .text else { return false }
        if isOnlyYesNo(line) {
            question.kind = .yesNo
            question.options = [.yes, .no]
            return true
        }
        if let boxed = boxedChoices(in: line), !containsLetters(boxed.question) {
            question.kind = .singleChoice
            question.options = boxed.options.map { FormOption(text: $0) }
            return true
        }
        return false
    }
}
