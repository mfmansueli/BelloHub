//
//  FormPointsOfferTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormPointsOffer")
struct FormPointsOfferTests {
    private let pro = FormsAccess(hasPro: true)

    private func plain(version: Int = 1) -> CustomForm {
        var form = makeSkinForm(version: version)
        form.scoresPoints = false
        form.indicators = []
        return form
    }

    @Test("An answer with no points offers the form as it is now")
    func offers() {
        let current = plain(version: 2)
        #expect(FormPointsOffer.form(answered: plain(), current: current, access: pro) == current)
    }

    @Test("Nothing when the answer already has points, or the form has them by now")
    func addsUpAlready() {
        #expect(FormPointsOffer.form(answered: makeSkinForm(), current: plain(version: 2), access: pro) == nil)
        #expect(FormPointsOffer.form(answered: plain(), current: makeSkinForm(version: 2), access: pro) == nil)
    }

    @Test("Nothing when no question can score")
    func cannotScore() {
        var written = plain()
        written.questions = written.questions.filter { !$0.kind.canScore }
        #expect(FormPointsOffer.form(answered: written, current: plain(version: 2), access: pro) == nil)
        #expect(FormPointsOffer.form(answered: plain(), current: written, access: pro) == nil)
    }

    @Test("Nothing when the form is archived or missing, or she cannot edit")
    func cannotEdit() {
        let archived = CustomFormRules.archived(plain(), at: formsNow)
        #expect(FormPointsOffer.form(answered: plain(), current: archived, access: pro) == nil)
        #expect(FormPointsOffer.form(answered: plain(), current: nil, access: pro) == nil)
        let free = FormsAccess(hasPro: false)
        #expect(FormPointsOffer.form(answered: plain(), current: plain(), access: free) == nil)
    }
}
