//
//  ConsentVersionRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ConsentVersionRules (D228)")
struct ConsentVersionRulesTests {
    private let formID = makeID(800)

    private func signed(_ client: Int, version: Int, minutes: Double = 0, answered: Bool = true) -> FormLink {
        FormLink(
            id: UUID(), clientID: makeID(client), target: .custom(formID: formID, version: version),
            title: "Peel consent", questionCount: 0, createdAt: formsNow,
            expiresAt: FormLinkRules.expiry(createdAt: formsNow),
            answeredAt: answered ? formsNow.addingTimeInterval(minutes * 60) : nil, formKind: .consent
        )
    }

    private func version(_ number: Int, asksAgain: Bool) -> CustomForm {
        var form = makeConsentForm(text: "Words \(number).", version: number)
        form.consent?.asksSignedAgain = asksAgain
        return form
    }

    @Test("Signatures group by version; each client counts once, with their last version")
    func grouping() {
        let links = [
            signed(1, version: 1), signed(1, version: 2, minutes: 5), signed(2, version: 1),
            signed(3, version: 2, answered: false)
        ]
        let byVersion = ConsentVersionRules.signatures(links, formID: formID)
        #expect(byVersion[1]?.count == 2 && byVersion[2]?.count == 1)
        let last = ConsentVersionRules.lastSigned(links, formID: formID)
        #expect(last.count == 2 && last[makeID(1)].flatMap(ConsentVersionRules.version(of:)) == 2)
        #expect(ConsentVersionRules.signedEarlier(than: 3, links: links, formID: formID) == 2)
        #expect(ConsentVersionRules.signedEarlier(than: 2, links: links, formID: formID) == 1)
        let otherForm = [FormLink(
            id: UUID(), clientID: makeID(9), target: .custom(formID: makeID(1), version: 1), title: "Skin",
            questionCount: 1, createdAt: formsNow, expiresAt: formsNow, answeredAt: formsNow
        )]
        #expect(ConsentVersionRules.signatures(otherForm, formID: formID).isEmpty)
    }

    @Test("New version only when a later version asked them to sign again (F15b)")
    func asksAgain() {
        let quiet = [version(1, asksAgain: false), version(2, asksAgain: false)]
        #expect(!ConsentVersionRules.asksNewSignature(signedVersion: 1, versions: quiet))
        let asking = [version(1, asksAgain: false), version(2, asksAgain: false), version(3, asksAgain: true)]
        #expect(ConsentVersionRules.asksNewSignature(signedVersion: 2, versions: asking))
        #expect(!ConsentVersionRules.asksNewSignature(signedVersion: 3, versions: asking))
    }
}
