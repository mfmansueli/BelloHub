//
//  ClientFileRules.swift
//  BelloHub
//

import Foundation

/// The rules of a file she keeps for a client (D188 H2.5): which "What is it" chips the sheet offers, what a draft
/// needs before it is saved, what the file is called, and how a draft becomes a `ClientFile`. Pure.
enum ClientFileRules {
    /// The chips that every profession has, before her profession's own.
    static let commonKindIDs = ["exam", "report", "prescription"]
    static let otherKindID = "other"

    /// Exam, report, prescription, then her professions' suggestions (each once, by key and by words), then Other.
    /// `title` gives the words of the common chips and of Other.
    static func kinds(
        suggestions: [ProfessionFileSuggestion], title: (String) -> String
    ) -> [ClientFileKind] {
        var seen = Set<String>()
        var kinds = commonKindIDs.map { ClientFileKind(id: $0, title: title($0)) }
        kinds += suggestions.map { ClientFileKind(id: $0.key, title: $0.title) }
        kinds.append(ClientFileKind(id: otherKindID, title: title(otherKindID)))
        return kinds.filter { seen.insert($0.id).inserted && seen.insert("title." + $0.title.lowercased()).inserted }
    }

    /// A file needs the file itself; everything else is optional.
    static func canSave(_ draft: ClientFileDraft) -> Bool {
        guard let document = draft.document else { return false }
        return ConsentRecordRules.acceptsDocument(bytes: document.data.count)
    }

    /// The name it is kept under: hers, else the chip's words (never "Other"), else nothing (the row shows the file's
    /// own name).
    static func label(for draft: ClientFileDraft, kinds: [ClientFileKind]) -> String? {
        let typed = draft.label.trimmingCharacters(in: .whitespacesAndNewlines)
        if !typed.isEmpty { return typed }
        guard let id = draft.kindID, id != otherKindID else { return nil }
        return kinds.first { $0.id == id }?.title
    }

    /// The file the sheet saves: hers, kept at once (never "To see").
    static func file(
        from draft: ClientFileDraft, kinds: [ClientFileKind], clientID: UUID, id: UUID, existing: ClientFile?
    ) -> ClientFile? {
        guard let document = draft.document else { return nil }
        return ClientFile(
            id: id, clientID: clientID, recordID: draft.recordID, createdAt: draft.date,
            fromClient: existing?.fromClient ?? false, formResponseID: existing?.formResponseID,
            seenAt: existing?.seenAt, label: label(for: draft, kinds: kinds), document: document
        )
    }

    /// What a row calls the file: her label, else the file's name, else nil (the kind's title then).
    static func displayName(_ file: ClientFile) -> String? {
        if let label = file.label?.trimmingCharacters(in: .whitespacesAndNewlines), !label.isEmpty { return label }
        return file.document.fileName
    }
}
