//
//  RecordTemplateViewModel+Failures.swift
//  BelloHub
//

import Foundation

extension RecordTemplateViewModel {
    static var saveFailure: String {
        String(interface: LocalizedStringResource(
            "recordTemplate.error.save",
            defaultValue: "Couldn't save this change. Check your iPhone's storage and try again."
        ))
    }

    /// The field sheet's: it stays open, so it also says that what she typed is still there.
    static var fieldSaveFailure: String {
        String(interface: LocalizedStringResource(
            "recordField.error.save",
            defaultValue: """
                Couldn’t save this field. Everything you typed is still here. Check your iPhone’s storage and try again.
                """
        ))
    }
}
