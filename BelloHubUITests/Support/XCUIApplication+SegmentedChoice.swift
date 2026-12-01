//
//  XCUIApplication+SegmentedChoice.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The three forms of the shared segmented choice (`SegmentedChoiceRow`, SEG-1 and SEG-2): the system segments
    /// while every word fits whole, then the segment grid (one element for VoiceOver, its container
    /// `<identifier>.grid.<columns>x<rows>`), otherwise the menu row, whose container is `<identifier>.menu`. Every
    /// form carries `identifier` on its control.
    enum SegmentedChoiceForm: Equatable {
        case segments
        case grid(columns: Int, rows: Int)
        case menu
    }

    /// Which form the choice shows, waiting up to `timeout` for any; nil when none came.
    @MainActor
    func segmentedChoiceForm(_ identifier: String, timeout: TimeInterval = 5) -> SegmentedChoiceForm? {
        let segments = segmentedControls[identifier]
        let grid = segmentGridContainer(identifier)
        let menu = descendants(matching: .any)["\(identifier).menu"]
        guard XCUIElement.poll(timeout: timeout, { segments.exists || grid.exists || menu.exists }) else { return nil }
        if segments.exists { return .segments }
        if grid.exists, let shape = Self.gridShape(grid.identifier, of: identifier) {
            return .grid(columns: shape.columns, rows: shape.rows)
        }
        return .menu
    }

    /// The container of the grid form (`<identifier>.grid.<columns>x<rows>`), whichever shape it has.
    @MainActor
    func segmentGridContainer(_ identifier: String) -> XCUIElement {
        descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "\(identifier).grid."))
            .firstMatch
    }

    /// Picks option `index` (in the order the choice lists them, in every language) of a shared segmented choice,
    /// in whichever form it shows: a tap on the segment, on the grid's cell, or the menu row and then its item.
    @MainActor
    func chooseSegment(_ identifier: String, index: Int, file: StaticString = #filePath, line: UInt = #line) {
        switch segmentedChoiceForm(identifier) {
        case .segments:
            segmentedControls[identifier].buttons.element(boundBy: index).tap()
        case let .grid(columns, rows):
            // The grid is one adjustable element for VoiceOver, so its cells are not elements: tap where the cell is.
            let grid = descendants(matching: .any).matching(identifier: identifier).firstMatch
            // At the largest sizes the fields above push the grid below the fold or under a sheet's Save bar.
            dismissKeyboard()
            scrollAboveBottomBar(grid)
            // At AX5 the drags above can leave a grid far down a long sheet still below the fold.
            // The adjustable grid can read as not hittable at AX5 while fully on screen; the tap lands on the cell's
            // point either way, and the caller proves the choice took (the saved patch test or incident).
            var onScreen: Bool { grid.exists && windows.firstMatch.frame.contains(grid.frame) }
            if !onScreen { scrollUntilHittable(grid) }
            XCTAssertTrue(
                grid.waitToBeHittable(timeout: 5) || onScreen,
                "\(identifier): no grid (\(grid.exists ? "\(grid.frame)" : "missing") in \(windows.firstMatch.frame))",
                file: file, line: line
            )
            let row = index / max(columns, 1)
            var column = index % max(columns, 1)
            if launchArguments.contains("(ar)") { column = columns - 1 - column }
            grid.coordinate(withNormalizedOffset: CGVector(
                dx: (CGFloat(column) + 0.5) / CGFloat(columns), dy: (CGFloat(row) + 0.5) / CGFloat(max(rows, 1))
            )).tap()
        case .menu:
            let row = buttons[identifier].firstMatch
            XCTAssertTrue(row.waitToBeHittable(timeout: 5), "\(identifier): no menu row", file: file, line: line)
            row.tap()
            // The menu lists the options in order, as buttons of the popover's collection view.
            let item = collectionViews.buttons.element(boundBy: index)
            XCTAssertTrue(item.waitToExist(timeout: 5), "\(identifier): no option \(index)", file: file, line: line)
            item.tap()
            XCTAssertTrue(item.waitToVanish(timeout: 5), "\(identifier): the menu stayed open", file: file, line: line)
        case nil:
            XCTFail("no segmented choice \(identifier)", file: file, line: line)
        }
    }

    /// The columns and rows a grid container's identifier names (`<identifier>.grid.2x2`).
    private static func gridShape(_ container: String, of identifier: String) -> (columns: Int, rows: Int)? {
        let parts = container.dropFirst("\(identifier).grid.".count).split(separator: "x").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return (parts[0], parts[1])
    }
}
