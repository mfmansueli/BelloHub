//
//  View+NewRecordField.swift
//  BelloHub
//

import SwiftUI

private struct NewRecordFieldPresenter: ViewModifier {
    @Binding var request: NewRecordFieldRequest?
    let onCreated: (RecordFieldSetting) -> Void

    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(ToastService.self) private var toasts: ToastService?

    func body(content: Content) -> some View {
        content.belloSheet(item: $request) { request in
            if let profile {
                NewRecordFieldSheet(
                    request: request, profile: profile, services: vault?.repository, toasts: toasts,
                    onCreated: onCreated
                )
            }
        }
    }
}

extension View {
    /// The one "Novo campo" sheet over this screen, which stays as it is underneath. `onCreated` gets the field once
    /// the vault holds it, just before the sheet closes.
    func newRecordField(
        _ request: Binding<NewRecordFieldRequest?>, onCreated: @escaping (RecordFieldSetting) -> Void
    ) -> some View {
        modifier(NewRecordFieldPresenter(request: request, onCreated: onCreated))
    }
}
