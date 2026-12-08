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
        // No "Saved." box (D125): the save shows as Save greying out once nothing is left to save.
        XCTAssertTrue(waitUntil { !app.buttons["languageRegion.saveButton"].isEnabled }, "not saved")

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

        // L3: the confirmation says her other devices lose everything too (no count from the server here).
        app.bringIntoView(app.buttons["deleteAccount.continueButton"])
        app.tapButton("deleteAccount.continueButton")
        let otherDevices = app.element("deleteAccount.otherDevices")
        XCTAssertTrue(otherDevices.waitToExist(timeout: 5), "the other devices are not mentioned")
        XCTAssertFalse(app.element("deleteAccount.deviceCount").exists, "no count without the server's")
        app.tapButton("deleteAccount.keepButton")
        XCTAssertTrue(app.waitUntilGone(otherDevices), "Keep my account did not close the sheet")
    }

    /// L3: with the server's count, the confirmation says on how many devices the account is erased.
    func testDeletingSaysOnHowManyDevicesTheAccountIsErased() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiSignedInDevices", "2"])
        openMore(app)
        app.tapButton("more.accountRow")
        XCTAssertTrue(app.textFields["account.nameField"].waitToExist(timeout: 5))
        app.bringIntoView(app.buttons["account.deleteButton"])
        app.tapButton("account.deleteButton")
        app.bringIntoView(app.buttons["deleteAccount.continueButton"])
        app.tapButton("deleteAccount.continueButton")
        let count = app.element("deleteAccount.deviceCount")
        XCTAssertTrue(count.waitToExist(timeout: 5), "the device count is missing")
        XCTAssertTrue(count.label.contains("2"), count.label)
        XCTAssertFalse(app.element("deleteAccount.otherDevices").exists, "one sentence, not both")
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

    /// D203: no 12-word backup key anywhere; her key travels with iCloud Keychain, and Privacy says where her data is.
    func testPrivacyOffersNoBackupWords() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        openMore(app)
        app.tapButton("more.privacyRow")
        XCTAssertTrue(app.element("privacy.icloudRow").waitToExist(timeout: 5), "Privacy did not open")
        XCTAssertFalse(app.buttons["privacy.recoveryKeyRow"].exists, "the backup key row is gone")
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
        // One action line says who bills her and ends in Manage subscription (D125); what to do about it stays visible
        // under it (App Store 5.1.1(v)). Each sentence once (EN-34 said who bills her twice).
        let manage = app.buttons["deleteAccount.manageSubscriptionButton"]
        XCTAssertTrue(manage.waitToExist(timeout: 5))
        let notice = app.element("deleteAccount.subscriptionNotice")
        XCTAssertTrue(notice.exists, "what to do about the plan is not on screen")
        XCTAssertTrue(manage.label.contains("billed by Apple"), manage.label)
        XCTAssertFalse(notice.label.contains("billed by Apple"), "said twice: \(notice.label)")
        app.tapButton("deleteAccount.keepButton")

        app.terminate()
        let free = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiPlan", "none"])
        openMore(free)
        free.tapButton("more.accountRow")
        free.bringIntoView(free.buttons["account.deleteButton"])
        free.tapButton("account.deleteButton")
        XCTAssertTrue(free.buttons["deleteAccount.continueButton"].waitToExist(timeout: 5))
        XCTAssertFalse(free.buttons["deleteAccount.manageSubscriptionButton"].exists)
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
        XCTAssertTrue(app.staticTexts["plan.headline"].waitToExist(timeout: 5))
        // One line under "Bello Hub PRO" says why it opened (D178).
        XCTAssertTrue(app.element("plan.status").label.contains("Your 10 free registrations are used up"))
        XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["plan.choice.monthly"].exists)
        let yearly = app.buttons["plan.choice.yearly"].label
        // The saving in money (12 x €14.99 - €149.99), in whichever format the launch locale writes it.
        XCTAssertTrue(yearly.contains("29.89") || yearly.contains("29,89"), "no yearly saving in: \(yearly)")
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
        app.tapButton("plan.welcome.continueButton")
        XCTAssertTrue(waitUntil(timeout: 10) { !app.staticTexts["plan.headline"].exists }, "the paywall closes")

        // From More, the Plan screen buys through the test store and the status changes. A fresh launch (no plan, 4
        // free registrations used): after a sheet on the Clients tab the tab bar does not take the next tap reliably.
        app.terminate()
        let again = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiRegisteredClients", "4"]
        )
        openMore(again)
        checkPlanScreen(again)
    }

    private func checkPlanScreen(_ app: XCUIApplication) {
        let planRow = app.buttons["more.planRow"]
        XCTAssertTrue(planRow.waitToExist(timeout: 5))
        // SET-07: without a plan the row says how many free registrations are used, the Plan hero how many are left.
        XCTAssertTrue(waitUntil { planRow.label.contains("4 of 10 free registrations used") }, planRow.label)
        planRow.tap()
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5))
        XCTAssertTrue(app.element("plan.status").label.contains("6 of 10 free registrations left"))
        XCTAssertTrue(app.buttons["plan.choice.yearly"].waitToExist(timeout: 5))
        app.bringIntoView(app.buttons["plan.buyButton"])
        app.tapButton("plan.buyButton")
        // The welcome shows once, then her member card.
        XCTAssertTrue(app.staticTexts["plan.welcome.title"].waitToExist(timeout: 5), "no welcome")
        app.tapButton("plan.welcome.continueButton")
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
