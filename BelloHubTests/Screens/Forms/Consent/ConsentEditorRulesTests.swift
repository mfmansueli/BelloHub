//
//  ConsentEditorRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D188 G, D191: her consent's words, versions and selfie, as she makes and edits it.
@Suite("ConsentEditorRules")
struct ConsentEditorRulesTests {
    @Test("The selfie follows the profession: locked on for injectables, starting on for tattoo, off for the rest")
    func selfieRule() {
        #expect(ConsentEditorRules.blank(now: formsNow, rule: .required).consent?.asksSelfie == true)
        #expect(ConsentEditorRules.asksSelfie(false, rule: .required), "an injector cannot switch it off")
        #expect(ConsentEditorRules.blank(now: formsNow, rule: .suggested).consent?.asksSelfie == true)
        #expect(!ConsentEditorRules.asksSelfie(false, rule: .suggested), "tattoo and PMU can switch it off")
        #expect(ConsentEditorRules.blank(now: formsNow, rule: .off).consent?.asksSelfie == false)
        #expect(ConsentEditorRules.asksSelfie(true, rule: .off), "everyone else can switch it on")
        var stored = makeConsentForm(asksSelfie: false)
        #expect(ConsentEditorRules.shownSelfie(of: stored, rule: .required), "an older choice shows locked on")
        stored.consent?.asksSelfie = false
        #expect(!ConsentEditorRules.shownSelfie(of: stored, rule: .suggested))
    }

    @Test("The rule per profession comes from the catalog: the strictest of hers")
    func perProfession() throws {
        let catalog = try ProfessionCatalog.loadBundled(localization: .en)
        #expect(catalog.consentSelfie(for: [.injectables]) == .required)
        #expect(catalog.consentSelfie(for: [.tattoo]) == .suggested)
        #expect(catalog.consentSelfie(for: [.nail]) == .off)
        #expect(catalog.consentSelfie(for: [.nail, .injectables]) == .required)
        #expect(catalog.consentSelfie(for: []) == .off)
    }

    @Test("Imported words are kept as they are, only normalized once, with their hash")
    func imported() {
        let form = ConsentEditorRules.imported(
            title: "Termo", text: "  Eu autorizo.\r\nAssinatura  ", now: formsNow, rule: .off
        )
        #expect(form.kind == .consent && form.questions.isEmpty)
        #expect(form.consent?.text == "Eu autorizo.\nAssinatura")
        #expect(form.consent?.hash == ConsentTextHash.hash(of: "Eu autorizo.\nAssinatura"))
        #expect(ConsentEditorRules.issues(form).isEmpty)
        #expect(ConsentEditorRules.issues(ConsentEditorRules.blank(now: formsNow, rule: .off)).contains(.noConsentText))
    }

    @Test("What the import read becomes a consent: its words, no signature line, the file's name, the selfie by rule")
    func importedRead() {
        let read = FormReadText(lines: ["Eu autorizo.", "Assinatura"], pageCount: 1, fileName: "Termo laser.pdf")
        let form = ConsentEditorRules.imported(read, now: formsNow, rule: .suggested)
        #expect(form.title == "Termo laser" && form.consent?.text == "Eu autorizo.")
        #expect(form.consent?.asksSelfie == true)
        let scan = ConsentEditorRules.imported(
            FormReadText(lines: ["Eu autorizo."], pageCount: 1, fileName: nil), now: formsNow, rule: .off
        )
        #expect(scan.title.isEmpty && scan.consent?.asksSelfie == false)
        #expect(ConsentEditorRules.issues(scan).contains(.noTitle))
    }

    @Test("Changing a sent consent's words makes a new version with a new hash; selfie and title do not (D228)")
    func versions() {
        let sent = makeConsentForm(usedAt: formsNow)
        let newWords = ConsentEditorRules.applying(
            title: sent.title, text: "Different words.", asksSelfie: true, rule: .off, to: sent
        )
        #expect(ConsentEditorRules.makesNewVersion(from: sent, to: newWords))
        let next = CustomFormRules.edited(sent, to: newWords, now: formsNow.addingTimeInterval(60))
        #expect(next.version == 2 && next.consent?.hash != sent.consent?.hash && next.usedAt == nil)
        let noSelfie = ConsentEditorRules.applying(
            title: sent.title, text: sent.consent?.text ?? "", asksSelfie: false, rule: .off, to: sent
        )
        #expect(!ConsentEditorRules.makesNewVersion(from: sent, to: noSelfie), "the selfie is not signed words")
        let renamed = ConsentEditorRules.applying(
            title: "Renamed", text: sent.consent?.text ?? "", asksSelfie: true, rule: .off, to: sent
        )
        #expect(!ConsentEditorRules.makesNewVersion(from: sent, to: renamed))
        let unsent = makeConsentForm(usedAt: nil)
        #expect(!ConsentEditorRules.makesNewVersion(from: unsent, to: newWords), "an unsent version changes in place")
    }

    @Test("A consent publishes its words, version, hash and selfie; a form of questions never as a consent")
    func publishing() {
        let consent = makeConsentForm()
        #expect(FormLinkRules.canPublish(consent))
        let published = PublicConsent(consent)
        #expect(published?.text == consent.consent?.text && published?.textHash == consent.consent?.hash)
        #expect(published?.asksSelfie == true && published?.version == 1)
        #expect(!FormLinkRules.canPublish(ConsentEditorRules.blank(now: formsNow, rule: .off)))
        #expect(ConsentTextHash.code(of: "3f9a21c7" + String(repeating: "0", count: 56)) == "3F9A 21C7")
    }
}
