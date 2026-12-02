//
//  PrototypeShotsUITests+Home.swift
//  BelloHubUITests
//

import XCTest

/// IN: Home, its notices, quick access and Para contatar.
extension PrototypeShotsUITests {
    func walkHome() {
        walk(Self.home) { screen in
            screen.shot("IN-01", "home.next")
            screen.parts("IN-02", "IN-20", "IN-21")
            screen.swipeDown(4)
            screen.tap("home.quick.registerVisit")
            screen.shot("IN-05", "clientPicker.list")
        }
        walk(Self.more) { screen in
            screen.shot("IN-03", "home.empty")
        }
        walk(Self.home) { screen in
            screen.tap("home.avatarButton")
            screen.shot("IN-04", "home.quickAccess.services")
            screen.peek("IN-29", "home.quickAccess.photo", away: 0.9)
            screen.waits("home.quickAccess.services")
            screen.strayed()
            screen.parts("IN-22", "IN-23")
        }
    }

    func walkHomeNotices() {
        walk(Self.home + ["-uiOnline", "fake"]) { screen in
            screen.shot("IN-06", "home.pageOffline")
        }
        walk(Self.home + ["-uiPlan", "none", "-uiRegisteredClients", "8"]) { screen in
            screen.shot("IN-07", bringing: "home.registrationCard")
        }
        walk(Self.more + [
            "-uiInbox", "newClientHeld", "-uiRegisteredClients", "10", "-uiPlan", "none"
        ]) { screen in
            screen.waits("home.heldClientsCard", timeout: 20)
            screen.shot("IN-08", bringing: "home.heldClientsCard")
        }
        walk(Self.home + ["-uiVisitToClose"]) { screen in
            let visit = screen.app.element(withPrefix: "toClose.visit.")
            guard visit.waitToExist(timeout: 10) else { return screen.miss("IN-09: no visit to close") }
            screen.shot("IN-09", bringing: visit.identifier)
        }
        walk(Self.more + ["-uiTimeZoneNotice", "-uiTab", "home"], environment: ["TZ": "Europe/Rome"]) { screen in
            screen.shot("IN-10", "home.timeZoneNotice", timeout: 15)
            screen.peek("IN-30", "home.timeZoneNotice")
        }
        walk(Self.home + ["-uiSync", "full"]) { screen in
            screen.shot("IN-11", "home.next")
            screen.tap("home.avatarButton")
            screen.shot("IN-12", "home.quickAccess.iCloudFull")
        }
        walk(Self.home + ["-uiInbox", "fixtures"]) { screen in
            screen.waits("home.today.requests", timeout: 20)
            screen.shot("IN-13", bringing: "home.today.requests")
        }
    }

    func walkFollowUps() {
        walk(Self.home) { screen in
            screen.tap("home.today.reminders")
            screen.shot("IN-14", "followUps.screen")
            screen.tap("followUps.filter.all")
            screen.shot("IN-24", "followUps.screen")
            screen.tap("followUps.filter.visits")
            screen.shot("IN-25", "followUps.screen")
            screen.tap("followUps.filter.returns")
            screen.shot("IN-26", "followUps.screen")
            screen.tap("followUps.filter.notBack")
            screen.shot("IN-27", "followUps.screen")
            screen.tap("followUps.filter.reminders")
            screen.tap(prefix: "followUps.action.reminder:")
            screen.shot("IN-17", "messageClient.form")
            screen.tap("messageClient.replyRow")
            screen.shot("IN-18", "messageClient.reply.newButton")
            screen.tap("messageClient.reply.newButton")
            screen.shot("IN-19", "quickReplyEditor.nameField")
        }
        walk(Self.home) { screen in
            screen.tap("home.reachOut.open")
            screen.waits("followUps.screen")
            screen.tap("followUps.filter.birthdays")
            screen.shot("IN-15", prefix: "followUps.reason.birthday:")
        }
        walk(Self.home) { screen in
            screen.tap("home.reachOut.open")
            screen.waits("followUps.screen")
            screen.tap(prefix: "followUps.menu.")
            guard screen.shot("IN-16", prefix: "followUps.later.") else { return }
            screen.tap(prefix: "followUps.later.")
            screen.shot("IN-28", "followUps.screen")
        }
    }
}
