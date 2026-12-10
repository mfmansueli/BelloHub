//
//  FormsReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Her forms walked end to end (FORMS-A): the library with a plan and without (Pro badges), the New form sheet, the
/// builder from a template (top and Result by points), a question editor, an indicator editor, the test and the Pro
/// sheet; in dark and light. FORMS-C adds the answer review (top, result, comparison, answers and the Always remember
/// sheet) on the seeded client's new answer (`-uiFormAnswers`). Every screen on the way must open.
///
/// In every plan it runs as a check, in English, without saving anything: it used to skip itself unless a folder was
/// given, so the review screens had no running UI test (2026-12-10). Given a folder it is also the review tool that
/// saves each screen: TEST_RUNNER_SCREENSHOT_DIR=<folder> TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar
/// scripts/test.sh only BelloHubUITests/FormsReviewUITests. TEST_RUNNER_SCREENSHOT_AX3=1 shoots at AX3 (named -ax3);
/// TEST_RUNNER_SCREENSHOT_DEVICE prefixes the names.
@MainActor
final class FormsReviewUITests: XCTestCase {
    /// Where the review screenshots go; nil when it runs as a check.
    private var folder: URL?
    private var environment: [String: String] { ProcessInfo.processInfo.environment }
    private var locales: [String] {
        environment["SCREENSHOT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en"]
    }

    private var isAX3: Bool { environment["SCREENSHOT_AX3"] == "1" }
    private var device: String { environment["SCREENSHOT_DEVICE"] ?? "iphone" }
    private static let modes = ["dark", "light"]

    override func setUp() async throws {
        guard let path = environment["SCREENSHOT_DIR"], !path.isEmpty else {
            continueAfterFailure = false
            return
        }
        // A review shoot goes on past a screen that did not open, so the other languages are still saved.
        continueAfterFailure = true
        let folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        self.folder = folder
    }

    func testFormsWithAPlan() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, plan: "active")
                save(app, "library-\(mode)-\(locale)")
                app.tapButton("forms.create.form")
                XCTAssertTrue(app.element("formTemplate.list").waitToExist(timeout: 5), "New form opens its templates")
                saveOnePage(app, "new-form-\(mode)-\(locale)")
                app.tapButton("formTemplate.close")
                XCTAssertTrue(app.element("formTemplate.list").waitToVanish(timeout: 5), "New form closes")

                // The templates live in New form's gallery, not in the library (D163).
                app.tapButton("forms.create.form")
                let template = app.button(withPrefix: "formTemplate.row.")
                XCTAssertTrue(template.waitToExist(timeout: 5), "no template in New form (\(mode), \(locale))")
                template.tap()
                app.tapButton("formTemplate.use")
                XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "the template opens")
                save(app, "builder-\(mode)-\(locale)")
                shootEditors(app, mode, locale)
                app.terminate()
            }
        }
    }

    func testFormsWithoutAPlan() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, plan: nil)
                save(app, "library-free-\(mode)-\(locale)")
                app.startBlankForm()
                XCTAssertTrue(app.buttons["paywall.closeButton"].waitToExist(timeout: 5), "without a plan, Pro opens")
                saveOnePage(app, "pro-sheet-\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    func testAnswerReview() {
        for locale in locales {
            for mode in Self.modes {
                let size = isAX3 ? ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"] : []
                let app = XCUIApplication.launchedForUITests(
                    locale: locale,
                    arguments: ["-uiSeed", "clientWithHealth", "-uiFormAnswers"] + size
                        + (mode == "dark" ? ["-uiDark"] : [])
                )
                app.openClientsTab()
                let row = app.clientRows.firstMatch
                XCTAssertTrue(row.waitToExist(timeout: 15), "the seeded client is listed (\(mode), \(locale))")
                row.tap()
                let news = app.element("clientRecord.news")
                XCTAssertTrue(news.waitToExist(timeout: 10), "her new answer shows under To see (\(mode), \(locale))")
                save(app, "record-paraver-\(mode)-\(locale)")
                news.tap()
                XCTAssertTrue(app.element("formReview.header").waitToExist(timeout: 10), "the answer's review opens")
                save(app, "review-top-\(mode)-\(locale)")
                shootReviewSections(app, "\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    // MARK: - Helpers

    private func shootReviewSections(_ app: XCUIApplication, _ suffix: String) {
        XCTAssertTrue(app.scrollUntilExists(app.buttons["formReview.compareRow"]), "no comparison row (\(suffix))")
        app.tapButton("formReview.compareRow")
        XCTAssertTrue(app.element("formReview.compare").waitToExist(timeout: 5), "the comparison opens (\(suffix))")
        saveOnePage(app, "review-compare-\(suffix)")
        app.tapButton("formReview.compare.close")
        XCTAssertTrue(app.scrollUntilExists(app.element("formReview.answers")), "no answers (\(suffix))")
        save(app, "review-answers-\(suffix)")
        let remember = app.buttons["formReview.remember"].firstMatch
        XCTAssertTrue(app.scrollUntilExists(remember), "no Always remember (\(suffix))")
        app.scrollAboveBottomBar(remember)
        save(app, "review-decision-\(suffix)")
        remember.tap()
        XCTAssertTrue(app.element("formRemember.scroll").waitToExist(timeout: 5), "Always remember opens (\(suffix))")
        save(app, "review-update-\(suffix)")
    }

    private func shootEditors(_ app: XCUIApplication, _ mode: String, _ locale: String) {
        let question = app.buttons["formBuilder.question.1"]
        XCTAssertTrue(app.scrollUntilExists(question), "no second question in the builder (\(mode), \(locale))")
        question.tap()
        XCTAssertTrue(app.element("formQuestion.textField").waitToExist(timeout: 5), "the question editor opens")
        save(app, "question-\(mode)-\(locale)")
        app.tapButton("formQuestion.close")
        XCTAssertTrue(app.buttons["formQuestion.close"].waitToVanish(timeout: 5), "the question editor closes")

        let indicator = app.button(withPrefix: "formBuilder.indicator.")
        XCTAssertTrue(app.scrollUntilExists(indicator), "no Result by points (\(mode), \(locale))")
        save(app, "builder-points-\(mode)-\(locale)")
        app.scrollAboveBottomBar(indicator)
        indicator.tap()
        XCTAssertTrue(app.element("formIndicator.nameField").waitToExist(timeout: 5), "the indicator editor opens")
        save(app, "indicator-\(mode)-\(locale)")
        app.tapButton("formIndicator.close")
        XCTAssertTrue(app.buttons["formIndicator.close"].waitToVanish(timeout: 5), "the indicator editor closes")

        let test = app.buttons["formBuilder.test"]
        XCTAssertTrue(app.scrollUntilExists(test), "no Test (\(mode), \(locale))")
        app.scrollAboveBottomBar(test)
        test.tap()
        XCTAssertTrue(app.buttons["formTest.close"].waitToExist(timeout: 5), "the test opens")
        save(app, "test-intro-\(mode)-\(locale)")
        app.tapButton("formTest.start")
        XCTAssertTrue(app.element("formTest.question").waitToExist(timeout: 5), "the test shows its first question")
        save(app, "test-\(mode)-\(locale)")
    }

    private func launch(_ locale: String, _ mode: String, plan: String?) -> XCUIApplication {
        let size = isAX3 ? ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"] : []
        var arguments = ["-uiSeed", "onboarded", "-uiHome"] + size + (mode == "dark" ? ["-uiDark"] : [])
        if let plan { arguments += ["-uiPlan", plan] }
        let app = XCUIApplication.launchedForUITests(locale: locale, arguments: arguments)
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.buttons["forms.create.form"].waitToExist(timeout: 10), "Forms opens from More")
        return app
    }

    /// Saves the screen, page by page, in a review shoot; a check saves nothing.
    private func save(_ app: XCUIApplication, _ name: String) {
        guard let folder else { return }
        app.savePages(fileName(name), in: folder)
    }

    /// For a menu or a half-height sheet: the drags that turn the pages would close it.
    private func saveOnePage(_ app: XCUIApplication, _ name: String) {
        guard let folder else { return }
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(fileName(name)).png"))
    }

    private func fileName(_ name: String) -> String { "\(device)-\(name)\(isAX3 ? "-ax3" : "")" }
}
