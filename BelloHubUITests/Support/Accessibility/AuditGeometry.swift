//
//  AuditGeometry.swift
//  BelloHubUITests
//

import XCTest

/// Where things are on the screen being audited, measured once before the audit runs: the rules ignore what the
/// system draws (bars, keyboard, date pickers) and what is not fully on screen (the next swipe audits it in place).
struct AuditGeometry: Equatable {
    var window: CGRect = .zero
    /// The top of the tab bar, or the bottom of the window when there is none.
    var visibleBottom: CGFloat = 0
    var navigationBar: CGRect = .zero
    var keyboard: CGRect = .zero
    /// The logo (`BrandLockup`, one image read as "Bello Hub"): a logo keeps its size.
    var logo: CGRect = .zero
    var datePickers: [CGRect] = []
    /// Native lists (`List`, a collection view): they drop the rows that leave the screen.
    var lists: [CGRect] = []
    /// The one-row choices drawn as a grid of segments (`SegmentGrid`, container `<id>.grid.<columns>x<rows>`).
    var segmentGrids: [CGRect] = []
    /// The top of a Continue bar pinned over a setup step (`.continueButton`), when one is up.
    var pinnedBarTop: CGFloat?

    /// Inside the window and above the tab bar.
    func isFullyVisible(_ frame: CGRect) -> Bool {
        !frame.isEmpty && frame.minY >= window.minY && frame.maxY <= visibleBottom
            && frame.minX >= window.minX - 1 && frame.maxX <= window.maxX + 1
    }

    func isInNavigationBar(_ frame: CGRect) -> Bool {
        !navigationBar.isEmpty && navigationBar.contains(CGPoint(x: frame.midX, y: frame.midY))
    }

    func isUnderKeyboard(_ frame: CGRect) -> Bool {
        !keyboard.isEmpty && keyboard.intersects(frame)
    }

    /// A cell of the keyboard's prediction bar while it is empty: iOS 26 draws the bar outside the keyboard element,
    /// as three unnamed buttons of a third of the width each, 44 pt tall, right on top of the keys (F2-14: the tag and
    /// field sheets open with the name field focused, before she types). The system's, never the app's.
    func isPredictionBarCell(_ element: AuditedElement) -> Bool {
        guard !keyboard.isEmpty, !window.isEmpty, element.type == .button, element.identifier.isEmpty,
              element.label.isEmpty else { return false }
        let frame = element.frame
        // Three equal cells in most languages; the Hindi keyboard draws a transliteration bar of narrower cells
        // (99, 99, 99 and 48 pt on a 390 pt screen), so a cell is up to a third of the width, not exactly one.
        let third = window.width / 3
        return (40...(third + 8)).contains(frame.width) && (36...52).contains(frame.height)
            && frame.minY >= keyboard.minY - 64 && frame.maxY <= keyboard.minY + 64
    }

    func isInsideDatePicker(_ frame: CGRect) -> Bool {
        datePickers.contains { $0.contains(CGPoint(x: frame.midX, y: frame.midY)) }
    }

    func isInsideList(_ frame: CGRect) -> Bool {
        lists.contains { $0.contains(CGPoint(x: frame.midX, y: frame.midY)) }
    }

    func isInsideSegmentGrid(_ frame: CGRect) -> Bool {
        segmentGrids.contains { $0.contains(CGPoint(x: frame.midX, y: frame.midY)) }
    }
}

extension AuditGeometry {
    /// Measures the screen of `app` as it is now.
    @MainActor
    init(app: XCUIApplication) {
        let window = app.windows.firstMatch.frame
        let tabBar = app.tabBars.firstMatch
        let navigationBar = app.navigationBars.firstMatch
        let keyboard = app.keyboards.firstMatch
        let logo = app.images["Bello Hub"].firstMatch
        let pinned = app.buttons.matching(NSPredicate(format: "identifier ENDSWITH '.continueButton'")).firstMatch
        let gridID = NSPredicate(format: "identifier MATCHES '.*\\\\.grid\\\\.[0-9]+x[0-9]+'")
        // Any element type: the AX5 run did not find the record's grid among the "other" elements.
        let grids = app.descendants(matching: .any).matching(gridID)
        // One snapshot per bar instead of `exists` then `frame`: a bar that leaves between the two (the treatment
        // flow's form giving way to "Visit saved", German at AX5, 2026-12-06) made `frame` fail the whole audit.
        func frame(_ element: XCUIElement) -> CGRect? { (try? element.snapshot())?.frame }
        self.init(
            window: window,
            visibleBottom: frame(tabBar)?.minY ?? window.maxY,
            navigationBar: frame(navigationBar) ?? .zero,
            keyboard: frame(keyboard) ?? .zero,
            logo: frame(logo)?.insetBy(dx: -2, dy: -2) ?? .zero,
            datePickers: app.datePickers.allElementsBoundByIndex.map(\.frame),
            lists: (app.collectionViews.allElementsBoundByIndex + app.tables.allElementsBoundByIndex).map(\.frame),
            segmentGrids: grids.allElementsBoundByIndex.map(\.frame),
            pinnedBarTop: frame(pinned)?.minY
        )
    }
}
