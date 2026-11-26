//
//  AccessibilityFeedbackMailTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import SwiftUI
import Testing

@Suite("AccessibilityFeedbackMail")
struct AccessibilityFeedbackMailTests {
    private func makeDevice() -> DeviceFacts {
        DeviceFacts(appVersion: "1.0 (42)", model: "iPhone16,1", systemVersion: "26.1")
    }

    @Test("Nothing is listed when every setting is at its default")
    func defaultsListNothing() {
        #expect(AccessibilitySettingsSnapshot().settingsInUse.isEmpty)
    }

    @Test("Larger Text counts only away from the default size, smaller sizes included")
    func largerText() {
        #expect(AccessibilitySettingsSnapshot(dynamicTypeSize: .large).settingsInUse.isEmpty)
        #expect(AccessibilitySettingsSnapshot(dynamicTypeSize: .accessibility3).settingsInUse == [.largerText])
        #expect(AccessibilitySettingsSnapshot(dynamicTypeSize: .small).settingsInUse == [.largerText])
    }

    @Test("Size codes are the short ones support reads", arguments: [
        (DynamicTypeSize.xSmall, "XS"), (.xLarge, "XL"), (.xxxLarge, "XXXL"), (.accessibility1, "AX1"),
        (.accessibility5, "AX5")
    ])
    func sizeCodes(size: DynamicTypeSize, code: String) {
        #expect(AccessibilitySettingsSnapshot.sizeCode(size) == code)
    }

    @Test("Settings are listed in the order iOS Settings shows them, whatever order they were turned on")
    func order() {
        let snapshot = AccessibilitySettingsSnapshot(
            voiceOver: true, switchControl: true, dynamicTypeSize: .accessibility2, boldText: true,
            reduceMotion: true, darkMode: true
        )
        let expected: [AccessibilitySettingsSnapshot.Setting] = [
            .voiceOver, .largerText, .boldText, .darkMode, .reduceMotion, .switchControl
        ]
        #expect(snapshot.settingsInUse == expected)
    }

    @Test("Every setting has its own catalog name, not its key")
    func names() {
        for setting in AccessibilitySettingsSnapshot.Setting.allCases {
            let name = AccessibilityFeedbackMail.name(of: setting, size: .accessibility3)
            #expect(!name.isEmpty)
            #expect(!name.hasPrefix("help."), "\(setting)")
        }
        #expect(AccessibilityFeedbackMail.name(of: .largerText, size: .accessibility3).contains("AX3"))
    }

    @Test("The body carries the build, the iPhone, the language and the settings, with room to write first")
    func body() {
        let snapshot = AccessibilitySettingsSnapshot(voiceOver: true, boldText: true)
        let body = AccessibilityFeedbackMail.body(settings: snapshot, device: makeDevice(), language: "pt-BR")
        let lines = body.components(separatedBy: "\n")
        #expect(lines.count == 9)
        #expect(lines[1].isEmpty && lines[2].isEmpty && lines[3].isEmpty, "blank lines for her answer")
        #expect(body.contains("1.0 (42)"))
        #expect(body.contains("iPhone16,1"))
        #expect(body.contains("26.1"))
        #expect(body.contains("pt-BR"))
        #expect(body.contains(AccessibilityFeedbackMail.name(of: .voiceOver, size: .large)))
        #expect(body.contains(AccessibilityFeedbackMail.name(of: .boldText, size: .large)))
        #expect(!body.contains("·"), "the locale's list format joins the names")
        #expect(!body.contains("help.accessibilityMail"), "no raw key")
    }

    @Test("With no setting on, the body says so instead of an empty list")
    func bodyWithNothingOn() {
        let body = AccessibilityFeedbackMail.body(
            settings: AccessibilitySettingsSnapshot(), device: makeDevice(), language: "en"
        )
        let none = String(interface: LocalizedStringResource("help.accessibilityMail.noSettings"))
        #expect(body.hasSuffix(none))
    }

    @Test("The mail link carries the body only when one is given")
    func mailURL() throws {
        let url = try #require(SupportContact.mailURL(subject: "Feedback", body: "Line one\nLine two"))
        #expect(url.absoluteString.hasPrefix("mailto:appolium.labs@gmail.com?subject=Feedback&body="))
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        #expect(items.first { $0.name == "body" }?.value == "Line one\nLine two")
        let plain = try #require(SupportContact.mailURL(subject: "Feedback"))
        #expect(!plain.absoluteString.contains("body="))
    }
}
