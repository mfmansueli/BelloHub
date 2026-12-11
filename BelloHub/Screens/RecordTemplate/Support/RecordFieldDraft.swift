//
//  RecordFieldDraft.swift
//  BelloHub
//

import Foundation

/// The values of the field editor while she fills it in (D130: one editor for record and visit fields). The answers
/// are the rows as she types them, blanks included while she fills a new one; `options` is the cleaned list the rules
/// work with. A visit field also carries "Necessário para finalizar", "Em uso" and "Aparece em"; a client field
/// "Mostrar em Importante saber". The editor saves them all at once with "Salvar".
struct RecordFieldDraft: Equatable, Sendable {
    var name = ""
    var kind = RecordFieldKind.text
    var answers: [String] = []
    var unit = ""
    var isRequired = false
    var isOn = true
    var showsInImportant = false
    var serviceIDs: [UUID] = []
    /// The suggestions she archived in the sheet (MR-C11); nil when the sheet does not show them, so a save keeps the
    /// field's archived words as they are.
    var archived: [String]?

    init() {}

    /// A new field: a visit field starts as "Uma opção" with two empty answers, as the prototype's editor does; a
    /// client field starts as free text.
    init(newIn place: RecordFieldPlace) {
        kind = place == .visit ? .choice : .text
        answers = kind.hasOptions ? ["", ""] : []
    }

    /// A draft that starts from a field she already has. `answers` are what the field offers now (a written field's
    /// quick answers, the profession's until she changes them).
    init(editing field: RecordFieldSetting, answers: [String]? = nil) {
        name = field.customName ?? ""
        kind = field.kind
        self.answers = answers ?? (FieldAnswerRules.hasAnswers(field.kind) ? field.options : [])
        unit = field.unit ?? ""
        isRequired = field.isRequired
        isOn = field.isOn
        showsInImportant = field.showsInImportant
        serviceIDs = field.serviceIDs
    }

    /// The answers as one text, a line per answer: how the earlier sheet and its tests wrote them.
    var optionsText: String {
        get { answers.joined(separator: "\n") }
        set { answers = newValue.components(separatedBy: .newlines) }
    }

    /// The answers she typed: whitespace collapsed, blanks and repeats (ignoring case and accents) dropped.
    var options: [String] { RecordTemplateEditor.parseOptions(answers.joined(separator: "\n")) }

    /// The kind chosen: a choice gets two answer rows to fill when it has none yet.
    mutating func choose(_ kind: RecordFieldKind) {
        self.kind = kind
        if kind.hasOptions, answers.filter({ !$0.isEmpty }).isEmpty, answers.count < 2 {
            answers = ["", ""]
        }
    }
}
