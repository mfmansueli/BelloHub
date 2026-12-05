//
//  CustomFormCopiesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Copies, order and archive: a copy shares nothing with its original, moving keeps ids, archiving deletes nothing.
@Suite("CustomFormRules copies")
struct CustomFormCopiesTests {
    private let later = formsNow.addingTimeInterval(60)

    @Test("A duplicate has ids of its own, version 1, the same words and points, and a name that says it is another")
    func duplicate() throws {
        let form = makeSkinForm(version: 3, usedAt: formsNow)
        let copy = CustomFormRules.duplicate(of: form, existingTitles: [form.title], now: later)
        #expect(copy.formID != form.formID && copy.version == 1 && !copy.isUsed && copy.createdAt == later)
        #expect(copy.title == "Skin follow-up 2")
        #expect(copy.questions.map(\.text) == form.questions.map(\.text))
        #expect(Set(copy.questions.map(\.id)).isDisjoint(with: form.questions.map(\.id)))
        let indicator = try #require(copy.indicators.first)
        #expect(indicator.id != totalID && indicator.ranges.map(\.start) == [0, 4, 8])
        #expect(FormScoring.maxPoints(for: indicator.id, in: copy.questions)
            == FormScoring.maxPoints(for: totalID, in: form.questions))
    }

    @Test("The duplicate's name takes the next free number and never grows past the limit", arguments: [
        ("Skin", ["Skin"], "Skin 2"),
        ("Skin", ["Skin", "skin 2"], "Skin 3"),
        ("Skin 2", ["Skin", "Skin 2"], "Skin 3"),
        ("Peel 2024", ["Peel 2024"], "Peel 2024 2")
    ])
    func duplicateTitle(title: String, existing: [String], expected: String) {
        #expect(CustomFormRules.duplicateTitle(title, existing: existing) == expected)
    }

    @Test("A long name is cut so the number fits")
    func longTitle() {
        let long = String(repeating: "a", count: CustomFormRules.titleLimit)
        let title = CustomFormRules.duplicateTitle(long, existing: [long])
        #expect(title.count == CustomFormRules.titleLimit && title.hasSuffix(" 2"))
    }

    @Test("Moving questions keeps every id, its answers and its points")
    func move() {
        let form = makeSkinForm()
        let moved = CustomFormRules.movingQuestions(form, from: IndexSet(integer: 2), to: 0)
        #expect(moved.questions.map(\.id) == [30, 10, 20, 40, 50].map(makeID))
        #expect(Set(moved.questions) == Set(form.questions))
        #expect(CustomFormRules.editCreatesVersion(makeSkinForm(usedAt: formsNow), to: moved))
    }

    @Test("A copied question comes right after its original, with ids of its own; yes and no keep theirs")
    func duplicateQuestion() throws {
        let form = makeSkinForm()
        let updated = CustomFormRules.duplicatingQuestion(makeID(10), in: form)
        #expect(updated.questions.count == 6 && updated.questions[0] == form.questions[0])
        let copy = updated.questions[1]
        #expect(copy.id != makeID(10) && copy.text == form.questions[0].text)
        #expect(copy.options.map(\.values) == form.questions[0].options.map(\.values))
        #expect(Set(copy.options.map(\.id)).isDisjoint(with: form.questions[0].options.map(\.id)))
        let yesNo = CustomFormRules.duplicatingQuestion(makeID(30), in: form).questions[3]
        #expect(yesNo.options.map(\.id) == [FormOption.yesID, FormOption.noID])
    }

    @Test("A form with the most questions takes no copy, and an unknown question changes nothing")
    func duplicateQuestionLimits() {
        var full = makeSkinForm()
        full.questions = (0..<CustomFormRules.maxQuestions).map { makeQuestion(1000 + $0) }
        #expect(CustomFormRules.duplicatingQuestion(full.questions[0].id, in: full) == full)
        #expect(CustomFormRules.duplicatingQuestion(UUID(), in: makeSkinForm()) == makeSkinForm())
    }

    @Test("Archiving keeps content, version and use; bringing back clears only the date")
    func archive() {
        let form = makeSkinForm(usedAt: formsNow)
        let archived = CustomFormRules.archived(form, at: later)
        #expect(archived.isArchived && archived.content == form.content && archived.isUsed)
        let restored = CustomFormRules.restored(archived, at: later)
        #expect(!restored.isArchived && restored.content == form.content && restored.usedAt == form.usedAt)
    }

    @Test("An edit of an archived form that saves a new version keeps it archived")
    func archivedVersion() {
        let archived = CustomFormRules.archived(makeSkinForm(usedAt: formsNow), at: later)
        var draft = archived
        draft.questions.removeLast()
        let next = CustomFormRules.edited(archived, to: draft, now: later)
        #expect(next.version == 2 && next.isArchived)
        #expect(CustomFormRules.currentVersions(of: [archived, next]).map(\.isArchived) == [true])
        let restored = CustomFormRules.restored(next, at: later.addingTimeInterval(1))
        #expect(CustomFormRules.currentVersions(of: [archived, restored]).map(\.isArchived) == [false])
    }

    @Test("A copy that does not know the form was archived never brings it back, nor archives it again")
    func staleCopy() {
        let before = makeSkinForm(usedAt: formsNow)
        let archived = CustomFormRules.archived(before, at: later)
        var renamed = before
        renamed.title = "Renamed on the other iPhone"
        let merged = CustomFormRules.merged(renamed, over: archived)
        #expect(merged?.isArchived == true && merged?.title == "Renamed on the other iPhone")
        // A whole version made there does not bring it back either.
        let next = CustomForm(
            formID: before.formID, version: 2, title: "Next", questions: [makeQuestion(10)], createdAt: later
        )
        #expect(CustomFormRules.currentVersions(of: [archived, next]).map(\.isArchived) == [true])

        let restored = CustomFormRules.restored(archived, at: later.addingTimeInterval(60))
        #expect(CustomFormRules.merged(archived, over: restored)?.isArchived == false)
        #expect(CustomFormRules.merged(restored, over: archived)?.isArchived == false)
        // A clock behind the one that archived it: bringing back still counts.
        let early = CustomFormRules.restored(archived, at: formsNow)
        #expect(CustomFormRules.merged(early, over: archived)?.isArchived == false)
    }
}
