//
//  FormLayoutCues.swift
//  BelloHub
//

import Foundation

/// What the document tells the client about answering (the owner's import test kit, 2026-12-07): "mark all the
/// regions" makes the question about regions take several answers, "* required answer" makes the starred questions
/// required, "one answer per row" makes a table's rows take one each. Written cues come before any guess. Such a line
/// is an instruction, never a question. Pure; the parser keeps one for the document.
struct FormLayoutCues: Equatable {
    /// The first letters of the words a "mark all" instruction named ("regio" for "regiões").
    private(set) var severalStems: Set<String> = []
    /// The document says what its star means.
    private(set) var starMeansRequired = false

    static let stemLength = 5

    /// A line that tells the client how to answer.
    static func isInstruction(_ text: String) -> Bool {
        let folded = FormLayoutText.folded(text)
        return FormImportVocabulary.instructions.contains { folded.contains($0) }
    }

    /// "As perguntas continuam na página seguinte": paper only.
    static func isContinuationNote(_ text: String) -> Bool {
        let folded = FormLayoutText.folded(text)
        return FormImportVocabulary.continuations.contains { folded.contains($0) }
    }

    static func oneAnswerPerRow(_ text: String) -> Bool {
        let folded = FormLayoutText.folded(text)
        return FormImportVocabulary.oneAnswerPerRow.contains { folded.contains($0) }
    }

    /// "Informe o produto e descreva a reação.": asks for words without a question mark.
    static func asksInWords(_ text: String) -> Bool {
        FormLayoutText.words(of: text).contains { FormImportVocabulary.requestVerbs.contains($0) }
    }

    /// Learns what an instruction says about the questions after it.
    mutating func note(_ instruction: String) {
        let folded = FormLayoutText.folded(instruction)
        if instruction.contains("*"), FormImportVocabulary.requiredLegend.contains(where: { folded.contains($0) }) {
            starMeansRequired = true
        }
        guard FormImportVocabulary.severalPhrases.contains(where: { folded.contains($0) }) else { return }
        for word in FormLayoutText.words(of: instruction) where word.count >= Self.stemLength
            && !FormImportVocabulary.instructionWords.contains(word) && !FormImportVocabulary.requiredLegend
                .contains(where: { word.hasPrefix($0) }) {
            severalStems.insert(String(word.prefix(Self.stemLength)))
        }
    }

    /// The document says which questions take several answers: a guess of "several" for the others is unlikely.
    var namesSeveral: Bool { !severalStems.isEmpty }

    /// The question is about what a "mark all" instruction named.
    func meansSeveral(_ question: String) -> Bool {
        guard !severalStems.isEmpty else { return false }
        return FormLayoutText.words(of: question).contains { word in
            word.count >= Self.stemLength && severalStems.contains(String(word.prefix(Self.stemLength)))
        }
    }

    /// "O que você quer melhorar? *": the question without its star, and whether it had one.
    static func starred(_ text: String) -> (text: String, isStarred: Bool) {
        var trimmed = text.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasSuffix("*") else { return (trimmed, false) }
        while trimmed.hasSuffix("*") { trimmed.removeLast() }
        return (trimmed.trimmingCharacters(in: .whitespaces), true)
    }
}
