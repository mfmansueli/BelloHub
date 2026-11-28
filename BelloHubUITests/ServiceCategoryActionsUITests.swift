//
//  ServiceCategoryActionsUITests.swift
//  BelloHubUITests
//

import XCTest

/// QA-1 item 5 (owner, 2026-11-28): in Edit service, Category pushes the list of her categories (D108). A category she
/// created ("Oi") should offer Edit and Delete like her other own rows (PICK-1: the trailing swipe and the long-press
/// menu of `ChoiceListView`). On b90435ca the category list passes no edit or delete action, so neither appears; the
/// check records that as an expected failure, and the test fails the day both arrive, to have the expectation removed.
@MainActor
final class ServiceCategoryActionsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testHerOwnCategoryOffersEditAndDelete() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        let glow = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(glow.waitToExist(timeout: 5), "no Glow Facial")
        glow.tap()
        openCategories(app)
        app.tapButton("serviceEditor.category.newButton")
        typeCategoryName("Oi", in: app)
        // A category just named comes back chosen: the form shows again; the list is opened once more.
        openCategories(app)
        let mine = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'serviceEditor.category.' AND label BEGINSWITH 'Oi'"
        )).firstMatch
        XCTAssertTrue(mine.waitToExist(timeout: 5), "Oi is not in the category list")
        keepScreenshot(app, named: "category-list")

        mine.swipeLeft()
        let swipeDelete = action("deleteAction", label: "Delete", in: app)
        let swipeShows = swipeDelete.waitToExist(timeout: 3)
        keepScreenshot(app, named: "category-swipe")
        if swipeShows { mine.swipeRight() }
        // Run 3: the swipe landed as a tap on the row, chose Oi and went back to the form. The list is opened again
        // for the long press.
        let swipeLeftTheList = app.element("serviceEditor.category.list").waitToVanish(timeout: 2)
        if swipeLeftTheList { openCategories(app) }
        XCTAssertTrue(mine.waitToExist(timeout: 5), "Oi is not in the category list for the long press")

        mine.press(forDuration: 1.2)
        let menuDelete = action("deleteAction", label: "Delete", in: app)
        let menuEdit = action("editAction", label: "Edit", in: app)
        // Run 4: the press chose Oi like a tap and went back to the form, where a button of the screen under the
        // sheet answered to "Edit". An action counts only while her list is still on screen.
        let list = app.element("serviceEditor.category.list")
        let pressLeftTheList = list.waitToVanish(timeout: 2)
        let menuShows = (
            delete: !pressLeftTheList && menuDelete.waitToExist(timeout: 3),
            edit: !pressLeftTheList && menuEdit.exists
        )
        keepScreenshot(app, named: "category-longPress")
        keepNote(
            "Oi: swipe shows Delete \(swipeShows), the swipe chose Oi and left the list \(swipeLeftTheList); "
                + "long press shows Delete \(menuShows.delete), Edit \(menuShows.edit), "
                + "the press chose Oi and left the list \(pressLeftTheList)",
            named: "category-actions"
        )
        XCTExpectFailure("ServiceCategoryList passes no onEdit or onDelete to ChoiceListView yet (QA-1, b90435ca)") {
            XCTAssertTrue(swipeShows, "a swipe on her category shows no Delete")
            XCTAssertTrue(menuShows.delete && menuShows.edit, "a long press on her category shows no Edit and Delete")
        }
    }

    // MARK: - Helpers

    private func openCategories(_ app: XCUIApplication) {
        let row = app.buttons["serviceEditor.categoryRow"]
        XCTAssertTrue(app.scrollUntilExists(row), "no Category row")
        app.bringIntoView(row)
        app.tapButton("serviceEditor.categoryRow")
        XCTAssertTrue(app.element("serviceEditor.category.list").waitToExist(timeout: 5), "the category list")
    }

    /// The system alert of "New category": its field and Add button, by identifier or by the alert's own controls.
    private func typeCategoryName(_ name: String, in app: XCUIApplication) {
        let field = app.textFields["serviceEditor.category.nameField"]
        let alertField = app.alerts.textFields.firstMatch
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { field.exists || alertField.exists }, "no New category alert")
        let target = field.exists ? field : alertField
        target.tap()
        target.typeText(name)
        // The alert's Add button is reported twice (a button inside a button), so it is taken by its first match.
        let add = app.buttons["serviceEditor.category.addButton"].firstMatch
        (add.exists ? add : app.alerts.buttons["Add"]).tap()
    }

    /// A row action by the identifier `ChoiceListView` gives it, or by its English word.
    private func action(_ suffix: String, label: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier ENDSWITH %@ OR label == %@", ".\(suffix)", label))
            .firstMatch
    }
}
