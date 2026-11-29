//
//  AccountUITests.swift
//  BelloHubUITests
//

import XCTest

/// Stage S10, screens 7.1 to 7.4 and 7.6 to 7.10: Language and region changes the previews, the optional backup key is
/// revealed behind Face ID, the Plan screen buys through the test store, and the paywall opens on the 11th
/// registration. One flow per test, in the UISmoke plan.
@MainActor
final class AccountUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testChangingTheRegionChangesThePreviews() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        openMore(app)
        app.tapButton("more.accountRow")
        XCTAssertTrue(app.textFields["account.nameField"].waitToExist(timeout: 5))
        XCTAssertEqual(app.textFields["account.nameField"].value as? String, "Maria Silva")

        app.tapButton("account.languageRegionRow")
        let currency = app.element("languageRegion.sets.currency")
        let privacyLaw = app.element("languageRegion.sets.privacyLaw")
        XCTAssertTrue(currency.waitToExist(timeout: 5))
        let currencyBefore = currency.label
        let privacyBefore = privacyLaw.label
        XCTAssertTrue(privacyBefore.contains("LGPD"), privacyBefore)
        XCTAssertFalse(app.buttons["languageRegion.saveButton"].isEnabled, "nothing changed yet")

        // Germany: the currency, the privacy law and the message previews follow, and the page offers German.
        app.choose("languageRegion.region.DE", from: "languageRegion.regionRow")
        XCTAssertTrue(waitUntil { currency.label != currencyBefore }, "currency row: \(currency.label)")
        XCTAssertTrue(currency.label.contains("€"), currency.label)
        XCTAssertTrue(privacyLaw.label.contains("GDPR"), privacyLaw.label)
        XCTAssertTrue(app.element("languageRegion.message.0").label.contains("Ana"))
        XCTAssertTrue(app.buttons["languageRegion.saveButton"].isEnabled)
        app.tapButton("languageRegion.saveButton")
        XCTAssertTrue(app.element("languageRegion.savedNotice").waitToExist(timeout: 5))

        // The page languages (a pushed list, D108): German is her language now, ticked, and a tap leaves it on;
        // Portuguese left with the region.
        app.tapButton("languageRegion.pageLanguagesRow")
        XCTAssertFalse(app.choiceRow("languageRegion.pageLanguage.pt-BR").isSelected)
        let german = app.choiceRow("languageRegion.pageLanguage.de")
        german.tap()
        XCTAssertTrue(german.isSelected, "her language stays on the page")
    }

    /// ENTRY-04: the delete offer step says how many online visits deleting would cancel (their clients are e-mailed),
    /// and Keep my account leaves everything as it was.
    func testDeletingSaysHowManyOnlineVisitsWillBeCancelled() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiUpcomingBookings", "2"])
        openMore(app)
        app.tapButton("more.accountRow")
        XCTAssertTrue(app.textFields["account.nameField"].waitToExist(timeout: 5))
        app.bringIntoView(app.buttons["account.deleteButton"])
        app.tapButton("account.deleteButton")
        let notice = app.element("deleteAccount.upcomingNotice")
        XCTAssertTrue(notice.waitToExist(timeout: 5), "the count is missing")
        XCTAssertTrue(notice.label.contains("2"), notice.label)
        app.tapButton("deleteAccount.keepButton")
        XCTAssertTrue(app.waitUntilGone(notice), "Keep my account did not close the sheet")
    }

    /// SET-12 and SET-22: the business time zone is shown; with a change not saved, Cancel replaces Back and asks.
    func testLanguageAndRegionShowsTheTimeZoneAndAsksBeforeDroppingChanges() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        openMore(app)
        app.tapButton("more.accountRow")
        app.tapButton("account.languageRegionRow")
        XCTAssertTrue(app.buttons["languageRegion.timeZoneMenu"].waitToExist(timeout: 5)
            || app.element("languageRegion.timeZoneMenu").waitToExist(timeout: 2), "the time zone is shown")
        XCTAssertFalse(app.buttons["languageRegion.cancelButton"].exists, "nothing changed: the system Back")

        app.choose("languageRegion.region.DE", from: "languageRegion.regionRow")
        app.tapButton("languageRegion.cancelButton")
        app.tapButton("languageRegion.discardButton")
        XCTAssertTrue(app.buttons["account.languageRegionRow"].waitToExist(timeout: 5), "back on Account")
        XCTAssertFalse(app.buttons["account.languageRegionRow"].label.contains("Germany"), "nothing was saved")
    }

    /// PRIV-03: "Export or delete one client's data" opens the client picker, then that client's Edit, where Export
    /// data and Delete data are.
    func testPrivacyOpensOneClientsDataActions() {
        // The Home seed has clients to choose from; the plain onboarded seed has none.
        let app = XCUIApplication.launchedOnHome()
        openMore(app)
        app.tapButton("more.privacyRow")
        let row = app.buttons["privacy.perClientRow"]
        XCTAssertTrue(row.waitToExist(timeout: 5))
        app.bringIntoView(row)
        row.tap()
        XCTAssertTrue(app.element("clientPicker.list").waitToExist(timeout: 5), "no client picker")
        let client = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "clientPicker.client."))
            .firstMatch
        XCTAssertTrue(client.waitToExist(timeout: 5), "no client to choose")
        client.tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["clientEdit.exportDataRow"]), "Edit did not open")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["clientEdit.deleteDataRow"]))
    }

    /// D63: the 12 words are an optional item inside Privacy, with no status, no warning and no "I saved it" step.
    func testTheBackupKeyIsOptionalAndRevealsBehindFaceID() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        openMore(app)
        let privacyRow = app.buttons["more.privacyRow"]
        XCTAssertTrue(privacyRow.waitToExist(timeout: 5))
        XCTAssertFalse(privacyRow.label.contains("recovery key"), privacyRow.label)
        privacyRow.tap()
        let keyRow = app.buttons["privacy.recoveryKeyRow"]
        XCTAssertTrue(keyRow.waitToExist(timeout: 5))
        XCTAssertTrue(keyRow.label.contains("optional"), keyRow.label)
        app.bringIntoView(keyRow)
        keyRow.tap()

        // Masked until Face ID (the test biometrics succeed), then twelve words, and nothing to confirm.
        let firstWord = app.element("recoveryKey.word.1")
        XCTAssertTrue(firstWord.waitToExist(timeout: 5))
        XCTAssertTrue(firstWord.label.contains("••••••"), firstWord.label)
        app.tapButton("recoveryKey.revealButton")
        XCTAssertTrue(waitUntil { !firstWord.label.contains("••••••") }, firstWord.label)
        XCTAssertTrue(app.element("recoveryKey.word.12").exists)
        XCTAssertFalse(app.buttons["recoveryKey.confirmButton"].exists)
    }

    /// D44: an Apple account is deleted through the Apple button; the fresh authorization travels with the request
    /// and the app returns to Welcome after the done screen. The phone flow keeps its plain confirmation.
    func testDeletingAnAppleAccountConfirmsWithApple() {
        let app = XCUIApplication.launchedForUITests()
        app.createAccountWithApple()
        app.completeSetup(name: "Helena Duarte")
        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5))
        app.tapButton("onboarding.ready.continueButton")
        openMore(app)
        app.tapButton("more.accountRow")
        XCTAssertTrue(app.textFields["account.nameField"].waitToExist(timeout: 5))
        // Apple gives no phone: no empty "Sign-in phone" fact (the profession fact is there).
        XCTAssertTrue(app.element("account.professionRow").waitToExist(timeout: 5))
        XCTAssertFalse(app.element("account.phoneRow").exists, "an Apple account has no sign-in phone to show")
        app.bringIntoView(app.buttons["account.deleteButton"])
        app.tapButton("account.deleteButton")
        XCTAssertTrue(app.buttons["deleteAccount.continueButton"].waitToExist(timeout: 5))
        XCTAssertFalse(app.element("deleteAccount.upcomingNotice").exists, "no online visits, no count")
        app.tapButton("deleteAccount.continueButton")

        XCTAssertTrue(app.element("deleteAccount.appleMessage").waitToExist(timeout: 5))
        XCTAssertFalse(app.buttons["deleteAccount.confirmButton"].exists, "an Apple account confirms with Apple")
        app.tapButton("deleteAccount.appleButton")
        XCTAssertTrue(app.element("deleteAccount.doneTitle").waitToExist(timeout: 10))
        app.tapButton("deleteAccount.doneButton")
        XCTAssertTrue(app.buttons["welcome.phoneButton"].waitToExist(timeout: 8))
    }

    /// ENTRY-03: with a plan, the delete sheet says Apple keeps billing and offers Manage subscription; without one,
    /// it says nothing about it.
    func testDeletingWithAPlanPointsToTheSubscription() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiPlan", "active"])
        openMore(app)
        app.tapButton("more.accountRow")
        app.bringIntoView(app.buttons["account.deleteButton"])
        app.tapButton("account.deleteButton")
        XCTAssertTrue(app.element("deleteAccount.subscriptionNotice").waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["deleteAccount.manageSubscriptionButton"].exists)
        app.tapButton("deleteAccount.keepButton")

        app.terminate()
        let free = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiPlan", "none"])
        openMore(free)
        free.tapButton("more.accountRow")
        free.bringIntoView(free.buttons["account.deleteButton"])
        free.tapButton("account.deleteButton")
        XCTAssertTrue(free.buttons["deleteAccount.continueButton"].waitToExist(timeout: 5))
        XCTAssertFalse(free.element("deleteAccount.subscriptionNotice").exists)
    }

    /// SET-20: with no mail app (the Simulator has none), Write to support says so and offers to copy the address.
    func testWriteToSupportWithoutMailOffersTheAddress() throws {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openMoreRow("more.helpRow")
        app.tapButton("help.contactButton")
        let copy = app.buttons["help.noMail.copyButton"].firstMatch
        guard copy.waitToExist(timeout: 5) else {
            throw XCTSkip("A mail app opened: the fallback is only for a phone without one")
        }
        copy.tap()
        XCTAssertTrue(app.waitUntilGone(copy))
        XCTAssertTrue(app.buttons["help.contactButton"].exists)
    }

    /// AX-S: Accessibility feedback sits with the other ways to reach a person and opens a pre-filled e-mail; with no
    /// mail app (the Simulator) it offers the address, like Write to support.
    func testAccessibilityFeedbackOpensAMail() throws {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openMoreRow("more.helpRow")
        let row = app.buttons["help.accessibilityButton"]
        XCTAssertTrue(app.scrollUntilExists(row))
        XCTAssertTrue(row.isHittable)
        row.tap()
        let copy = app.buttons["help.noMail.copyButton"].firstMatch
        guard copy.waitToExist(timeout: 5) else {
            throw XCTSkip("A mail app opened: the fallback is only for a phone without one")
        }
        copy.tap()
        XCTAssertTrue(app.waitUntilGone(copy))
        XCTAssertTrue(row.exists)
    }

    /// LP-04: Send problem reports shows only when the iPhone kept a report, and opens the share sheet (she chooses
    /// where it goes; the app sends nothing itself).
    func testProblemReportsShowOnlyWhenThereAreSome() {
        let none = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        none.openMoreRow("more.helpRow")
        XCTAssertTrue(none.scrollUntilExists(none.buttons["help.feedbackButton"]))
        XCTAssertFalse(none.element("help.diagnosticsButton").exists, "no row without a report")
        none.terminate()

        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDiagnostics"])
        app.openMoreRow("more.helpRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["help.diagnosticsButton"]))
        app.tapButton("help.diagnosticsButton")
        XCTAssertTrue(app.otherElements["ActivityListView"].waitToExist(timeout: 10), "the share sheet opens")
    }

    /// SET-20: an answer that names a screen opens it; the client one goes to the Clients tab.
    func testHelpAnswersOpenTheirScreens() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openMoreRow("more.helpRow")
        app.tapButton("help.topic.freeRegistrations")
        app.tapButton("help.link.freeRegistrations")
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 10))
        app.navigationBars.buttons.firstMatch.tap()
        app.tapButton("help.topic.deleteClient")
        app.tapButton("help.link.deleteClient")
        // The system tab bar does not carry identifiers to XCUITest, so the Clients tab is found by position.
        XCTAssertTrue(waitUntil { app.tab(1).isSelected })
    }

    func testPlanScreenAndPaywall() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiRegisteredClients", "10", "-uiPlan", "none"]
        )

        // The 11th registration opens the paywall: the Plan screen as a sheet, with the two offers. A new client needs
        // her number and e-mail, each confirmed, before the save reaches the registration gate.
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Carla Dias", intoField: "newClient.nameField")
        app.type("11981230011", intoField: "newClient.phoneField")
        app.type("11981230011", intoField: "newClient.confirmPhoneField")
        app.type("carla@example.com", intoField: "newClient.emailField")
        app.type("carla@example.com", intoField: "newClient.confirmEmailField")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.staticTexts["paywall.title"].waitToExist(timeout: 5))
        XCTAssertTrue(app.element("paywall.reassurance").exists)
        XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["plan.choice.monthly"].exists)
        XCTAssertTrue(app.buttons["plan.choice.yearly"].label.contains("17"), "the yearly saving is shown")
        // App Review 3.1.2: restore, the renewal sentence and the two legal texts are on the paywall itself.
        let terms = app.buttons["plan.legal.termsButton"]
        app.bringIntoView(terms)
        XCTAssertTrue(app.buttons["plan.restoreButton"].exists)
        XCTAssertTrue(app.element("plan.legal.renewal").exists)
        XCTAssertTrue(app.buttons["plan.legal.privacyButton"].exists)
        terms.tap()
        XCTAssertTrue(app.element("legalNotice.body").waitToExist(timeout: 5), "the Terms open")
        app.tapButton("legalNotice.closeButton")
        XCTAssertTrue(waitUntil { !app.element("legalNotice.body").exists })
        // SET-07: buying here closes the paywall by itself, so the save she was making goes on.
        app.bringIntoView(app.buttons["plan.buyButton"])
        app.tapButton("plan.buyButton")
        XCTAssertTrue(waitUntil(timeout: 10) { !app.staticTexts["paywall.title"].exists }, "the paywall closes")

        // From More, the Plan screen buys through the test store and the status changes. A fresh launch (no plan, 4
        // free registrations used): after a sheet on the Clients tab the tab bar does not take the next tap reliably.
        app.terminate()
        let again = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiRegisteredClients", "4"]
        )
        openMore(again)
        checkPlanScreen(again)
    }

    /// Test builds only: Plan's reset puts the free registrations back to 0 of 10, so the owner can test the limit
    /// again on her own iPhone (the count lives on the iPhone, D59; reinstalling does not reset it).
    func testATestBuildResetPutsTheFreeRegistrationsBack() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiRegisteredClients", "10", "-uiShowsTestReset"]
        )
        openMore(app)
        let planRow = app.buttons["more.planRow"]
        XCTAssertTrue(planRow.waitToExist(timeout: 5))
        XCTAssertTrue(waitUntil { planRow.label.contains("10 of 10 free registrations used") }, planRow.label)
        planRow.tap()
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5))
        app.bringIntoView(app.buttons["plan.testReset.button"])
        app.tapButton("plan.testReset.button")
        app.tapButton("plan.testReset.confirmButton")
        XCTAssertTrue(
            waitUntil { Self.saysNoneUsed(app.element("plan.status").label) }, app.element("plan.status").label
        )
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitUntil { Self.saysNoneUsed(planRow.label) }, planRow.label)
    }

    /// "0 of 10 free registrations used", and not the "10 of 10" it contains.
    private static func saysNoneUsed(_ label: String) -> Bool {
        label.range(of: "(^|[^0-9])0 of 10 free registrations used", options: .regularExpression) != nil
    }

    private func checkPlanScreen(_ app: XCUIApplication) {
        let planRow = app.buttons["more.planRow"]
        XCTAssertTrue(planRow.waitToExist(timeout: 5))
        // SET-07: without a plan the row and the Plan screen say how many free registrations are used.
        XCTAssertTrue(waitUntil { planRow.label.contains("4 of 10 free registrations used") }, planRow.label)
        planRow.tap()
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5))
        XCTAssertTrue(app.element("plan.status").label.contains("4 of 10 free registrations used"))
        XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5))
        app.bringIntoView(app.buttons["plan.buyButton"])
        app.tapButton("plan.buyButton")
        XCTAssertTrue(app.element("plan.notice").waitToExist(timeout: 5))
        XCTAssertTrue(waitUntil { app.element("plan.status").label.contains("Bello Hub Pro") })
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitUntil { planRow.label.contains("Bello Hub Pro") }, planRow.label)
    }

    // MARK: - Helpers

    private func openMore(_ app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8))
        app.tab(4).tap()
        XCTAssertTrue(app.buttons["more.accountRow"].waitToExist(timeout: 5))
    }

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }
}
