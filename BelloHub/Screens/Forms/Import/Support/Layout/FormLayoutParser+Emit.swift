//
//  FormLayoutParser+Emit.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// How the open question, label or paragraph becomes part of the draft once the next thing starts.
extension FormLayoutParser {
    mutating func flush() {
        guard let open = pending else { return }
        pending = nil
        switch open.role {
        case .paragraph: flushParagraph(open)
        case .question, .label, .professional: flushQuestion(open)
        }
    }

    // MARK: - Paragraphs

    /// A declaration waits for its signature; words before the first question are what the form says to the
    /// client; a paragraph with room for an answer under it is a question to check; any other is left out.
    private mutating func flushParagraph(_ open: FormLayoutPending) {
        let text = open.text
        let folded = FormLayoutText.folded(text)
        if leavesOutAsInstruction(open) { return }
        if FormImportVocabulary.declarations.contains(where: { folded.hasPrefix($0) }) {
            if let held = declaration { emitSignature(text: held.text, from: held, isUnclear: false) }
            declaration = open
            return
        }
        // A request for photos or files, or words that ask without a question mark ("Se teve alergia, informe o
        // produto e descreva a reação."): a question.
        if FormLayoutPhotos.isRequestLine(text) || FormLayoutFiles.isRequestLine(text)
            || FormLayoutCues.asksInWords(text) && FormLayoutText.words(of: text).count <= 20 {
            var question = open
            question.role = .question
            flushQuestion(question)
            return
        }
        if !open.fields.isEmpty || open.answerLines >= 1.6 || open.blankLines > 0 {
            var question = open
            question.role = .question
            flushQuestion(question, review: .unclear)
            return
        }
        if draft.questions.isEmpty {
            draft.details = draft.details.isEmpty ? text : draft.details + "\n" + text
        } else {
            leaveOut(text, index: open.line, reason: .notAQuestion)
        }
    }

    // MARK: - Questions

    private mutating func flushQuestion(_ open: FormLayoutPending, review given: FormImportReview? = nil) {
        if leavesOutAsInstruction(open) { return }
        let starred = FormLayoutCues.starred(FormLayoutText.unnumbered(open.text))
        let bare = FormLayoutText.withoutColon(starred.text)
        let isLabelLike = open.role == .label || !FormLayoutText.asks(bare)
        if signs(open, label: bare, isLabelLike: isLabelLike) { return }
        var question = CustomFormQuestion(text: bare, kind: .text, isRequired: starred.isStarred)
        var review = given
        let personal = isLabelLike ? Self.personalInput(bare) : nil
        let leftOver = answer(&question, review: &review, open: open)
        // Name, date, phone, e-mail, address: the app records them; administrative lines never become questions.
        if personal != nil, question.kind == .text {
            let signed = lastEmitted == .initials || lastEmitted == .signature
            leaveOut(bare, index: open.line, reason: signed ? .coveredBySignature : .personalDetails)
            return
        }
        if let leftOver { leaveOut(leftOver, index: open.line, reason: .notAQuestion) }
        if question.kind.isRequest, review == .unclear { review = nil }
        if open.isForProfessional { question.isForProfessional = true }
        let folded = FormLayoutText.folded(question.text)
        if FormImportVocabulary.diagram.contains(where: { folded.contains($0) }) { review = .diagram }
        if review == nil, Self.isUnanswered(open, question: question) { review = .unclear }
        emit(question, from: open, review: review)
        for added in FormLayoutPhotos.additions(in: question.text, hasMainRequest: question.kind == .photoRequest)
        where !open.isForProfessional {
            var request = CustomFormQuestion(text: added.text, kind: .photoRequest, isRequired: added.isRequired)
            request.photo = added.photo
            emit(request, from: open, review: review == .diagram ? .diagram : nil, isAddition: true)
        }
    }

    /// A signature field or line becomes the signature step; initials beside it are what it records (C5).
    private mutating func signs(_ open: FormLayoutPending, label: String, isLabelLike: Bool) -> Bool {
        if open.fields.contains(where: { $0.kind == .signature })
            || isLabelLike && open.options.isEmpty && open.role != .professional
            && Self.matches(label, FormImportVocabulary.signature) {
            emitSignature(text: declaration?.text ?? label, from: open, isUnclear: false)
            return true
        }
        if isLabelLike, open.options.isEmpty, Self.matches(label, FormImportVocabulary.initials) {
            leaveOut(label, index: open.line, reason: .coveredBySignature)
            lastEmitted = .initials
            return true
        }
        return false
    }

    /// The question's answer type, from its options, its words and the room for the answer (C3, C4). Returns the
    /// words it had no place for (a file request's instructions), for the left-out list.
    private func answer(
        _ question: inout CustomFormQuestion, review: inout FormImportReview?, open: FormLayoutPending
    ) -> String? {
        var options = open.options
        if options.isEmpty, open.fields.isEmpty, open.lines.count == 1,
           let inline = FormLayoutLines.inlineOptions(question.text) {
            question.text = inline.question
            options = inline.options
        }
        if !options.isEmpty {
            var decision = FormLayoutChoice.decide(question: question.text, options: options, isRadio: open.isRadio)
            // A written cue ("Marque todas as regiões") comes before any guess.
            if decision.kind != .yesNo, cues.meansSeveral(question.text) {
                decision = FormLayoutChoice.Decision(kind: .multipleChoice, isSure: true)
            } else if decision.kind == .multipleChoice, !decision.isSure, cues.namesSeveral {
                // "Marque todas as regiões" names the question that takes several; this one takes one.
                decision.kind = .singleChoice
            }
            question.kind = decision.kind
            question.options = decision.kind == .yesNo ? [.yes, .no] : options.map { FormOption(text: $0) }
            question.asksDetails = open.asksDetails
            if !decision.isSure { review = .choiceKind }
            return nil
        }
        return answerWithoutOptions(&question, open: open)
    }

    private func answerWithoutOptions(_ question: inout CustomFormQuestion, open: FormLayoutPending) -> String? {
        if let scale = FormLayoutChoice.scale(in: question.text) {
            question.kind = .singleChoice
            question.options = scale.map { FormOption(text: $0) }
            let asking = FormLayoutText.sentences(question.text).filter(FormLayoutText.asks).count
            question.asksDetails = open.asksDetails || asking > 1
            return nil
        }
        if !open.isForProfessional, let request = FormLayoutPhotos.request(lines: open.lines, language: language) {
            question.text = FormLayoutText.withoutColon(FormLayoutText.unnumbered(request.text))
            question.kind = .photoRequest
            question.photo = request.photo
            question.isRequired = request.isRequired
            return nil
        }
        if !open.isForProfessional, let request = FormLayoutFiles.request(lines: open.lines) {
            question.text = FormLayoutText.withoutColon(FormLayoutText.unnumbered(request.text))
            question.kind = .fileRequest
            question.file = request.file
            question.isRequired = request.isRequired
            return request.details
        }
        question.asksDetails = false
        // "Quantas sessões já fez?" asks for a number, whatever room the paper leaves, unless its words or a tall
        // field ask for a text.
        if Self.asksNumber(question.text), !Self.isLongForSure(open) {
            question.kind = .number
        } else if Self.isLong(open) {
            question.input = .long
        }
        return nil
    }

    /// A tall field, two fill-in lines or more, a box's room under it (a label's room only when something follows it
    /// on the page: a label's blank is beside it), or words that ask for a text ("Remarks", "Describe").
    /// Words with nothing that asks and nothing to answer in: no number, no "?", no field, no options, no room.
    private static func isUnanswered(_ open: FormLayoutPending, question: CustomFormQuestion) -> Bool {
        guard question.text.contains(where: \.isLetter) else { return true }
        guard question.kind == .text, question.input == nil, open.role == .question else { return false }
        return FormLayoutText.numbered(open.text) == nil && !FormLayoutText.asks(open.text) && open.fields.isEmpty
            && open.answerLines < 1.6 && open.blankLines == 0
    }

    /// A tall field, two fill-in lines, or words that ask for a text.
    private static func isLongForSure(_ open: FormLayoutPending) -> Bool {
        if let field = open.fields.first { return field.isMultiline && field.frame.height >= 28 }
        let words = Set(FormLayoutText.words(of: open.text))
        return open.blankLines >= 2 || FormImportVocabulary.longAnswers.contains(where: { words.contains($0) })
    }

    private static func isLong(_ open: FormLayoutPending) -> Bool {
        if let field = open.fields.first { return field.isMultiline && field.frame.height >= 28 }
        if open.blankLines >= 2 { return true }
        let words = Set(FormLayoutText.words(of: open.text))
        if FormImportVocabulary.longAnswers.contains(where: { words.contains($0) }) { return true }
        if open.role == .label && open.gapReachesPageEnd { return false }
        return open.answerLines >= 3.6
    }

    /// "How many glasses of water?", "Qual a sua idade?": one short question asking for a count.
    private static func asksNumber(_ text: String) -> Bool {
        let asking = FormLayoutText.sentences(text).filter(FormLayoutText.asks)
        guard asking.count == 1, let sentence = asking.first else { return false }
        let start = String(FormLayoutText.folded(sentence).drop { !$0.isLetter })
        if FormImportVocabulary.numberCues.contains(where: { start.hasPrefix($0) }) { return true }
        let words = FormLayoutText.words(of: sentence)
        return words.count <= 8 && words.contains { FormImportVocabulary.numberNouns.contains($0) }
    }

    /// A line for something the app may know (a name, a date, a phone, an e-mail, an address), with its input.
    struct PersonalLine {
        var input: FormTextInput?
    }

    static func personalInput(_ label: String) -> PersonalLine? {
        // "Name: ____  Date: __/__/__" on one line: every label on it is a personal detail.
        let labels = label.split(separator: ":").map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { $0.contains(where: \.isLetter) }
        if labels.count > 1 {
            return labels.allSatisfy { personalInput($0) != nil } ? PersonalLine(input: nil) : nil
        }
        if let labels = sideBySide(label), labels.allSatisfy({ personalInput($0) != nil }) {
            return PersonalLine(input: nil)
        }
        guard FormLayoutText.words(of: label).count <= 5 else { return nil }
        if matches(label, FormImportVocabulary.date) { return PersonalLine(input: .date) }
        if matches(label, FormImportVocabulary.email) { return PersonalLine(input: .email) }
        if matches(label, FormImportVocabulary.phone) { return PersonalLine(input: .phone) }
        if matches(label, FormImportVocabulary.name) || matches(label, FormImportVocabulary.address)
            || FormImportVocabulary.place.contains(FormLayoutText.folded(label).trimmingCharacters(in: .whitespaces)) {
            return PersonalLine(input: nil)
        }
        return nil
    }

    /// "Nome da cliente   Nome da profissional", "Local   Data": labels side by side with no colon, cut where each
    /// personal word starts. Nil when no second label starts on the line.
    static func sideBySide(_ label: String) -> [String]? {
        let words = label.split(separator: " ").map(String.init)
        let starts = [0] + words.indices.dropFirst().filter { index in
            let word = FormLayoutText.folded(words[index])
            return Self.personalStarts.contains(word)
        }
        guard starts.count > 1 else { return nil }
        return zip(starts, starts.dropFirst() + [words.count]).map { words[$0..<$1].joined(separator: " ") }
    }

    /// The first word of every personal label, where a label beside another starts.
    private static let personalStarts: Set<String> = Set(
        (FormImportVocabulary.date + FormImportVocabulary.email + FormImportVocabulary.phone
            + FormImportVocabulary.name + FormImportVocabulary.address + FormImportVocabulary.place)
            .compactMap { $0.split(separator: " ").first.map(String.init) }
    )

    /// The label is one of the words, or starts with one followed by more words.
    static func matches(_ label: String, _ words: [String]) -> Bool {
        let folded = FormLayoutText.folded(label).trimmingCharacters(in: .whitespaces)
        return words.contains { folded == $0 || folded.hasPrefix($0 + " ") }
    }

    // MARK: - Emitting

    mutating func emitSection(
        _ text: String, fontSize: Double, element: FormLayoutOrder.Element, index: Int, level given: Int? = nil,
        isForProfessional: Bool = false
    ) {
        let words = FormLayoutText.withoutColon(FormLayoutText.unnumbered(text))
        let level: Int
        if let given {
            level = given
        } else if let recognized = recognizedLevel(of: text) {
            level = recognized
        } else if let first = levelOneSize, fontSize < first - 0.3 {
            level = 2
        } else {
            level = 1
            if levelOneSize == nil {
                levelOneSize = fontSize
                levelOneLine = index
            }
        }
        if !isForProfessional { inProfessionalBlock = false }
        gridColumns = nil
        var section = CustomFormQuestion(
            text: words, kind: .section, isRequired: false, section: FormSectionHeading(level: level)
        )
        section.isForProfessional = isForProfessional || inProfessionalBlock
        draft.questions.append(FormImportQuestion(
            question: section, line: index, source: text, page: element.page + 1
        ))
        lastEmitted = .other
        headingTail = fontSize > 0
            ? HeadingTail(
                fontSize: fontSize, bottom: element.frame.maxY, page: element.page, isTitle: false, text: words
            )
            : nil
    }

    /// A signature step: the declaration she signs, or the signature line's words when there is none (C5). A date
    /// line just before it is what the signature records itself.
    mutating func emitSignature(text: String, from open: FormLayoutPending, isUnclear: Bool) {
        let signature = CustomFormQuestion(text: text, kind: .signature, isRequired: true)
        emit(signature, from: declaration ?? open, review: isUnclear ? .unclear : nil)
        declaration = nil
        lastEmitted = .signature
    }

    mutating func emit(
        _ question: CustomFormQuestion, from open: FormLayoutPending, review given: FormImportReview?,
        isAddition: Bool = false
    ) {
        var review = given
        let limit = CustomFormRules.textLimit(of: question.kind)
        if question.text.count > limit || question.options.count > CustomFormRules.maxOptions { review = .tooLong }
        var item = FormImportQuestion(
            question: question, line: open.line, source: open.text, page: open.page + 1, review: review,
            isAddition: isAddition
        )
        item.isMisread = open.confidence < FormLayout.lowConfidence
        item.optionsSource = open.optionsSource
        draft.questions.append(item)
        lastEmitted = .other
        headingTail = nil
    }

    // MARK: - Instructions

    /// "Marque todas as regiões de interesse.", "* Resposta obrigatória": what it says is kept for the questions
    /// after it, and the line goes with the form's words to the client before the first question, or with what was
    /// left out after it. "As perguntas continuam na página seguinte" is paper only.
    mutating func leavesOutAsInstruction(_ open: FormLayoutPending) -> Bool {
        guard open.options.isEmpty, open.fields.isEmpty, !open.isForProfessional else { return false }
        let text = open.text
        if FormLayoutCues.isContinuationNote(text) {
            leaveOut(text, index: open.line, reason: .pageFurniture)
            return true
        }
        guard FormLayoutCues.isInstruction(text), !FormLayoutText.asks(text) else { return false }
        cues.note(text)
        if draft.questions.contains(where: { $0.question.kind.isQuestion }) {
            leaveOut(text, index: open.line, reason: .notAQuestion)
        } else {
            draft.details = draft.details.isEmpty ? text : draft.details + "\n" + text
        }
        return true
    }
}
