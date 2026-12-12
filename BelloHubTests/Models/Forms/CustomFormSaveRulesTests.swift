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

    @Test("No points yet, or a range no answers land in, is said and does not stop the save")
    func cautions() throws {
        let form = makeSkinForm()
        let total = try #require(form.indicators.first)
        #expect(CustomFormRules.caution(about: total, in: form.questions) == nil)
        let written = form.questions.filter { !$0.kind.canScore }
        #expect(CustomFormRules.caution(about: total, in: written) == .noPoints)

        var gap = makeSkinForm(indicators: [FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 2, 3]))])
        gap.questions = gap.questions.filter { $0.kind == .yesNo }
        let between = try #require(gap.indicators.first)
        #expect(CustomFormRules.caution(about: between, in: gap.questions) == .emptyRange)
        #expect(CustomFormRules.saveIssues(gap).isEmpty)
        #expect(CustomFormRules.emptyRangeIDs(between.ranges, possiblePoints: [0, 3]) == [between.ranges[1].id])
        #expect(CustomFormRules.emptyRangeIDs(between.ranges, possiblePoints: nil).isEmpty, "too many to tell")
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

    @Test("The title, the introduction and the indicator words are cut at their caps, at a whole character, on save")
    func wordsAreCapped() throws {
        var form = makeSkinForm()
        form.title = String(repeating: "a", count: CustomFormRules.titleLimit - 1) + "👩🏽"
        form.details = String(repeating: "b", count: CustomFormRules.detailsLimit + 5)
        var indicator = try #require(form.indicators.first)
        indicator.name = String(repeating: "c", count: CustomFormRules.indicatorNameLimit + 1)
        indicator.ranges[0].name = String(repeating: "d", count: CustomFormRules.rangeNameLimit + 1)
        indicator.ranges[0].note = String(repeating: "e", count: CustomFormRules.rangeNoteLimit + 1)
        form.indicators[0] = indicator

        let saved = CustomFormRules.cleaned(form)
        #expect(saved.title == String(repeating: "a", count: CustomFormRules.titleLimit - 1), "the emoji does not fit")
        #expect(saved.details.utf16.count == CustomFormRules.detailsLimit)
        let kept = try #require(saved.indicators.first)
        #expect(kept.name.count == CustomFormRules.indicatorNameLimit)
        #expect(kept.ranges[0].name.count == CustomFormRules.rangeNameLimit)
        #expect(kept.ranges[0].note.count == CustomFormRules.rangeNoteLimit)
        #expect(CustomFormRules.cappingWords(saved) == saved, "words within their caps stay as they are")
    }
}
