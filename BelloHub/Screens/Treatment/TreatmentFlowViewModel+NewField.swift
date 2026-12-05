//
//  TreatmentFlowViewModel+NewField.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    /// "New field" from the visit: of each visit, for this service, with any of the five kinds. Where it shows is the
    /// editor's "appears in" row, which starts with this service.
    var newFieldRequest: NewRecordFieldRequest {
        var start = RecordFieldDraft(newIn: .visit)
        if let service { start.serviceIDs = [service.id] }
        return NewRecordFieldRequest(
            place: .visit, profession: profile.profile?.professions.first, draft: start, showsServices: true
        )
    }

    /// A field she made, which the line lets her edit or delete (R6). The fields every visit has are not.
    func canEditField(_ field: TreatmentFormField) -> Bool { !isLocked && fieldSetting(field)?.isCustom == true }

    func fieldSetting(_ field: TreatmentFormField) -> RecordFieldSetting? {
        profile.template?.fields.first { $0.key == field.key }
    }

    /// A field made from inside the form is in it at once, empty; everything she wrote stays.
    func fieldCreated(_ field: RecordFieldSetting) {
        buildFieldsKeepingAnswers()
        newFieldKey = field.key
    }
}
