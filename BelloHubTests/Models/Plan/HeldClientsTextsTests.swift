//
//  HeldClientsTextsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("HeldClientsTexts")
struct HeldClientsTextsTests {
    private static let localizations = AppLocalization.allCases

    private func resolve(_ resource: LocalizedStringResource, _ locale: Locale) -> String {
        String(localized: resource.localized(in: locale))
    }

    @Test("Every text has its own key per term, in the String Catalog in every localization",
          arguments: ClientTerm.allCases)
    func everyTermIsInTheCatalog(term: ClientTerm) {
        let resources = [
            HeldClientsTexts.title(count: 2, term: term), HeldClientsTexts.message(value: "R$ 240", term: term),
            HeldClientsTexts.message(value: nil, term: term),
            HeldClientsTexts.caption(count: 2, value: "R$ 240", term: term),
            HeldClientsTexts.caption(count: 2, value: nil, term: term), HeldClientsTexts.planNeededTitle(term: term),
            HeldClientsTexts.planNeededMessage(name: "Ana", term: term)
        ]
        for resource in resources {
            if term != .client { #expect(resource.key.hasSuffix(".\(term.rawValue)"), "\(resource.key)") }
            for localization in Self.localizations {
                let text = resolve(resource, localization.locale)
                #expect(text != resource.key, "\(resource.key) missing in \(localization.rawValue)")
                #expect(!text.contains("%"), "\(resource.key) in \(localization.rawValue): \(text)")
            }
        }
    }

    @Test("A patient, student or guest term never says client", arguments: [ClientTerm.patient, .student, .guest])
    func otherTermsNeverSayClient(term: ClientTerm) {
        let english = Locale(identifier: "en")
        let portuguese = Locale(identifier: "pt_BR")
        let texts = [
            HeldClientsTexts.title(count: 2, term: term), HeldClientsTexts.message(value: "R$ 240", term: term),
            HeldClientsTexts.message(value: nil, term: term),
            HeldClientsTexts.caption(count: 2, value: "R$ 240", term: term),
            HeldClientsTexts.planNeededTitle(term: term), HeldClientsTexts.planNeededMessage(name: "Ana", term: term)
        ]
        for resource in texts {
            let english = resolve(resource, english)
            #expect(!english.lowercased().contains("client"), "\(english)")
            #expect(english.contains(term.pluralText(in: Locale(identifier: "en")))
                || english.contains(term.singularText(in: Locale(identifier: "en"))), "\(english)")
            #expect(!resolve(resource, portuguese).lowercased().contains("cliente"), "\(resource.key)")
        }
    }

    @Test("The card title counts with the language's plural forms")
    func titlePlural() {
        let english = Locale(identifier: "en")
        #expect(resolve(HeldClientsTexts.title(count: 1, term: .patient), english).contains("patient wants"))
        #expect(resolve(HeldClientsTexts.title(count: 3, term: .patient), english).contains("3 new patients"))
    }

    @Test("See request for the one request, See requests for several, the Arabic dual for two")
    func seeRequestsByCount() {
        let english = Locale(identifier: "en")
        #expect(resolve(HeldClientsTexts.seeRequests(count: 1), english) == "See request")
        #expect(resolve(HeldClientsTexts.seeRequests(count: 3), english) == "See requests")
        #expect(resolve(HeldClientsTexts.seeRequests(count: 1), Locale(identifier: "pt_BR")) == "Ver pedido")
        #expect(resolve(HeldClientsTexts.seeRequests(count: 2), Locale(identifier: "ar")) == "عرض الطلبين")
    }
}
