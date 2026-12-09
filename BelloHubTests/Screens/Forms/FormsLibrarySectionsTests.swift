//
//  FormsLibrarySectionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// F1 (D218): her forms and consents in their own sections, drafts apart, and a search that keeps only what matches.
@Suite("FormsLibrarySections")
struct FormsLibrarySectionsTests {
    private func makeForm(_ id: Int, _ title: String, kind: CustomFormKind = .questions) -> CustomForm {
        var form = CustomForm(formID: makeID(id), title: title, questions: [makeQuestion(10)], createdAt: formsNow)
        form.kind = kind
        return form
    }

    private func makeDraft(_ id: Int, _ title: String) -> CustomFormDraft {
        CustomFormDraft(
            form: makeForm(id, title), baseVersion: nil, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        )
    }

    @Test("Forms and consents go to their own sections, in the library's order")
    func split() {
        let sections = FormsLibrarySections.make(
            active: [makeForm(1, "Skin"), makeForm(2, "Peel", kind: .consent), makeForm(3, "Hair")],
            drafts: [makeDraft(9, "Lashes")], query: ""
        )
        #expect(sections.forms.map(\.title) == ["Skin", "Hair"])
        #expect(sections.consents.map(\.title) == ["Peel"])
        #expect(sections.drafts.count == 1 && sections.showsFixedRows && !sections.hasNoMatch)
    }

    @Test("A search keeps only the names that match, ignoring case and accents, and hides the fixed rows")
    func search() {
        let active = [
            makeForm(1, "Pele sensível"), makeForm(2, "Limpeza de pele", kind: .consent), makeForm(3, "Cabelo")
        ]
        let sections = FormsLibrarySections.make(active: active, drafts: [makeDraft(9, "Unhas")], query: " PELE ")
        #expect(sections.forms.map(\.title) == ["Pele sensível"] && sections.consents.count == 1)
        #expect(sections.drafts.isEmpty && !sections.showsFixedRows && !sections.hasNoMatch)
        let none = FormsLibrarySections.make(active: active, drafts: [], query: "zzz")
        #expect(none.hasNoMatch)
    }

    @Test("The search button shows once she has a form, a consent or a draft")
    func showsSearch() {
        #expect(!FormsLibrarySections.showsSearch(formCount: 0, draftCount: 0))
        #expect(FormsLibrarySections.showsSearch(formCount: 1, draftCount: 0))
        #expect(FormsLibrarySections.showsSearch(formCount: 0, draftCount: 1))
    }
}
