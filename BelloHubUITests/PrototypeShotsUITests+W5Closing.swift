//
//  PrototypeShotsUITests+W5Closing.swift
//  BelloHubUITests
//

import XCTest

/// W5 closing: the boards the closing built or changed, for its one capture pass against the canvases (CV-NT4, CV-EN1,
/// CV-AN4, MR-G3, MR-A1, MR-BB14, MR-A3, MR-F1, MR-F2, MR-G4). Skipped unless the folder is set, like the rest.
extension PrototypeShotsUITests {
    func testW5Closing() {
        walkW5Visit()
        walkW5Alerts()
        walkW5More()
        finish("W5")
    }

    private func walkW5Visit() {
        // CV-NT4: Register's Before you start with its about parts.
        walkDayForm { screen in
            screen.shot("W5-NT4", bringing: "visitForm.signHere")
        }
        // CV-AN4: Done that did not save.
        walk(Self.appointments + ["-uiVaultWrites", "failAppointmentOnce"]) { screen in
            guard screen.tap("debugAppointments.missed"), screen.waits("appointment.clientRecordLink", timeout: 20),
                  screen.tap("appointment.completeButton") else { return }
            screen.shot("W5-AN4", "appointment.actionFailed")
        }
    }

    private func walkW5Alerts() {
        // CV-EN1 and MR-G3: To finish first with Continue, then To send with "ready at", then Updates.
        walkDay("draft", ["-uiSendQueue", "-uiVisitToClose"]) { screen in
            guard screen.waits("home.greeting", timeout: 20), screen.tab(3) else { return }
            screen.shot("W5-EN1", "alerts.screen", timeout: 20)
            screen.shot("W5-G3", bringing: "alerts.sendQueue")
            screen.shot("W5-EN1b", bringing: "alerts.section.notices")
        }
    }

    private func walkW5More() {
        walk(Self.more) { screen in
            screen.settings("more.profileCard")
            screen.shot("W5-A1", bringing: "account.live")
        }
        // MR-BB14 draws a page that is live and paused: the fake server takes her page live first.
        walk(Self.more + ["-uiMore", "paused", "-uiOnline", "fake"]) { screen in
            guard screen.settings("more.bookingPageRow"), screen.tap("bookingSettings.goOnlineButton", timeout: 15),
                  screen.waits("bookingSettings.viewPageButton", timeout: 15) else { return }
            screen.shot("W5-BB14", "bookingSettings.acceptingSwitch", timeout: 15)
        }
        walk(Self.more) { screen in
            screen.settings("more.languageRegionRow")
            screen.shot("W5-A3", "languageRegion.languageMenu")
        }
        walk(Self.more) { screen in
            screen.settings("more.notificationsRow")
            screen.shot("W5-F1", prefix: "notificationSettings.")
        }
        walk(Self.more) { screen in
            screen.settings("more.iPhoneCalendarRow")
            screen.shot("W5-F2", prefix: "iPhoneCalendar.")
        }
        walk(Self.more) { screen in
            screen.settings("more.quickRepliesRow")
            guard screen.tap(prefix: "quickReplies.row.") else { return }
            screen.shot("W5-G4", "quickReplyEditor.messageField")
        }
    }
}
