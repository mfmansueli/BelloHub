//
//  CustomFormSaveRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What stops a save, and what counts as a change.
@Suite("CustomFormRules save")
struct CustomFormSaveRulesTests {
    @Test("A form with no question is not saved as a form: it stays a draft")
    func noQuestions() {
        var form = CustomFormRules.blank(now: formsNow)
        form.title = "New"
        #expect(CustomFormRules.saveIssues(form) == [.noQuestions])
    }

    @Test("A range that starts above the most the answers add up to stops the save, in the indicator's own words")
    func unreachableRange() {
        let indicator = FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 4, 9]))
        let form = makeSkinForm(indicators: [indicator])
        #expect(CustomFormRules.saveIssues(form) == [.indicator(totalID, .unreachableRange)])
        #expect(CustomFormRules.unreachableRangeIDs(indicator.ranges, maxPoints: 8) == [indicator.ranges[2].id])
        #expect(CustomFormRules.unreachableRangeIDs(indicator.ranges, maxPoints: 9).isEmpty)
        #expect(CustomFormRules.unreachableRangeIDs(indicator.ranges, maxPoints: 0).isEmpty, "no points yet")
    }

    @Test("Only a change in the words or the content counts as a change")
    func differs() {
        let form = makeSkinForm()
        #expect(!CustomFormRules.differs(form, from: form))
        var spaced = form
        spaced.title = "  Skin follow-up "
        #expect(!CustomFormRules.differs(spaced, from: form))
        var renamed = form
        renamed.title = "Skin check"
        #expect(CustomFormRules.differs(renamed, from: form))
        var fewer = form
        fewer.questions.removeLast()
        #expect(CustomFormRules.differs(fewer, from: form))
    }
}
