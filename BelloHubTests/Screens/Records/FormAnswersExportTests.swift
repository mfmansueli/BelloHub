//
//  FormAnswersExportTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormAnswersExport")
struct FormAnswersExportTests {
    @Test func eachAnswerIsASectionOfQuestionsAndAnswersNewestFirst() {
        let older = makeAnswer(earlierAnswers, submittedAt: formsNow.addingTimeInterval(-86_400))
        let newer = makeAnswer(reviewedAnswers, submittedAt: formsNow)
        let sections = FormAnswersExport.sections(
            [older, newer], forms: [makeSkinForm()], words: reviewWords,
            heading: { title, date in "\(title) \(date == formsNow ? "today" : "before")" }, noAnswer: "—"
        )
        #expect(sections.map(\.heading) == ["Skin follow-up today", "Skin follow-up before"])
        #expect(sections.first?.items.first == .line(label: "Question", value: "Tight and flaky"))
        #expect(sections.first?.items.last == .line(label: "Question", value: "—"))
    }

    @Test func herResultsAndNotesNeverReachTheExport() {
        var reviewed = FormReviewRules.reviewed(
            makeAnswer(reviewedAnswers), note: "Private note", decision: .historyOnly, now: formsNow
        )
        reviewed.reviewedAt = formsNow
        let sections = FormAnswersExport.sections(
            [reviewed], forms: [makeSkinForm()], words: reviewWords, heading: { title, _ in title }, noAnswer: "—"
        )
        let text = sections.flatMap(\.items).map { "\($0)" }.joined()
        #expect(!text.contains("Private note"))
        #expect(!text.contains("R2"))
        #expect(sections.first?.items.count == 5)
    }

    @Test func anAnswerWhoseVersionIsMissingIsLeftOut() {
        let sections = FormAnswersExport.sections(
            [makeAnswer(reviewedAnswers, version: 9)], forms: [makeSkinForm()], words: reviewWords,
            heading: { title, _ in title }, noAnswer: "—"
        )
        #expect(sections.isEmpty)
    }
}
