//
//  ServicesListUITests.swift
//  BelloHubUITests
//

import XCTest

/// The Services list after D262 (canvas `servicos-editor-2026-12`): one "Add" menu in the corner, each category's
/// "···" menu (rename, move), the shared price card's live line, a row with no price opening on its value, and an
/// add-on opened from the Add-ons block. `-uiCatalog` adds a second category (Protocol) and four add-ons.
@MainActor
final class ServicesListUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// L14: one Add with a service, a package, an add-on and a category.
    func testTheAddMenuOffersEveryNewThing() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        XCTAssertTrue(app.button(prefix: "services.row.", containing: "Glow Facial").waitToExist(timeout: 5))
        app.tapButton("services.addButton")
        for (identifier, label) in [
            ("services.add.service", "New service"), ("services.add.package", "New package"),
            ("services.add.addOn", "New add-on"), ("services.add.category", "New category")
        ] {
            XCTAssertTrue(app.menuItem(identifier, labelPrefix: label).waitToExist(timeout: 5), "no \(label) in Add")
        }
    }

    /// L13: a category's "···" moves its block and renames it.
    func testACategoryMenuMovesAndRenamesItsBlock() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiCatalog"])
        app.openBusinessScreen(row: "more.servicesRow")
        let facial = app.element("services.block.category.facial")
        let protocolBlock = app.element("services.block.category.protocol")
        XCTAssertTrue(facial.waitToExist(timeout: 5), "no Facial block")
        XCTAssertTrue(app.scrollUntilVisible(protocolBlock), "no Protocol block")
        app.scrollToTop()
        let facialFirst = blockFrame(facial, in: app).minY < blockFrame(protocolBlock, in: app).minY
        let first = facialFirst ? "category.facial" : "category.protocol"

        // Move down: the first block goes under the second.
        app.chooseMenuItem(
            "services.blockMenu.moveDown", englishLabel: "Move down", from: "services.blockMenu.\(first)",
            opens: app.element("services.block.\(first)")
        )
        let swapped = XCUIElement.poll(timeout: 5) {
            (self.blockFrame(facial, in: app).minY < self.blockFrame(protocolBlock, in: app).minY) != facialFirst
        }
        XCTAssertTrue(swapped, "Move down did not move the block")

        // Rename: the system alert, then the block carries the new name.
        app.scrollToTop()
        app.tapButton("services.blockMenu.category.facial")
        let rename = app.menuItem("services.blockMenu.rename", englishLabel: "Rename")
        XCTAssertTrue(rename.waitToBeHittable(timeout: 5), "no Rename in the block menu")
        rename.tap()
        let field = app.textFields["services.category.renameField"]
        let alertField = app.alerts.textFields.firstMatch
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { field.exists || alertField.exists }, "no Rename alert")
        let target = field.exists ? field : alertField
        target.tap()
        // The field starts with the old name: erase it, then type the new one.
        target.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + "Face care")
        let save = app.buttons["services.category.renameButton"].firstMatch
        (save.exists ? save : app.alerts.buttons.element(boundBy: 1)).tap()
        let renamed = app.element("services.block.category.face care")
        let byLabel = app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND label CONTAINS %@", "services.block.", "Face care"
        )).firstMatch
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { renamed.exists || byLabel.exists }, "the block was not renamed")
    }

    /// E1, E5: the live line under the price card says what her page shows, and follows the mode.
    func testThePriceCardLineFollowsTheMode() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        app.chooseMenuItem(
            "services.add.service", englishLabel: "New service", from: "services.addButton",
            opens: app.textFields["serviceEditor.nameField"]
        )
        app.type("Brow Lamination", intoField: "serviceEditor.nameField")
        app.type("60", intoField: "serviceEditor.priceField")
        let line = app.element("serviceEditor.priceLine")
        XCTAssertTrue(line.waitToExist(timeout: 5), "no live line")
        XCTAssertTrue(line.label.contains("60"), line.label)
        let shown = line.label

        app.chooseMenuItem(
            "serviceEditor.priceModeMenu.onRequest", englishLabel: "On request", from: "serviceEditor.priceModeMenu",
            opens: line
        )
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { line.label != shown }, "the line did not change: \(line.label)")
        XCTAssertTrue(line.label.localizedCaseInsensitiveContains("on request"), line.label)
        XCTAssertFalse(line.label.contains("60"), "a price on request is never shown: \(line.label)")
        app.tapButton("serviceEditor.cancelButton")
    }

    /// E3, E4: a row with no price carries the chip and opens the form with the price field in focus.
    func testARowWithoutAPriceOpensOnThePrice() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        let glow = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(glow.waitToExist(timeout: 5))
        XCTAssertTrue(glow.label.contains("No price"), "no chip on the row: \(glow.label)")
        glow.tap()
        let price = app.textFields["serviceEditor.priceField"]
        XCTAssertTrue(price.waitToExist(timeout: 5), "no price field")
        let focused = XCUIElement.poll(timeout: 5) { price.value(forKey: "hasKeyboardFocus") as? Bool == true }
        XCTAssertTrue(focused, "the price field is not in focus")
        app.tapButton("serviceEditor.cancelButton")
    }

    /// A1: an add-on opens its form from its row in the Add-ons block, with the "On your page" line.
    func testAnAddOnOpensFromTheList() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiCatalog"])
        app.openBusinessScreen(row: "more.servicesRow")
        let tint = app.button(prefix: "addOns.row.", containing: "Eyebrow tint")
        XCTAssertTrue(app.scrollUntilVisible(tint), "no Eyebrow tint in the Add-ons block")
        tint.tap()
        let name = app.textFields["addOnEditor.nameField"]
        XCTAssertTrue(name.waitToExist(timeout: 5), "the add-on form did not open")
        XCTAssertEqual(name.value as? String, "Eyebrow tint")
        let onPage = app.element("addOnEditor.onPage")
        XCTAssertTrue(onPage.exists, "no On your page line")
        XCTAssertTrue(onPage.label.contains("Eyebrow tint"), onPage.label)
        app.tapButton("addOnEditor.cancelButton")
    }

    // MARK: - Helpers

    /// A block title's frame once it is on screen; the list builds only the blocks near the screen.
    private func blockFrame(_ block: XCUIElement, in app: XCUIApplication) -> CGRect {
        block.exists ? block.frame : .infinite
    }
}
