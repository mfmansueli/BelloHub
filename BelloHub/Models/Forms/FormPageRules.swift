//
//  FormPageRules.swift
//  BelloHub
//

import Foundation

/// The limits and the promise of the client's form page (web/src/routes/form/customForm.ts), so the test on the iPhone
/// is the page she will send. No IO.
enum FormPageRules {
    /// The longest number the page's field takes.
    static let numberLimit = 24

    /// The longest answer a text question takes: 1000, less when the form has so many that all of them full could not
    /// be sealed (48 KiB of words, 3 bytes for each UTF-16 unit).
    static func textLimit(_ form: PublicForm) -> Int {
        let texts = form.questions.count { $0.kind == .text }
        return min(1_000, 48 * 1_024 / 3 / max(1, texts))
    }

    /// "About 2 minutes": whole minutes, rounded up, never less than one.
    static func minutes(for form: PublicForm) -> Int {
        let seconds = form.questions.reduce(0) { $0 + seconds($1.kind) }
        return max(1, (seconds + 59) / 60)
    }

    /// What the field keeps of `text`: the page counts UTF-16 units, and a letter is never cut in half.
    static func limited(_ text: String, to limit: Int) -> String {
        guard text.utf16.count > limit else { return text }
        var kept = text
        while kept.utf16.count > limit { kept.removeLast() }
        return kept
    }

    private static func seconds(_ kind: FormQuestionKind) -> Int {
        switch kind {
        case .text: 45
        case .number, .multipleChoice: 15
        case .singleChoice: 10
        case .yesNo: 8
        // Finding the photo or the file and sending it, each one.
        case .photoRequest, .fileRequest: 30
        // Reading the words and drawing the signature.
        case .signature: 30
        case .section: 0
        }
    }
}
