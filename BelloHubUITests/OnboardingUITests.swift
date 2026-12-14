//
//  OnboardingUITests.swift
//  BelloHubUITests
//

import XCTest

/// The first-run flow: welcome, phone and code, the three setup steps and the Ready screen, then the app. No system
/// permission is asked during the setup (routine-a item 3).
@MainActor
final class OnboardingUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testANewProfessionalCanSetUpAndReachHome() {
        let app = XCUIApplication.launchedForUITests()

        app.createAccount()
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 5))
        app.completeSetup()

        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5))
        app.tapButton("onboarding.ready.continueButton")

        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        XCTAssertTrue(app.staticTexts["home.greeting"].label.contains("Maria"))
    }

    func testContinueIsDisabledUntilThereIsAName() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccount()

        let continueButton = app.buttons["onboarding.about.continueButton"]
        XCTAssertTrue(continueButton.waitToExist(timeout: 5))
        XCTAssertFalse(continueButton.isEnabled)

        app.type("Ma", intoField: "onboarding.about.nameField")
        XCTAssertTrue(continueButton.isEnabled)
    }

    func testAWrongCodeIsExplained() {
        let app = XCUIApplication.launchedForUITests()
        app.tapButton("welcome.phoneButton")
        app.type("+14155552671", intoField: "signIn.phoneField")
        app.tapButton("signIn.sendButton")

        app.type("000000", intoField: "signIn.codeField")

        // The error is a card now (D125), so its id is on the card, not on a static text.
        XCTAssertTrue(app.element("signIn.error").waitToExist(timeout: 5))
        XCTAssertFalse(app.staticTexts["onboarding.about.title"].exists)
    }

    func testBackReturnsToThePreviousStepAndKeepsTheChoice() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccount()
        app.type("Maria", intoField: "onboarding.about.nameField")
        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.choice.hair")

        app.tapButton("onboarding.backButton")
        XCTAssertTrue(app.staticTexts["onboarding.workplace.title"].waitToExist(timeout: 5))
        app.tapButton("onboarding.backButton")

        let name = app.textFields["onboarding.about.nameField"]
        XCTAssertTrue(name.waitToExist(timeout: 5))
        XCTAssertEqual(name.value as? String, "Maria")
    }

    /// ENTRY-07: Back on About you asks before it signs her out; Ready has a Back to her first service.
    func testBackOnAboutAsksAndReadyGoesBack() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccountWithApple()
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 5))
        app.tapButton("onboarding.backButton")
        let leave = app.buttons["onboarding.leaveConfirmButton"].firstMatch
        XCTAssertTrue(leave.waitToExist(timeout: 5), "asked first")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12)).tap()
        XCTAssertTrue(app.waitUntilGone(leave))
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].exists, "a tap outside keeps her in the setup")

        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        app.tapButton("onboarding.services.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5))
        app.tapButton("onboarding.backButton")
        XCTAssertTrue(app.staticTexts["onboarding.services.title"].waitToExist(timeout: 5))
    }

    func testTheSetupResumesWhereSheLeftItAfterARelaunch() {
        let first = XCUIApplication.launchedForUITests(locale: "en")
        first.createAccount()
        first.type("Maria", intoField: "onboarding.about.nameField")
        first.tapButton("onboarding.about.continueButton")
        first.tapButton("onboarding.workplace.continueButton")
        first.tapButton("onboarding.profession.choice.hair")
        first.tapButton("onboarding.profession.continueButton")
        XCTAssertTrue(first.buttons["onboarding.services.choice.hair.cut"].waitToExist(timeout: 5))
        first.terminate()

        let second = XCUIApplication.launchedForUITests(
            locale: "en", arguments: ["-uiKeepState", "-uiBiometrics", "cancelFirst"]
        )
        if second.buttons["locked.unlockButton"].waitToExist(timeout: 3) {
            second.tapButton("locked.unlockButton")
        }
        XCTAssertTrue(second.staticTexts["onboarding.services.title"].waitToExist(timeout: 5))
        second.tapButton("onboarding.backButton")
        second.tapButton("onboarding.backButton")
        second.tapButton("onboarding.backButton")
        let name = second.textFields["onboarding.about.nameField"]
        XCTAssertTrue(name.waitToExist(timeout: 5))
        XCTAssertEqual(name.value as? String, "Maria")
    }

    func testRelaunchAfterSetupLandsOnTheLockScreenThenTheApp() {
        let first = XCUIApplication.launchedForUITests()
        first.createAccount()
        first.completeSetup()
        first.tapButton("onboarding.ready.continueButton")
        XCTAssertTrue(first.staticTexts["home.greeting"].waitToExist(timeout: 5))
        first.terminate()

        // The first Face ID prompt is dismissed, so the Locked screen stays; the button then unlocks.
        let second = XCUIApplication.launchedForUITests(arguments: ["-uiKeepState", "-uiBiometrics", "cancelFirst"])
        XCTAssertTrue(second.staticTexts["locked.title"].waitToExist(timeout: 5))
        XCTAssertFalse(second.staticTexts["home.greeting"].exists)

        second.tapButton("locked.unlockButton")
        XCTAssertTrue(second.staticTexts["home.greeting"].waitToExist(timeout: 5))
    }

    /// ENTRY-05: the server already knows the account (`-uiOnline returning`), so About you says welcome back, where
    /// her records are, and that her address stays hers; a first day (`-uiOnline fake`) says nothing.
    func testAReturningProfessionalIsWelcomedBack() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiOnline", "returning"])
        app.createAccount()
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 5))

        let notice = app.element("onboarding.welcomeBack")
        XCTAssertTrue(notice.waitToExist(timeout: 10), "no welcome back for a known account")
        XCTAssertTrue(app.element("onboarding.welcomeBack.restoreLink").exists, "no way to read how to restore")

        let first = XCUIApplication.launchedForUITests(arguments: ["-uiOnline", "fake"])
        first.createAccount()
        XCTAssertTrue(first.staticTexts["onboarding.about.title"].waitToExist(timeout: 5))
        XCTAssertFalse(
            first.element("onboarding.welcomeBack").waitToExist(timeout: 3), "a first day is welcomed back"
        )
    }

    /// D115, her place: the address from the search goes to Booking page with her mode; Ready lists it and the link.
    func testMyPlacePathKeepsTheAddressInBookingPage() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccount()
        app.type("Maria Silva", intoField: "onboarding.about.nameField")
        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.workplace.mode.studio")
        app.pickFirstAddress()
        XCTAssertFalse(app.textFields["onboarding.workplace.areaField"].exists, "no area for her place alone")
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        app.tapButton("onboarding.services.continueButton")

        let place = app.element("onboarding.ready.placeRow")
        XCTAssertTrue(place.waitToExist(timeout: 5))
        XCTAssertTrue(place.label.contains("Rua Augusta"), place.label)
        XCTAssertTrue(app.element("onboarding.ready.linkRow").label.contains("maria-silva"))
        app.tapButton("onboarding.ready.continueButton")

        app.openSettingsRow("more.bookingPageRow")
        let row = app.buttons["bookingSettings.requirements.placeRow"]
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(row.label.contains("Rua Augusta"), row.label)
    }

    /// D215: the place step sets the business time zone from her country's zones, and Language and region shows it.
    func testPlaceStepSetsTheBusinessTimeZone() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccount()
        app.type("Maria Silva", intoField: "onboarding.about.nameField")
        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.workplace.countryRow")
        let usa = app.buttons["onboarding.workplace.country.US"]
        XCTAssertTrue(app.scrollUntilExists(usa), "no United States")
        usa.tap()
        let zoneRow = app.buttons["onboarding.workplace.timeZoneMenu"]
        XCTAssertTrue(zoneRow.waitToExist(timeout: 5), "no time zone row")
        zoneRow.tap()
        let chicago = app.buttons["onboarding.workplace.timeZone.America/Chicago"]
        XCTAssertTrue(app.scrollUntilExists(chicago), "no Chicago")
        XCTAssertFalse(app.buttons["onboarding.workplace.timeZone.Europe/Rome"].exists, "another country's zone")
        chicago.tap()
        XCTAssertTrue(zoneRow.waitToExist(timeout: 5))
        XCTAssertTrue(zoneRow.label.contains("Central"), zoneRow.label)
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        app.tapButton("onboarding.services.continueButton")
        app.tapButton("onboarding.ready.continueButton")

        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.tab(4).tap()
        let languageRegion = app.buttons["more.languageRegionRow"]
        XCTAssertTrue(app.scrollUntilExists(languageRegion), "no Language and region row")
        app.bringIntoView(languageRegion)
        app.tapButton("more.languageRegionRow")
        let stored = app.buttons["languageRegion.timeZoneMenu"]
        XCTAssertTrue(app.scrollUntilExists(stored), "no time zone in Language and region")
        XCTAssertTrue(stored.label.contains("Central"), stored.label)
    }

    /// D115, home visits: the area she covers reaches Ready and Booking page, with no address asked.
    func testHomeVisitsPathKeepsTheArea() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccount()
        app.type("Maria Silva", intoField: "onboarding.about.nameField")
        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.workplace.mode.clientHomes")
        XCTAssertFalse(app.buttons["onboarding.workplace.addressSearchButton"].exists, "no address for home visits")
        app.type("Zona Sul", intoField: "onboarding.workplace.areaField")
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        app.tapButton("onboarding.services.continueButton")

        let place = app.element("onboarding.ready.placeRow")
        XCTAssertTrue(place.waitToExist(timeout: 5))
        XCTAssertTrue(place.label.contains("Zona Sul"), place.label)
        app.tapButton("onboarding.ready.continueButton")

        app.openSettingsRow("more.bookingPageRow")
        app.tapButton("bookingSettings.requirements.placeRow")
        let area = app.textFields["workplace.areaField"]
        XCTAssertTrue(area.waitToExist(timeout: 5))
        XCTAssertEqual(area.value as? String, "Zona Sul")
        XCTAssertFalse(app.buttons["workplace.addressSearchButton"].exists, "home visits show no address")
    }
}

extension OnboardingUITests {
    /// MR-O4: with a name and her sign-in number, About you shows the button her clients will see instead of the
    /// static note; the note stays while there is no name.
    func testAboutYouShowsTheWhatsAppButtonClientsSee() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccount()
        XCTAssertTrue(app.staticTexts["onboarding.about.title"].waitToExist(timeout: 5))
        XCTAssertFalse(app.element("onboarding.about.whatsAppLive").exists, "no name yet: the static note")

        app.type("Maria Silva", intoField: "onboarding.about.nameField")
        let live = app.element("onboarding.about.whatsAppLive")
        XCTAssertTrue(live.waitToExist(timeout: 5))
        XCTAssertTrue(live.label.contains("Maria") && live.label.contains("2671"), live.label)
    }
}
