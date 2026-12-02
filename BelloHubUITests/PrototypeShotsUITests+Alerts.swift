//
//  PrototypeShotsUITests+Alerts.swift
//  BelloHubUITests
//

import XCTest

/// AL: Alertas, a booking request, a reschedule request, the waitlist and what comes by the mailbox.
extension PrototypeShotsUITests {
    private static let inbox = ["-uiSeed", "onboarded", "-uiInbox", "fixtures"]

    func walkAlertsList() {
        walk(Self.more) { screen in
            screen.tab(3)
            screen.shot("AL-02", "alerts.empty")
        }
        walk(Self.inbox) { screen in
            screen.tab(3)
            screen.shot("AL-01", "alerts.request.req-ana", timeout: 20)
            screen.parts("AL-03", "AL-04")
        }
    }

    func walkBookingRequest() {
        walk(Self.inbox) { screen in
            openRequest(screen, "alerts.request.req-ana.action")
            screen.shot("AL-05", "bookingRequest.reason")
            screen.tap("bookingRequest.acceptButton")
            screen.shot("AL-06", "bookingRequest.outcome")
        }
        walk(Self.inbox) { screen in
            openRequest(screen, "alerts.request.req-ana.action")
            screen.tap("bookingRequest.declineButton")
            screen.shot("AL-07", "bookingRequest.declineConfirmButton")
            screen.tap("bookingRequest.declineConfirmButton")
            screen.shot("AL-08", "bookingRequest.outcome")
        }
        walk(Self.inbox) { screen in
            openRequest(screen, "alerts.request.req-ana.action")
            let suggest = screen.app.buttons["bookingRequest.suggestButton"]
            if suggest.waitToExist(timeout: 8) {
                screen.app.bringIntoView(suggest, clearOf: screen.app.buttons["bookingRequest.acceptButton"])
            }
            screen.tap("bookingRequest.suggestButton")
            screen.shot("AL-09", "bookingRequest.suggest.closeButton")
            screen.tap("bookingRequest.suggest.sendButton")
            screen.shot("AL-10", "bookingRequest.suggest.held")
        }
        walk(["-uiSeed", "onboarded", "-uiInbox", "unverified"]) { screen in
            openRequest(screen, "alerts.request.req-ana.action")
            screen.shot("AL-11", "bookingRequest.unverified")
        }
        walk([
            "-uiSeed", "onboarded", "-uiInbox", "newClientHeld", "-uiRegisteredClients", "10", "-uiPlan", "none"
        ]) { screen in
            openRequest(screen, "alerts.request.req-lara.action")
            screen.shot("AL-12", "bookingRequest.reason.planNeeded")
        }
    }

    func walkRescheduleAndWaitlist() {
        walk(Self.inbox) { screen in
            openRequest(screen, "alerts.reschedule.rr-camila.action")
            screen.shot("AL-13", "rescheduleRequest.requested")
            screen.tap("rescheduleRequest.acceptButton")
            screen.shot("AL-14", "rescheduleRequest.outcome")
        }
        walk(Self.inbox) { screen in
            openRequest(screen, "alerts.reschedule.rr-camila.action")
            screen.tap("rescheduleRequest.declineButton")
            screen.shot("AL-21", screen.app.navigationBars.firstMatch, named: "declined")
        }
        walk(Self.inbox) { screen in
            openRequest(screen, "alerts.waitlist.action")
            screen.waits("waitlist.openTime")
            screen.tap("waitlist.offerAllButton")
            _ = screen.app.buttons["waitlist.offer.wl-paula"].waitToVanish(timeout: 8)
            screen.shot("AL-22", "waitlist.openTime")
        }
        walk(Self.inbox) { screen in
            openRequest(screen, "alerts.waitlist.action")
            screen.shot("AL-15", "waitlist.openTime")
            screen.tap("waitlist.offer.wl-paula")
            _ = screen.app.buttons["waitlist.offer.wl-paula"].waitToVanish(timeout: 8)
            screen.shot("AL-16", "waitlist.offer.wl-marina")
        }
    }

    /// The sealed items take longer to arrive: they are opened and matched on the iPhone first.
    func walkMailbox() {
        walk(["-uiSeed", "onboarded", "-uiInbox", "mailbox"]) { screen in
            screen.tab(3)
            let imported = screen.app.element(withPrefix: "alerts.mailbox.imported.")
            screen.shot("AL-17", imported, named: "an imported form", timeout: 30)
            let reaction = element(endingIn: ".logReaction", screen)
            if reaction.waitToExist(timeout: 15) { screen.app.bringIntoView(reaction) }
            screen.shot("AL-18", reaction, named: "a reaction check-in")
            let deletion = element(endingIn: ".deleteData", screen)
            if screen.app.scrollUntilExists(deletion, limit: 8) { screen.app.bringIntoView(deletion) }
            screen.shot("AL-19", deletion, named: "a deletion request")
            let unmatched = element(endingIn: ".chooseClient", screen)
            if screen.app.scrollUntilExists(unmatched, limit: 8) { screen.app.bringIntoView(unmatched) }
            screen.shot("AL-20", unmatched, named: "a form with no booking")
            screen.tap(unmatched, named: "choose client")
            screen.shot("AL-23", prefix: "clientPicker.")
        }
    }

    // MARK: - Steps

    private func openRequest(_ screen: PrototypeWalk, _ identifier: String) {
        screen.tab(3)
        screen.tap(identifier, timeout: 20)
    }

    private func element(endingIn suffix: String, _ screen: PrototypeWalk) -> XCUIElement {
        screen.app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'alerts.mailbox.' AND identifier ENDSWITH %@", suffix
        )).firstMatch
    }
}
