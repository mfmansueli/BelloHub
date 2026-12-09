//
//  FormImportUnusedRules.swift
//  BelloHub
//

/// "Not used" lines of the paper made items (forms plan decision 7, F3c, D225), with no IO: a line she taps becomes a
/// text question with its words (blanks and the label's colon gone), placed where it stood on the paper, for her to
/// set how it is answered. Nothing of the paper is lost: every line is an item, a heading, text, or "Not used".
enum FormImportUnusedRules {
    /// The line as a question to edit, with the line it came from.
    static func item(from line: FormImportLeftOut) -> FormImportQuestion {
        let words = FormLayoutText.withoutColon(FormLayoutText.withoutBlanks(line.text))
        let question = CustomFormQuestion(text: words.isEmpty ? line.text : words, kind: .text)
        return FormImportQuestion(question: question, line: line.line, source: line.text)
    }

    /// The questions with `item` before the first one that comes later on the paper; added ones stay last.
    static func inserting(_ item: FormImportQuestion, into questions: [FormImportQuestion]) -> [FormImportQuestion] {
        var result = questions
        let index = questions.firstIndex { $0.line > item.line } ?? questions.count
        result.insert(item, at: index)
        return result
    }

    /// Something she added with "Add" (F3c-mais): not from the paper, so it has no line and no snippet.
    static func added(_ question: CustomFormQuestion) -> FormImportQuestion {
        FormImportQuestion(question: question, line: Int.max, source: "")
    }
}
