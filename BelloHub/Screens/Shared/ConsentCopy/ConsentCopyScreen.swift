//
//  ConsentCopyScreen.swift
//  BelloHub
//

import SwiftUI

/// The signed copy of a consent, with the Services it reads taken from the environment: where a record or a link's
/// status opens it (D188 12.4).
struct ConsentCopyScreen: View {
    let clientID: UUID
    let consentID: UUID
    /// In its own sheet: a close button (pushed, the back button does it).
    var showsClose = false

    @Environment(VaultService.self) private var vault
    @Environment(FormsService.self) private var forms: FormsService?
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ConsentCopyView(viewModel: ConsentCopyViewModel(
            clientID: clientID, consentID: consentID, vault: vault, forms: forms, responses: responses,
            professionalName: profile?.profile?.displayName ?? "", locale: locale,
            timeZone: profile?.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        ))
        .toolbar {
            if showsClose {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("consentCopy.close")
                }
            }
        }
    }
}
