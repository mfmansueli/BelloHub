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

    func isInsideDatePicker(_ frame: CGRect) -> Bool {
        datePickers.contains { $0.contains(CGPoint(x: frame.midX, y: frame.midY)) }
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
        self.init(
            window: window,
            visibleBottom: tabBar.exists ? tabBar.frame.minY : window.maxY,
            navigationBar: navigationBar.exists ? navigationBar.frame : .zero,
            keyboard: keyboard.exists ? keyboard.frame : .zero,
            logo: logo.exists ? logo.frame.insetBy(dx: -2, dy: -2) : .zero,
            datePickers: app.datePickers.allElementsBoundByIndex.map(\.frame),
            pinnedBarTop: pinned.exists ? pinned.frame.minY : nil
        )
    }
}
