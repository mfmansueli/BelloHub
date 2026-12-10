//
//  FormSendSheet.swift
//  BelloHub
//

import SwiftUI

/// "Send form" for one client (D132): the one entry the client's record opens, from its ⋯ menu and from Information
/// and Documents (RECORD-1). With `linkID` it opens on that link's status (the record's "Link shared · no answer yet"
/// line). It reads the Services from the environment and hands them to `FormSendContentView`, which owns the
/// ViewModel. `newForm` is the builder that "Create new form" opens (FORMS-A); it calls back with the saved form,
/// which comes back chosen. Without it the row is not offered.
struct FormSendSheet<NewForm: View>: View {
    let clientID: UUID?
    var linkID: UUID?
    var formID: UUID?
    /// "Send form" or "Ask for a signature" (D188 G).
    var purpose = FormSendPurpose.forms
    /// Opens with the health form chosen (its detail's Send, A19-detalhe).
    var healthChosen = false
    let newForm: (
        _ clientName: String?, _ start: FormSendCreateStart, _ onSaved: @escaping (CustomForm) -> Void
    ) -> NewForm

    @Environment(FormLinkService.self) private var links
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(MessageService.self) private var messages: MessageService?
    @Environment(SendQueueService.self) private var memory: SendQueueService?
    @Environment(\.locale) private var locale

    /// `clientID` nil asks who it is for first; `formID` (or `healthChosen`) opens with that form chosen; `linkID`
    /// opens on that link.
    init(
        clientID: UUID?, linkID: UUID? = nil, formID: UUID? = nil, purpose: FormSendPurpose = .forms,
        healthChosen: Bool = false,
        @ViewBuilder newForm: @escaping (
            _ clientName: String?, _ start: FormSendCreateStart, _ onSaved: @escaping (CustomForm) -> Void
        ) -> NewForm
    ) {
        self.clientID = clientID
        self.linkID = linkID
        self.formID = formID
        self.purpose = purpose
        self.healthChosen = healthChosen
        self.newForm = newForm
    }

    var body: some View {
        FormSendContentView(
            viewModel: FormSendViewModel(
                clientID: clientID, linkID: linkID, formID: formID, links: links, vault: vault, forms: links.forms,
                profile: profile?.profile, locale: locale, sender: sender, purpose: purpose,
                healthChosen: healthChosen
            ),
            offersNewForm: ObjectIdentifier(NewForm.self) != ObjectIdentifier(EmptyView.self), newForm: newForm
        )
    }
}

extension FormSendSheet {
    /// Her chat with the link (D179), in the app she used with this client last, else her region's.
    private var sender: ClientSendViewModel {
        ClientSendViewModel(
            messages: messages, memory: memory,
            region: AgendaBusinessContext(profile: profile?.profile).preferredChannel,
            template: FormSendViewModel.messageTemplate
        )
    }
}

extension FormSendSheet where NewForm == EmptyView {
    /// Without a builder: "Create new form" is not offered.
    init(clientID: UUID?, linkID: UUID? = nil, formID: UUID? = nil, purpose: FormSendPurpose = .forms) {
        self.init(clientID: clientID, linkID: linkID, formID: formID, purpose: purpose) { _, _, _ in EmptyView() }
    }
}
