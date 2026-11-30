//
//  ClientKitReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a review tool that saves screenshots of the client kit (D126) where the app uses it: Record a visit's
/// top (the compact client header and the autosave status line), the record opened from that header, the New option
/// sheet, Respostas salvas' rename sheet with its before → after, and the one delete confirmation; in dark and light.
/// It only runs when a folder is given, so every plan skips it:
/// `TEST_RUNNER_SCREENSHOT_DIR=<folder> TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar
/// scripts/test.sh only BelloHubUITests/ClientKitReviewUITests`. `TEST_RUNNER_SCREENSHOT_AX3=1` shoots the same screens
/// at the accessibility size AX3, named with `-ax3`; `TEST_RUNNER_SCREENSHOT_DEVICE` prefixes the names.
@MainActor
final class ClientKitReviewUITests: XCTestCase {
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

    func testVisitHeaderRecordAndNewOption() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, [
                    "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow",
                    "-uiCamera", "scripted"
                ])
                _ = app.element("treatmentFlow.form").waitToExist(timeout: 30)
                _ = app.buttons["visitForm.client"].waitToExist(timeout: 10)
                save(app, "visit-header-\(mode)-\(locale)")

                app.buttons["visitForm.client"].tap()
                _ = app.element("clientProfile.overview").waitToExist(timeout: 10)
                save(app, "visit-record-\(mode)-\(locale)")
                if app.buttons["visitForm.client.close"].waitToExist(timeout: 3) {
                    app.buttons["visitForm.client.close"].tap()
                }

                let add = app.buttons.matching(NSPredicate(format: "identifier ENDSWITH '.addOption'")).firstMatch
                if app.scrollUntilExists(add) {
                    app.scrollAboveBottomBar(add)
                    add.tap()
                    _ = app.textFields["optionAdd.field"].waitToExist(timeout: 5)
                    app.textFields["optionAdd.field"].typeText("Kit")
                    save(app, "new-option-\(mode)-\(locale)")
                }
                app.terminate()
            }
        }
    }

    func testRenameBeforeAfterAndDelete() {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode, ["-uiSeed", "onboarded", "-uiHome"])
                _ = app.staticTexts["home.greeting"].waitToExist(timeout: 10)
                app.openSettingsRow("more.personalizationRow")
                let list = app.buttons["savedAnswers.list.saved.technique"]
                _ = app.scrollUntilExists(list)
                list.tap()
                app.tapButton("savedAnswers.empty.addButton")
                app.type("Niacinamida", intoField: "optionAdd.field")
                app.tapButton("optionAdd.confirm")
                let option = app.buttons["personalization.option.Niacinamida"]
                _ = option.waitToExist(timeout: 5)
                option.tap()
                app.replaceText(inField: "personalization.renameField", with: "Niacinamida 10%")
                _ = app.element("beforeAfter").waitToExist(timeout: 5)
                save(app, "rename-\(mode)-\(locale)")
                app.tapButton("savedAnswers.edit.cancelButton")
                if app.buttons["savedAnswers.edit.discardButton"].waitToExist(timeout: 2) {
                    app.buttons["savedAnswers.edit.discardButton"].firstMatch.tap()
                }

                _ = option.waitToExist(timeout: 5)
                option.swipeLeft()
                let delete = app.buttons["personalization.archiveAction.Niacinamida"]
                if delete.waitToExist(timeout: 3) {
                    delete.tap()
                    _ = app.buttons["removalDialog.archive"].waitToExist(timeout: 5)
                    save(app, "delete-confirm-\(mode)-\(locale)")
                }
                app.terminate()
            }
        }
    }

    // MARK: - Helpers

    private func launch(_ locale: String, _ mode: String, _ arguments: [String]) -> XCUIApplication {
        let size = isAX3 ? ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"] : []
        return XCUIApplication.launchedForUITests(
            locale: locale, arguments: arguments + size + (mode == "dark" ? ["-uiDark"] : [])
        )
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        let file = "\(device)-\(name)\(isAX3 ? "-ax3" : "")"
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(file).png"))
    }
}
