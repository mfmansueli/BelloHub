//
//  ConsentPaperText.swift
//  BelloHub
//

/// Her paper consent read for the consent editor (F5c, D226): the title the paper prints, the words exactly as
/// printed with its paragraphs, the words to check, and the lines that ask for a signature, initials, a date or a name,
/// which are not copied.
struct ConsentPaperText: Hashable, Sendable {
    var title: String?
    var text: String
    var marks: [ConsentPaperMark]
    var uncertain: [ConsentUncertainWord]
}
