//
//  HealthUpdateSource.swift
//  BelloHub
//

import Foundation

/// Reads what "Update here" (D252) needs from the vault: her health form today
/// (`FormLinkService.currentHealthTemplate`, the one a link would send), its words, and the client's last health form.
/// Nothing leaves the iPhone.
@MainActor
struct HealthUpdateSource {
    let vault: VaultService
    let links: FormLinkService
    var catalogs: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider()

    /// Nil when the vault is closed, she has no health form, or its words are missing from this build.
    func read(
        clientID: UUID, professions: [ProfessionID], localization: AppLocalization
    ) async -> HealthUpdateSnapshot? {
        guard let repository = vault.repository,
              let template = await links.currentHealthTemplate(professions: professions, localization: localization),
              let catalog = try? catalogs.catalog(for: localization)
        else { return nil }
        let forms = (try? await repository.healthForms(for: clientID)) ?? []
        return HealthUpdateSnapshot(
            template: template, catalog: catalog, last: HealthFormTemplateRules.latestForm(in: forms)
        )
    }
}
