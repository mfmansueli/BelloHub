//
//  XCUIApplication+Forms.swift
//  BelloHubUITests
//

import XCTest

/// The boards' example forms (`-uiFormBoards`).
extension XCUIApplication {
    static let boardFormID = "B0A2D500-0000-4000-8000-000000000110"
    static let boardAnswerID = "B0A2D500-0000-4000-8000-000000000201"

    /// From the library, opens the page of the boards' skin form.
    @MainActor
    func openBoardForm(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("forms.form.\(Self.boardFormID)", file: file, line: line)
        XCTAssertTrue(element("formPage.header").waitToExist(timeout: 10), "no form page", file: file, line: line)
    }

    /// Share on the send sheet makes the link and opens the system's share sheet; closes it and waits for the status.
    @MainActor
    func createFormLink(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("formSend.createLinkButton", file: file, line: line)
        XCTAssertTrue(element("formLink.status").waitToExist(timeout: 15), "no link", file: file, line: line)
        closeShareSheet()
    }

    /// The link left (D220): her chat opened and the send sheet closed, or, with no number, the share sheet is up over
    /// the link's status, which it closes.
    @MainActor
    func expectFormLinkSent(file: StaticString = #filePath, line: UInt = #line) {
        let status = element("formLink.status")
        let list = element("clientPicker.list")
        let choose = element("formSend.choose")
        let left = XCUIElement.poll(timeout: 15) { status.exists || (!list.exists && !choose.exists) }
        XCTAssertTrue(left, "the link did not leave", file: file, line: line)
        if status.exists { closeShareSheet() }
    }

    /// The record's Send of several (F8a, D250) shows what the client needs alone: "Other" opens the whole list.
    /// Nothing to do when it is already whole.
    @MainActor
    func openOtherFormChoices() {
        let other = buttons["formSend.batch.other"]
        if other.waitToExist(timeout: 3) { other.tap() }
    }

    /// "New form" (F1), then Blank in the gallery (A20a): the builder opens. With no template the builder opens at
    /// once.
    @MainActor
    func startBlankForm(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("forms.create.form", file: file, line: line)
        let blank = buttons["formTemplate.blank"]
        if blank.waitToExist(timeout: 10) { blank.tap() }
    }

    /// The system's share sheet: its close button, a tap above it where it has none, or a drag down. Nothing to do when
    /// it is not up.
    @MainActor
    func closeShareSheet() {
        let sheet = otherElements["ActivityListView"]
        let close = buttons["header.closeButton"]
        guard XCUIElement.poll(timeout: 10, { sheet.exists || close.exists }) else { return }
        // The sheet stops at half the screen and a drag is not always enough to put it away.
        for attempt in 0..<3 where sheet.exists || close.exists {
            if close.exists, close.isHittable {
                close.tap()
            } else if attempt == 0 {
                coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
            } else {
                let top = sheet.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.02))
                top.press(forDuration: 0.1, thenDragTo: top.withOffset(CGVector(dx: 0, dy: 600)))
            }
            if sheet.waitToVanish(timeout: 4) { return }
        }
    }

    /// A link's menu, then "Turn off link".
    @MainActor
    func askToTurnOffFormLink(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("formLink.menu", file: file, line: line)
        tapButton("formLink.cancelButton", file: file, line: line)
    }

    /// On a form's page, shows its links on the line (D163, F3).
    @MainActor
    func showFormLinks(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("formAnswers.filter", file: file, line: line)
        filterChoice("formAnswers.filter.links", at: 2).tap()
        XCTAssertTrue(
            button(withPrefix: "formLinks.row.").waitToExist(timeout: 10), "no links", file: file, line: line
        )
    }

    /// In the builder, adds one question with two answers.
    @MainActor
    func addFormQuestion(file: StaticString = #filePath, line: UInt = #line) {
        // With questions already there, "Add" is a menu with the same three choices as the empty form's tiles.
        if buttons["formBuilder.add"].exists { tapButton("formBuilder.add", file: file, line: line) }
        tapButton("formBuilder.addQuestion", file: file, line: line)
        XCTAssertTrue(
            element("formQuestion.textField").waitToExist(timeout: 5), "no question editor", file: file, line: line
        )
        type("How does your skin feel today?", intoField: "formQuestion.textField")
        // With the keyboard up the answers' rows may not be built yet.
        dismissKeyboard()
        XCTAssertTrue(
            scrollUntilExists(element("formQuestion.answer.2"), limit: 6), "no answers", file: file, line: line
        )
        type("Calm", intoField: "formQuestion.answer.1")
        type("Tight", intoField: "formQuestion.answer.2")
        tapButton("formQuestion.save", file: file, line: line)
        XCTAssertTrue(
            buttons["formBuilder.question.1"].waitToExist(timeout: 5), "not listed", file: file, line: line
        )
    }

    /// From a form's page or list, opens the boards' new answer.
    @MainActor
    func openBoardAnswer(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("formAnswers.row.\(Self.boardAnswerID)", file: file, line: line)
        XCTAssertTrue(element("formReview.header").waitToExist(timeout: 10), "no answer", file: file, line: line)
    }
}
