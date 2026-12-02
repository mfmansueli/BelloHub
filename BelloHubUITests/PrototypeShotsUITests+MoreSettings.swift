//
//  PrototypeShotsUITests+MoreSettings.swift
//  BelloHubUITests
//

import XCTest

/// MA, the settings: the Mais tab itself, the plan, privacy, language and region, help and AI.
extension PrototypeShotsUITests {
    func walkMoreTab() {
        walk(Self.more) { screen in
            screen.tab(4)
            screen.shot("MA-01", "more.profileCard")
            screen.scrolled("MA-02")
            screen.scrolled("MA-03", times: 2)
        }
    }

    func walkPlan() {
        for (state, code, ready) in [
            ("none", "MA-57", "plan.choice.yearly"), ("active", "MA-58", "plan.status"),
            ("paymentIssue", "MA-60", "plan.manageButton"), ("revoked", "MA-61", "plan.choice.yearly")
        ] {
            walk(Self.more + ["-uiPlan", state]) { screen in
                screen.settings("more.planRow")
                screen.shot(code, ready)
            }
        }
        walk(Self.more + ["-uiPlan", "pending"]) { screen in
            screen.settings("more.planRow")
            screen.tap("plan.buyButton")
            screen.shot("MA-59", "plan.notice")
        }
    }

    func walkPrivacy() {
        walk(Self.more) { screen in
            screen.settings("more.privacyRow")
            screen.shot("MA-62", "privacy.icloudRow")
            // MA-64, the legal text, is left out: it names a real person and their address.
            screen.scrolled("MA-63")
            screen.peek("MA-115", "privacy.lockAfterMenu")
            screen.strayed()
            screen.parts("MA-125", "MA-126")
        }
        walk(Self.more) { screen in
            screen.settings("more.privacyRow")
            screen.tap("privacy.recoveryKeyRow")
            screen.shot("MA-65", "recoveryKey.word.1")
            screen.tap("recoveryKey.revealButton")
            screen.shot("MA-66", "recoveryKey.printButton")
        }
        walk(Self.more + ["-uiOnline", "fake"]) { screen in
            screen.settings("more.privacyRow")
            screen.tap("privacy.replaceInboxKeyRow")
            screen.shot("MA-67", "privacy.replaceInboxKeyConfirmButton")
        }
        for (state, code) in [("full", "MA-68"), ("offline", "MA-69"), ("signedOut", "MA-70")] {
            walk(Self.more + ["-uiSync", state]) { screen in
                screen.settings("more.privacyRow")
                screen.shot(code, bringing: "privacy.icloudRow")
            }
        }
    }

    func walkLanguage() {
        walk(Self.more) { screen in
            screen.settings("more.accountRow")
            screen.tap("account.languageRegionRow")
            screen.shot("MA-71", "languageRegion.languageMenu")
            screen.parts("MA-72", "MA-121", "MA-122", "MA-123")
            screen.tap("languageRegion.pageLanguagesRow")
            _ = screen.app.buttons["languageRegion.saveButton"].waitToVanish(timeout: 5)
            screen.shot("MA-73", "BackButton")
        }
    }

    func walkLanguageChoices() {
        for (row, code) in [
            ("languageRegion.appLanguageMenu", "MA-116"), ("languageRegion.regionRow", "MA-117"),
            ("languageRegion.timeZoneMenu", "MA-118"), ("languageRegion.languageMenu", "MA-119"),
            ("languageRegion.currencyMenu", "MA-120"), ("languageRegion.clientTermRow", "MA-124")
        ] {
            walk(Self.more) { screen in
                screen.settings("more.accountRow")
                screen.tap("account.languageRegionRow")
                screen.waits("languageRegion.languageMenu")
                screen.tap(row)
                screen.shot(code, screen.app.collectionViews.firstMatch, named: "the list")
            }
        }
    }

    func walkHelp() {
        walk(Self.more) { screen in
            screen.settings("more.helpRow")
            screen.shot("MA-74", prefix: "help.topic.")
            screen.tap(prefix: "help.topic.")
            screen.shot("MA-75", prefix: "help.answer.")
            screen.tap("help.contactButton")
            screen.shot("MA-76", "help.noMail.copyButton")
        }
    }
}
