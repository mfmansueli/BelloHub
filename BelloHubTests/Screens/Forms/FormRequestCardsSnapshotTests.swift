//
//  FormRequestCardsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The request cards of D188 in every snapshot cell (ComponentSnapshot): a photo and a file request as builder rows,
/// as the test draws them, the "New form" card and a template card with its first questions, with long words.
@MainActor
@Suite("Form request cards snapshots")
struct FormRequestCardsSnapshotTests {
    private static let photo = CustomFormQuestion(
        id: makeID(80), text: "Your face from the front and from each side, in daylight, without makeup",
        kind: .photoRequest, photo: FormPhotoRequest(purpose: .progress, count: 4)
    )
    private static let file = CustomFormQuestion(
        id: makeID(81), text: "Recent exams or a medical clearance from your doctor", kind: .fileRequest,
        isRequired: false, file: FormFileRequest(count: 3)
    )

    private static var form: CustomForm {
        var form = makeSkinForm()
        form.questions = [photo, file]
        return form
    }

    @Test("Photo and file requests fit in every language, theme, text size and width")
    func requests() async {
        await ComponentSnapshot("FormRequestCards")
            .state("photo request row") { _ in
                FormQuestionCard(question: Self.photo, form: Self.form, number: 1, showsIssue: false)
            }
            .state("file request row") { _ in
                FormQuestionCard(question: Self.file, form: Self.form, number: 2, showsIssue: false)
            }
            .state("photo request in the test") { _ in
                FormTestRequestCard(question: PublicForm(Self.form).questions[0])
            }
            .state("file request in the test") { _ in
                FormTestRequestCard(question: PublicForm(Self.form).questions[1])
            }
            .sweep()
    }

    @Test("The create buttons, the empty state and a detail's Send and usage fit in every language, theme, size, width")
    func doors() async {
        await ComponentSnapshot("FormDoors")
            .state("create buttons, needs Pro") { _ in
                FormsCreateButtons(
                    needsPro: true, showsIntelligence: true, onForm: {}, onConsent: {}, onPaper: { _ in }
                )
            }
            .state("create buttons") { _ in
                FormsCreateButtons(
                    needsPro: false, showsIntelligence: false, onForm: {}, onConsent: {}, onPaper: { _ in }
                )
            }
            .state("empty state") { _ in
                FormsNewCard(needsPro: false, showsIntelligence: true, onForm: {}, onConsent: {}, onPaper: { _ in })
            }
            .state("detail send") { _ in
                FormDetailSendButton(title: "consentSend.short", identifier: "snapshot.send") {}
            }
            .state("detail usage") { _ in
                FormUsageSection(usage: FormUsage(done: 1_204, waiting: 12, expired: 3), isConsent: true)
            }
            .sweep()
    }
}
