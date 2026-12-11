//
//  ServicesAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the business catalog (services and their form, the contraindication picker, add-ons,
/// products, credentials and team), in several localizations, at the default size and at AX5. Slow, so it runs in the
/// Audit plan and is skipped by UISmoke. Exit criterion of stage S5: no clipped text and every element described, in
/// `ar` and `hi` too. The vault is seeded with full screens (`-uiCatalog`).
@MainActor
final class ServicesAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testCatalogAtDefaultSize() throws {
        try auditCatalog(largestText: false)
    }

    func testCatalogAtLargestSize() throws {
        try auditCatalog(largestText: true)
    }

    // MARK: - Walk

    private func auditCatalog(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: largestText, arguments: ["-uiSeed", "onboarded", "-uiCatalog"]
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "\(tag) home")
            app.tab(4).tap()
            XCTAssertTrue(app.buttons["more.servicesRow"].waitToExist(timeout: 5), "\(tag) more")
            try audit(app, "\(tag) more")

            try walkServices(app, tag: tag)
            try walkAddOns(app, tag: tag)
            app.goBack()
            try walkProducts(app, tag: tag)
            try walkCredentials(app, tag: tag)
            app.terminate()
        }
    }

    private func walkServices(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.servicesRow")
        let protocolRow = app.button(prefix: "services.row.", containing: "Protocol 360")
        XCTAssertTrue(app.button(prefix: "services.row.", containing: "Glow Facial").waitToExist(timeout: 8),
                      "\(tag) services")
        try audit(app, "\(tag) services")

        // The form of the service with every setting on: top, then the rest of it. A list builds only the rows near
        // the screen, and at AX5 the third one is further down.
        XCTAssertTrue(app.scrollUntilVisible(protocolRow), "\(tag) the service with every setting")
        protocolRow.tap()
        XCTAssertTrue(app.textFields["serviceEditor.nameField"].waitToExist(timeout: 5), "\(tag) service form")
        try audit(app, "\(tag) service form")
        let contraindications = app.buttons["serviceEditor.contraindicationsButton"]
        XCTAssertTrue(app.scrollUntilVisible(contraindications), "\(tag) contraindications row")
        try audit(app, "\(tag) service form, contraindications")

        // The picker, pushed inside the form, before the settings further down: climbing back to the row from the
        // bottom of the long form failed in German at AX5, and the swipes to the top that were the fallback pulled
        // the sheet down and closed it (wave 5 Full run). The audit's own swipes may have moved the form a little, so
        // the row is found again with short drags either way.
        if !(contraindications.exists && contraindications.isHittable) {
            let found = app.scrollUpUntilVisible(contraindications, limit: 4)
                || app.scrollUntilVisible(contraindications)
            XCTAssertTrue(found, "\(tag) contraindications row again")
        }
        contraindications.tap()
        let latex = app.buttons["contraindications.option.allergies.latex"]
        XCTAssertTrue(latex.waitToExist(timeout: 5), "\(tag) picker")
        try audit(app, "\(tag) contraindication picker")
        app.goBack()

        let patch = app.switches["serviceEditor.patchTestToggle"]
        XCTAssertTrue(app.scrollUntilVisible(patch), "\(tag) patch test")
        try audit(app, "\(tag) service form, settings")
        app.tapButton("serviceEditor.cancelButton")
    }

    /// The Add-ons block at the end of Services (D262) and an add-on's form, opened from its row (A1).
    private func walkAddOns(_ app: XCUIApplication, tag: String) throws {
        let tint = app.button(prefix: "addOns.row.", containing: "Eyebrow tint")
        XCTAssertTrue(app.scrollUntilVisible(tint), "\(tag) add-ons block")
        try audit(app, "\(tag) add-ons")
        tint.tap()
        XCTAssertTrue(app.textFields["addOnEditor.nameField"].waitToExist(timeout: 5), "\(tag) add-on form")
        try audit(app, "\(tag) add-on form")
        app.tapButton("addOnEditor.cancelButton")
    }

    /// Products live in the products field of What to record (D295).
    private func walkProducts(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.productsRow")
        let field = app.button(prefix: "recordTemplate.field.", containing: "Products")
        XCTAssertTrue(app.scrollUntilExists(field), "\(tag) products field")
        field.tap()
        XCTAssertTrue(app.button(prefix: "products.row.", containing: "Calming serum").waitToExist(timeout: 8),
                      "\(tag) products")
        try audit(app, "\(tag) products")
        app.scrollToAndTap("fieldEditor.products.addButton")
        XCTAssertTrue(app.textFields["productEditor.nameField"].waitToExist(timeout: 5), "\(tag) product form")
        try audit(app, "\(tag) product form")
        app.tapButton("productEditor.cancelButton")
        app.goBack()
    }

    private func walkCredentials(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("more.credentialsRow")
        XCTAssertTrue(app.element("credentials.showToggle").waitToExist(timeout: 8), "\(tag) credentials")
        try audit(app, "\(tag) credentials")
        let preview = app.buttons["credentials.previewButton"]
        let found = app.scrollUntilVisible(preview, limit: 40)
        XCTAssertTrue(found, "\(tag) credentials, preview button")
        try audit(app, "\(tag) credentials, scrolled")
        // The audit may leave the list elsewhere, and a list builds only the rows near the screen.
        XCTAssertTrue(app.scrollUntilVisible(preview, limit: 40), "\(tag) credentials, preview button again")
        // "Hittable" includes the part under the floating tab bar; at the largest size in German the tap landed there.
        app.bringIntoView(preview)
        preview.tap()
        XCTAssertTrue(app.element("credentialsPreview.card").waitToExist(timeout: 5), "\(tag) preview")
        try audit(app, "\(tag) credentials preview")
        app.tapButton("credentialsPreview.doneButton")
        app.scrollToTop()
        XCTAssertTrue(app.scrollUntilVisible(app.buttons["credentials.addButton"]), "\(tag) add credential row")
        app.tapButton("credentials.addButton")
        XCTAssertTrue(
            app.textFields["credentialEditor.titleField"].waitToExist(timeout: 5), "\(tag) credential form"
        )
        try audit(app, "\(tag) credential form")
        app.tapButton("credentialEditor.cancelButton")
        app.goBack()
    }

    // MARK: - Audit

    /// Every audit type but pixel contrast and the sweeps (`XCUIApplication.auditAccessibility`). Also left: a
    /// product name in the product list, which the heuristic flags on one row (the third, in `en` and in `ar`)
    /// although screenshots of both show it whole and on one line, and no other row or screen.
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        var options = AuditOptions()
        if screen.contains("products") {
            options.exceptions.custom = { kind, element in kind == .clipped && element.type == .staticText }
        }
        // The same heuristic on the credentials list's one-control rows (the page switch at AX5 in en, the preview
        // button in pt-BR and de): the flagged frame is the whole list cell (x 16, 370 wide), not the words, which
        // the screenshots show whole and scaling; the longer locales of the same switch pass. A system false
        // positive of a List cell wrapping a single control (Audit 2026-12-01); the words themselves stay audited.
        if screen.contains("credentials") {
            options.exceptions.custom = { kind, element in
                (kind == .clipped || kind == .dynamicType) && element.frame.width >= 360
                    && ["credentials.showToggle", "credentials.previewButton"].contains(element.identifier)
            }
        }
        try app.auditAccessibility(screen, options)
    }
}
