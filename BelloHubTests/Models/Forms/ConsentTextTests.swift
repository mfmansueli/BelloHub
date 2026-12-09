//
//  ConsentTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ConsentText")
struct ConsentTextTests {
    private func consentForm(_ text: String, version: Int = 1, usedAt: Date? = nil) -> CustomForm {
        CustomForm(
            formID: makeID(500), version: version, title: "Microblading consent", createdAt: formsNow, usedAt: usedAt,
            kind: .consent, consent: FormConsentText(text: text, asksSelfie: true)
        )
    }

    @Test("The hash is SHA-256 of the exact UTF-8 bytes, as 64 lowercase hex digits")
    func knownVectors() {
        #expect(ConsentTextHash.hash(of: "abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        #expect(ConsentTextHash.hash(of: "") == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
        // The same vector is pinned in the server's tests (formLinks.test.ts), so both sides agree on non-ASCII text.
        #expect(ConsentTextHash.hash(of: "Autorizo a aplicação.\nAssinatura")
                == "51499cd00a8904024fc0ad2eeeeb77c9fbe716d1cbdb7475b84509409b2e9916")
        #expect(ConsentTextHash.isWellFormed(ConsentTextHash.hash(of: "Termo")))
        #expect(!ConsentTextHash.isWellFormed("ABC"))
        #expect(!ConsentTextHash.isWellFormed(String(repeating: "G", count: 64)))
    }

    @Test("Saving normalizes line breaks, composes accents and trims the edges, and nothing else")
    func normalization() {
        let decomposed = "  Eu, cliente,\r\nautorizo a aplicac\u{0327}a\u{0303}o.\rObrigada  \n"
        let normalized = ConsentTextHash.normalized(decomposed)
        #expect(normalized == "Eu, cliente,\nautorizo a aplicação.\nObrigada")
        #expect(ConsentTextHash.normalized(normalized) == normalized, "normalizing twice changes nothing")
        let text = FormConsentText(text: decomposed)
        #expect(text.text == normalized && text.hash == ConsentTextHash.hash(of: normalized) && text.isIntact)
        #expect(FormConsentText(text: "Same words") == FormConsentText(text: "Same words\r\n"))
    }

    @Test("A consent form stores its words and selfie choice and reads back whole; older forms read as questions")
    func coding() throws {
        let form = consentForm("I agree to the procedure.")
        let back = try JSONDecoder().decode(CustomForm.self, from: JSONEncoder().encode(form))
        #expect(back == form && back.kind == .consent && back.consent?.asksSelfie == true)

        let old = makeSkinForm()
        var object = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any])
        #expect(object["kind"] == nil && object["consent"] == nil, "a form of questions is stored as before D188")
        object.removeValue(forKey: "kind")
        object.removeValue(forKey: "consent")
        let oldData = try JSONSerialization.data(withJSONObject: object)
        let read = try JSONDecoder().decode(CustomForm.self, from: oldData)
        #expect(read.kind == .questions && read.consent == nil && read == old)
    }

    @Test("Changing the words of a used consent saves a new version; the signed version keeps its words")
    func versions() {
        let used = consentForm("Version one words.", usedAt: formsNow)
        var draft = used
        draft.consent = FormConsentText(text: "Version two words.", asksSelfie: true)
        let saved = CustomFormRules.edited(used, to: draft, now: formsNow.addingTimeInterval(60))
        #expect(saved.version == 2 && saved.kind == .consent && saved.consent?.text == "Version two words.")
        #expect(used.consent?.text == "Version one words.")
        #expect(saved.consent?.hash != used.consent?.hash)

        var retitled = used
        retitled.title = "Brows consent"
        #expect(CustomFormRules.edited(used, to: retitled, now: formsNow).version == 1, "a new title is not new words")

        var noSelfie = used
        noSelfie.consent?.asksSelfie = false
        let switched = CustomFormRules.edited(used, to: noSelfie, now: formsNow)
        #expect(switched.version == 1 && switched.consent?.asksSelfie == false, "D228: the selfie is not signed words")
    }

    @Test("A consent needs words and has no questions; the page gets only title, words, version, hash and selfie")
    func publishing() throws {
        let empty = CustomForm(
            title: "Consent", createdAt: formsNow, kind: .consent, consent: FormConsentText(text: " ")
        )
        #expect(CustomFormRules.saveIssues(empty) == [.noConsentText])
        #expect(PublicConsent(empty) == nil)
        let long = CustomForm(
            title: "Consent", createdAt: formsNow, kind: .consent,
            consent: FormConsentText(text: String(repeating: "a", count: FormConsentText.maxCharacters + 1))
        )
        #expect(CustomFormRules.saveIssues(long) == [.consentTooLong])

        let form = consentForm("I agree.", version: 3)
        #expect(CustomFormRules.saveIssues(form).isEmpty)
        let published = try #require(PublicConsent(form))
        #expect(published.consentID == form.formID && published.version == 3 && published.asksSelfie)
        #expect(published.textHash == ConsentTextHash.hash(of: "I agree."))
        let object = try #require(
            try JSONSerialization.jsonObject(with: JSONEncoder().encode(published)) as? [String: Any]
        )
        #expect(Set(object.keys) == ["consentID", "version", "title", "text", "textHash", "asksSelfie"])
        #expect(PublicConsent(makeSkinForm()) == nil)
    }
}
