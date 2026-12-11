//
//  ClientAnswerView.swift
//  BelloHub
//

import SwiftUI

/// The one answer page (F16, CV-RE1/RE2, D306): an answer of one client, the health form or one of her forms, opened
/// from the record's Documents and History, the Clients list, Alerts, the form's page, a link's status or the send
/// sheet. Both read the same way: the client and how it came on top, what matters first (allergies, the result), what
/// changed since last time, the answers, her part, and "Keep on record" (CV-RE3). It reads the Services from the
/// environment and hands them to the page that owns the ViewModel. Opening it is looking at it (D231).
struct ClientAnswerView: View {
    enum Answer: Hashable, Sendable {
        /// A health form, by its id.
        case healthForm(UUID)
        /// An answer to one of her forms (`FormResponse.id`).
        case form(UUID)
    }

    let clientID: UUID
    let answer: Answer
    /// "See in About", which takes her to the client's record. Off inside a sheet, which would stay in front of it.
    var offersAbout = true
    @Environment(VaultService.self) private var vault
    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(MailboxService.self) private var mailbox: MailboxService?
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.photoProcessing) private var photoProcessing
    @Environment(\.locale) private var locale
    /// The next answer she asked for, in place of this one: back goes to where she came from, not through each answer.
    @State private var next: FormResponseReviewViewModel.Next?

    var body: some View {
        switch answer {
        case .healthForm(let formID):
            HealthAnswerPage(viewModel: ClientHealthViewModel(
                clientID: clientID, formID: formID, repository: vault.repository, records: vault.repository,
                profile: profile, photos: photoProcessing, locale: locale, toasts: toasts
            ))
            .task { mailbox?.markFormSeen(formID: formID) }
        case .form(let responseID):
            formPage(responseID)
        }
    }

    private func formPage(_ responseID: UUID) -> some View {
        let clientID = next?.clientID ?? clientID
        let responseID = next?.responseID ?? responseID
        return FormResponseReviewContentView(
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
