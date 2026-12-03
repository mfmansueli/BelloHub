//
//  FormLinksView.swift
//  BelloHub
//

import SwiftUI

/// A form's links, for whom and how each one is; a tap opens the link to share it again, check it or end it.
struct FormLinksView: View {
    let formID: UUID
    @Environment(FormsService.self) private var forms
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormLinkService.self) private var links: FormLinkService?

    var body: some View {
        FormLinksContentView(
            viewModel: FormLinksViewModel(formID: formID, links: links, clients: vault?.repository),
            host: FormsHost(forms: forms), title: forms.form(formID)?.title ?? ""
        )
    }
}
