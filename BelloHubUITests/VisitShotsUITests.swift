//
//  VisitShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// VISIT-1 shots (not committed): the visit form, the close question, the saved step, the correction sheet and the
/// reaction note. Run: TEST_RUNNER_SCREENSHOT_DIR=<folder> scripts/test.sh only BelloHubUITests/VisitShotsUITests
/// Narrow `combos` for one pass (AX3 dark: large = true, dark = true).
@MainActor
final class VisitShotsUITests: XCTestCase {
    private struct Combo {
        let locale: String
        let large: Bool
        let dark: Bool
    }

    private var folder: URL?

    override func setUp() async throws {
        continueAfterFailure = true
        let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] ?? NSTemporaryDirectory() + "visit-shots"
        let url = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        folder = url
    }

    private var combos: [Combo] {
        // The capture pass shoots the owner's case only: AX3, dark, in pt-BR and the longest language.
        ["pt-BR", "de"].map { Combo(locale: $0, large: true, dark: true) }
    }

    private func shot(_ name: String, _ combo: Combo) {
        let tag = "\(combo.locale)-\(combo.large ? "ax3" : "default")-\(combo.dark ? "dark" : "light")-\(name).png"
        guard let folder else { return }
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appendingPathComponent(tag))
    }

    private func launch(_ combo: Combo, _ arguments: [String]) -> XCUIApplication {
        XCUIApplication.launchedForUITests(
            locale: combo.locale, textSize: combo.large ? "UICTContentSizeCategoryAccessibilityL" : nil,
            arguments: arguments + (combo.dark ? ["-uiDark"] : [])
        )
    }

    func testVisitFlowShots() {
        for combo in combos {
            let app = launch(combo, [
                "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
            ])
            guard app.element("treatmentFlow.form").waitToExist(timeout: 30) else { app.terminate(); continue }
            shot("1-form-top", combo)
            app.typeNotes("Pele um pouco sensível nas bochechas.")
            app.openVisitRow("return")
            let sixWeeks = app.buttons["treatmentFlow.next.weeks.6"]
            app.scrollAboveBottomBar(sixWeeks)
            shot("2-form-mid", combo)
            if sixWeeks.exists { sixWeeks.tap() }
            app.swipeUp()
            app.swipeUp()
            shot("3-form-bottom", combo)
            app.tapButton("treatmentFlow.register.cancelButton")
            let stay = app.buttons["treatmentFlow.stayButton"].firstMatch
            if stay.waitToExist(timeout: 5) {
                shot("4-close", combo)
                stay.tap()
                _ = stay.waitToVanish(timeout: 5)
            }
            // D143j: with a before and an after the saved visit offers the post.
            app.takeScriptedVisitPhoto()
            app.takeScriptedVisitPhoto()
            app.tapButton("treatmentFlow.form.saveButton")
            if app.element("treatmentFlow.saved").waitToExist(timeout: 15) {
                shot("5-saved", combo)
                app.swipeUp()
                app.swipeUp()
                shot("6-saved-bottom", combo)
            }
            app.terminate()
        }
    }

    func testCorrectionAndReactionShots() {
        for combo in combos {
            let app = launch(combo, ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRoute", "recordHistory"])
            let locked = XCUIApplication.lockedRecordID
            if app.element("recordHistory.overview").waitToExist(timeout: 30) {
                app.tapRow("recordHistory.change.\(locked)", expecting: "recordHistory.correction.form")
                if app.element("recordHistory.correction.form").waitToExist(timeout: 10) {
                    shot("7-correction", combo)
                    app.typeIntoNote(" Calmer.", identifier: "recordHistory.correction.newValueField")
                    let chip = app.buttons["changeConfirm.reason.0"].firstMatch
                    app.scrollAboveBottomBar(chip)
                    chip.tap()
                    app.swipeUp()
                    shot("8-correction-filled", combo)
                }
            }
            app.terminate()
            let profile = launch(combo, ["-uiSeed", "clientWithHealth", "-uiRecords"])
            profile.openClientsTab()
            let row = profile.clientRows.firstMatch
            if row.waitToExist(timeout: 15) {
                row.tap()
                profile.chooseRecordMenuItem("clientRecord.menu.incident", expecting: "incident.form")
                profile.buttons["incident.symptom.redness"].firstMatch.tap()
                shot("9-reaction", combo)
                profile.swipeUp()
                shot("10-reaction-bottom", combo)
            }
            profile.terminate()
        }
    }
}
