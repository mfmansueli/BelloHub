//
//  FormResponsesView.swift
//  BelloHub
//

import SwiftUI

/// Every answer to one form, with its points. Opening the list marks nothing as seen.
struct FormResponsesView: View {
    let formID: UUID
    @Environment(FormsService.self) private var forms
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormResponseService.self) private var responses: FormResponseService?

    var body: some View {
        FormResponsesContentView(
            viewModel: FormAnswersViewModel(
                formID: formID, forms: forms, responses: responses, clients: vault?.repository, filter: .all
            ),
            host: FormsHost(forms: forms), title: forms.form(formID)?.title ?? ""
        )
    }
}
