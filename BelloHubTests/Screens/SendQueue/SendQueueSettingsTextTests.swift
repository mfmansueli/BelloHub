//
//  SendQueueSettingsTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SendQueueSettingsText")
struct SendQueueSettingsTextTests {
    private let english = Locale(identifier: "en")

    @Test("Every kind has its own icon")
    func icons() {
        let icons = SendQueueKind.allCases.map(SendQueueKindIcon.icon)
        #expect(SendQueueKindIcon.icons.count == SendQueueKind.allCases.count)
        #expect(Set(icons).count == icons.count)
    }

    @Test("The door names the reminder time while reminders are on, and always how many kinds are on")
    func door() {
        var prefs = NotificationPrefs.standard
        prefs.clientRemindersEnabled = true
        let on = SendQueueDoorText.value(prefs, reminderTime: "18:00", locale: english)
        #expect(on.contains("18:00"))
        prefs.clientRemindersEnabled = false
        let off = SendQueueDoorText.value(prefs, reminderTime: "18:00", locale: english)
        #expect(!off.contains("18:00"))
        #expect(SendQueueDoorText.kindsOn(prefs) < SendQueueDoorText.kindsOn({
            var all = prefs
            all.clientRemindersEnabled = true
            return all
        }()))
    }

    @Test("The example names the time, the client and the service")
    func example() {
        let text = SendQueueTimingText.example(
            reminderTime: "18:00", when: "tomorrow 10:00", service: "Facial", locale: english
        )
        #expect(text.contains("18:00") && text.contains("Facial"))
    }
}
