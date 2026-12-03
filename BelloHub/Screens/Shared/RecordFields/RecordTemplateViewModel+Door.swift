//
//  RecordTemplateViewModel+Door.swift
//  BelloHub
//

import Foundation

extension RecordTemplateViewModel {
    /// Her fields as they are now, for a door outside What to record (the record, the visit form). Made fresh each
    /// time it opens, so it never writes back an older copy.
    static func door(
        profile: ProfileService, services: (any AgendaRepository)?, toasts: ToastService?,
        profession: ProfessionID? = nil
    ) -> RecordTemplateViewModel {
        let localization = InterfaceLocale.localization
        let catalog = (try? ProfessionCatalog.loadBundled(localization: localization))
            ?? ProfessionCatalog(localization: localization.rawValue, status: "needs_review", entries: [])
        let model = RecordTemplateViewModel(profile: profile, catalog: catalog, services: services, toasts: toasts)
        if let profession { model.select(profession) }
        return model
    }
}
