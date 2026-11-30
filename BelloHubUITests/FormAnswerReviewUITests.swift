//
//  FormAnswerReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// FORMS-C (D133): a new answer to one of her forms shows as the record's one "Para ver" line and opens its review
/// directly: her result (her range and text, the answers that counted), the comparison with the previous answer on the
/// questions both versions share, every question with its answer, her note and the decision. Finishing takes it out
/// of "Para ver" and History says Reviewed. "Update a record field" opens the before → after sheet.
@MainActor
final class FormAnswerReviewUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testANewAnswerOpensItsReviewAndFinishingTakesItOutOfParaVer() {
        let app = XCUIApplication.launchedOnSeededProfile(arguments: ["-uiFormAnswers"])

        let news = app.element("clientRecord.news")
        XCTAssertTrue(news.waitToExist(timeout: 10), "the new answer shows under Para ver")
        news.tap()

        XCTAssertTrue(app.element("formReview.header").waitToExist(timeout: 10), "one new answer opens its review")
        XCTAssertTrue(app.element("formReview.compare").waitToExist(timeout: 5), "compared with the previous answer")
        XCTAssertTrue(app.element("formReview.compare.partial").exists, "it says it covers part of the form")
        let result = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'formReview.result.'")).firstMatch
        XCTAssertTrue(result.exists, "her result shows")

        app.typeIntoNote("Dryness went up on the cheeks.", identifier: "formReview.note")
        app.tapButton("formReview.finish")

        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "back on the record")
        XCTAssertTrue(news.waitToVanish(timeout: 10), "the answer left Para ver")
    }

    func testUpdatingAFieldShowsTheBeforeAndAfterSheet() {
        let app = XCUIApplication.launchedOnSeededProfile(arguments: ["-uiFormAnswers"])

        let news = app.element("clientRecord.news")
        XCTAssertTrue(news.waitToExist(timeout: 10))
        news.tap()
        XCTAssertTrue(app.element("formReview.header").waitToExist(timeout: 10))

        app.tapButton("formReview.decision.updateField")
        app.tapButton("formReview.chooseField")
        XCTAssertTrue(app.element("changeConfirm.close").waitToExist(timeout: 10), "the field sheet opens")
        app.tapButton("changeConfirm.close")
        XCTAssertTrue(app.element("changeConfirm.close").waitToVanish(timeout: 5))
        XCTAssertTrue(app.element("formReview.header").exists, "closing it keeps the review")
    }
}
