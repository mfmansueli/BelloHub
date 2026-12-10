//
//  FormGalleryRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A20a (D221, D222): the gallery offers one kind's templates, starts its filter on her profession, keeps the
/// templates for every profession under any filter, and opens only when there is a template to offer.
@Suite("FormGalleryRules")
struct FormGalleryRulesTests {
    private func makeTemplate(
        _ key: String, _ professions: [ProfessionID], kind: CustomFormKind = .questions
    ) -> FormTemplate {
        var form = makeSkinForm()
        form.kind = kind
        return FormTemplate(key: key, professions: professions, form: form)
    }

    private var library: [FormTemplate] {
        [
            makeTemplate("face", [.esthetician]), makeTemplate("hair", [.hair]), makeTemplate("nails", [.nail]),
            makeTemplate("general", []), makeTemplate("peel", [.esthetician], kind: .consent)
        ]
    }

    @Test("Only the templates of the kind she is making")
    func kind() {
        let forms = FormGalleryRules.templates(library, kind: .questions)
        #expect(forms.map(\.key) == ["face", "hair", "nails", "general"])
        #expect(FormGalleryRules.templates(library, kind: .consent).map(\.key) == ["peel"])
    }

    @Test("With no template of that kind, Blank opens at once")
    func opens() {
        #expect(FormGalleryRules.opensGallery(templates: [makeTemplate("face", [])]))
        #expect(!FormGalleryRules.opensGallery(templates: []))
    }

    @Test("The filter offers her professions first, then the others with a template, and starts on hers")
    func filter() {
        let forms = FormGalleryRules.templates(library, kind: .questions)
        let offered = FormGalleryRules.professions(in: forms, hers: [.nail, .tattoo])
        #expect(offered == [.nail, .esthetician, .hair])
        #expect(FormGalleryRules.initialFilter(hers: [.tattoo, .nail], offered: offered) == .nail)
        #expect(FormGalleryRules.initialFilter(hers: [.tattoo], offered: offered) == nil)
        #expect(FormGalleryRules.showsFilter(professions: offered))
        #expect(!FormGalleryRules.showsFilter(professions: [.nail]))
    }

    @Test("A profession's templates come first, and the ones for every profession stay under any filter")
    func filtered() {
        let forms = FormGalleryRules.templates(library, kind: .questions)
        #expect(FormGalleryRules.filtered(forms, by: .hair).map(\.key) == ["hair", "general"])
        #expect(FormGalleryRules.filtered(forms, by: nil).count == 4)
    }

    @Test("The search finds a template by its name, any case or accent; an empty search keeps them all (#29)")
    func search() {
        var form = makeSkinForm()
        form.title = "Peeling químico"
        let all = [makeTemplate("face", []), FormTemplate(key: "peel", professions: [], form: form)]
        let locale = Locale(identifier: "pt_BR")
        #expect(FormGalleryRules.matching(all, query: "  ", locale: locale).count == 2)
        #expect(FormGalleryRules.matching(all, query: "QUIMICO", locale: locale).map(\.key) == ["peel"])
        #expect(FormGalleryRules.matching(all, query: "laser", locale: locale).isEmpty)
    }
}
