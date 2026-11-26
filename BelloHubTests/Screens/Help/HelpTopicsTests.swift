//
//  HelpTopicsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("HelpTopics")
struct HelpTopicsTests {
    @Test("Every topic has a question and an answer in the catalog, in English and in Arabic")
    func topicsAreLocalized() throws {
        #expect(HelpTopics.topics.count == 6)
        let english = try localizedBundle("en")
        let arabic = try localizedBundle("ar")
        for topic in HelpTopics.topics {
            let link = topic.destination == nil ? [] : [topic.linkKey]
            for key in [topic.questionKey, topic.answerKey] + link {
                let englishText = english.localizedString(forKey: key, value: key, table: nil)
                let arabicText = arabic.localizedString(forKey: key, value: key, table: nil)
                #expect(englishText != key, "\(key)")
                #expect(arabicText != key && arabicText != englishText, "\(key)")
            }
        }
    }

    @Test("Every answer that names a screen opens it (SET-20)")
    func answersLinkToTheirScreens() {
        let destinations = Dictionary(uniqueKeysWithValues: HelpTopics.topics.map { ($0.id, $0.destination) })
        #expect(destinations["whereData"] == .more(.privacy))
        #expect(destinations["recoveryKey"] == .more(.recoveryKey))
        #expect(destinations["freeRegistrations"] == .more(.plan))
        #expect(destinations["bookingLink"] == .more(.bookingPage))
        #expect(destinations["export"] == .more(.exportAll))
        #expect(destinations["deleteClient"] == .clients)
    }

    private func localizedBundle(_ localization: String) throws -> Bundle {
        let path = try #require(Bundle.main.path(forResource: localization, ofType: "lproj"))
        return try #require(Bundle(path: path))
    }

    @Test("The support mail link carries the subject and never a body")
    func mailURL() throws {
        let url = try #require(SupportContact.mailURL(subject: "Bello Hub support"))
        #expect(url.scheme == "mailto")
        #expect(url.absoluteString.hasPrefix("mailto:appolium.labs@gmail.com?subject="))
        #expect(url.absoluteString.contains("Bello%20Hub%20support"))
        #expect(!url.absoluteString.contains("body="))
    }
}
