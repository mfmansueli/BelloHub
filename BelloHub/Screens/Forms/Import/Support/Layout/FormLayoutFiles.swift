//
//  FormLayoutFiles.swift
//  BelloHub
//

import Foundation

/// File requests in a document's words (D188 C2, the owner's import test kit): "Anexe a orientação escrita da equipe,
/// se tiver. Opcional. Envie 1 arquivo" asks for one file, optional. A verb to send, a word for a file or a document,
/// no word for a photo (that is a photo request). The request keeps its title, how many and whether it is required;
/// its instructions have no place in a file request, so the parser lists them with what it left out. Pure.
enum FormLayoutFiles {
    struct Request: Equatable {
        var text: String
        var file: FormFileRequest
        var isRequired: Bool
        /// The instructions under the title, for the left-out list.
        var details: String?
    }

    static func request(lines: [String]) -> Request? {
        let whole = FormLayoutText.joined(lines)
        guard isRequestLine(whole) else { return nil }
        let parts = FormLayoutPhotos.split(lines)
        let count = number(in: whole) ?? 1
        return Request(
            text: parts.title,
            file: FormFileRequest(count: min(max(count, 1), FormRequestRules.fileCounts.upperBound)),
            isRequired: FormLayoutPhotos.isRequired(whole) ?? true, details: parts.details
        )
    }

    /// Words that send a file and name one, with no photo among them.
    static func isRequestLine(_ text: String) -> Bool {
        let words = Set(FormLayoutText.words(of: text))
        return words.contains(where: FormImportVocabulary.fileVerbs.contains)
            && words.contains(where: FormImportVocabulary.fileNouns.contains)
            && !FormImportVocabulary.photoNouns.contains(where: words.contains)
    }

    /// "Envie 1 arquivo", "dois exames".
    private static func number(in text: String) -> Int? {
        let words = FormLayoutText.words(of: text)
        for (index, word) in words.enumerated() where FormImportVocabulary.fileNouns.contains(word) && index > 0 {
            let before = words[index - 1]
            if let value = Int(before) ?? FormImportVocabulary.numberWords[before] { return value }
        }
        return nil
    }
}
