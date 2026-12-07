//
//  FormLayoutPhotos.swift
//  BelloHub
//

import Foundation

/// Photo requests in a document's words (form import fidelity, C4). "Send three photos, one from the front and one
/// from each side" is a request for three, labelled front, left side and right side, in the document's language;
/// "if you have spots on the chest, back or neck, send pictures of them" is one more, optional, labelled with those
/// regions; "Do you have photos from before?" stays a question and offers an optional request; a drawing to mark
/// offers one too. A sentence that asks ("Can you send photos?") is a question, not a request. Pure.
enum FormLayoutPhotos {
    struct Request: Equatable {
        /// The words the request shows: the whole question for the main one, its own sentence for an added one.
        var text: String
        var photo: FormPhotoRequest
        var isRequired: Bool
    }

    /// The request a question's lines make (the owner's import test kit): its title, the lines up to the one that
    /// starts its instructions, and those instructions as the request's details ("Opcional. Envie 1 foto de frente,
    /// …"); how many photos either says, when they are taken, and whether the words make it optional or required.
    static func request(lines: [String], language: String) -> Request? {
        let whole = FormLayoutText.joined(lines)
        guard var request = request(in: whole, language: language) else { return nil }
        let parts = split(lines)
        request.photo.purpose = purpose(title: parts.title, whole: whole)
        request.isRequired = isRequired(whole) ?? true
        guard let details = parts.details, details.count <= FormRequestRules.maxPhotoDetailsCharacters else {
            return request
        }
        request.text = parts.title
        request.photo.details = details
        if let count = counted(parts.title) ?? counted(details) {
            let least = request.photo.labels?.count ?? 1
            request.photo.count = min(max(count, least), FormRequestRules.photoCounts.upperBound)
        }
        return request
    }

    /// A line that asks for photos: never a heading, even in bold over its box.
    static func isRequestLine(_ text: String) -> Bool {
        FormLayoutText.sentences(text).contains(where: isInstruction)
    }

    /// A request's title and its instructions: the instructions start at the first line, after the first, that starts
    /// with a capital letter or says "optional" or "required"; a title that wraps goes on in lowercase.
    static func split(_ lines: [String]) -> (title: String, details: String?) {
        let trimmed = lines.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard trimmed.count > 1,
              let cut = trimmed.indices.dropFirst().first(where: { startsInstructions(trimmed[$0]) }) else {
            return (FormLayoutText.joined(trimmed), nil)
        }
        let title = FormLayoutText.joined(Array(trimmed[..<cut]))
        return (FormLayoutText.unnumbered(title), FormLayoutText.joined(Array(trimmed[cut...])))
    }

    private static func startsInstructions(_ line: String) -> Bool {
        let first = FormLayoutText.words(of: line).first ?? ""
        return line.first?.isUppercase == true || FormImportVocabulary.optionalWords.contains(first)
            || FormImportVocabulary.requiredWords.contains(first)
    }

    /// Before the session unless the words say after (the result) or along the way (a follow-up); "before" in the
    /// title wins.
    static func purpose(title: String, whole: String) -> PhotoKind {
        if says(title, FormImportVocabulary.beforeWords) { return .before }
        if says(whole, FormImportVocabulary.afterWords) { return .after }
        if says(whole, FormImportVocabulary.progressWords) { return .progress }
        return .before
    }

    /// "Opcional": false; "Obrigatório": true; nil when the words say neither.
    static func isRequired(_ text: String) -> Bool? {
        if says(text, FormImportVocabulary.optionalWords) { return false }
        if says(text, FormImportVocabulary.requiredWords) { return true }
        return nil
    }

    /// Whole words, or a phrase anywhere ("follow up").
    static func says(_ text: String, _ list: [String]) -> Bool {
        let folded = FormLayoutText.folded(text)
        let words = Set(FormLayoutText.words(of: text))
        return list.contains { item in
            item.contains(" ") || item.contains("-") ? folded.contains(item) : words.contains(item)
        }
    }

    /// The number of photos any of its sentences names ("Envie 2 fotos").
    private static func counted(_ text: String) -> Int? {
        FormLayoutText.sentences(text).lazy.compactMap(number).first
    }

    /// The default number of photos when the words say "photos" and no number.
    static let pluralCount = 3

    /// The request a question makes, if its words ask for photos (not in a question: an instruction).
    static func request(in text: String, language: String) -> Request? {
        let sentences = FormLayoutText.sentences(text)
        guard let asking = sentences.first(where: isInstruction) else { return nil }
        let labels = views(in: asking, language: language) ?? regions(in: asking)
        let count = number(in: asking) ?? labels?.count ?? (isPlural(asking) ? pluralCount : 1)
        let clamped = min(max(count, labels?.count ?? 1), FormRequestRules.photoCounts.upperBound)
        return Request(
            text: text, photo: FormPhotoRequest(purpose: .before, count: clamped, labels: labels), isRequired: true
        )
    }

    /// Requests added to a question: one more sentence asking for photos of regions, "Do you have photos from
    /// before?", or a drawing to mark. Each is optional.
    static func additions(in text: String, hasMainRequest: Bool) -> [Request] {
        let sentences = FormLayoutText.sentences(text)
        var added: [Request] = []
        if hasMainRequest {
            for sentence in sentences.filter(isInstruction).dropFirst() {
                guard let labels = regions(in: sentence) else { continue }
                let photo = FormPhotoRequest(purpose: .before, count: labels.count, labels: labels)
                added.append(Request(text: sentence, photo: photo, isRequired: false))
            }
            return added
        }
        let folded = FormLayoutText.folded(text)
        if let sentence = sentences.first(where: { sentence in
            FormImportVocabulary.havePhotos.contains { FormLayoutText.folded(sentence).contains($0) }
        }) {
            let photo = FormPhotoRequest(purpose: .before, count: pluralCount)
            added.append(Request(text: sentence, photo: photo, isRequired: false))
        } else if FormImportVocabulary.diagram.contains(where: { folded.contains($0) }) {
            added.append(Request(text: text, photo: FormPhotoRequest(purpose: .before, count: 1), isRequired: false))
        }
        return added
    }

    // MARK: - Pieces

    /// A sentence that tells her to send or take photos: a verb to send, a word for photo, and no question mark.
    private static func isInstruction(_ sentence: String) -> Bool {
        guard !FormLayoutText.asks(sentence) else { return false }
        let words = Set(FormLayoutText.words(of: sentence))
        return FormImportVocabulary.photoVerbs.contains { words.contains($0) }
            && FormImportVocabulary.photoNouns.contains { words.contains($0) }
    }

    private static func isPlural(_ sentence: String) -> Bool {
        let words = FormLayoutText.words(of: sentence)
        return words.contains { word in
            FormImportVocabulary.photoNouns.contains(word) && (word.hasSuffix("s") || word.hasSuffix("i")
                || word.hasSuffix("e") && word != "image" && word != "imagine")
        }
    }

    /// "três fotos", "3 photos".
    private static func number(in sentence: String) -> Int? {
        let words = FormLayoutText.words(of: sentence)
        for (index, word) in words.enumerated() where FormImportVocabulary.photoNouns.contains(word) {
            for back in 1...2 where index - back >= 0 {
                let before = words[index - back]
                if let value = Int(before) ?? FormImportVocabulary.numberWords[before] { return value }
            }
        }
        return nil
    }

    /// "One from the front and one from each side": front, left side, right side.
    private static func views(in sentence: String, language: String) -> [String]? {
        let folded = FormLayoutText.folded(sentence)
        guard FormImportVocabulary.frontWords.contains(where: { folded.contains($0) }),
              FormImportVocabulary.sideWords.contains(where: { folded.contains($0) }) else { return nil }
        return FormImportVocabulary.views[language] ?? FormImportVocabulary.views["en"]
    }

    /// The regions a sentence names, as the document writes them, in its order: "Colo", "Costas", "Pescoço".
    private static func regions(in sentence: String) -> [String]? {
        let words = sentence.split { !$0.isLetter }.map(String.init)
        var found: [String] = []
        for word in words where FormImportVocabulary.regions.contains(FormLayoutText.folded(word)) {
            let label = word.prefix(1).uppercased() + word.dropFirst()
            if !found.contains(label) { found.append(label) }
        }
        return found.isEmpty ? nil : Array(found.prefix(FormRequestRules.photoCounts.upperBound))
    }
}
