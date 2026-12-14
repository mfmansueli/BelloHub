//
//  ServicesShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Review shots of the approved services canvas (`servicos-editor-2026-12`, D256-D262), each named after its board
/// (L3, V1, E3, B3, H2, O3, ...) so a person compares them picture by picture, per language and theme. Runs only when
/// `SHOTS_DIR` is set (it skips otherwise, so no plan pays for it); `SHOTS_LOCALES=pt-BR,en` picks the languages
/// (pt-BR first: the canvas is drawn in it).
@MainActor
final class ServicesShotsUITests: XCTestCase {
    private var folder: URL!
    private var locales: [String] = []
    /// The price modes' menu words, which the system menu shows without the SwiftUI identifiers.
    private static let modeWords: [String: [String: String]] = [
        "pt-BR": ["onRequest": "Sob consulta", "hide": "Não mostrar", "startingFrom": "A partir de"],
        "en": ["onRequest": "On request", "hide": "Don't show", "startingFrom": "From"]
    ]

    override func setUp() async throws {
        continueAfterFailure = true
        let environment = ProcessInfo.processInfo.environment
        guard let path = environment["SHOTS_DIR"], !path.isEmpty else { throw XCTSkip("SHOTS_DIR is not set") }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        locales = environment["SHOTS_LOCALES"]?.split(separator: ",").map(String.init) ?? ["pt-BR"]
    }

    // One test per tour, so each stays inside the plan's time allowance.
    func testPricesShots() { everyLook(pricesTour) }
    func testListShots() { everyLook(listTour) }
    func testBookingShots() { everyLook(bookingTour) }
    func testSetupShots() { everyLook(setupTour) }

    // MARK: - Tours

    /// L3, V1, V2, V4, then a service still waiting: E4 (no value), E3 (typed), E2 (the menu), E5, E6.
    private func pricesTour(locale: String, theme: String, prefix: String) {
        let app = launch(locale: locale, theme: theme, seed: "onboardedNoPrices")
        app.openBusinessScreen(row: "more.servicesRow")
        guard app.element("services.invitation").waitToExist(timeout: 8) else {
            XCTFail("\(prefix): no invitation")
            return app.terminate()
        }
        save(app, "\(prefix)-L3-after-setup")
        app.tapButton("services.invitation.setPricesButton")
        let field = app.textFields["setPrices.priceField.0"]
        if field.waitToExist(timeout: 5) {
            save(app, "\(prefix)-V1-set-prices")
            field.tap()
            field.typeText("60")
            saveScreen(app, "\(prefix)-V2-typing")
            app.tapButton("setPrices.saveButton")
            _ = app.waitUntilGone(app.buttons["setPrices.saveButton"], timeout: 8)
            save(app, "\(prefix)-V4-after-saving")
        }
        let waiting = app.descendants(matching: .button).matching(NSPredicate(
            format: "identifier BEGINSWITH %@", "services.row."
        )).element(boundBy: 1)
        if waiting.waitToExist(timeout: 5) {
            waiting.tap()
            let price = app.textFields["serviceEditor.priceField"]
            if price.waitToExist(timeout: 5) {
                saveScreen(app, "\(prefix)-E4-no-value")
                price.typeText("60")
                saveScreen(app, "\(prefix)-E3-show")
                app.tapButton("serviceEditor.priceModeMenu")
                // The menu grows out of its row: the picture waits for its last choice, or it catches the morph.
                let last = Self.modeWords[locale]?["hide"] ?? "Don't show"
                _ = app.menuItem("serviceEditor.priceModeMenu.hide", englishLabel: last).waitToBeHittable(timeout: 5)
                saveScreen(app, "\(prefix)-E2-menu")
                chooseMode(app, "onRequest", locale: locale)
                save(app, "\(prefix)-E5-on-request")
                chooseMode(app, "hide", locale: locale)
                save(app, "\(prefix)-E6-dont-show")
                app.tapButton("serviceEditor.cancelButton")
            }
        }
        app.terminate()
    }

    /// L1/L2 with two categories and add-ons, L14 the Add menu, L10 a block menu, L12 the end of the list, A1, E1,
    /// E7 with options, P1 the package.
    private func listTour(locale: String, theme: String, prefix: String) {
        let app = launch(locale: locale, theme: theme, seed: "onboarded", extra: ["-uiCatalog"])
        app.openBusinessScreen(row: "more.servicesRow")
        guard app.buttons["services.addButton"].waitToExist(timeout: 8) else { return app.terminate() }
        save(app, "\(prefix)-L1-services")
        app.tapButton("services.addButton")
        saveScreen(app, "\(prefix)-L14-add-menu")
        app.tapButton("services.add.service")
        newServiceShots(app, prefix)
        menuShots(app, prefix)
        app.scrollToTop()
        app.tapButton("services.addButton")
        app.tapButton("services.add.package")
        if app.buttons["packageEditor.saveButton"].waitToExist(timeout: 5) {
            save(app, "\(prefix)-P1-package")
            app.tapButton("packageEditor.cancelButton")
        }
        app.terminate()
    }

    /// E1 (a new service), E7 (options, one without a value), E14 (discard).
    private func newServiceShots(_ app: XCUIApplication, _ prefix: String) {
        if app.textFields["serviceEditor.nameField"].waitToExist(timeout: 5) {
            saveScreen(app, "\(prefix)-E1-new-service")
            app.type("Laser", intoField: "serviceEditor.nameField")
            app.scrollToAndTap("serviceEditor.addToMenu")
            app.tapButton("serviceEditor.addTo.options")
            for (name, price) in [("Underarm", "60"), ("Upper lip", "")] {
                app.scrollToAndTap("serviceEditor.addOptionButton")
                app.type(name, intoField: "serviceOption.nameField")
                if !price.isEmpty { app.type(price, intoField: "serviceOption.priceField") }
                app.tapButton("serviceOption.saveButton")
            }
            save(app, "\(prefix)-E7-options")
            app.tapButton("serviceEditor.cancelButton")
            let discard = app.sheets.buttons.firstMatch
            if discard.waitToExist(timeout: 3) {
                saveScreen(app, "\(prefix)-E14-discard")
                discard.tap()
            }
        }
    }

    /// L10 a block menu, L8 a row's long press, L12 the end of the list and A1 an add-on.
    private func menuShots(_ app: XCUIApplication, _ prefix: String) {
        let blockMenu = app.descendants(matching: .button).matching(NSPredicate(
            format: "identifier BEGINSWITH %@", "services.blockMenu.category."
        )).firstMatch
        if blockMenu.waitToExist(timeout: 5) {
            blockMenu.tap()
            saveScreen(app, "\(prefix)-L10-category-menu")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap()
        }
        let row = app.descendants(matching: .button).matching(NSPredicate(
            format: "identifier BEGINSWITH %@", "services.row."
        )).firstMatch
        if row.waitToExist(timeout: 5) {
            row.press(forDuration: 1.2)
            saveScreen(app, "\(prefix)-L8-long-press")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap()
        }
        let addOn = app.descendants(matching: .button).matching(NSPredicate(
            format: "identifier BEGINSWITH %@", "addOns.row."
        )).firstMatch
        if app.scrollUntilVisible(addOn) {
            app.swipeUp()
            app.swipeUp()
            saveScreen(app, "\(prefix)-L12-end-of-list")
            _ = app.scrollUpUntilVisible(addOn)
            addOn.tap()
            if app.textFields["addOnEditor.nameField"].waitToExist(timeout: 5) {
                saveScreen(app, "\(prefix)-A1-add-on")
                let cancel = app.buttons["addOnEditor.cancelButton"]
                if cancel.exists { cancel.tap() } else { app.swipeDown(velocity: .fast) }
                _ = app.waitUntilGone(app.textFields["addOnEditor.nameField"], timeout: 5)
            }
        }
    }

    /// B2 (not online, prices missing), B3 (after tapping Go online), H2 (Home's card).
    private func bookingTour(locale: String, theme: String, prefix: String) {
        var app = launch(locale: locale, theme: theme, seed: "onboardedNoPrices")
        app.openSettingsRow("more.bookingPageRow")
        let goOnline = app.buttons["bookingSettings.goOnlineButton"]
        if goOnline.waitToExist(timeout: 8) {
            save(app, "\(prefix)-B2-booking-page")
            goOnline.tap()
            _ = app.element("bookingSettings.requirements.missingLine").waitToExist(timeout: 5)
            saveScreen(app, "\(prefix)-B3-after-go-online")
        }
        app.terminate()
        app = launch(locale: locale, theme: theme, seed: "onboardedNoPrices", extra: ["-uiHome"])
        if app.element("home.pageOffline").waitToExist(timeout: 10) { saveScreen(app, "\(prefix)-H2-home") }
        app.terminate()
    }

    /// O1 (the Services step with its calm line) and O3 (the basics sheet).
    private func setupTour(locale: String, theme: String, prefix: String) {
        let app = XCUIApplication.launchedForUITests(locale: locale, arguments: theme == "dark" ? ["-uiDark"] : [])
        app.openServicesStep(professions: ["esthetician"])
        save(app, "\(prefix)-O1-setup-services")
        let pencil = app.descendants(matching: .button).matching(NSPredicate(
            format: "identifier BEGINSWITH %@", "onboarding.services.edit."
        )).firstMatch
        if pencil.waitToExist(timeout: 5) {
            pencil.tap()
            if app.buttons["customService.saveButton"].waitToExist(timeout: 5) {
                save(app, "\(prefix)-O3-setup-service")
            }
        }
        app.terminate()
    }

    // MARK: - Helpers

    private func everyLook(_ tour: (String, String, String) -> Void) {
        for locale in locales {
            for theme in ["light", "dark"] { tour(locale, theme, "\(locale)-\(theme)") }
        }
    }

    private func launch(locale: String, theme: String, seed: String, extra: [String] = []) -> XCUIApplication {
        XCUIApplication.launchedForUITests(
            locale: locale,
            arguments: ["-uiSeed", seed, "-uiOnline", "fake"] + (theme == "dark" ? ["-uiDark"] : []) + extra
        )
    }

    /// Picks a price mode from the card's menu by its words in `locale` (the menu is open or gets opened).
    private func chooseMode(_ app: XCUIApplication, _ mode: String, locale: String) {
        let words = Self.modeWords[locale]?[mode] ?? Self.modeWords["en"]?[mode] ?? mode
        let item = app.menuItem("serviceEditor.priceModeMenu.\(mode)", englishLabel: words)
        if !item.exists { app.tapButton("serviceEditor.priceModeMenu") }
        if item.waitToBeHittable(timeout: 5) { item.tap() }
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        app.savePages(name, in: folder)
    }

    private func saveScreen(_ app: XCUIApplication, _ name: String) {
        _ = app.wait(for: .runningForeground, timeout: 2)
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
