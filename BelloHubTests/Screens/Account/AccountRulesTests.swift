//
//  AccountRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AccountRules")
struct AccountRulesTests {
    private func makeProfile(name: String = "Maria Silva", business: String = "") -> ProfessionalProfile {
        ProfessionalProfile(
            displayName: name, businessName: business, regionCode: "BR", timeZoneID: "America/Sao_Paulo",
            currencyCode: "BRL", appLocaleID: "pt-BR", createdAt: TestClock.now
        )
    }

    @Test("The name is trimmed, must not be empty and has a limit; the business name is optional")
    func names() {
        #expect(AccountRules.cleaned("  Maria  ") == "Maria")
        #expect(AccountRules.nameIssue("   ") == .empty)
        #expect(AccountRules.nameIssue(String(repeating: "a", count: 61)) == .tooLong)
        #expect(AccountRules.nameIssue(String(repeating: "a", count: 60)) == nil)
        #expect(AccountRules.businessNameIssue("") == nil)
        #expect(AccountRules.businessNameIssue(String(repeating: "b", count: 61)) == .tooLong)
    }

    @Test("The sign-in phone shows for a phone account, and for an Apple account only when it has a phone")
    func signInPhone() {
        #expect(AccountRules.showsSignInPhone(method: .phone, phoneE164: "+5511987654321"))
        #expect(AccountRules.showsSignInPhone(method: .apple, phoneE164: "+5511987654321"))
        #expect(!AccountRules.showsSignInPhone(method: .apple, phoneE164: nil))
        #expect(!AccountRules.showsSignInPhone(method: .apple, phoneE164: "  "))
        #expect(AccountRules.showsSignInPhone(method: .phone, phoneE164: nil), "a phone account always has the row")
    }

    @Test("The delete sheet mentions Apple's billing only with a plan (App Store guideline 5.1.1(v))")
    func subscriptionNotice() {
        #expect(AccountRules.showsSubscriptionNotice(hasActivePlan: true))
        #expect(!AccountRules.showsSubscriptionNotice(hasActivePlan: false))
    }

    @Test("Changes are measured against the stored profile after cleaning")
    func changes() {
        let profile = makeProfile(name: "Maria Silva", business: "Glow")
        func hasChanges(
            _ name: String = "Maria Silva", _ business: String = "Glow", _ handle: String = "",
            from profile: ProfessionalProfile?
        ) -> Bool {
            AccountRules.hasChanges(displayName: name, businessName: business, socialHandle: handle, profile: profile)
        }
        #expect(!hasChanges(" Maria Silva ", from: profile))
        #expect(hasChanges("Maria S.", from: profile))
        #expect(hasChanges("Maria Silva", "", from: profile))
        #expect(!hasChanges("Maria", "", from: nil), "nothing to compare")
        #expect(hasChanges("Maria Silva", "Glow", "glow", from: profile))
        #expect(!hasChanges("Maria Silva", "Glow", " @ ", from: profile), "a lone @ is no @")
    }

    @Test("The delete offer says a count only when there are visits to cancel and the server could say (ENTRY-04)")
    func visitsToCancel() {
        #expect(AccountRules.visitsToCancel(2) == 2)
        #expect(AccountRules.visitsToCancel(0) == nil)
        #expect(AccountRules.visitsToCancel(nil) == nil)
    }

    @Test("The delete confirmation says a device count only for two or more known devices (L3)")
    func devicesToErase() {
        #expect(AccountRules.devicesToErase(2) == 2)
        #expect(AccountRules.devicesToErase(3) == 3)
        #expect(AccountRules.devicesToErase(1) == nil, "this iPhone alone: the sentence without a number")
        #expect(AccountRules.devicesToErase(0) == nil, "no push token yet")
        #expect(AccountRules.devicesToErase(nil) == nil, "the server could not say")
    }

    @Test("The page line names her and the business, her alone without one, and nothing without her name (MR-A1)")
    func pageLine() {
        let english = Locale(identifier: "en")
        let both = AccountRules.pageLine(name: " Maria Silva ", business: "Studio Bella", hasPhoto: true)
        #expect(both?.key == "account.live")
        #expect(both?.resolved(in: english).contains("Maria Silva · Studio Bella") == true)
        #expect(AccountRules.pageLine(name: "Maria Silva", business: "", hasPhoto: false)?.key
            == "account.live.nameOnly.initials")
        let repeated = AccountRules.pageLine(name: "Maria Silva", business: "maria silva", hasPhoto: true)
        #expect(repeated?.key == "account.live.nameOnly", "a business name that repeats hers shows once, like the page")
        #expect(repeated?.resolved(in: english).contains("·") == false)
        #expect(AccountRules.pageLine(name: "  ", business: "Studio Bella", hasPhoto: true) == nil)
    }
}
