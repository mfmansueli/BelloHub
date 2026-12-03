//
//  FormsHostPresenter.swift
//  BelloHub
//

import SwiftUI

/// Every screen and sheet a forms screen can open (`FormsHost`).
struct FormsHostPresenter: ViewModifier {
    @Bindable var host: FormsHost

    func body(content: Content) -> some View {
        content
            .navigationDestination(item: $host.route) { route in
                switch route {
                case .page(let formID): FormPageView(formID: formID)
                case .responses(let formID): FormResponsesView(formID: formID)
                case .links(let formID): FormLinksView(formID: formID)
                case .review(let clientID, let responseID):
                    FormResponseReviewView(clientID: clientID, responseID: responseID)
                case .archived: ArchivedFormsView()
                case .health: FormTemplatesView()
                }
            }
            .belloSheet(item: $host.builder, onDismiss: host.builderDismissed) { route in
                NavigationStack {
                    FormBuilderView(draft: route.draft, isCopy: route.isCopy, onNext: host.choose)
                }
                .presentationDetents([.large])
            }
            .belloSheet(item: $host.sending) { route in
                FormSendSheet(clientID: route.clientID, linkID: route.linkID, formID: route.formID) { name, onSaved in
                    FormSendNewFormView(clientName: name, onSaved: onSaved)
                }
            }
            .belloSheet(item: $host.tested) { form in FormTestView(form: form) }
            .belloSheet(item: $host.proReason) { reason in FormsProSheet(reason: reason) }
    }
}
