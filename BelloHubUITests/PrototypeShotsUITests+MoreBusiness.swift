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
            screen.shot("MA-06", bringing: "bookingSettings.slotStepPicker")
            screen.peek("MA-81", "bookingSettings.noticePicker")
            screen.peek("MA-82", "bookingSettings.windowPicker")
            screen.strayed()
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
                "bookingSettings.acceptingSwitch", opens: screen.app.buttons["bookingSettings.pauseSheet.backOn.date"]
            )
            screen.shot("MA-07", "bookingSettings.pauseSheet.backOn.date")
            screen.tap("bookingSettings.pauseSheet.saveButton")
            screen.shot("MA-08", "bookingSettings.resumeButton")
        }
    }

    func walkShareLink() {
        walk(Self.more + ["-uiOnline", "fake"]) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.chooseAddressButton")
            screen.tap("shareLink.addressRow")
            screen.shot("MA-09", "shareLink.suggestion.maria-silva")
            screen.tap("shareLink.suggestion.maria-silva")
            screen.tap("shareLink.saveButton")
            screen.shot("MA-10", "shareLink.notOnline")
            screen.tap("shareLink.goOnlineButton")
            screen.shot("MA-11", "shareLink.online")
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
            guard screen.waits("shareLink.online") else { return screen.miss("MA-15: not online") }
            screen.tap("shareLink.addressRow")
            screen.app.replaceText(inField: "shareLink.addressField", with: "maria-silva-studio")
            screen.tap("shareLink.saveButton")
            screen.shot("MA-15", "shareLink.changeConfirmButton")
        }
    }

    func walkWorkplaceAndPolicies() {
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.requirements.placeRow")
            screen.shot("MA-16", "workplace.mode.studio")
            screen.tap("workplace.mode.clientHomes")
            screen.shot("MA-17", "workplace.areaField")
            screen.tap("workplace.mode.both")
            screen.tap("workplace.addressSearchButton")
            screen.shot("MA-18", screen.app.searchFields.firstMatch, named: "the address search")
        }
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.requirements.placeRow")
            screen.waits("workplace.mode.studio")
            screen.tap("workplace.countryPicker")
            screen.shot("MA-90", screen.app.collectionViews.firstMatch, named: "countries")
        }
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            screen.tap("bookingSettings.policyRow")
            screen.waits("bookingPolicy.ruleText")
            screen.peek("MA-91", "bookingPolicy.windowMenu")
            screen.peek("MA-92", "bookingPolicy.timesMenu")
            screen.strayed()
            screen.peek("MA-96", "bookingPolicy.graceMenu")
        }
        for code in ["MA-19", "MA-20"] {
            walk(Self.more) { screen in
                screen.settings("more.bookingPageRow")
                screen.tap("bookingSettings.policyRow")
                screen.shot(code, "bookingPolicy.ruleText")
            }
        }
        // WhatsApp is edited on the page itself now (MR-B10): its field, then the country list.
        walk(Self.more) { screen in
            screen.settings("more.bookingPageRow")
            screen.shot("MA-21", bringing: "clientWhatsApp.numberField")
            screen.tap("clientWhatsApp.numberField.countryMenu")
            screen.shot("MA-135", "clientWhatsApp.numberField.countryList.list")
        }
    }

    func walkServices() {
        walk(Self.more) { screen in
            screen.settings("more.servicesRow")
            screen.shot("MA-22", prefix: "services.row.")
            // Reorder lives in a row's long-press menu (L8); Done in the corner ends it.
            screen.app.chooseContextMenuItem(
                "services.reorderAction", englishLabel: "Reorder", on: screen.app.element(withPrefix: "services.row.")
            )
            screen.shot("MA-98", "services.doneButton")
            screen.tap("services.doneButton")
            screen.tap("services.addButton")
            screen.tap("services.add.service")
            screen.shot("MA-23", "serviceEditor.nameField")
            screen.tap("serviceEditor.contraindicationsButton")
            screen.shot("MA-26", prefix: "contraindications.option.")
        }
        walk(Self.more) { screen in
            screen.settings("more.servicesRow")
            screen.tap(prefix: "services.row.")
            screen.shot("MA-24", "serviceEditor.nameField")
            screen.tap("serviceEditor.deleteButton")
            screen.shot("MA-100", screen.app.buttons.firstMatch, named: "delete the service")
        }
        walk(Self.more) { screen in
            // The Categories screen is gone (D262): her categories are the form's Category list and each block's menu.
            screen.settings("more.servicesRow")
            screen.tap(prefix: "services.row.")
            screen.tap("serviceEditor.categoryRow")
            screen.shot("MA-27", "serviceEditor.category.list")
        }
        walk(Self.more) { screen in
            screen.settings("more.servicesRow")
            screen.tap("services.addButton")
            screen.tap("services.add.package")
            screen.shot("MA-25", "packageEditor.serviceRow")
        }
        walk(Self.more) { screen in
            screen.settings("more.servicesRow")
            // Add-ons are the last block of Services (no screen of their own, so no MA-28): New add-on is in Add.
            screen.tap("services.addButton")
            screen.tap("services.add.addOn")
            screen.shot("MA-29", "addOnEditor.nameField")
            screen.app.dismissKeyboard()
            screen.peek("MA-101", "addOnEditor.minutesMenu")
        }
    }

    func walkAvailability() {
        walk(Self.more) { screen in
            screen.settings("more.availabilityRow")
            screen.shot("MA-30", prefix: "availability.day.")
            screen.tap("availability.addButton")
            screen.tap("availability.add.dayOff")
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
            screen.tap("availability.addButton")
            screen.tap("availability.add.break")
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
            screen.shot("MA-38", "notificationSettings.remindersLink")
        }
    }

    // MARK: - Steps

    /// Booking page > Share your link, with the suggested address saved.
    private func openLink(_ screen: PrototypeWalk) {
        screen.settings("more.bookingPageRow")
        screen.tap("bookingSettings.chooseAddressButton")
        screen.tap("shareLink.addressRow")
        screen.tap("shareLink.suggestion.maria-silva")
        screen.tap("shareLink.saveButton")
    }

    /// Tomorrow's weekday (1 = Sunday) in the seeded business time zone, as AvailabilityUITests counts it.
    private static func tomorrowWeekday() -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return calendar.component(.weekday, from: tomorrow)
    }
}
