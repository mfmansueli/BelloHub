//
//  PrototypeShotsUITests+Entry.swift
//  BelloHubUITests
//

import XCTest

/// EN: Welcome, sign-in, the set-up, the lock and the account.
extension PrototypeShotsUITests {
    func walkEntry() {
        walk([]) { screen in
            guard signIn(screen) else { return }
            screen.shot("EN-05", "onboarding.about.title")
            screen.tap("onboarding.about.whatsAppField.countryMenu")
            screen.shot("EN-41", "onboarding.about.whatsAppField.countryList.list")
            screen.strayed()
            screen.tap("onboarding.about.whatsAppField.countryList.closeButton")
            _ = screen.app.element("onboarding.about.whatsAppField.countryList.list").waitToVanish(timeout: 5)
            screen.strayed()
            screen.waits("onboarding.backButton")
            screen.tap("onboarding.backButton")
            screen.shot("EN-07", "onboarding.leaveConfirmButton")
            screen.tapAway(dy: 0.12)
            screen.type("Maria Silva", "onboarding.about.nameField")
            screen.tap("onboarding.about.continueButton")
            screen.shot("EN-08", "onboarding.workplace.title")
            screen.tap("onboarding.workplace.mode.both")
            screen.shot("EN-43", "onboarding.workplace.mode.both")
            screen.tap("onboarding.workplace.mode.studio")
            screen.shot("EN-09", "onboarding.workplace.addressSearchButton")
            screen.tap("onboarding.workplace.mode.clientHomes")
            screen.shot("EN-10", "onboarding.workplace.areaField")
            screen.tap("onboarding.workplace.continueButton")
            screen.shot("EN-11", "onboarding.profession.title")
            screen.tap("onboarding.profession.choice.esthetician")
            screen.tap("onboarding.profession.continueButton")
            screen.shot("EN-12", "onboarding.services.title")
            screen.tap("onboarding.services.edit.esthetician.deep")
            screen.shot("EN-44", "customService.saveButton")
            screen.peek("EN-45", "customService.durationMenu")
            screen.strayed()
            screen.tap("customService.cancelButton")
            screen.tap("onboarding.services.addCustomButton")
            screen.shot("EN-13", "customService.nameField")
            screen.app.dismissKeyboard()
            screen.peek("EN-46", "customService.durationMenu")
            screen.tap("customService.categoryRow")
            screen.shot("EN-47", "customService.category.list")
            screen.app.navigationBars.buttons.firstMatch.tap()
            screen.strayed()
            screen.tap("customService.cancelButton")
            screen.tap("onboarding.services.continueButton")
            screen.shot("EN-14", "onboarding.ready.title")
            screen.tap("onboarding.ready.linkRow")
            screen.shot("EN-15", "onboarding.linkSheet.cancelButton")
        }
    }

    func walkEntryChoices() {
        walk([]) { screen in
            screen.shot("EN-01", "welcome.headline")
            screen.tap("welcome.phoneButton")
            screen.shot("EN-02", "signIn.phoneField")
            screen.app.dismissKeyboard()
            screen.tap("signIn.countryMenu")
            screen.shot("EN-39", screen.app.collectionViews.firstMatch, named: "countries")
            screen.closeMenu()
            screen.type("+5511987654321", "signIn.phoneField")
            screen.tap("signIn.sendButton")
            screen.shot("EN-03", "signIn.codeField")
            screen.type("000000", "signIn.codeField")
            screen.shot("EN-04", "signIn.error")
        }
        walk([]) { screen in
            screen.tap("welcome.phoneButton")
            screen.waits("signIn.phoneField")
            screen.tap("signIn.switchModeButton")
            screen.shot("EN-40", "signIn.phoneField")
        }
        walk([]) { screen in
            guard signIn(screen) else { return }
            screen.type("Maria Silva", "onboarding.about.nameField")
            screen.tap("onboarding.about.continueButton")
            screen.tap("onboarding.workplace.countryRow")
            screen.shot("EN-42", screen.app.collectionViews.firstMatch, named: "countries")
        }
        walk(["-uiOnline", "returning"]) { screen in
            guard signIn(screen) else { return }
            screen.shot("EN-06", "onboarding.welcomeBack")
        }
    }

    func walkLock() {
        walk(Self.more + ["-uiBiometrics", "cancelFirst"]) { screen in
            screen.shot("EN-16", "locked.title")
        }
        // The seeded workspace belongs to the phone account; the Apple stub is another professional.
        walk(Self.more + ["-uiBiometrics", "fail"]) { screen in
            screen.shot("EN-17", "locked.error")
            screen.tap("locked.helpButton")
            screen.shot("EN-18", "locked.help.signOutButton")
            screen.tap("locked.help.signOutButton")
            screen.tap("signIn.appleButton")
            screen.shot("EN-19", "otherWorkspace.title")
            screen.tap("otherWorkspace.eraseButton")
            screen.shot("EN-20", "otherWorkspace.eraseConfirmButton")
        }
        walk(Self.more + ["-uiSessionExpired"]) { screen in
            screen.shot("EN-21", "sessionExpired.title")
        }
        walk(["-uiStorageUnavailable"]) { screen in
            screen.shot("EN-22", "storage.unavailable")
        }
    }

    func walkAccount() {
        walk(Self.more) { screen in
            screen.settings("more.profileCard")
            screen.shot("EN-24", "account.nameField")
            screen.peek("EN-37", "account.photo")
            screen.waits("account.nameField")
            screen.strayed()
            screen.tap("account.signOutButton")
            screen.shot("EN-26", "account.signOutConfirmButton")
        }
        walk(Self.more) { screen in
            screen.settings("more.profileCard")
            screen.tap("account.professionRow")
            screen.shot("EN-27", "profession.choice.esthetician")
        }
    }

    func walkAccountPhoto() {
        walk(Self.more + ["-uiAvatarPhoto"]) { screen in
            screen.settings("more.profileCard")
            screen.tap("account.photo")
            screen.shot("EN-28", "account.photo.view")
            screen.tap("account.photo.view")
            screen.shot("EN-29", "avatarPhoto.viewer")
        }
        walk(Self.more + ["-uiAvatarPhoto"]) { screen in
            screen.settings("more.profileCard")
            screen.tap("account.photo")
            screen.tap("account.photo.adjust")
            screen.shot("EN-30", "avatarFraming.photo")
        }
    }

    func walkAccountDeletion() {
        walk(Self.more + ["-uiUpcomingBookings", "0"]) { screen in
            openDeletion(screen)
            screen.shot("EN-31", "deleteAccount.continueButton")
            screen.tap("deleteAccount.exportButton")
            screen.shot("EN-32", "export.prepareButton")
            screen.tap("export.prepareButton")
            screen.shot("EN-38", prefix: "export.share", timeout: 30)
        }
        walk(Self.more + ["-uiUpcomingBookings", "2"]) { screen in
            openDeletion(screen)
            screen.shot("EN-33", "deleteAccount.upcomingNotice")
        }
        walk(Self.more + ["-uiPlan", "active"]) { screen in
            openDeletion(screen)
            screen.shot("EN-34", "deleteAccount.manageSubscriptionButton")
        }
        walk([]) { screen in
            guard screen.tap("signIn.appleButton"), setUp(screen) else { return }
            screen.tap("onboarding.ready.continueButton")
            openDeletion(screen)
            screen.tap("deleteAccount.continueButton")
            screen.shot("EN-35", "deleteAccount.appleMessage")
            screen.tap("deleteAccount.appleButton")
            screen.shot("EN-36", "deleteAccount.doneTitle")
        }
    }

    // MARK: - Steps

    static let phone = "+5511987654321"

    func signIn(_ screen: PrototypeWalk, phone: String = PrototypeShotsUITests.phone) -> Bool {
        screen.tap("welcome.phoneButton")
            && screen.type(phone, "signIn.phoneField")
            && screen.tap("signIn.sendButton")
            && screen.type(XCUIApplication.developmentCode, "signIn.codeField")
    }

    private func setUp(_ screen: PrototypeWalk) -> Bool {
        screen.type("Maria Silva", "onboarding.about.nameField")
            && screen.tap("onboarding.about.continueButton")
            && screen.tap("onboarding.workplace.continueButton")
            && screen.tap("onboarding.profession.choice.esthetician")
            && screen.tap("onboarding.profession.continueButton")
            && screen.tap("onboarding.services.continueButton")
    }

    private func openDeletion(_ screen: PrototypeWalk) {
        screen.settings("more.profileCard")
        screen.tap("account.deleteButton")
    }
}
