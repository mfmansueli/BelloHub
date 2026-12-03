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
    let newForm: (_ clientName: String?, _ onSaved: @escaping (CustomForm) -> Void) -> NewForm

    @Environment(FormLinkService.self) private var links
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.locale) private var locale

    /// `clientID` nil asks who it is for first; `formID` opens with that form chosen; `linkID` opens on that link.
    init(
        clientID: UUID?, linkID: UUID? = nil, formID: UUID? = nil,
        @ViewBuilder newForm: @escaping (_ clientName: String?, _ onSaved: @escaping (CustomForm) -> Void) -> NewForm
    ) {
        self.clientID = clientID
        self.linkID = linkID
        self.formID = formID
        self.newForm = newForm
    }

    var body: some View {
        FormSendContentView(
            viewModel: FormSendViewModel(
                clientID: clientID, linkID: linkID, formID: formID, links: links, vault: vault, forms: links.forms,
                professions: profile?.profile?.professions ?? [], locale: locale
            ),
            offersNewForm: ObjectIdentifier(NewForm.self) != ObjectIdentifier(EmptyView.self), newForm: newForm
        )
    }
}

extension FormSendSheet where NewForm == EmptyView {
    /// Without a builder: "Create new form" is not offered.
    init(clientID: UUID?, linkID: UUID? = nil, formID: UUID? = nil) {
        self.init(clientID: clientID, linkID: linkID, formID: formID) { _, _ in EmptyView() }
    }
}
