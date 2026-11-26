//
//  XCUIApplication+Onboarding.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The fixed code of the development sign-in provider (`LocalDevAuthProvider.fixedCode`).
    static let developmentCode = "123456"

    /// Types into a text field by its identifier: taps it first so the keyboard is up. A tap that lands while the
    /// keyboard is still changing (a name keyboard with its contact suggestions giving way to the phone pad) can give
    /// no focus ("Neither element nor any descendant has keyboard focus", CommonTasksAccessibilityUITests T7), so it
    /// taps again, the last time at the field's leading edge, before typing.
    @MainActor
    func type(_ text: String, intoField identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let field = textFields[identifier]
        XCTAssertTrue(field.waitForExistence(timeout: 5), "no field \(identifier)", file: file, line: line)
        let hasFocus = NSPredicate(format: "hasKeyboardFocus == true")
        for attempt in 0..<3 {
            if attempt < 2 {
                field.tap()
            } else {
                field.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.5)).tap()
            }
            let focused = XCTNSPredicateExpectation(predicate: hasFocus, object: field)
            if XCTWaiter().wait(for: [focused], timeout: 3) == .completed { break }
        }
        field.typeText(text)
    }

    /// Taps a button by its identifier once it exists and can be hit. A button that exists behind a sheet still
    /// sliding away is not hittable for a moment, and tapping it then fails the test; the short wait absorbs that.
    @MainActor
    func tapButton(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let button = buttons[identifier].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5), "no button \(identifier)", file: file, line: line)
        let hittable = NSPredicate(format: "isHittable == true")
        _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: hittable, object: button)], timeout: 5)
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
        tapButton("onboarding.profession.choice.\(profession)")
        tapButton("onboarding.profession.continueButton")
        tapButton("onboarding.services.continueButton")
    }
}
