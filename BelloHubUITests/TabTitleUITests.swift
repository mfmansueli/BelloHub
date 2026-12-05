//
//  TabTitleUITests.swift
//  BelloHubUITests
//

import XCTest

/// The large titles of the tabs (D153): Clients, Calendar, Alerts and More, whole, on the row of the bar's buttons, in
/// every localization. Run it on the smallest supported iPhone too (DESIGN.md "Navigation titles and long text").
@MainActor
final class TabTitleUITests: XCTestCase {
    private static let locales = [
        "pt-BR", "pt-PT", "es-MX", "es-419", "es", "en", "en-GB", "it", "fr", "de", "tr", "id", "hi", "ar"
    ]

    func testTheTabTitlesAreLargeAndWholeInEveryLanguage() {
        for locale in Self.locales {
            let app = XCUIApplication.launchedOnHome(locale: locale)
            for tab in 1...4 {
                app.tab(tab).tap()
                let title = app.navigationBars.staticTexts.firstMatch
                XCTAssertTrue(title.waitToExist(timeout: 10), "no title on tab \(tab) in \(locale)")
                let font = UIFont.systemFont(ofSize: 34, weight: .bold)
                let whole = (title.label as NSString).size(withAttributes: [.font: font])
                let place = "\(title.label) (tab \(tab), \(locale))"
                XCTAssertGreaterThan(title.frame.height, 34, "not large: \(place)")
                XCTAssertGreaterThan(title.frame.width, whole.width * 0.97, "cut: \(place)")
                XCTAssertLessThan(title.frame.midY, app.frame.height / 5, "not on the bar's row: \(place)")
            }
            app.terminate()
        }
    }
}
