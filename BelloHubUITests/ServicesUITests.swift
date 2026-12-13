//
//  ServicesUITests.swift
//  BelloHubUITests
//

import XCTest

/// The business catalog: add a service with a contraindication and a patch test, add an add-on from the one "Add" menu
/// (D262), and see both are still there, with their settings, when she leaves the screen and comes back (the screen
/// reads them from the vault again). Stage S5, screens 6.1, 6.2 and 6.3. The vault of a UI-test launch is in memory, so
/// a relaunch would start empty; that the settings survive a real store is proven by the contract tests against
/// SwiftData (`RepositoryCatalogContractTests`).
@MainActor
final class ServicesUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// One way to save (D271): Save waits for a change, and once there is one a swipe down from a page pushed inside
    /// the editor (the category list) leaves the editor open, so her change is never dropped without the question.
    func testAChangedServiceStaysOpenOnASwipeDownFromAPushedPage() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        let glow = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(glow.waitToExist(timeout: 5))
        glow.tap()
        let save = app.buttons["serviceEditor.saveButton"]
        XCTAssertTrue(save.waitToExist(timeout: 5))
        XCTAssertFalse(save.isEnabled, "Save waits for a change")
        app.type(" Plus", intoField: "serviceEditor.nameField")
        XCTAssertTrue(save.isEnabled, "a change lights Save")

        app.scrollUntilVisible(app.buttons["serviceEditor.categoryRow"])
        app.tapButton("serviceEditor.categoryRow")
        app.navigationBars.firstMatch.swipeDown(velocity: .fast)
        app.goBack()
        XCTAssertTrue(save.waitToExist(timeout: 5), "the swipe dropped her change")
    }

    func testAddingAServiceWithSettingsAndAnAddOn() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")

        // The setup left two services.
        XCTAssertTrue(app.button(prefix: "services.row.", containing: "Glow Facial").waitToExist(timeout: 5))
        XCTAssertTrue(app.button(prefix: "services.row.", containing: "Deep Cleansing").exists)

        // A new service with a price, a contraindication and a patch test, from the one "Add" menu (D182, D262).
        app.tapButton("services.addButton")
        app.tapButton("services.add.service")
        app.type("Brow Lamination", intoField: "serviceEditor.nameField")
        app.type("45", intoField: "serviceEditor.priceField")
        app.scrollUntilVisible(app.buttons["serviceEditor.contraindicationsButton"])
        app.tapButton("serviceEditor.contraindicationsButton")
        let latex = app.buttons["contraindications.option.allergies.latex"]
        XCTAssertTrue(latex.waitToExist(timeout: 5))
        latex.tap()
        XCTAssertTrue(latex.isSelected, "the option she tapped is ticked")
        app.goBack()
        // The choice reads as the row's value (E10).
        XCTAssertTrue(contraindicationsRow(in: app).label.localizedCaseInsensitiveContains("latex"))
        let patchToggle = app.switches["serviceEditor.patchTestToggle"]
        XCTAssertTrue(app.scrollUntilVisible(patchToggle))
        XCTAssertEqual(patchToggle.value as? String, "0")
        app.flip(patchToggle)
        XCTAssertEqual(patchToggle.value as? String, "1")
        app.tapButton("serviceEditor.saveButton")

        let brow = app.button(prefix: "services.row.", containing: "Brow Lamination")
        XCTAssertTrue(brow.waitToExist(timeout: 5))
        // The row is lean (D185): its settings live inside the service now.
        XCTAssertTrue(brow.label.contains("45"), brow.label)
        XCTAssertFalse(brow.label.contains("Patch test"), brow.label)

        // An add-on, from the same "Add" menu; it joins the Add-ons block at the end of the list.
        app.chooseMenuItem(
            "services.add.addOn", englishLabel: "New add-on", from: "services.addButton",
            opens: app.textFields["addOnEditor.nameField"]
        )
        app.type("Hand massage", intoField: "addOnEditor.nameField")
        app.tapButton("addOnEditor.saveButton")
        let handMassage = app.button(prefix: "addOns.row.", containing: "Hand massage")
        XCTAssertTrue(app.scrollUntilVisible(handMassage), "the add-on is not in the Add-ons block")

        // Away and back: both are read again from the vault, with what she chose.
        app.goBack()
        XCTAssertTrue(app.buttons["more.servicesRow"].waitToExist(timeout: 5))
        app.tapButton("more.servicesRow")
        let again = app.button(prefix: "services.row.", containing: "Brow Lamination")
        XCTAssertTrue(again.waitToExist(timeout: 5))
        again.tap()
        XCTAssertTrue(app.textFields["serviceEditor.priceField"].waitToExist(timeout: 5))
        XCTAssertEqual(app.textFields["serviceEditor.priceField"].value as? String, "45")
        XCTAssertTrue(app.scrollUntilVisible(contraindicationsRow(in: app)))
        XCTAssertTrue(contraindicationsRow(in: app).label.localizedCaseInsensitiveContains("latex"))
        let patchAgain = app.switches["serviceEditor.patchTestToggle"]
        XCTAssertTrue(app.scrollUntilVisible(patchAgain))
        XCTAssertEqual(patchAgain.value as? String, "1", "the patch-test setting was kept")
        app.tapButton("serviceEditor.cancelButton")

        XCTAssertTrue(app.scrollUntilVisible(app.button(prefix: "addOns.row.", containing: "Hand massage")))
    }

    /// WCAG 2.5.7 (AX-M): a service moves with its long-press menu, no drag and no Edit mode, and the order is kept
    /// when she comes back to the screen. While the system's context menu is open the app never reports its
    /// animations done, so the press and the tap on Move down each wait XCTest's whole 60 s idle timeout (148 s for
    /// the test): it runs in the Audit plan with the other accessibility suites, not in Full or UISmoke (SPD-1).
    func testMovingAServiceWithTheLongPressMenuKeepsTheOrder() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        let glow = app.button(prefix: "services.row.", containing: "Glow Facial")
        let deep = app.button(prefix: "services.row.", containing: "Deep Cleansing")
        XCTAssertTrue(glow.waitToExist(timeout: 5))
        XCTAssertTrue(deep.exists)
        let glowWasFirst = glow.frame.minY < deep.frame.minY
        let first = glowWasFirst ? glow : deep

        first.press(forDuration: 1.2)
        let moveUp = menuItem("reorder.moveUp", label: "Move up", in: app)
        XCTAssertTrue(moveUp.waitToExist(timeout: 5), "no Move up in the row's menu")
        XCTAssertFalse(moveUp.isEnabled, "Move up on the first row should do nothing")
        menuItem("reorder.moveDown", label: "Move down", in: app).tap()

        XCTAssertTrue(app.waitUntilGone(moveUp, timeout: 5))
        let swapped = { (glow.frame.minY < deep.frame.minY) != glowWasFirst }
        XCTAssertTrue(waitUntil(swapped), "Move down did not move the row")

        // Away and back: the new order was saved.
        app.goBack()
        app.tapButton("more.servicesRow")
        XCTAssertTrue(glow.waitToExist(timeout: 5))
        XCTAssertTrue(waitUntil(swapped), "the order was not kept")
    }

    /// D56, E11: prep, clean-up and processing time come into the service form through "Add to service", are kept, and
    /// the processing menus appear only while the switch is on.
    func testExtraAndProcessingTime() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        let glow = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(glow.waitToExist(timeout: 5))
        glow.tap()

        // Only what the service has is drawn: extra time comes in through "Add to service" (E11).
        XCTAssertFalse(app.buttons["serviceEditor.prepMenu"].exists, "not drawn while the service has no extra time")
        XCTAssertTrue(app.scrollUntilVisible(app.buttons["serviceEditor.addToMenu"]))
        app.chooseMenuItem(
            "serviceEditor.addTo.extraTime", englishLabel: "Extra time", from: "serviceEditor.addToMenu",
            opens: app.buttons["serviceEditor.prepMenu"]
        )
        XCTAssertTrue(app.scrollUntilVisible(app.buttons["serviceEditor.prepMenu"]))
        XCTAssertTrue(app.buttons["serviceEditor.cleanupMenu"].exists)
        XCTAssertFalse(app.buttons["serviceEditor.processingMenu"].exists, "no processing menus while it is off")
        let processing = app.switches["serviceEditor.processingToggle"]
        XCTAssertTrue(app.scrollUntilVisible(processing))
        app.flip(processing)
        XCTAssertEqual(processing.value as? String, "1")
        XCTAssertTrue(app.buttons["serviceEditor.processingMenu"].waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["serviceEditor.processingStartMenu"].exists)
        app.tapButton("serviceEditor.saveButton")

        let again = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(again.waitToExist(timeout: 5))
        again.tap()
        // A service with extra time draws the section by itself.
        let kept = app.switches["serviceEditor.processingToggle"]
        XCTAssertTrue(app.scrollUntilVisible(kept))
        XCTAssertEqual(kept.value as? String, "1", "the processing time was kept")
        XCTAssertTrue(app.buttons["serviceEditor.processingMenu"].exists)
        app.tapButton("serviceEditor.cancelButton")
    }

    // MARK: - Helpers

    private func contraindicationsRow(in app: XCUIApplication) -> XCUIElement {
        app.buttons["serviceEditor.contraindicationsButton"]
    }

    /// Waits on a condition the element queries cannot express (the rows' order), checking it every tenth of a second.
    private func waitUntil(_ condition: () -> Bool, timeout: TimeInterval = 5) -> Bool {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }

    /// A long-press menu's item. The system menu does not always carry the item's identifier, so its English words
    /// find it too (as in ServiceCategoryActionsUITests).
    private func menuItem(_ identifier: String, label: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier == %@ OR label == %@", identifier, label)).firstMatch
    }
}
