//
//  NewRecordFieldRequest.swift
//  BelloHub
//

import Foundation

/// What a door asks of the new-field sheet: where the field goes, and what it already knows of it.
struct NewRecordFieldRequest: Identifiable, Equatable, Sendable {
    let id = UUID()
    let place: RecordFieldPlace
    /// The visit's own profession; nil takes the one Record fields opens with.
    var profession: ProfessionID?
    /// The name, kind and options the door already has (a form question's); nil starts empty.
    var draft: RecordFieldDraft?
    /// The "appears in" row: off where the door does not choose services.
    var showsServices = false
    /// One line about what happens after adding, already in the interface language.
    var note: String?
}
