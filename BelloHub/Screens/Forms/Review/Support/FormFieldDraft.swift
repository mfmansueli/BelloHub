//
//  FormFieldDraft.swift
//  BelloHub
//

import Foundation

/// The client field a form question suggests: its words as the name, the same type and the same answers. She changes
/// what she likes before adding it. No IO.
enum FormFieldDraft {
    static func make(question: CustomFormQuestion, optionText: (FormOption) -> String) -> RecordFieldDraft {
        var draft = RecordFieldDraft(newIn: .client)
        draft.name = name(from: question.text)
        draft.kind = kind(of: question.kind)
        draft.answers = draft.kind.hasOptions ? question.options.map(optionText) : []
        return draft
    }

    /// The question without its question mark, up to the last whole word a field's name has room for.
    static func name(from text: String, limit: Int = RecordTemplateEditor.maximumNameLength) -> String {
        let marks = CharacterSet(charactersIn: "?¿؟!¡.:…").union(.whitespacesAndNewlines)
        let words = text.trimmingCharacters(in: marks).split(whereSeparator: \.isWhitespace)
        var name = ""
        for word in words {
            let longer = name.isEmpty ? String(word) : "\(name) \(word)"
            guard longer.count <= limit else { break }
            name = longer
        }
        return name.trimmingCharacters(in: marks.union(CharacterSet(charactersIn: ",;")))
    }

    private static func kind(of kind: FormQuestionKind) -> RecordFieldKind {
        switch kind {
        case .text: .text
        case .singleChoice: .choice
        case .multipleChoice: .multiChoice
        case .number: .number
        case .yesNo: .yesNo
        // Photos and files land in the visit and in Documents (D188), never in a client field; the review offers no
        // field for them, so this is only the safe answer if one ever asks.
        case .photoRequest, .fileRequest, .section, .signature: .text
        }
    }
}
