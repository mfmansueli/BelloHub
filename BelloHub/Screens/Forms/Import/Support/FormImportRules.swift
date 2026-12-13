//
//  FormImportRules.swift
//  BelloHub
//

import Foundation

/// How the import compares words from her paper, PDF or Word form in any language (D189): folded (lowercase, no
/// accents) and split into words. The import itself reads the document's layout (`FormLayoutParser`); the health
/// form's match words (`FormImportHealthRules`) use these.
enum FormImportRules {
    /// Lowercase and without accents, for comparing words in any language.
    static func folded(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }

    /// The folded words of a text, letters and digits only.
    static func words(of text: String) -> [String] {
        folded(text).split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }
}
