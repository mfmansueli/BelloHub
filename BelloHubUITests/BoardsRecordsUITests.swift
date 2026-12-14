//
//  BoardsRecordsUITests.swift
//  BelloHubUITests
//

import XCTest

/// One picture of the app per approved board of "records and visits" (8A to 10W, 14A to 14R and the 13x of those), in
/// the board's state, kept as `board-<code>`. It captures and checks only that each screen was reached; the short
/// flow tests check behavior. In the Audit plan.
@MainActor
final class BoardsRecordsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = true
        executionTimeAllowance = 3_600
    }

    func testWhatToRecord() {
        shootWhatToRecord()
    }

    func testEachVisit() {
        shootEachVisit()
    }

    func testBeforeTheVisit() {
        shootBeforeTheVisit()
    }

    func testVisitForm() {
        shootVisitForm()
    }

    func testAfterTheVisit() {
        shootAfterTheVisit()
    }

    func testVisitDetails() {
        shootVisitDetails()
    }

    func testRecord() {
        shootRecord()
    }

    func testThemesSizesAndLanguages() {
        shootThemesSizesAndLanguages()
    }

    // MARK: - Helpers

    func walk(
        _ words: String = "plain", locale: String = "pt-BR", textSize: String? = nil, more: [String] = [],
        holdsToasts: Bool = true, _ steps: (PrototypeWalk) -> Void
    ) {
        let app = XCUIApplication.launchedForUITests(
            locale: locale, textSize: textSize,
            arguments: XCUIApplication.boardArguments(words, (holdsToasts ? ["-uiToastHold"] : []) + more)
        )
        let screen = PrototypeWalk(app: app, folder: URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true))
        steps(screen)
        app.terminate()
        XCTAssertTrue(screen.missed.isEmpty, "\(words): \(screen.missed)")
    }

    func walkForm(_ words: String = "plain", more: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walk(words, more: more) { screen in
            screen.tap("home.next.open", timeout: 20)
            screen.tap("appointment.registerVisitButton")
            guard screen.waits("treatmentFlow.form", timeout: 20) else { return }
            steps(screen)
        }
    }

    /// The draft of today finalized, on "Visit saved".
    func walkSaved(more: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walk("draft", more: more) { screen in
            screen.tap(prefix: "home.records.")
            screen.tap("treatmentFlow.form.saveButton", timeout: 20)
            guard screen.waits("treatmentFlow.saved", timeout: 20) else { return }
            _ = screen.app.scrollUntilExists(screen.app.element("rememberAlways.card"))
            screen.app.bringIntoView(screen.app.element("rememberAlways.card"))
            steps(screen)
        }
    }

    /// A field made inside the record (14G), then open to fill in (14H, 14I).
    func walkNewField(shots: Bool = true, more: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walk(more: more) { screen in
            guard openSection(2, of: "Marina", screen) else { return }
            screen.tap("clientRecord.about.add")
            screen.tap("clientRecord.remember.newField")
            screen.type("Durante o atendimento", "fieldEditor.nameField")
            screen.tap("fieldEditor.kind.choice")
            answers(["Prefere conversar", "Prefere silêncio"], screen)
            if shots { board("14G", screen, "fieldEditor.saveButton", fromTop: true) }
            screen.tap("fieldEditor.saveButton")
            let row = screen.app.button(
                prefix: "clientProfile.knowledge.field.", containing: "Durante o atendimento"
            )
            if shots { board("14H", screen, bringing: row) }
            screen.tap(row, named: "the new field")
            guard screen.waits("clientRecord.fillField.saveButton") else { return }
            steps(screen)
        }
    }

    func openSection(_ index: Int, of name: String, _ screen: PrototypeWalk) -> Bool {
        screen.app.openBoardClient(name)
        screen.app.showRecordSection(index)
        return screen.waits("clientProfile.knowledge")
    }

    func visit(_ id: String, _ screen: PrototypeWalk) -> XCUIElement {
        screen.app.element("clientRecord.visit.\(id)")
    }

    func answers(_ words: [String], _ screen: PrototypeWalk) {
        for (index, word) in words.enumerated() {
            let field = "fieldEditor.answer.\(index)"
            if !screen.app.element(field).waitToExist(timeout: 1) { screen.tap("fieldEditor.answers.addButton") }
            screen.type(word, field)
        }
    }

    func board(
        _ code: String, _ screen: PrototypeWalk, _ ready: String, timeout: TimeInterval = 10, fromTop: Bool = false
    ) {
        guard screen.waits(ready, timeout: timeout) else { return screen.miss("board \(code)") }
        if fromTop {
            screen.app.dismissKeyboard()
            screen.app.scrollToTop()
        }
        keep(code, screen)
    }

    func board(_ code: String, _ screen: PrototypeWalk, prefix: String) {
        guard screen.app.element(withPrefix: prefix).waitToExist(timeout: 10) else {
            return screen.miss("board \(code): no \(prefix)*")
        }
        keep(code, screen)
    }

    func board(_ code: String, _ screen: PrototypeWalk, bringing element: XCUIElement) {
        guard element.waitToExist(timeout: 3) || screen.app.scrollUntilExists(element, limit: 12) else {
            return screen.miss("board \(code): not on the screen")
        }
        screen.app.bringIntoView(element)
        keep(code, screen)
    }

    func openOldVisit(_ screen: PrototypeWalk) -> Bool {
        screen.app.openBoardClient("Marina")
        let old = visit(XCUIApplication.BoardSeed.oldRecord, screen)
        guard screen.app.scrollUntilExists(old) else {
            screen.miss("the old visit")
            return false
        }
        screen.app.bringIntoView(old)
        return screen.tap(old, named: "old visit")
    }

    func keep(_ code: String, _ screen: PrototypeWalk) {
        screen.waitForStill()
        keepScreenshot(screen.app, named: "board-\(code)")
    }
}
