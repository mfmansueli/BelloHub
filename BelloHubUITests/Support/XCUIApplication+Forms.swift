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

    /// On a form's page, shows its links on the line (D163, F3).
    @MainActor
    func showFormLinks(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("formAnswers.filter", file: file, line: line)
        tapButton("formAnswers.filter.links", file: file, line: line)
        XCTAssertTrue(
            button(withPrefix: "formLinks.row.").waitToExist(timeout: 10), "no links", file: file, line: line
        )
    }

    /// In the builder, adds one question with two answers.
    @MainActor
    func addFormQuestion(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("formBuilder.addQuestion", file: file, line: line)
        XCTAssertTrue(
            element("formQuestion.textField").waitToExist(timeout: 5), "no question editor", file: file, line: line
        )
        type("How does your skin feel today?", intoField: "formQuestion.textField")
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
