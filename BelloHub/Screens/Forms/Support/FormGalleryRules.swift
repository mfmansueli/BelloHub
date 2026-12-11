//
//  FormGalleryRules.swift
//  BelloHub
//

import Foundation

/// The creating gallery (A20a, D221): New form and New consent open it with Blank first, then the templates of that
/// kind, filtered by profession (her own first). With no template of that kind there is nothing to choose, so Blank
/// opens at once. The one owner of what the gallery offers.
enum FormGalleryRules {
    /// The templates of one kind (forms or consents), in the library's order.
    static func templates(_ all: [FormTemplate], kind: CustomFormKind) -> [FormTemplate] {
        all.filter { $0.form.kind == kind }
    }

    /// The gallery opens only when it has a template to offer besides Blank.
    static func opensGallery(templates: [FormTemplate]) -> Bool {
        !templates.isEmpty
    }

    /// The professions the filter offers: hers first, in her order, then the others that have a template of their
    /// own, in the app's order. A template for every profession names none.
    static func professions(in templates: [FormTemplate], hers: [ProfessionID]) -> [ProfessionID] {
        let named = Set(templates.flatMap(\.professions))
        let own = hers.filter { named.contains($0) }
        return own + ProfessionID.allCases.filter { named.contains($0) && !own.contains($0) }
    }

    /// The filter starts on her profession when it has templates (A20a "já com a dela"), else on every profession.
    static func initialFilter(hers: [ProfessionID], offered: [ProfessionID]) -> ProfessionID? {
        hers.first { offered.contains($0) }
    }

    /// The templates of one profession, with the ones for every profession after them; nil keeps them all.
    static func filtered(_ templates: [FormTemplate], by profession: ProfessionID?) -> [FormTemplate] {
        guard let profession else { return templates }
        let own = templates.filter { $0.professions.contains(profession) }
        return own + templates.filter(\.professions.isEmpty)
    }

    /// A search by name (A20a, #29), any case and accent, inside what the filter shows; an empty search keeps them all.
    static func matching(_ templates: [FormTemplate], query: String, locale: Locale) -> [FormTemplate] {
        let words = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !words.isEmpty else { return templates }
        return templates.filter {
            $0.form.title.range(of: words, options: [.caseInsensitive, .diacriticInsensitive], locale: locale) != nil
        }
    }

    /// The filter is worth a menu only when there are two professions to choose between (D222).
    static func showsFilter(professions: [ProfessionID]) -> Bool {
        professions.count > 1
    }
}
