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

    @Environment(VaultService.self) private var vault
    @Environment(FormsService.self) private var forms: FormsService?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.locale) private var locale

    var body: some View {
        ConsentCopyView(viewModel: ConsentCopyViewModel(
            clientID: clientID, consentID: consentID, vault: vault, forms: forms,
            professionalName: profile?.profile?.displayName ?? "", locale: locale,
            timeZone: profile?.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        ))
    }
}
