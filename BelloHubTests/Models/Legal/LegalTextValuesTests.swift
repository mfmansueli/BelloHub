//
//  LegalTextValuesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("LegalTextValues")
struct LegalTextValuesTests {
    private func makeText(version: String = "2026-10-2", localization: String = "pt-BR") -> LegalNoticeText {
        LegalNoticeText(
            notice: .privacyPolicy, localization: localization, version: version, status: "draft",
            body: "{{OPERATOR_NAME}}|{{OPERATOR_EMAIL}}|{{OPERATOR_ADDRESS}}|{{WEB_BASE_URL}}/x|{{EFFECTIVE_DATE}}"
        )
    }

    private func makeURL(_ text: String) throws -> URL {
        try #require(URL(string: text))
    }

    @Test("A notice is filled with the operator, the site's address and its effective month in its own language")
    func fillsFromTheirOwners() throws {
        let text = makeText()
        let values = LegalTextValues.forNotice(text, webBaseURL: try makeURL("https://bellohub.app"))
        let filled = LegalTextRenderer.fill(text.body, values: values, pending: .visible)
        #expect(filled.split(separator: "|") == [
            "Appolium Labs (Iago Xavier de Lima)", "appolium.labs@gmail.com", "Via Venasca 25, 10139 Torino (TO), Italia",
            "https://bellohub.app/x",
            "outubro de 2026"
        ])
    }

    @Test("The site's address loses a trailing slash, as the web build writes it")
    func trailingSlash() throws {
        let values = LegalTextValues.forNotice(makeText(), webBaseURL: try makeURL("https://example.com//"))
        #expect(values.webBaseURL == "https://example.com")
    }

    @Test("The date follows the file's localization, which is English when the notice fell back to it")
    func dateFollowsTheFile() throws {
        let values = LegalTextValues.forNotice(
            makeText(version: "2026-10", localization: "en"), webBaseURL: try makeURL("https://bellohub.app")
        )
        #expect(values.effectiveDate == "October 2026")
    }

    @Test("No bundled notice, in any localization, has a placeholder left pending")
    func everyBundledNoticeIsFilled() throws {
        let library = BundleLegalNoticeLibrary()
        let site = try makeURL("https://bellohub.app")
        for localization in AppLocalization.allCases {
            for notice in LegalNotice.offered(in: localization) {
                let text = try library.latest(notice, localization: localization)
                let filled = LegalTextRenderer.fill(
                    text.body, values: .forNotice(text, webBaseURL: site), pending: .visible
                )
                #expect(!filled.contains("pending]]") && !filled.contains("{{"), "\(notice) \(localization)")
            }
        }
    }
}
