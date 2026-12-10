//
//  FormPageView.swift
//  BelloHub
//

import SwiftUI

/// A saved form's page, pushed from the library and from "Form saved".
struct FormPageView: View {
    let formID: UUID
    @Environment(FormsService.self) private var forms
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.locale) private var locale

    var body: some View {
        FormPageContentView(viewModel: FormPageViewModel(
            formID: formID, forms: forms, responses: responses, links: links, clients: vault?.repository,
            toasts: toasts, services: vault?.repository, locale: locale
        ))
    }
}
