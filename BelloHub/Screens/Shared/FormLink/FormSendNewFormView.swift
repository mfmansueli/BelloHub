//
//  FormSendNewFormView.swift
//  BelloHub
//

import SwiftUI

/// "Or create one now" from the send sheet (D132; D188, A4): Blank opens the builder at once; From a template opens the
/// list of her profession's templates first, then the builder on her copy. Saving calls `onSaved`, and the send sheet
/// comes back with that form chosen. The same screens as Mais › Forms, so a form made here is the same as one made
/// there.
struct FormSendNewFormView: View {
    /// Who the send is for, so the builder says where she comes back to.
    var clientName: String?
    var start = FormSendCreateStart.blank
    let onSaved: (CustomForm) -> Void

    @State private var draft: CustomForm?

    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.locale) private var locale

    private var professions: [ProfessionID] { profile?.profile?.professions ?? [] }

    /// Her profession's forms first, as in Mais › Forms; consents have their own button here.
    private var templates: [FormTemplate] {
        FormGalleryRules.templates(
            forms.templates(for: professions, localization: AppLocalization(locale: locale)), kind: .questions
        )
    }

    var body: some View {
        // The builder takes the chooser's place, so its X closes back to the send.
        if start == .consent {
            ConsentEditorSheet(onSaved: onSaved)
        } else if let draft {
            NavigationStack {
                FormBuilderView(draft: draft, returnsTo: clientName, onSaved: onSaved)
            }
        } else if start == .template, !templates.isEmpty {
            FormGallerySheet(
                kind: .questions, templates: templates, professions: professions, needsPro: false,
                offersBlank: false, dismissesOnChoice: false
            ) { template in
                draft = forms.draft(from: template)
            }
        } else {
            // Blank goes straight to the builder; the draft is made once, so the builder keeps one form.
            Color.clear.onAppear { draft = forms.blankDraft() }
        }
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    return FormSendNewFormView(clientName: "Marina Costa") { _ in }
        .environment(vault)
        .environment(ProfileService(vault: vault))
        .environment(FormsService(repository: InMemoryClientRecordRepository()))
}
#endif
