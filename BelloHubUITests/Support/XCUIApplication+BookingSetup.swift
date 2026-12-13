//
//  XCUIApplication+BookingSetup.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The state `-uiSeed onboarded` leaves: a signed-in professional ("Maria Silva") with her workspace set up, on
    /// Home. The booking setup (hours, page, policies, quick replies) starts from its defaults, as for a new account.
    @MainActor
    static func launchedOnBookingSetup(locale: String? = nil, largestText: Bool = false) -> XCUIApplication {
        launchedForUITests(locale: locale, largestText: largestText, arguments: ["-uiSeed", "onboarded"])
    }

    /// Availability's one Add in the corner (MR-H1, D272), then "New break" (`break`) or "Day off or vacation"
    /// (`dayOff`). With no room for another break the corner is a plain Add that opens the day off at once.
    @MainActor
    func addOnAvailability(_ item: String, file: StaticString = #filePath, line: UInt = #line) {
        tapButton("availability.addButton", file: file, line: line)
        let choice = buttons["availability.add.\(item)"]
        if choice.waitToExist(timeout: 3) { choice.tap() }
    }

    /// Share your link > "Your link" (MR-B6, MR-B7): opens the sheet, picks the suggested address and saves it in the
    /// corner; the sheet closes once it is saved.
    @MainActor
    func saveSuggestedLink(_ slug: String = "maria-silva", file: StaticString = #filePath, line: UInt = #line) {
        tapButton("shareLink.addressRow", file: file, line: line)
        tapButton("shareLink.suggestion.\(slug)", file: file, line: line)
        // Save waits for the check (a 400 ms pause, then the server): a tap before the answer does nothing.
        let save = buttons["shareLink.saveButton"]
        XCTAssertTrue(
            save.waitToBeEnabled(timeout: 8), "the suggested link never became saveable", file: file, line: line
        )
        save.tap()
        XCTAssertTrue(waitUntilGone(save, timeout: 5), "the link sheet stayed open", file: file, line: line)
    }

    /// The address row's system search (MR-B9, D115): a few letters, then one of the two fixed addresses of a UI-test
    /// launch (`UITestAddressSearch`: 0 is "Rua Augusta, 1200", 1 is "Avenida Paulista, 900", both in São Paulo).
    @MainActor
    func searchAddress(
        result: Int = 0, from button: String = "workplace.addressSearchButton",
        file: StaticString = #filePath, line: UInt = #line
    ) {
        tapButton(button, file: file, line: line)
        let search = searchFields.firstMatch
        XCTAssertTrue(search.waitToExist(timeout: 5), "no address search", file: file, line: line)
        search.tap()
        search.typeText("Rua")
        tapButton("addressSearch.result.\(result)", file: file, line: line)
        XCTAssertTrue(search.waitToVanish(timeout: 5), "the address search stayed open", file: file, line: line)
    }

    /// Opens the More tab and pushes the screen behind `rowIdentifier`.
    @MainActor
    func openSettingsRow(_ rowIdentifier: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(
            staticTexts["home.greeting"].waitToExist(timeout: 8), "no Home", file: file, line: line
        )
        tab(4).tap()
        tapButton(rowIdentifier, file: file, line: line)
    }

    /// Taps the switch with this identifier. A switch in a card row reports the whole row as its frame and its center
    /// is the label, so the tap goes to the edge where the control is: the trailing one, which is the right in a
    /// left-to-right language and the left in Arabic, so both are tried. A switch that only opens a sheet keeps its
    /// value, so `opens` names what appears when the tap worked. `clearOf` is a bar pinned to the bottom of a sheet
    /// (a confirm button): the switch is scrolled above it first, or a tap meant for the switch confirms the sheet.
    @MainActor
    func flipSwitch(
        _ identifier: String, opens target: XCUIElement? = nil, clearOf bottomBar: XCUIElement? = nil,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let toggle = switches[identifier]
        XCTAssertTrue(toggle.waitToExist(timeout: 5), "no switch \(identifier)", file: file, line: line)
        // At the largest size in German a row can be taller than the screen, so it never fits between the bars; the
        // control drawn inside the row is then the thing to bring into view and tap.
        let control = toggle.switches.firstMatch
        if control.exists {
            bringIntoView(control, clearOf: bottomBar)
            let controlBefore = control.value as? String ?? ""
            control.tap()
            if let target, target.waitToExist(timeout: 2) { return }
            if target == nil, XCUIElement.poll(timeout: 2, { control.value as? String ?? "" != controlBefore }) {
                return
            }
        }
        bringIntoView(toggle, clearOf: bottomBar)
        let before = toggle.value as? String ?? ""
        // Where the control is: at the middle of the trailing or leading edge, or lower when a large text size stacks
        // the label above it.
        for point in [(0.92, 0.5), (0.08, 0.5), (0.92, 0.85), (0.08, 0.85), (0.5, 0.5), (0.5, 0.9)] {
            toggle.coordinate(withNormalizedOffset: CGVector(dx: point.0, dy: point.1)).tap()
            if let target {
                if target.waitToExist(timeout: 2) { return }
            } else if XCUIElement.poll(timeout: 2, { toggle.value as? String ?? "" != before }) {
                return
            }
        }
        XCTFail("the switch \(identifier) did not respond", file: file, line: line)
    }

    /// Waits until the element is no longer there.
    @MainActor
    func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        element.waitToVanish(timeout: timeout)
    }

    /// Scrolls up the screen until `element` exists: a list builds only the rows near the screen, and at AX5 the row
    /// the test wants can be several screens down.
    @MainActor
    func scrollUntilExists(_ element: XCUIElement, limit: Int = 24) -> Bool {
        let start = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        let end = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        var drags = 0
        while !element.waitToExist(timeout: 1.5), drags < limit {
            start.press(forDuration: 0.05, thenDragTo: end)
            drags += 1
        }
        return element.exists
    }

    /// Scrolls down until the element can be tapped: an element of a long list below the screen exists but has no
    /// frame, so `bringIntoView` cannot measure it yet.
    @MainActor
    func scrollUntilHittable(_ element: XCUIElement, limit: Int = 24) {
        let start = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        let end = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
        var drags = 0
        while !(element.exists && !element.frame.isEmpty && element.isHittable), drags < limit {
            start.press(forDuration: 0.05, thenDragTo: end)
            drags += 1
        }
    }

    /// Scrolls until the element sits clear of the navigation bar and the tab bar, so a tap at a point of its frame
    /// lands on it and not on what the bars float over. At the largest text size a row can be half under the bar when
    /// it first exists. `clearOf` raises the bottom limit to the top of a bar pinned over the content.
    @MainActor
    func bringIntoView(_ element: XCUIElement, clearOf bar: XCUIElement? = nil, attempts: Int = 24) {
        // A bar that is not there (the answer page shows Finish only while an answer is new, C1) is no limit: reading
        // the frame of a missing element stops the test.
        let bottomBar = bar.map(\.firstMatch).flatMap { $0.exists ? $0 : nil }
        let screen = windows.firstMatch.frame
        for _ in 0..<attempts {
            let frame = element.frame
            let bottomLimit = min(screen.maxY - 150, bottomBar.map { $0.frame.minY - 8 } ?? .greatestFiniteMagnitude)
            let tooHigh = frame.minY < 150
            let tooLow = frame.maxY > bottomLimit
            guard tooHigh || tooLow else { return }
            // A long drag when it is far away (a very long page at the largest size), a short one when it is close.
            let far = frame.minY < -200 || frame.maxY > screen.maxY + 200
            let near = far ? 0.2 : 0.45
            // A drag that starts on a pinned bar (Welcome's Apple capsule at AX3) moves nothing, so the low end of the
            // drag stays above the bar.
            let barTop = bottomBar.map { Double(($0.frame.minY - 24) / screen.height) } ?? 1
            let distant = min(far ? 0.8 : 0.7, max(barTop, near + 0.2))
            let from = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: tooHigh ? near : distant))
            let to = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: tooHigh ? distant : near))
            from.press(forDuration: 0.05, thenDragTo: to)
            // The page cannot scroll further (a last row near the bottom of a short form): it is as visible as it
            // gets, so stop instead of dragging for the remaining attempts (that cost ~40 s per call).
            if element.frame == frame { return }
        }
    }
}
