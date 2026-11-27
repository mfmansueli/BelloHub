//
//  LegalNoticeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("LegalNotice")
struct LegalNoticeTests {
    @Test("German lists the terms, the privacy policy and the Impressum, in that order")
    func germanOffersTheImpressum() {
        #expect(LegalNotice.offered(in: .de) == [.termsAndDPA, .privacyPolicy, .impressum])
    }

    @Test("Every other localization lists the terms and the privacy policy only",
          arguments: AppLocalization.allCases.filter { $0 != .de })
    func othersLeaveTheImpressumOut(localization: AppLocalization) {
        #expect(LegalNotice.offered(in: localization) == [.termsAndDPA, .privacyPolicy])
    }

    @Test("The bundled Impressum names the operator, the full postal address and the e-mail (D105)")
    func impressumCarriesTheOperator() throws {
        let text = try BundleLegalNoticeLibrary().latest(.impressum, localization: .de)
        #expect(text.localization == "de")
        let site = try #require(URL(string: "https://bellohub.app"))
        let filled = LegalTextRenderer.fill(text.body, values: .forNotice(text, webBaseURL: site), pending: .visible)
        for value in [LegalOperator.name, LegalOperator.address, LegalOperator.email] {
            #expect(filled.contains(value), "\(value)")
        }
        #expect(!filled.contains("pending]]") && !filled.contains("{{"))
    }
}
