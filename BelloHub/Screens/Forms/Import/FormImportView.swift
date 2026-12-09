//
//  FormImportView.swift
//  BelloHub
//

import SwiftUI

/// "Her own form" (plan section F; forms plan P2, F3b, F3c): a sheet that reads the paper, PDF or Word form she
/// already uses, picked behind the door's menu (F1-ia), and turns it into her questions, her health form or a consent.
/// The entry the Forms screen presents: it reads the Services from the environment and hands them to
/// `FormImportContentView`, which owns the ViewModel.
struct FormImportView: View {
    @Environment(FormsService.self) private var forms
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(\.locale) private var locale

    /// What she picked behind the door, read as the sheet opens; nil opens on the list of sources.
    var pick: Result<FormImportSource, FormTextReadError>?
    /// What she saved, once she saved it (the sheet closes by itself).
    var onSaved: (FormImportSaved) -> Void = { _ in }
    /// The consent choice hands the text to the consent editor (F5c); nil hides the choice.
    var onConsent: ((FormReadText) -> Void)?
    /// She has no Pro: "Form" and "Consent" carry the Pro label in the Tipo picker (D197).
    var lacksPro = false

    var body: some View {
        FormImportContentView(
            viewModel: FormImportViewModel(
                reader: Self.reader(), model: AppleIntelligenceFormDraftModel.make(), forms: forms,
                templates: vault.repository, professions: profile.profile?.professions ?? [], locale: locale,
                allowsConsent: onConsent != nil, lacksPro: lacksPro
            ),
            pick: pick, onSaved: onSaved, onConsent: onConsent
        )
    }

    static func reader() -> any FormTextReading {
        #if DEBUG
        if let scripted = ScriptedFormTextReader.make() { return scripted }
        #endif
        return FormTextReader()
    }
}

#if DEBUG
#Preview {
    let repository = InMemoryClientRecordRepository()
    let vault = VaultService(repository: repository)
    return FormImportView()
        .environment(vault)
        .environment(ProfileService(vault: vault))
        .environment(FormsService(repository: repository))
}
#endif
