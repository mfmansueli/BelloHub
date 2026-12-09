//
//  ConsentVersionsView.swift
//  BelloHub
//

import SwiftUI

/// A24b (D228): "Versions" of a consent, pushed from its page (F6): each version with its date and how many signed
/// it, and under it the clients who signed it by link, the current version's with "Signed" and an older one's with
/// "New version" when she asked them to sign again. Their old signatures stay kept with what they signed.
struct ConsentVersionsView: View {
    let formID: UUID
    @Environment(FormsService.self) private var forms
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(VaultService.self) private var vault: VaultService?

    var body: some View {
        ConsentVersionsContentView(viewModel: ConsentVersionsViewModel(
            formID: formID, forms: forms, links: links, clients: vault?.repository
        ))
    }
}
