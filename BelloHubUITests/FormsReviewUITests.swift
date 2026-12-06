//
//  FormsReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a review tool that saves screenshots of her forms (FORMS-A): the library with a plan and without
/// (Pro badges), the New form sheet, the builder from a template (top and Result by points), a question editor, an
/// indicator editor, the test and the Pro sheet; in dark and light. It only runs when a folder is given, so every
/// plan skips it: TEST_RUNNER_SCREENSHOT_DIR=<folder> TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar
/// scripts/test.sh only BelloHubUITests/FormsReviewUITests. TEST_RUNNER_SCREENSHOT_AX3=1 shoots at AX3 (named -ax3);
/// TEST_RUNNER_SCREENSHOT_DEVICE prefixes the names. FORMS-C adds the answer review (top, result, comparison, answers
/// and the Always remember sheet) on the seeded client's new answer (`-uiFormAnswers`).
@MainActor
final class FormsReviewUITests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var environment: [String: String] { ProcessInfo.processInfo.environment }
    private var locales: [String] {
        environment["SCREENSHOT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en"]
    }

    private var isAX3: Bool { environment["SCREENSHOT_AX3"] == "1" }
    private var device: String { environment["SCREENSHOT_DEVICE"] ?? "iphone" }
    private static let modes = ["dark", "light"]

    override func setUp() async throws {
        continueAfterFailure = true
        guard let path = environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_SCREENSHOT_DIR to save the review screenshots")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testFormsWithAPlan() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, plan: "active")
                save(app, "library-\(mode)-\(locale)")
                app.tapButton("forms.new.template")
                _ = app.element("formTemplate.list").waitToExist(timeout: 5)
                saveOnePage(app, "new-form-\(mode)-\(locale)")
                app.tapButton("formTemplate.close")
                _ = app.element("formTemplate.list").waitToVanish(timeout: 5)

                let template = app.button(withPrefix: "forms.template.")
                if template.waitToExist(timeout: 5) {
                    template.tap()
                    app.tapButton("formTemplate.use")
                    _ = app.element("formBuilder.titleField").waitToExist(timeout: 10)
                    save(app, "builder-\(mode)-\(locale)")
                    shootEditors(app, mode, locale)
                }
                app.terminate()
            }
        }
    }

    func testFormsWithoutAPlan() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, plan: nil)
                save(app, "library-free-\(mode)-\(locale)")
                app.tapButton("forms.new.blank")
                _ = app.buttons["paywall.closeButton"].waitToExist(timeout: 5)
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
                guard row.waitToExist(timeout: 15) else { continue }
                row.tap()
                let news = app.element("clientRecord.news")
                guard news.waitToExist(timeout: 10) else { continue }
                save(app, "record-paraver-\(mode)-\(locale)")
                news.tap()
                _ = app.element("formReview.header").waitToExist(timeout: 10)
                save(app, "review-top-\(mode)-\(locale)")
                shootReviewSections(app, "\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    // MARK: - Helpers

    private func shootReviewSections(_ app: XCUIApplication, _ suffix: String) {
        if app.scrollUntilExists(app.buttons["formReview.compareRow"]) {
            app.tapButton("formReview.compareRow")
            _ = app.element("formReview.compare").waitToExist(timeout: 5)
            saveOnePage(app, "review-compare-\(suffix)")
            app.tapButton("formReview.compare.close")
        }
        if app.scrollUntilExists(app.element("formReview.answers")) {
            save(app, "review-answers-\(suffix)")
        }
        let remember = app.buttons["formReview.remember"].firstMatch
        if app.scrollUntilExists(remember) {
            app.scrollAboveBottomBar(remember)
            save(app, "review-decision-\(suffix)")
            remember.tap()
            _ = app.element("formRemember.scroll").waitToExist(timeout: 5)
            save(app, "review-update-\(suffix)")
        }
    }

    private func shootEditors(_ app: XCUIApplication, _ mode: String, _ locale: String) {
        let question = app.buttons["formBuilder.question.1"]
        if app.scrollUntilExists(question) {
            question.tap()
            _ = app.element("formQuestion.textField").waitToExist(timeout: 5)
            save(app, "question-\(mode)-\(locale)")
            app.tapButton("formQuestion.close")
            _ = app.buttons["formQuestion.close"].waitToVanish(timeout: 5)
        }
        let indicator = app.button(withPrefix: "formBuilder.indicator.")
        if app.scrollUntilExists(indicator) {
            save(app, "builder-points-\(mode)-\(locale)")
            app.scrollAboveBottomBar(indicator)
            indicator.tap()
            _ = app.element("formIndicator.nameField").waitToExist(timeout: 5)
            save(app, "indicator-\(mode)-\(locale)")
            app.tapButton("formIndicator.close")
            _ = app.buttons["formIndicator.close"].waitToVanish(timeout: 5)
        }
        let test = app.buttons["formBuilder.test"]
        if app.scrollUntilExists(test) {
            app.scrollAboveBottomBar(test)
            test.tap()
            _ = app.buttons["formTest.close"].waitToExist(timeout: 5)
            save(app, "test-intro-\(mode)-\(locale)")
            app.tapButton("formTest.start")
            _ = app.element("formTest.question").waitToExist(timeout: 5)
            save(app, "test-\(mode)-\(locale)")
        }
    }

    private func launch(_ locale: String, _ mode: String, plan: String?) -> XCUIApplication {
        let size = isAX3 ? ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"] : []
        var arguments = ["-uiSeed", "onboarded", "-uiHome"] + size + (mode == "dark" ? ["-uiDark"] : [])
        if let plan { arguments += ["-uiPlan", plan] }
        let app = XCUIApplication.launchedForUITests(locale: locale, arguments: arguments)
        app.openSettingsRow("more.formsRow")
        _ = app.buttons["forms.new.blank"].waitToExist(timeout: 10)
        return app
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        app.savePages(fileName(name), in: folder)
    }

    /// For a menu or a half-height sheet: the drags that turn the pages would close it.
    private func saveOnePage(_ app: XCUIApplication, _ name: String) {
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(fileName(name)).png"))
    }

    private func fileName(_ name: String) -> String { "\(device)-\(name)\(isAX3 ? "-ax3" : "")" }
}
