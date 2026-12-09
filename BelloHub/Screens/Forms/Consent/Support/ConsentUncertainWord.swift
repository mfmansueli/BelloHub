//
//  ConsentUncertainWord.swift
//  BelloHub
//

/// A word of the text Vision was not sure of (F5c, D226): the word as read, what Vision's other readings say in its
/// place, and which of the text's occurrences of that word it is, so a fix lands where the paper had it even when the
/// word repeats.
struct ConsentUncertainWord: Identifiable, Hashable, Sendable {
    let id: Int
    let word: String
    /// Vision's other readings of the word, most likely first; may be empty (then only "Keep" and her own edit).
    let suggestions: [String]
    /// 0-based, among the whole-word matches of `word` in the text.
    var occurrence: Int
}
