//
//  XCUIApplication+Onboarding.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The fixed code of the development sign-in provider (`LocalDevAuthProvider.fixedCode`).
    static let developmentCode = "123456"

    /// Types into a text field by its identifier: taps it first so the keyboard is up.
    @MainActor
    func type(_ text: String, intoField identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let field = textFields[identifier]
        XCTAssertTrue(field.waitToExist(timeout: 5), "no field \(identifier)", file: file, line: line)
        focus(field)
        field.typeText(text)
    }

    /// Taps a field until it has the keyboard. At the largest text size the floating bar of a page can cover a field
    /// low on it (the sign-in phone field under its dock at AX5, D166): the tap lands on the bar, and typing failed
    /// with "Neither element nor any descendant has keyboard focus". So it drags the page up, as she would, and taps
    /// again.
    /// A field that took the tap costs nothing more.
    @MainActor
    private func focus(_ field: XCUIElement) {
        field.tap()
        for _ in 0..<4 {
            if XCUIElement.poll(timeout: 1, { field.value(forKey: "hasKeyboardFocus") as? Bool == true }) { return }
            // From the upper middle of the page, above any bar, to near its top.
            let from = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
            from.press(forDuration: 0.05, thenDragTo: coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2)))
            field.tap()
        }
    }

    /// Taps a button by its identifier once it exists and can be hit. A button that exists behind a sheet still
    /// sliding away is not hittable for a moment, and tapping it then fails the test; the short wait absorbs that.
    @MainActor
    func tapButton(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let button = buttons[identifier].firstMatch
        XCTAssertTrue(button.waitToExist(timeout: 5), "no button \(identifier)", file: file, line: line)
        button.waitToBeHittable(timeout: 5)
        // A button can be disabled for a moment (the visit form's Finalize while a draft autosaves): a tap then does
        // nothing, so it waits until the button takes taps.
        button.waitToBeEnabled(timeout: 10)
        button.tap()
    }

    /// Any element with this identifier, whatever its type (a combined card reads as a static text or an "other").
    @MainActor
    func element(_ identifier: String) -> XCUIElement {
        descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// A tab of the system tab bar. The system draws the bar and does not pass identifiers to its buttons, so the tab
    /// is found by position, which holds in every language.
    @MainActor
    func tab(_ position: Int) -> XCUIElement {
        tabBars.buttons.element(boundBy: position)
    }

    /// Welcome, then a new phone number and the development code: lands on the first setup step. The default number
    /// is in international form, so it is valid whatever region the test runs in.
    @MainActor
    func createAccount(phone: String = "+14155552671") {
        tapButton("welcome.phoneButton")
        type(phone, intoField: "signIn.phoneField")
        tapButton("signIn.sendButton")
        type(Self.developmentCode, intoField: "signIn.codeField")
    }

    /// Welcome, then Sign in with Apple through the development stub (no system sheet): lands on the first setup step
    /// with the stub's name ("Helena Duarte") already filled in.
    @MainActor
    func createAccountWithApple() {
        tapButton("signIn.appleButton")
    }

    /// Walks the whole setup (name, profession, the suggested first service), ending on the Ready screen.
    @MainActor
    func completeSetup(name: String = "Maria Silva", profession: String = "esthetician") {
        type(name, intoField: "onboarding.about.nameField")
        tapButton("onboarding.about.continueButton")
        tapButton("onboarding.workplace.continueButton")
        tapButton("onboarding.profession.choice.\(profession)")
        tapButton("onboarding.profession.continueButton")
        tapButton("onboarding.services.continueButton")
    }

    /// Opens the address search of "Where do you see clients?", types a street and picks the first of the UI-test
    /// addresses (`UITestAddressSearch`: Rua Augusta, 1200).
    @MainActor
    func pickFirstAddress(prefix: String = "onboarding.workplace") {
        tapButton("\(prefix).addressSearchButton")
        let search = searchFields.firstMatch
        XCTAssertTrue(search.waitToExist(timeout: 5), "the address search did not open")
        search.tap()
        search.typeText("Rua")
        tapButton("addressSearch.result.0")
        XCTAssertTrue(element("\(prefix).address").waitToExist(timeout: 5), "the address was not picked")
    }
}
