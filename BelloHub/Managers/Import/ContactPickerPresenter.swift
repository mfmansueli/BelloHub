//
//  ContactPickerPresenter.swift
//  BelloHub
//

import SwiftUI

/// Puts `ContactPickerHost` behind the content, so the system picker opens whenever `importer.isPickerPresented`
/// is true and its answer (or its cancellation) always reaches `importer.finishPicking`, which ends a waiting
/// `pickContacts()`.
struct ContactPickerPresenter: ViewModifier {
    let importer: any ContactsImporting

    func body(content: Content) -> some View {
        content.background {
            ContactPickerHost(isRequested: importer.isPickerPresented) { importer.finishPicking($0) }
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    /// Shows the system contact picker whenever `importer` asks for it.
    func contactPicker(for importer: any ContactsImporting) -> some View {
        modifier(ContactPickerPresenter(importer: importer))
    }
}
