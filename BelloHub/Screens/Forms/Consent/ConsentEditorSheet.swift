//
//  ConsentEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// The consent editor in its own sheet, with the selfie rule of her professions read from the profession catalog
/// (D191, `consentSelfie`). `form` nil starts a new consent, which can bring its words from paper (F5a, D226).
/// Opened from the Forms screen, a consent's page, the "Ask for a signature" sheet and the import (F5c, with the words
/// it read, `imported`).
struct ConsentEditorSheet: View {
    var form: CustomForm?
    /// What the import read from her paper, PDF or Word: a new consent with those words, the selfie as her rule starts.
    var imported: FormReadText?
    var onSaved: ((CustomForm) -> Void)?

    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ConsentEditorView(
                viewModel: ConsentEditorViewModel(
                    form: form ?? start(now: Date()), rule: rule, forms: forms,
                    paper: imported.map { ConsentPaperRules.reading(of: $0.layout) },
                    reader: form == nil ? FormImportView.reader() : nil, links: links
                ),
                onSaved: onSaved
            )
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private func start(now: Date) -> CustomForm {
        guard let imported else { return ConsentEditorRules.blank(now: now, rule: rule) }
        return ConsentEditorRules.imported(imported, now: now, rule: rule)
    }

    /// The strictest rule of her professions; off when the catalog cannot be read (she can still switch it on).
    private var rule: ConsentSelfieRule {
        let catalog = try? ProfessionCatalog.loadBundled(localization: AppLocalization(locale: locale))
        return catalog?.consentSelfie(for: profile?.profile?.professions ?? []) ?? .off
    }
}

#if DEBUG
#Preview {
    let repository = InMemoryClientRecordRepository()
    let vault = VaultService(repository: repository)
    return ConsentEditorSheet()
        .environment(FormsService(repository: repository))
        .environment(ProfileService(vault: vault))
}
#endif
