//
//  TreatmentFlowViewModel+NewField.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    /// A field made from inside the form is in it at once, empty; everything she wrote stays.
    func fieldCreated(_ field: RecordFieldSetting) {
        buildFieldsKeepingAnswers()
        newFieldKey = field.key
    }
}
