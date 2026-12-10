//
//  FormLinkMessageSeveralTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormLinkMessage.several (F8a, D250)")
struct FormLinkMessageSeveralTests {
    private let healthLink = URL(string: "https://bellohub.app/f/AAAAAAAAAAAAAAAAAAAAAA")
    private let consentLink = URL(string: "https://bellohub.app/f/BBBBBBBBBBBBBBBBBBBBBB")

    @Test("One item is the one-link message, word for word, with its link")
    func one() throws {
        let link = try #require(healthLink)
        let text = FormLinkMessage.several(
            clientName: "Ana Costa", professionalName: "Maria Souza",
            items: [.init(title: "", isHealth: true, isConsent: false, link: link)], localization: .en
        )
        let sentence = FormLinkMessage.sentence(
            clientName: "Ana Costa", professionalName: "Maria Souza", formTitle: "", isHealth: true, localization: .en
        )
        #expect(text.hasPrefix(sentence))
        #expect(text.hasSuffix(link.absoluteString))
    }

    @Test("Several share one greeting, then each on its line with its link on the next, in order")
    func several() throws {
        let text = FormLinkMessage.several(
            clientName: "Ana Costa", professionalName: "Maria Souza",
            items: [
                .init(title: "", isHealth: true, isConsent: false, link: healthLink),
                .init(title: "Peel consent", isHealth: false, isConsent: true, link: consentLink)
            ], localization: .en
        )
        #expect(text.hasPrefix("Hi Ana! This is Maria, with a few things for you."))
        let health = try #require(text.range(of: "Your health form"))
        let consent = try #require(text.range(of: "“Peel consent”, to read and sign"))
        #expect(health.upperBound < consent.lowerBound)
        #expect(text.contains("Your health form\n" + (healthLink?.absoluteString ?? "-")))
        #expect(text.contains("to read and sign\n" + (consentLink?.absoluteString ?? "-")))
        #expect(!text.contains("Costa"))
    }

    @Test("The preview, before the links exist, names the items without links")
    func preview() {
        let text = FormLinkMessage.several(
            clientName: "Ana", professionalName: "Maria",
            items: [
                .init(title: "Skin check", isHealth: false, isConsent: false, link: nil),
                .init(title: "", isHealth: true, isConsent: false, link: nil)
            ], localization: .en
        )
        #expect(text.contains("“Skin check”, to answer"))
        #expect(!text.contains("https://"))
    }
}
