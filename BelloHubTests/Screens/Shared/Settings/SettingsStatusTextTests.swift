//
//  SettingsStatusTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SettingsStatusText")
struct SettingsStatusTextTests {
    private let english = Locale(identifier: "en")

    @Test("Her record items: the first three and \"and more\"; three or fewer read as a list")
    func recordItems() throws {
        let four = try #require(SettingsStatusText.recordItems(
            ["Allergies", "Reaction", "Aftercare", "Products"], locale: english
        ))
        #expect(four.hasPrefix("Allergies, Reaction, Aftercare"))
        #expect(!four.contains("Products"))
        let two = try #require(SettingsStatusText.recordItems(["Allergies", "Reaction"], locale: english))
        #expect(two.contains("Allergies") && two.contains("Reaction") && !two.contains("more"))
        #expect(SettingsStatusText.recordItems([], locale: english) == nil)
    }

    @Test("Arabic joins the items with its own comma")
    func arabicComma() {
        let joined = SettingsStatusText.firstItems(["أ", "ب", "ج"], locale: Locale(identifier: "ar"))
        #expect(joined == "أ، ب، ج")
    }

    @Test("Counts say nothing before she has one")
    func counts() {
        #expect(SettingsStatusText.tags(0, locale: english) == nil)
        #expect(SettingsStatusText.tags(5, locale: english)?.contains("5") == true)
        #expect(SettingsStatusText.quickReplies(0, locale: english) == nil)
        #expect(SettingsStatusText.quickReplies(9, locale: english)?.contains("9") == true)
    }

    @Test("Messages to send names the reminder time only while reminders are on")
    func sendQueue() {
        let on = SettingsStatusText.sendQueue(remindersOn: true, reminderTime: "18:00", locale: english)
        let off = SettingsStatusText.sendQueue(remindersOn: false, reminderTime: "18:00", locale: english)
        #expect(on.contains("18:00"))
        #expect(!off.contains("18:00"))
    }

    @Test("Privacy shows the lock wait from a minute up; Notifications only while Hold overnight is on")
    func privacyAndNotifications() {
        #expect(SettingsStatusText.privacy(lockOn: true, graceSeconds: 300, locale: english)?.contains("5") == true)
        #expect(SettingsStatusText.privacy(lockOn: true, graceSeconds: 30, locale: english) == nil)
        #expect(SettingsStatusText.privacy(lockOn: false, graceSeconds: 300, locale: english) == nil)
        #expect(SettingsStatusText.notifications(quietUntil: nil, locale: english) == nil)
        #expect(SettingsStatusText.notifications(quietUntil: "08:00", locale: english)?.contains("08:00") == true)
    }

    @Test("iPhone Calendar reads three ways")
    func calendar() {
        let off = SettingsStatusText.iPhoneCalendar(isOn: false, hidesNames: true, locale: english)
        let on = SettingsStatusText.iPhoneCalendar(isOn: true, hidesNames: false, locale: english)
        let hidden = SettingsStatusText.iPhoneCalendar(isOn: true, hidesNames: true, locale: english)
        #expect(Set([off, on, hidden]).count == 3)
    }

    @Test("Language and region joins the language, the currency and the clock")
    func languageRegion() {
        let text = SettingsStatusText.languageRegion(
            language: "Português (Brasil)", currencySymbol: "R$", uses24Hour: true, locale: english
        )
        #expect(text.hasPrefix("Português (Brasil) · R$ · "))
    }
}
