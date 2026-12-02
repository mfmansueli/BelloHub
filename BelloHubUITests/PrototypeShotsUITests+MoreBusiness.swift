//
//  PrototypeShotsUITests+MoreBusiness.swift
//  BelloHubUITests
//

import XCTest

/// MA, the business: the booking page, its link, where she works, the rules, services, hours and messages.
extension PrototypeShotsUITests {
    func walkBookingPage() {
        walk(Self.more + ["-uiOnline", "fake"]) { screen in
            screen.settings("more.bookingPageRow")
            screen.shot("MA-04", "bookingSettings.notOnline")
            screen.parts("MA-05", "MA-78", "MA-79")
            screen.shot("MA-06", bringing: "bookingSettings.moreOptions")
            screen.peek("MA-80", "bookingSettings.bufferPicker")
            screen.peek("MA-81", "bookingSettings.noticePicker")
            screen.peek("MA-82", "bookingSettings.windowPicker")
            screen.strayed()
            screen.tap("bookingSettings.moreOptions")
            screen.scrolled("MA-83")
            screen.tap("bookingSettings.preview.servicePicker")
            screen.shot("MA-84", screen.app.navigationBars.element(boundBy: 0), named: "the services")
        }
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            guard screen.app.scrollUntilExists(screen.app.element("bookingSettings.acceptingSwitch"), limit: 8) else {
                return screen.miss("MA-07: no accepting switch")
            }
            screen.flip(
                "bookingSettings.acceptingSwitch", opens: screen.app.switches["bookingSettings.pauseSheet.dateSwitch"]
            )
            screen.shot("MA-07", "bookingSettings.pauseSheet.dateSwitch")
            screen.tap("bookingSettings.pauseSheet.confirmButton")
            screen.shot("MA-08", "bookingSettings.resumeButton")
        }
    }

    func walkShareLink() {
        walk(Self.more + ["-uiOnline", "fake"]) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.chooseAddressButton")
            screen.shot("MA-09", "shareLink.suggestion.maria-silva")
            screen.tap("shareLink.suggestion.maria-silva")
            screen.tap("shareLink.saveAddressButton")
            screen.shot("MA-10", "shareLink.notOnline")
            screen.tap("shareLink.goOnlineButton")
            screen.shot("MA-11", "shareLink.online")
            screen.parts("MA-85", "MA-86")
            screen.swipeDown(3)
            screen.back()
            screen.shot("MA-12", "bookingSettings.onlineStatus")
            screen.tap("bookingSettings.stopButton")
            screen.shot("MA-13", "bookingSettings.stopConfirmButton")
            screen.tap("bookingSettings.stopConfirmButton")
            screen.shot("MA-87", "bookingSettings.notOnline")
        }
        walk(Self.more) { screen in
            openLink(screen)
            screen.tap("shareLink.goOnlineButton")
            screen.shot("MA-14", "shareLink.publishError")
        }
        walk(Self.more + ["-uiOnline", "fake"]) { screen in
            openLink(screen)
            screen.tap("shareLink.goOnlineButton")
            guard screen.waits("shareLink.online"), screen.app.textFields["shareLink.addressField"].exists else {
                return screen.miss("MA-15: not online")
            }
            screen.app.replaceText(inField: "shareLink.addressField", with: "maria-silva-studio")
            screen.tap("shareLink.saveAddressButton")
            screen.shot("MA-15", "shareLink.changeConfirmButton")
        }
    }

    func walkWorkplaceAndPolicies() {
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.workplaceRow")
            screen.shot("MA-16", "workplace.mode.studio")
            screen.parts("MA-88", "MA-89")
            screen.swipeDown(3)
            screen.tap("workplace.mode.clientHomes")
            screen.shot("MA-17", "workplace.areaField")
            screen.tap("workplace.mode.both")
            screen.tap("workplace.addressSearchButton")
            screen.shot("MA-18", screen.app.searchFields.firstMatch, named: "the address search")
        }
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.workplaceRow")
            screen.waits("workplace.mode.studio")
            screen.tap("workplace.countryPicker")
            screen.shot("MA-90", screen.app.collectionViews.firstMatch, named: "countries")
        }
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.cancelRow")
            screen.waits("cancelPolicy.ruleText")
            screen.peek("MA-91", "cancelPolicy.windowMenu")
            screen.peek("MA-92", "cancelPolicy.timesMenu")
            screen.strayed()
            screen.parts("MA-93", "MA-94")
            screen.peek("MA-96", "cancelPolicy.graceMenu")
        }
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.noShowRow")
            screen.waits("noShowPolicy.ruleText")
            screen.scrolled("MA-97")
        }
        for (row, code, ready) in [
            ("bookingSettings.cancelRow", "MA-19", "cancelPolicy.ruleText"),
            ("bookingSettings.noShowRow", "MA-20", "noShowPolicy.ruleText"),
            ("bookingSettings.whatsAppRow", "MA-21", "clientWhatsApp.numberField")
        ] {
            walk(Self.more) { screen in
                screen.settings("more.bookingPageRow")
                screen.tap(row)
                screen.shot(code, ready)
            }
        }
    }

    func walkServices() {
        walk(Self.more) { screen in
            screen.settings("more.servicesRow")
            screen.shot("MA-22", prefix: "services.row.")
            screen.tap("services.editButton")
            screen.shot("MA-98", prefix: "services.row.")
            screen.tap("services.editButton")
            screen.tap("services.addButton")
            screen.shot("MA-23", "serviceEditor.nameField")
            screen.tap("serviceEditor.contraindicationsButton")
            screen.shot("MA-26", prefix: "contraindications.option.")
        }
        walk(Self.more) { screen in
            screen.settings("more.servicesRow")
            screen.tap(prefix: "services.row.")
            screen.shot("MA-24", "serviceEditor.nameField")
            screen.scrolled("MA-99")
            screen.tap("serviceEditor.deleteButton")
            screen.shot("MA-100", screen.app.buttons.firstMatch, named: "delete the service")
        }
        walk(Self.more) { screen in
            screen.settings("more.servicesRow")
            screen.tap("services.categoriesLink")
            screen.shot("MA-27", prefix: "serviceCategories.")
        }
        walk(Self.more) { screen in
            screen.settings("more.servicesRow")
            screen.tap("services.addOnsLink")
            screen.shot("MA-28", "addOns.empty")
            screen.tap("addOns.addButton")
            screen.shot("MA-29", "addOnEditor.nameField")
            screen.app.dismissKeyboard()
            screen.peek("MA-101", "addOnEditor.minutesMenu")
        }
    }

    func walkAvailability() {
        walk(Self.more) { screen in
            screen.settings("more.availabilityRow")
            screen.shot("MA-30", prefix: "availability.day.")
            screen.shot("MA-31", bringing: "availability.addDayOffButton")
            screen.tap("availability.addDayOffButton")
            screen.shot("MA-34", "availability.dayOffSheet.saveButton")
            screen.peek("MA-104", "availability.dayOffSheet.kindPicker")
        }
        walk(Self.more) { screen in
            screen.settings("more.availabilityRow")
            screen.peek("MA-105", "availability.bufferPicker")
        }
        walk(Self.more) { screen in
            screen.settings("more.availabilityRow")
            screen.tap("availability.day.3")
            screen.shot("MA-32", "availability.hoursSheet.saveButton")
            screen.tap("availability.hoursSheet.addButton")
            screen.shot("MA-102", "availability.hoursSheet.saveButton")
        }
        walk(Self.more) { screen in
            screen.settings("more.availabilityRow")
            screen.tap("availability.addBreakButton")
            screen.shot("MA-33", "availability.breakSheet.nameField")
            screen.app.dismissKeyboard()
            screen.peek("MA-103", "availability.breakSheet.appliesPicker")
        }
        walk(Self.more + ["-uiCalendar", "-uiCalendarVisits"]) { screen in
            screen.settings("more.availabilityRow")
            let toggle = "availability.dayToggle.\(Self.tomorrowWeekday())"
            guard screen.app.scrollUntilExists(screen.app.switches[toggle], limit: 8) else {
                return screen.miss("MA-35: no \(toggle)")
            }
            screen.flip(toggle, opens: screen.app.buttons["availability.review.saveButton"])
            screen.shot("MA-35", prefix: "availability.review.visit.")
        }
    }

    func walkMessages() {
        walk(Self.more) { screen in
            screen.settings("more.quickRepliesRow")
            screen.shot("MA-36", prefix: "quickReplies.row.")
            screen.tap(prefix: "quickReplies.row.")
            screen.shot("MA-37", "quickReplyEditor.messageField")
        }
        walk(Self.more) { screen in
            screen.settings("more.notificationsRow")
            screen.shot("MA-38", "notificationSettings.reminderTimePicker")
            screen.scrolled("MA-39")
        }
    }

    // MARK: - Steps

    /// Booking page > Share your link, with the suggested address saved.
    private func openLink(_ screen: PrototypeWalk) {
        screen.settings("more.bookingPageRow")
        screen.tap("bookingSettings.chooseAddressButton")
        screen.tap("shareLink.suggestion.maria-silva")
        screen.tap("shareLink.saveAddressButton")
    }

    /// Tomorrow's weekday (1 = Sunday) in the seeded business time zone, as AvailabilityUITests counts it.
    private static func tomorrowWeekday() -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return calendar.component(.weekday, from: tomorrow)
    }
}
