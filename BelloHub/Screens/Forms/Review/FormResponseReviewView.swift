//
//  FormResponseReviewView.swift
//  BelloHub
//

import SwiftUI

/// The review of one answer to one of her forms (FORMS-C, D133), pushed as `RecordRoute.formResponse` from the
/// record's "Para ver", a History or Documents line and the link's status. It reads the Services from the environment
/// and hands them to `FormResponseReviewContentView`, which owns the ViewModel.
struct FormResponseReviewView: View {
    let clientID: UUID
    let responseID: UUID
    @Environment(VaultService.self) private var vault
    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        FormResponseReviewContentView(
            viewModel: FormResponseReviewViewModel(
                clientID: clientID, responseID: responseID, vault: vault, forms: forms, profile: profile,
                responses: responses, toasts: toasts
            )
        )
    }
}
