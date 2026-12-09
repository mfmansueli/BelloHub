//
//  FormReviewRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormReviewRules")
struct FormReviewRulesTests {
    private let form = makeSkinForm()

    private func versions(_ forms: [CustomForm]) -> (UUID, Int) -> CustomForm? {
        { formID, version in forms.first { $0.formID == formID && $0.version == version } }
    }

    // MARK: - An answer left out

    @Test func anOlderAnswerWhoseVersionIsMissingIsNotSaidWhileANewerOneIsCompared() {
        let current = makeAnswer(reviewedAnswers, submittedAt: formsNow)
        let newer = makeAnswer(earlierAnswers, submittedAt: formsNow.addingTimeInterval(-60))
        let older = makeAnswer(earlierAnswers, version: 3, submittedAt: formsNow.addingTimeInterval(-120))
        let version = versions([form])
        #expect(!FormReviewRules.skipsMissingVersion(
            of: current, compared: newer, among: [older, newer], version: version
        ))
        #expect(FormReviewRules.skipsMissingVersion(of: current, compared: nil, among: [older], version: version))
        #expect(!FormReviewRules.skipsMissingVersion(of: current, compared: nil, among: [], version: version))
    }

    // MARK: - Previous compatible answer

    @Test func comparesWithTheNewestEarlierAnswerOfTheSameClientAndForm() {
        let current = makeAnswer(reviewedAnswers, submittedAt: formsNow)
        let older = makeAnswer(earlierAnswers, submittedAt: formsNow.addingTimeInterval(-86_400 * 60))
        let newer = makeAnswer(earlierAnswers, submittedAt: formsNow.addingTimeInterval(-86_400 * 10))
        let found = FormReviewRules.previousCompatible(
            of: current, form: form, among: [older, current, newer], version: versions([form])
        )
        #expect(found?.response.id == newer.id)
    }

    @Test("Compare with offers every earlier answer that can be compared, the newest first")
    func comparableAnswers() {
        let current = makeAnswer(reviewedAnswers, submittedAt: formsNow)
        let older = makeAnswer(earlierAnswers, submittedAt: formsNow.addingTimeInterval(-200))
        let newer = makeAnswer(earlierAnswers, submittedAt: formsNow.addingTimeInterval(-100))
        let missing = makeAnswer(earlierAnswers, version: 7, submittedAt: formsNow.addingTimeInterval(-50))
        let found = FormReviewRules.comparable(
            with: current, form: makeSkinForm(), among: [older, current, missing, newer],
            version: versions([makeSkinForm()])
        )
        #expect(found.map(\.response.id) == [newer.id, older.id])
    }

    @Test("The next answer is the newest that waits, never this one")
    func nextAnswer() {
        let first = makeAnswer(reviewedAnswers), second = makeAnswer(earlierAnswers, clientID: makeID(501))
        #expect(FormReviewRules.next(after: first.id, among: [first, second])?.id == second.id)
        #expect(FormReviewRules.next(after: first.id, among: [first]) == nil)
    }

    @Test func neverComparesWithAnotherClientAnotherFormOrALaterAnswer() {
        let current = makeAnswer(reviewedAnswers, submittedAt: formsNow)
        let otherClient = makeAnswer(
            earlierAnswers, clientID: makeID(501), submittedAt: formsNow.addingTimeInterval(-60)
        )
        let otherForm = makeAnswer(earlierAnswers, formID: makeID(2), submittedAt: formsNow.addingTimeInterval(-60))
        let later = makeAnswer(earlierAnswers, submittedAt: formsNow.addingTimeInterval(60))
        let found = FormReviewRules.previousCompatible(
            of: current, form: form, among: [otherClient, otherForm, later], version: versions([form])
        )
        #expect(found == nil)
    }

    @Test func skipsAnEarlierAnswerWhoseVersionIsNotOnThisIPhone() {
        let current = makeAnswer(reviewedAnswers, version: 2, submittedAt: formsNow)
        let missing = makeAnswer(earlierAnswers, version: 3, submittedAt: formsNow.addingTimeInterval(-60))
        let kept = makeAnswer(earlierAnswers, version: 1, submittedAt: formsNow.addingTimeInterval(-120))
        let found = FormReviewRules.previousCompatible(
            of: current, form: makeSkinFormV2(), among: [missing, kept], version: versions([form, makeSkinFormV2()])
        )
        #expect(found?.response.id == kept.id)
        #expect(FormReviewRules.skipsMissingVersion(
            of: current, compared: kept, among: [missing, kept], version: versions([form, makeSkinFormV2()])
        ))
        #expect(found?.form.version == 1)
    }

    // MARK: - Finishing

    @Test func finishingKeepsTheTrimmedNoteAndTheDecisionAndTakesItOutOfParaVer() {
        let answer = makeAnswer(reviewedAnswers)
        let reviewed = FormReviewRules.reviewed(
            answer, note: "  Dryness went up on the cheeks.\n", decision: .historyOnly, now: formsNow
        )
        #expect(reviewed.note == "Dryness went up on the cheeks.")
        #expect(reviewed.decision == .historyOnly)
        #expect(reviewed.reviewedAt == formsNow)
        #expect(!reviewed.isNew)
        #expect(reviewed.answers == answer.answers)
    }

    @Test func anEmptyNoteIsNoNoteAndSavingAgainKeepsTheFirstReviewDate() {
        let first = FormReviewRules.reviewed(
            makeAnswer(reviewedAnswers), note: "x", decision: .historyOnly, now: formsNow
        )
        let again = FormReviewRules.reviewed(
            first, note: "   ", decision: .updateField, now: formsNow.addingTimeInterval(3_600)
        )
        #expect(again.note == nil)
        #expect(again.decision == .updateField)
        #expect(again.reviewedAt == formsNow)
    }

    @Test func aVeryLongNoteIsCut() {
        let long = String(repeating: "a", count: FormReviewRules.maxNoteLength + 50)
        let reviewed = FormReviewRules.reviewed(makeAnswer([]), note: long, decision: .historyOnly, now: formsNow)
        #expect(reviewed.note?.count == FormReviewRules.maxNoteLength)
    }

    // MARK: - Field updates

    @Test func anUpdateKeepsWhatTheFieldSaidBefore() throws {
        let update = try #require(FormReviewRules.update(
            before: makeFieldEntry(value: "Mild soap"), after: makeFieldEntry(value: " Mild soap; SPF daily "),
            now: formsNow
        ))
        #expect(update.before?.value == "Mild soap")
        #expect(update.after.value == "Mild soap; SPF daily")
        #expect(update.at == formsNow)
    }

    @Test func anUpdateFromAnEmptyFieldHasNoBefore() {
        let update = FormReviewRules.update(
            before: makeFieldEntry(value: " "), after: makeFieldEntry(value: "SPF"), now: formsNow
        )
        #expect(update?.before == nil)
    }

    @Test func theSameValueOrAnEmptyOneIsNoUpdate() {
        #expect(FormReviewRules.update(
            before: makeFieldEntry(value: "SPF"), after: makeFieldEntry(value: " SPF "), now: formsNow
        ) == nil)
        #expect(FormReviewRules.update(before: nil, after: makeFieldEntry(value: "  "), now: formsNow) == nil)
    }

    @Test func recordingAnUpdateJoinsTheTrailAndSaysUpdateField() throws {
        let first = try #require(
            FormReviewRules.update(before: nil, after: makeFieldEntry(value: "SPF"), now: formsNow)
        )
        let second = try #require(FormReviewRules.update(
            before: first.after, after: makeFieldEntry(value: "SPF and serum"), now: formsNow.addingTimeInterval(60)
        ))
        let answer = FormReviewRules.recording(second, on: FormReviewRules.recording(first, on: makeAnswer([])))
        #expect(answer.fieldUpdates == [first, second])
        #expect(answer.decision == .updateField)
    }

    @Test("Opening an answer reviews it once; an answer already reviewed stays as it was (P6, D231)")
    func openingReviews() {
        let new = makeAnswer(reviewedAnswers)
        let opened = FormReviewRules.opened(new, now: formsNow)
        #expect(opened.reviewedAt == formsNow)
        #expect(!opened.isNew)
        #expect(opened.note == new.note && opened.decision == new.decision)
        #expect(FormReviewRules.opened(opened, now: formsNow.addingTimeInterval(60)) == opened)
    }
}
