//
//  FieldAnswerRules.swift
//  BelloHub
//

import Foundation

/// The answers one field of her template offers (D130): which are active, whether a kind has answers at all and how
/// long one may be. Adding, renaming and removing answers belong to the field editor (`RecordTemplateEditor`).
///
/// A written field's answers are its quick answers (`RecordFieldSetting.quickAnswers`): the profession's until she
/// changes one, hers after (`replacesCatalogAnswers`). A choice field's answers are its options, and a choice needs at
/// least `RecordTemplateEditor.minimumOptions` active ones. Records keep
/// the words they were written with: nothing here touches a saved record.
enum FieldAnswerRules {
    /// The answers offered now, in her order.
    static func active(_ field: RecordFieldSetting, catalogTags: [String]) -> [String] {
        switch field.kind {
        case .text: field.quickAnswers(catalogTags: catalogTags)
        case .choice, .multiChoice: field.options
        case .number, .yesNo: []
        }
    }

    /// Whether the field has a list of answers at all (a number is typed, yes or no is fixed).
    static func hasAnswers(_ kind: RecordFieldKind) -> Bool {
        kind == .text || kind.hasOptions
    }

    /// The longest answer: a choice keeps the editor's limit, a written field's quick answers the saved-word limit.
    static func maximumLength(of kind: RecordFieldKind) -> Int {
        kind.hasOptions ? RecordTemplateEditor.maximumOptionLength : OptionNameRules.maxLength
    }
}
