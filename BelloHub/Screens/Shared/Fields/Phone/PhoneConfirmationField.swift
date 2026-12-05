//
//  PhoneConfirmationField.swift
//  BelloHub
//

import SwiftUI

/// The number typed a second time. One form has one country control: this text is read in the first field's country,
/// unless it carries its own.
struct PhoneConfirmationField: View {
    let title: LocalizedStringResource
    let phone: PhoneFieldValue
    @Binding var value: PhoneFieldValue
    let editor: PhoneFieldEditor
    let prompt: LocalizedStringResource
    var error: LocalizedStringResource?
    let identifier: String

    var body: some View {
        PhoneFieldFrame(title: title, error: error, identifier: identifier) {
            PhoneTextBox(
                title: title, value: $value, prompt: prompt, error: error, identifier: identifier,
                composing: { editor.composing($1, in: $0) },
                edit: { editor.edited($0, confirming: phone, by: PhoneFieldChange($1)) }
            )
        }
    }
}
