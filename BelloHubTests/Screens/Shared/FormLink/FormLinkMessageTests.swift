//
//  FormLinkMessageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The message of a form link: it says who sends it and what it is in every language, and the link stays a link.
@Suite("FormLinkMessage")
struct FormLinkMessageTests {
    private let link = URL(string: "https://bellohub.app/f/abc123") ?? URL(filePath: "/")

    private func make(isHealth: Bool, _ localization: AppLocalization) -> ClientLinkMessage {
        FormLinkMessage.message(
            FormLinkMessage.Input(
                clientName: "Ana Souza", professionalName: "Maria Lima", formTitle: isHealth ? "" : "Skin follow-up",
                isHealth: isHealth, link: link
            ), localization: localization
        )
    }

    @Test("It names the client, the sender and the form before the link", arguments: AppLocalization.allCases)
    func context(localization: AppLocalization) {
        let form = make(isHealth: false, localization)
        for word in ["Ana", "Maria", "Skin follow-up"] {
            #expect(form.sentence.contains(word), "\(localization.rawValue): \(form.sentence)")
        }
        #expect(!form.sentence.contains("Souza") && !form.sentence.contains("Lima"))
        let health = make(isHealth: true, localization)
        #expect(health.sentence.contains("Ana") && health.sentence.contains("Maria"))
        #expect(health.sentence != form.sentence)
    }

    @Test("The link stands alone on the last line, so every chat app opens it", arguments: AppLocalization.allCases)
    func linkOnItsOwnLine(localization: AppLocalization) {
        for isHealth in [true, false] {
            let text = make(isHealth: isHealth, localization).text
            let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
            #expect(lines.count == 2)
            #expect(lines.last == "https://bellohub.app/f/abc123")
        }
    }
}
