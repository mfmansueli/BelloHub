//
//  XCUIApplication+FollowUps.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The kinds of the follow-up queue's filter, in the order its menu lists them.
    enum FollowUpKindFilter: String, CaseIterable {
        case all, reminders, visits, returns, notBack, birthdays
    }

    /// Opens the queue's filter menu and chooses one kind.
    @MainActor
    func chooseFollowUps(_ kind: FollowUpKindFilter, file: StaticString = #filePath, line: UInt = #line) {
        let menu = buttons["followUps.filter"]
        XCTAssertTrue(menu.waitToExist(timeout: 8), "no filter on the queue", file: file, line: line)
        bringIntoView(menu)
        menu.tap()
        let named = buttons["followUps.filter.\(kind.rawValue)"]
        if named.waitToExist(timeout: 3) {
            named.tap()
            return
        }
        // The system may draw a picker's choices without their identifiers: then by place.
        let index = FollowUpKindFilter.allCases.firstIndex(of: kind) ?? 0
        let choices = collectionViews.buttons
        _ = choices.firstMatch.waitToExist(timeout: 3)
        var place = index
        // At AX5 the menu shows only its first choices (four of six). A choice it does not show whole is scrolled to
        // before the tap, and the menu then drops the rows above it, so the place no longer points at it. So the menu
        // scrolls to its end first, and the place is counted from there.
        if index >= choices.count || !choices.element(boundBy: index).isHittable {
            collectionViews.firstMatch.swipeUp()
            let fromEnd = FollowUpKindFilter.allCases.count - 1 - index
            place = max(0, choices.count - 1 - fromEnd)
        }
        let choice = choices.element(boundBy: place)
        XCTAssertTrue(choice.waitToExist(timeout: 3), "no \(kind.rawValue) in the filter", file: file, line: line)
        choice.tap()
    }
}
