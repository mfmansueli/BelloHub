//
//  CustomFormDraftRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CustomFormDraftRules")
struct CustomFormDraftRulesTests {
    private func draft(_ form: CustomForm, open: CustomFormDraft.OpenQuestion? = nil, at date: Date = formsNow)
        -> CustomFormDraft {
        CustomFormDraft(form: form, baseVersion: nil, openQuestion: open, openIndicator: nil, updatedAt: date)
    }

    @Test("An untouched form is not a draft; a word, a question or an open editor is")
    func worthKeeping() {
        let blank = CustomFormRules.blank(now: formsNow)
        #expect(!CustomFormDraftRules.isWorthKeeping(draft(blank), comparedTo: blank))
        var titled = blank
        titled.title = "Skin"
        #expect(CustomFormDraftRules.isWorthKeeping(draft(titled), comparedTo: blank))
        let open = CustomFormDraft.OpenQuestion(question: makeQuestion(10), number: nil)
        #expect(CustomFormDraftRules.isWorthKeeping(draft(blank, open: open), comparedTo: blank))
        #expect(!CustomFormDraftRules.isWorthKeeping(draft(makeSkinForm()), comparedTo: makeSkinForm()))
    }

    @Test("She stopped at the open question, else at the first unfinished one, else at the last")
    func stoppedAt() {
        var form = makeSkinForm()
        #expect(CustomFormDraftRules.stoppedAt(draft(form)) == 5)
        form.questions[1].text = " "
        #expect(CustomFormDraftRules.stoppedAt(draft(form)) == 2)
        let edited = CustomFormDraft.OpenQuestion(question: form.questions[3], number: 4)
        #expect(CustomFormDraftRules.stoppedAt(draft(form, open: edited)) == 4)
        let added = CustomFormDraft.OpenQuestion(question: makeQuestion(99), number: nil)
        #expect(CustomFormDraftRules.stoppedAt(draft(form, open: added)) == 6)
        #expect(CustomFormDraftRules.stoppedAt(draft(CustomFormRules.blank(now: formsNow))) == nil)
    }

    @Test("Only drafts of forms never saved are listed, the latest first")
    func newForms() {
        let old = draft(CustomFormRules.blank(formID: makeID(70), now: formsNow))
        let new = draft(
            CustomFormRules.blank(formID: makeID(71), now: formsNow), at: formsNow.addingTimeInterval(60)
        )
        let ofSaved = draft(makeSkinForm())
        let listed = CustomFormDraftRules.newForms([old, ofSaved, new], saved: [makeSkinForm()])
        #expect(listed.map(\.id) == [makeID(71), makeID(70)])
    }
}
