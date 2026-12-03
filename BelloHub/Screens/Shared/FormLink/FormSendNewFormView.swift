//
//  FormSendNewFormView.swift
//  BelloHub
//

import SwiftUI

/// "Create new form" from the send sheet (D132): FORMS-A's own New form list (Blank, then the templates of her
/// professions), then its builder. Saving calls `onSaved`, and the send sheet comes back with that form chosen.
/// The same screens as Mais › Forms, so a form made here is the same as one made there.
struct FormSendNewFormView: View {
    /// Who the send is for, so the builder says where she comes back to.
    var clientName: String?
    let onSaved: (CustomForm) -> Void

    @State private var draft: CustomForm?

    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.locale) private var locale

    private var templates: [FormTemplate] {
        forms.templates(for: profile?.profile?.professions ?? [], localization: AppLocalization(locale: locale))
    }

    var body: some View {
        // The builder takes the chooser's place, so its X closes back to the send.
        if let draft {
            NavigationStack {
                FormBuilderView(draft: draft, returnsTo: clientName, onSaved: onSaved)
            }
        } else {
            NewFormSheet(templates: templates) { template in
                draft = template.map(forms.draft(from:)) ?? forms.blankDraft()
            }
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
