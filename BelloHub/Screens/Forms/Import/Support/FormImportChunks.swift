//
//  FormImportChunks.swift
//  BelloHub
//

import Foundation

/// The model's part of the import (form import fidelity, C8), as pure rules: which flagged items it is asked about,
/// in chunks that fit its small context, and how its verdicts change the draft. The model never sees a whole form
/// and never returns words: what it can change is a choice's one-or-several and what an unclear line is.
enum FormImportChunks {
    /// Characters per request: the on-device model's context is about 4,000 tokens, instructions and answer included.
    static let budget = 1_800

    /// The items to put to the model: a choice whose one-or-several is unknown, a line the parser could not place
    /// (unless Vision misread it: it stays a question to check, whatever the model would say).
    static func checks(in draft: FormImportDraft) -> [FormDraftCheck] {
        draft.questions.enumerated().compactMap { index, item in
            switch item.review {
            case .choiceKind:
                return FormDraftCheck(
                    index: index, question: .oneOrSeveral, text: item.question.text,
                    options: item.question.options.map(\.text)
                )
            case .unclear where item.question.kind == .text && !item.isMisread:
                return FormDraftCheck(index: index, question: .whatIsIt, text: item.question.text, options: [])
            default:
                return nil
            }
        }
    }

    /// The line as a heading of level 2, the professional's mark kept (C6).
    private static func heading(_ question: CustomFormQuestion) -> CustomFormQuestion {
        var heading = CustomFormQuestion(
            id: question.id, text: question.text, kind: .section, isRequired: false,
            section: FormSectionHeading(level: 2)
        )
        heading.isForProfessional = question.isForProfessional
        return heading
    }

    /// An instruction to the client is a sentence: it ends like one or is long. A short line with no full stop that the
    /// model calls an instruction ("Rotina de manhã e à noite") is a heading, kept in the form instead of left out.
    static func readsAsSentence(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        return trimmed.last.map { ".!。۔".contains($0) } == true || FormLayoutText.words(of: trimmed).count > 8
    }

    /// The checks in order, cut into requests of at most `budget` characters; an item bigger than the budget is
    /// cut to half of it (the start of a question says what it is).
    static func chunks(_ checks: [FormDraftCheck], budget: Int = budget) -> [[FormDraftCheck]] {
        var chunks: [[FormDraftCheck]] = []
        var current: [FormDraftCheck] = []
        var used = 0
        for check in checks {
            let fitted = check.size > budget
                ? FormDraftCheck(index: check.index, question: check.question,
                                 text: String(check.text.prefix(budget / 2)), options: check.options)
                : check
            if !current.isEmpty, used + fitted.size > budget {
                chunks.append(current)
                current = []
                used = 0
            }
            current.append(fitted)
            used += fitted.size
        }
        if !current.isEmpty { chunks.append(current) }
        return chunks
    }

    /// The draft with the verdicts applied: only a verdict that answers what was asked, about an item that was
    /// asked; a decided item is no longer flagged. An instruction leaves the questions for the left-out list, never
    /// silently. A misread line (low OCR confidence) is never made a heading or left out: it stays a question, still
    /// flagged, because a guess about words Vision could not read is not worth a lost question. A heading keeps the
    /// professional's mark (C6).
    static func merged(_ verdicts: [FormDraftVerdict], into draft: FormImportDraft,
                       asked: [FormDraftCheck]) -> FormImportDraft {
        let questions = Dictionary(asked.map { ($0.index, $0.question) }, uniquingKeysWith: { first, _ in first })
        var result = draft
        var removed: Set<Int> = []
        for verdict in verdicts where draft.questions.indices.contains(verdict.index) {
            guard let question = questions[verdict.index] else { continue }
            var item = result.questions[verdict.index]
            if item.isMisread, question == .whatIsIt { continue }
            switch (question, verdict.choice) {
            case (.oneOrSeveral, .one): item.question.kind = .singleChoice
            case (.oneOrSeveral, .several): item.question.kind = .multipleChoice
            case (.whatIsIt, .question): break
            case (.whatIsIt, .heading):
                item.question = Self.heading(item.question)
            case (.whatIsIt, .instruction) where !Self.readsAsSentence(item.question.text):
                item.question = Self.heading(item.question)
            case (.whatIsIt, .instruction):
                removed.insert(verdict.index)
                result.leftOut.append(
                    FormImportLeftOut(line: item.line, text: item.question.text, reason: .notAQuestion)
                )
            default: continue
            }
            item.review = nil
            result.questions[verdict.index] = item
        }
        result.questions = result.questions.enumerated().filter { !removed.contains($0.offset) }.map(\.element)
        return result
    }
}
