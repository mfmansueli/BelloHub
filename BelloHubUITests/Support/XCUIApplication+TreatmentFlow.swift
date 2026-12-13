//
//  XCUIApplication+TreatmentFlow.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Launches on the treatment flow (5.1 to 5.9) for the seeded client Ana Costa, who has signed a photo consent.
    /// `voice` makes dictation and structuring scripted (`-uiVoice scripted`); without it voice is not available, as in
    /// v1. The camera is always the scripted one, because a simulator has none.
    @MainActor
    static func launchedOnTreatmentFlow(
        voice: Bool = false, locale: String? = nil, largestText: Bool = false, toastHold: Bool = false,
        extraArguments: [String] = []
    ) -> XCUIApplication {
        var arguments = [
            "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
        ]
        if voice { arguments += ["-uiVoice", "scripted"] }
        if toastHold { arguments.append("-uiToastHold") }
        return launchedForUITests(locale: locale, largestText: largestText, arguments: arguments + extraArguments)
    }

    /// Opens a field of the visit's line (its key, or "result" and "return").
    @MainActor
    func openVisitRow(_ key: String, file: StaticString = #filePath, line: UInt = #line) {
        let row = buttons["visitForm.row.\(key)"].firstMatch
        if !row.waitToExist(timeout: 10) {
            // A field folded for this service waits under "More fields" (D163); at AX5 the line is long, so it may
            // also sit below the screen.
            let more = buttons["treatmentFlow.form.moreFields"]
            if more.exists || scrollUntilExists(more) {
                scrollAboveBottomBar(more)
                more.tap()
            }
        }
        XCTAssertTrue(
            row.waitToExist(timeout: 10) || scrollUntilExists(row), "no \(key) on the line", file: file, line: line
        )
        scrollAboveBottomBar(row)
        row.tap()
    }

    /// The row of the field with this name.
    @MainActor
    func visitRow(named name: String) -> XCUIElement {
        buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'visitForm.row.' AND label CONTAINS %@", name
        )).firstMatch
    }

    /// Opens what she wrote, folded under the steps of the saved page.
    @MainActor
    func openSavedSummary(file: StaticString = #filePath, line: UInt = #line) {
        let toggle = element("treatmentFlow.saved.summaryToggle")
        XCTAssertTrue(scrollUntilExists(toggle), "no summary", file: file, line: line)
        bringIntoView(toggle)
        toggle.tap()
    }

    /// Writes the notes on the writing page and comes back to the line.
    @MainActor
    func typeNotes(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        openVisitRow("notes", file: file, line: line)
        let field = descendants(matching: .any).matching(identifier: "treatmentFlow.form.field.notes").firstMatch
        XCTAssertTrue(field.waitToExist(timeout: 10), "no notes field", file: file, line: line)
        field.tap()
        field.typeText(text)
        tapButton("visitWriting.closeButton")
        XCTAssertTrue(field.waitToVanish(timeout: 10), "the writing page did not close", file: file, line: line)
    }
}
