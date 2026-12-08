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
                case .review(let clientID, let responseID):
                    FormResponseReviewView(clientID: clientID, responseID: responseID)
                case .archived: ArchivedFormsView()
                case .healthDetail: HealthFormDetailView()
                case .health: FormTemplatesView()
                }
            }
            .belloSheet(item: $host.builder, onDismiss: host.builderDismissed) { route in
                NavigationStack {
                    FormBuilderView(draft: route.draft, isCopy: route.isCopy, onNext: host.choose)
                }
                .presentationDetents([.large])
            }
            .belloSheet(item: $host.templates, onDismiss: host.templatesDismissed) { route in
                FormTemplatePreviewSheet(
                    templates: route.templates, start: route.start, needsPro: !host.access.canCreate, onUse: host.use
                )
            }
            .belloSheet(isPresented: $host.importsOwnForm, onDismiss: host.importDismissed) {
                FormImportView(
                    onSaved: host.imported, onConsent: host.makeConsent, lacksPro: !host.access.canCreate
                )
            }
            .belloSheet(item: $host.sending) { route in
                FormSendSheet(
                    clientID: route.clientID, linkID: route.linkID, formID: route.formID, purpose: route.purpose,
                    healthChosen: route.formID == nil
                ) { name, start, onSaved in
                    FormSendNewFormView(clientName: name, start: start, onSaved: onSaved)
                }
            }
            .belloSheet(item: $host.consent, onDismiss: host.consentDismissed) { route in
                ConsentEditorSheet(form: route.form, imported: route.imported) { saved in
                    host.consentSaved(saved, in: route)
                }
            }
            .belloSheet(item: $host.tested) { form in FormTestView(form: form) }
            .belloSheet(item: $host.proReason) { _ in FormsProSheet() }
    }
}
