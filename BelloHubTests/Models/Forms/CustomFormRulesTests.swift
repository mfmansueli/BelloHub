//
//  CustomFormRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CustomFormRules")
struct CustomFormRulesTests {
    private let later = formsNow.addingTimeInterval(3_600)

    // MARK: - Ids and options

    @Test("Each version has its own stable id, derived from the form")
    func versionIDs() {
        let form = makeSkinForm()
        #expect(CustomForm.id(formID: form.formID, version: 1) == form.id)
        #expect(CustomForm.id(formID: form.formID, version: 2) != form.id)
        #expect(CustomForm.id(formID: form.formID, version: 2) == makeSkinForm(version: 2).id)
        #expect(form.id != form.formID)
    }

    @Test("An answer's values are whole numbers from 0 to the limit; zero is the same as not set")
    func optionValues() {
        var option = FormOption(id: makeID(1), text: "Yes")
        option.setPoints(-3, for: totalID)
        #expect(option.points(for: totalID) == 0)
        #expect(option == FormOption(id: makeID(1), text: "Yes"))
        option.setPoints(5_000, for: totalID)
        #expect(option.points(for: totalID) == CustomFormRules.maxOptionPoints)
        option.setPoints(2, for: totalID)
        option.removeValues(for: totalID)
        #expect(option.values.isEmpty)
    }

    // MARK: - New forms

    @Test("A blank form is version 1 with no questions and no points")
    func blank() {
        let form = CustomFormRules.blank(now: formsNow)
        #expect(form.version == 1)
        #expect(form.questions.isEmpty)
        #expect(!form.scoresPoints)
        #expect(!form.isUsed)
    }

    @Test("Using a template makes her own copy: new ids, values kept on the new indicators, yes/no ids kept")
    func copy() {
        let template = makeSkinForm(usedAt: formsNow)
        let copy = CustomFormRules.copy(of: template, templateKey: "skin", now: later)
        #expect(copy.formID != template.formID)
        #expect(copy.version == 1)
        #expect(!copy.isUsed)
        #expect(copy.templateKey == "skin")
        #expect(copy.createdAt == later)
        #expect(Set(copy.questions.map(\.id)).isDisjoint(with: template.questions.map(\.id)))
        let newTotal = copy.indicators[0].id
        #expect(newTotal != totalID)
        #expect(copy.questions[0].options[2].points(for: newTotal) == 2)
        #expect(copy.questions[2].options.map(\.id) == [FormOption.yesID, FormOption.noID])
        let original = FormScoring.score(template, answers: makeAnswers([(10, choices(13))])).indicators[0].points
        let answers = [FormAnswer(questionID: copy.questions[0].id, value: .choices([copy.questions[0].options[2].id]))]
        #expect(FormScoring.score(copy, answers: answers).indicators[0].points == original)
    }

    // MARK: - Points and indicators

    @Test("Turning points on adds one indicator with one range from 0; off and on again keeps hers")
    func points() {
        let on = CustomFormRules.enablingPoints(CustomFormRules.blank(now: formsNow), firstIndicatorName: "Total")
        #expect(on.scoresPoints)
        #expect(on.indicators.map(\.name) == ["Total"])
        #expect(on.indicators.first?.ranges.map(\.start) == [0])
        let off = CustomFormRules.disablingPoints(makeSkinForm())
        #expect(!off.scoresPoints)
        #expect(off.indicators.count == 1)
        #expect(CustomFormRules.enablingPoints(off, firstIndicatorName: "Total").indicators == off.indicators)
    }

    @Test("Deleting an indicator removes its values; the last one stays")
    func removeIndicator() {
        let two = CustomFormRules.addingIndicator(FormIndicator(id: hydrationID, name: "Hydration"), to: makeSkinForm())
        #expect(two.indicators.count == 2)
        #expect(CustomFormRules.addingIndicator(FormIndicator(id: hydrationID, name: "Again"), to: two) == two)
        let one = CustomFormRules.removingIndicator(hydrationID, from: two)
        #expect(one.indicators.map(\.id) == [totalID])
        #expect(one.questions[0].options[2].points(for: hydrationID) == 0)
        #expect(one.questions[0].options[2].points(for: totalID) == 2)
        #expect(CustomFormRules.removingIndicator(totalID, from: one) == one)
        #expect(!CustomFormRules.canRemoveIndicator(from: one))
    }

    @Test("Editing an indicator replaces it in place")
    func replaceIndicator() {
        var edited = FormIndicator(id: totalID, name: "Skin", ranges: makeRanges([0, 5]))
        edited.ranges[1].note = "Talk first."
        let form = CustomFormRules.replacingIndicator(edited, in: makeSkinForm())
        #expect(form.indicators == [edited])
    }

    // MARK: - Ranges

    @Test("Ranges are valid from 0, each after the one before, within the limit")
    func rangeValidity() {
        #expect(CustomFormRules.rangesAreValid(makeRanges([0])))
        #expect(CustomFormRules.rangesAreValid(makeRanges([0, 4, 8])))
        #expect(!CustomFormRules.rangesAreValid([]))
        #expect(!CustomFormRules.rangesAreValid(makeRanges([1, 4])))
        #expect(!CustomFormRules.rangesAreValid(makeRanges([0, 4, 4])))
        #expect(!CustomFormRules.rangesAreValid(makeRanges([0, 6, 4])))
        #expect(!CustomFormRules.rangesAreValid(makeRanges(Array(0...CustomFormRules.maxRanges))))
    }

    @Test("A new range starts halfway to the most the answers reach, at least one point after the last")
    func addRange() {
        #expect(CustomFormRules.addingRange(to: makeRanges([0]), maxPoints: 8).map(\.start) == [0, 4])
        #expect(CustomFormRules.addingRange(to: makeRanges([0, 4]), maxPoints: 8).map(\.start) == [0, 4, 6])
        #expect(CustomFormRules.addingRange(to: makeRanges([0, 8]), maxPoints: 8).map(\.start) == [0, 8, 9])
        #expect(CustomFormRules.addingRange(to: [], maxPoints: 3).map(\.start) == [0])
        let full = makeRanges(Array(0..<CustomFormRules.maxRanges))
        #expect(CustomFormRules.addingRange(to: full, maxPoints: 99) == full)
    }

    @Test("A start moves only between its neighbours, and the first always starts at 0")
    func moveStart() {
        let ranges = makeRanges([0, 4, 8])
        #expect(CustomFormRules.movingStart(ofRangeAt: 1, by: 1, in: ranges).map(\.start) == [0, 5, 8])
        #expect(CustomFormRules.movingStart(ofRangeAt: 1, by: -3, in: ranges).map(\.start) == [0, 1, 8])
        #expect(CustomFormRules.movingStart(ofRangeAt: 1, by: -4, in: ranges) == ranges)
        #expect(CustomFormRules.movingStart(ofRangeAt: 1, by: 4, in: ranges) == ranges)
        #expect(CustomFormRules.movingStart(ofRangeAt: 2, by: 50, in: ranges).map(\.start) == [0, 4, 58])
        #expect(CustomFormRules.movingStart(ofRangeAt: 0, by: 1, in: ranges) == ranges)
        #expect(!CustomFormRules.canMoveStart(ofRangeAt: 1, by: -4, in: ranges))
        #expect(CustomFormRules.canMoveStart(ofRangeAt: 2, by: -3, in: ranges))
    }

    @Test("Deleting a range gives its points to its neighbour; the last range stays")
    func removeRange() {
        let ranges = makeRanges([0, 4, 8])
        #expect(CustomFormRules.removingRange(at: 0, from: ranges).map(\.start) == [0, 8])
        #expect(CustomFormRules.removingRange(at: 0, from: ranges).map(\.name) == ["R2", "R3"])
        #expect(CustomFormRules.removingRange(at: 2, from: ranges).map(\.start) == [0, 4])
        #expect(CustomFormRules.removingRange(at: 0, from: makeRanges([0])) == makeRanges([0]))
    }

    // MARK: - Questions

    @Test("Changing the answer type keeps what still fits")
    func withKind() {
        let single = makeQuestion(1, options: [makeOption(2, "A", total: 1), makeOption(3, "B")])
        #expect(CustomFormRules.withKind(.multipleChoice, single).options == single.options)
        #expect(CustomFormRules.withKind(.text, single).options.isEmpty)
        #expect(CustomFormRules.withKind(.number, single).options.isEmpty)
        let yesNo = CustomFormRules.withKind(.yesNo, single)
        #expect(yesNo.options.map(\.id) == [FormOption.yesID, FormOption.noID])
        let back = CustomFormRules.withKind(.singleChoice, yesNo)
        #expect(back.options.count == 2)
        #expect(back.options.allSatisfy { $0.text.isEmpty && !$0.isYesNo })
        var valued = yesNo
        valued.options[0].setPoints(2, for: totalID)
        #expect(CustomFormRules.withKind(.yesNo, valued).options[0].points(for: totalID) == 2)
    }

    @Test("A question needs words; a choice needs two different answers; blank answers are dropped")
    func questionIssues() {
        #expect(CustomFormRules.issue(of: makeQuestion(1, .text, text: "  ")) == .noText)
        #expect(CustomFormRules.issue(of: makeQuestion(1, .text)) == nil)
        let blanks = makeQuestion(1, options: [makeOption(2, "A"), makeOption(3, " ")])
        #expect(CustomFormRules.issue(of: blanks) == .tooFewOptions)
        #expect(CustomFormRules.cleaned(blanks).options.map(\.text) == ["A"])
        let repeated = makeQuestion(1, options: [makeOption(2, "Yes"), makeOption(3, "yes ")])
        #expect(CustomFormRules.issue(of: repeated) == .repeatedOption)
        let many = makeQuestion(1, options: (0...CustomFormRules.maxOptions).map { makeOption(100 + $0, "A\($0)") })
        #expect(CustomFormRules.issue(of: many) == .tooManyOptions)
        #expect(CustomFormRules.issue(of: CustomFormRules.withKind(.yesNo, makeQuestion(1))) == nil)
        #expect(CustomFormRules.issue(of: makeQuestion(1, .yesNo, options: [FormOption.yes])) == .tooFewOptions)
    }

    // MARK: - Save and send

    @Test("A save needs a title, valid questions, and named indicators with valid ranges")
    func saveIssues() {
        var form = makeSkinForm()
        #expect(CustomFormRules.saveIssues(form).isEmpty)
        form.title = " "
        form.questions.append(makeQuestion(9, text: ""))
        form.indicators[0].name = ""
        form.indicators.append(FormIndicator(id: hydrationID, name: "H", ranges: makeRanges([2])))
        #expect(CustomFormRules.saveIssues(form) == [
            .noTitle, .question(makeID(9), .noText), .indicator(totalID, .noName),
            .indicator(hydrationID, .invalidRanges)
        ])
        form.scoresPoints = false
        #expect(CustomFormRules.saveIssues(form) == [.noTitle, .question(makeID(9), .noText)])
    }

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

    // MARK: - Versions

    @Test("No change keeps the version as it was")
    func editedUnchanged() {
        let form = makeSkinForm(usedAt: formsNow)
        #expect(CustomFormRules.edited(form, to: form, now: later) == form)
    }

    @Test("A version nobody used is edited in place")
    func editedUnused() {
        let form = makeSkinForm()
        var draft = form
        draft.questions.removeLast()
        let saved = CustomFormRules.edited(form, to: draft, now: later)
        #expect(saved.version == 1)
        #expect(saved.questions.count == 4)
        #expect(saved.updatedAt == later)
        #expect(!CustomFormRules.editCreatesVersion(form, to: draft))
    }

    @Test("Changing the questions of a used version saves the next version; the old one stays as it was")
    func editedUsed() {
        let form = makeSkinForm(usedAt: formsNow)
        var draft = form
        draft.questions[0].options[0].setPoints(1, for: totalID)
        #expect(CustomFormRules.editCreatesVersion(form, to: draft))
        let saved = CustomFormRules.edited(form, to: draft, now: later)
        #expect(saved.version == 2)
        #expect(saved.formID == form.formID)
        #expect(!saved.isUsed)
        #expect(saved.createdAt == later)
        #expect(saved.firstCreatedAt == form.firstCreatedAt)
        #expect(saved.questions[0].options[0].points(for: totalID) == 1)
    }

    @Test("A new range name or text on a used version is a new version too: it changes the result")
    func editedRanges() {
        let form = makeSkinForm(usedAt: formsNow)
        var draft = form
        draft.indicators[0].ranges[2].note = "Talk before acids."
        #expect(CustomFormRules.edited(form, to: draft, now: later).version == 2)
    }

    @Test("A new title or description on a used version stays on that version")
    func editedWords() {
        let form = makeSkinForm(usedAt: formsNow)
        var draft = form
        draft.title = "  Skin check  "
        let saved = CustomFormRules.edited(form, to: draft, now: later)
        #expect(saved.version == 1)
        #expect(saved.title == "Skin check")
        #expect(saved.isUsed)
        #expect(!CustomFormRules.editCreatesVersion(form, to: draft))
    }

    @Test("A repository refuses new content over a used version and never clears its use")
    func merged() {
        let used = makeSkinForm(usedAt: formsNow)
        var changed = makeSkinForm()
        changed.questions.removeLast()
        #expect(CustomFormRules.merged(changed, over: used) == nil)
        var renamed = makeSkinForm()
        renamed.title = "Renamed"
        #expect(CustomFormRules.merged(renamed, over: used)?.usedAt == formsNow)
        #expect(CustomFormRules.merged(changed, over: makeSkinForm()) == changed)
        #expect(CustomFormRules.merged(changed, over: nil) == changed)
        let laterUse = makeSkinForm(usedAt: later)
        #expect(CustomFormRules.merged(laterUse, over: used)?.usedAt == formsNow)
    }

    @Test("Marking a version used keeps the first date")
    func markingUsed() {
        let used = CustomFormRules.markingUsed(makeSkinForm(), now: formsNow)
        #expect(used.usedAt == formsNow)
        #expect(CustomFormRules.markingUsed(used, now: later).usedAt == formsNow)
    }

    @Test("The library lists the latest version of each form in the order they were first made")
    func currentVersions() {
        let older = CustomForm(formID: makeID(5), title: "Older", createdAt: formsNow.addingTimeInterval(-60))
        let versions = [makeSkinForm(version: 1), older, makeSkinForm(version: 3), makeSkinForm(version: 2)]
        #expect(CustomFormRules.currentVersions(of: versions).map(\.id) == [older.id, makeSkinForm(version: 3).id])
        #expect(CustomFormRules.version(2, of: makeID(1), in: versions) == makeSkinForm(version: 2))
        #expect(CustomFormRules.version(9, of: makeID(1), in: versions) == nil)
    }
}
