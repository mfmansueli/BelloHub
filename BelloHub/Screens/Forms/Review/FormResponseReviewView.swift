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

    var body: some View {
        FormResponseReviewContentView(
            viewModel: FormResponseReviewViewModel(
                clientID: clientID, responseID: responseID, vault: vault, forms: forms, profile: profile,
                responses: responses, toasts: toasts
            ),
            onSeeAbout: seeAbout
        )
    }

    private var seeAbout: ((String) -> Void)? {
        guard offersAbout, let navigation else { return nil }
        return { key in navigation.openClientAbout(clientID, fieldKey: key) }
    }
}
