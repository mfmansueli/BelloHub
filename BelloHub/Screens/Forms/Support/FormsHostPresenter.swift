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
                    ClientAnswerView(clientID: clientID, answer: .form(responseID))
                case .archived: ArchivedFormsView()
                case .healthDetail: HealthFormDetailView()
                case .health: FormTemplatesView()
                case .consentVersions(let formID): ConsentVersionsView(formID: formID)
                }
            }
            .belloSheet(item: $host.builder, onDismiss: host.builderDismissed) { route in
                NavigationStack {
                    FormBuilderView(draft: route.draft, isCopy: route.isCopy, onNext: host.choose)
                }
                .presentationDetents([.large])
            }
            .belloSheet(item: $host.gallery, onDismiss: host.galleryDismissed) { route in
                FormGallerySheet(
                    kind: route.kind, templates: route.templates, professions: route.professions,
                    needsPro: !host.access.canCreate, onBlank: { host.choose(.blank(route.kind)) },
                    onUse: { host.choose(.template($0)) }
                )
            }
            .formImportSourcePicker(start: $host.paperStart, onPick: host.picked)
            .belloSheet(item: $host.importing, onDismiss: host.importDismissed) { route in
                FormImportView(
                    pick: route.pick, onSaved: host.imported, onConsent: host.makeConsent,
                    lacksPro: !host.access.canCreate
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
            .belloSheet(item: $host.fillingHere) { form in ClientModeWhoSheet(handing: .form(form)) }
            .belloSheet(isPresented: $host.fillsHealthHere) { ClientModeWhoSheet(handing: .health) }
            .belloSheet(item: $host.proReason) { _ in FormsProSheet() }
    }
}
