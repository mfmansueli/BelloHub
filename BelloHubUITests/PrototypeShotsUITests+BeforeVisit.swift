//
//  PrototypeShotsUITests+BeforeVisit.swift
//  BelloHubUITests
//

import XCTest

/// IN, AG and AD: what matters before a visit, on Home, in the calendar and in the appointment.
extension PrototypeShotsUITests {
    func walkBeforeVisit() {
        // C2: the notes for the visits (CV-AN1 the client's own, CV-NT12 on Home), `BeforeVisitUITestSeeding`.
        walkDay("plain", ["-uiBeforeYouStart"]) { screen in
            screen.shot("IN-31", "home.next.summary", timeout: 20)
            screen.tap("home.next.open")
            screen.shot("AD-60", "appointment.beforeVisit.important")
            screen.back()
            screen.tap("home.visit.\(XCUIApplication.BoardSeed.renataVisit)")
            screen.shot("AD-62", "appointment.beforeYouStart")
            screen.back()
            screen.tap("home.visit.\(XCUIApplication.BoardSeed.juliaVisit)")
            screen.shot("AD-63", "appointment.beforeVisit.last")
        }
        walkDay("reminder") { screen in
            guard screen.tab(2) else { return }
            let visit = screen.app.descendants(matching: .any)
                .matching(NSPredicate(format: "label CONTAINS 'Marina Costa'")).firstMatch
            guard visit.waitToExist(timeout: 10) || screen.app.scrollUntilExists(visit) else {
                return screen.miss("AG-24: no visit of Marina")
            }
            screen.app.bringIntoView(visit)
            screen.strayed()
            screen.shot("AG-24", visit, named: "Marina's visit")
        }
    }

    func walkBeforeVisitStates() {
        walkDay("many") { screen in
            screen.tap("home.next.open", timeout: 20)
            screen.shot("AD-61", "appointment.beforeVisit.important")
        }
        walkDay("plain", ["-uiDark"]) { screen in
            screen.tap("home.next.open", timeout: 20)
            screen.shot("AD-64", "appointment.beforeVisit.important")
        }
        walkDay("draft") { screen in
            screen.waits("home.greeting", timeout: 20)
            let draft = screen.app.element(withPrefix: "home.records.")
            guard screen.app.scrollUntilExists(draft) else { return screen.miss("IN-32: no draft") }
            screen.app.bringIntoView(draft)
            screen.strayed()
            screen.shot("IN-32", draft, named: "the draft")
        }
    }
}
