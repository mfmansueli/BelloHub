//
//  ClientFormDraft.swift
//  BelloHub
//

import Foundation

/// What the new-client and edit-client forms hold while she types: raw text, not yet a `Client`. The rules that turn it
/// into one, validate it and tell whether it changed are in `ClientFormRules`.
struct ClientFormDraft: Equatable, Sendable {
    var name = ""
    /// As shown in the field, with its country; read into the stored form on save.
    var phone = PhoneFieldValue()
    var confirmPhone = PhoneFieldValue()
    var email = ""
    var confirmEmail = ""
    /// In the order she chose them.
    var tagIDs: [UUID] = []
    var importantNote = ""
    /// AL-02 (D301): what she is allergic to, chosen from the allergies list or typed, on the new-client form.
    var allergies: [String] = []
    /// Decision 4 (D336): her What to record lines about the client, answered on the new-client form.
    var fieldEntries: [RecordFieldEntry] = []
    var birthday = BirthdayInput()
    var onlineBookingStopped = false
    var stopReason = ""
    var remindersEnabled = true

    /// The same draft with surrounding spaces removed from every text, the form the rules compare and save. The phones
    /// stay as they are: the engine reads the whole text.
    var trimmed: ClientFormDraft {
        var copy = self
        copy.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.confirmEmail = confirmEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.importantNote = importantNote.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.allergies = OptionNameRules.unique(allergies.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) })
            .filter { !$0.isEmpty }
        copy.fieldEntries = fieldEntries.filter { !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        copy.stopReason = stopReason.trimmingCharacters(in: .whitespacesAndNewlines)
        return copy
    }
}
