//
//  ClientAboutSheets.swift
//  BelloHub
//

import Foundation

/// Which sheet of About is open over the record.
struct ClientAboutSheets {
    var filling: ClientFieldRows.Row?
    var newField: NewRecordFieldRequest?
    var editingField: RecordFieldSetting?
    var showsNote = false
    var showsAdd = false
    /// The list whose sheet is open (CV-SO3).
    var editingList: KnowledgeSection?
}
