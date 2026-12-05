//
//  FormResponseReviewView.swift
//  BelloHub
//

import SwiftUI

/// The review's entry: an answer of one client, opened from the record, the Clients list, the form's page or a link.
struct FormResponseReviewView: View {
    let clientID: UUID
    let responseID: UUID
    /// "See in About", which takes her to the client's record. Off inside a sheet, which would stay in front of it.
    var offersAbout = true
    @Environment(VaultService.self) private var vault
    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    /// The next answer she asked for, in place of this one: back goes to where she came from, not through each answer.
    @State private var next: FormResponseReviewViewModel.Next?

    var body: some View {
        let clientID = next?.clientID ?? clientID
        let responseID = next?.responseID ?? responseID
        FormResponseReviewContentView(
            viewModel: FormResponseReviewViewModel(
                clientID: clientID, responseID: responseID, vault: vault, forms: forms, profile: profile,
                responses: responses, toasts: toasts
            ),
            onSeeAbout: seeAbout, onNext: { next = $0 }
        )
        .id(responseID)
    }

    private var seeAbout: ((String) -> Void)? {
        guard offersAbout, let navigation else { return nil }
        let clientID = next?.clientID ?? clientID
        return { key in navigation.openClientAbout(clientID, fieldKey: key) }
    }
}
