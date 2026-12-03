//
//  ClientFormPhoneRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The two phone fields of the client form (docs/plans/phone/plan.md, I5).
@Suite("ClientFormRules (phone)")
struct ClientFormPhoneRulesTests {
    private let calendar = TestClock.calendar()
    private let brazil = ClientFormRules(phones: JSPhoneEngine.shared, regionCode: "BR")

    private func issues(_ draft: ClientFormDraft, original: Client? = nil) -> [ClientFormRules.Issue] {
        brazil.issues(in: draft, original: original, now: TestClock.now, calendar: calendar)
    }

    @Test("Another way to write the same number is not a change; another number is")
    func formatIsNotAChange() throws {
        let client = makeListedClient(name: "Ana", phone: "+5511981234410")
        let initial = brazil.draft(for: client)
        var rewritten = initial
        rewritten.phone = .typed("+55 11 98123-4410")
        rewritten.confirmPhone = .typed("11981234410")

        #expect(!brazil.isDirty(rewritten, comparedTo: initial))
        #expect(issues(rewritten, original: client).isEmpty)
        let saved = brazil.updated(client, from: rewritten, now: TestClock.now, calendar: calendar)
        #expect(saved?.phoneE164 == "+5511981234410")

        rewritten.phone = .typed("11 98123-4411")
        #expect(brazil.isDirty(rewritten, comparedTo: initial))
    }

    @Test("A new form starts in the business region with nothing typed, and is not dirty")
    func newDraft() {
        let draft = brazil.newDraft()
        #expect(draft.phone.isEmpty && draft.phone.country == "BR" && draft.confirmPhone.country == "BR")
        #expect(!brazil.isDirty(draft, comparedTo: brazil.newDraft()))
        var portuguese = draft
        portuguese.phone = brazil.editor.choosing("PT", in: draft.phone)
        #expect(!brazil.isDirty(portuguese, comparedTo: draft), "a country alone is nothing to lose")
    }

    @Test("The confirmation passes only for the same number, however it is written", arguments: [
        ("11912345678", "+5511912345678", true), ("11912345678", "\u{2066}+55 11 91234-5678\u{2069}", true),
        ("11912345678", "＋5511912345678", true), ("11912345678", "tel:+55-11-91234-5678", true),
        ("+11912345678", "11912345678", false), ("11912345678", "11912345679", false), ("11912345678", "", false)
    ])
    func confirmation(phone: String, confirmation: String, passes: Bool) {
        // Checked as numbers and not as digits: the US number and the Brazilian one have the same digits.
        let draft = ClientFormDraft(name: "Ana", phone: .typed(phone), confirmPhone: .typed(confirmation))
        #expect(issues(draft).isEmpty == passes)
    }

    @Test("Never two phone problems at once: a bad number first, then the confirmation")
    func oneProblem() {
        var draft = ClientFormDraft(name: "Ana", phone: .typed("123"), confirmPhone: .typed("456"))
        #expect(issues(draft) == [.phone(.incomplete)])
        draft.phone = .typed("11912345678")
        #expect(issues(draft) == [.phoneMismatch])
    }

    @Test("The confirmation follows the country of the number")
    func confirmationFollows() {
        let start = ClientFormDraft(name: "Ana", phone: .typed("912345678"), confirmPhone: .typed("912345678"))
        let draft = brazil.setting(phone: brazil.editor.choosing("PT", in: start.phone), in: start)
        #expect(draft.confirmPhone.country == "PT" && issues(draft).isEmpty)
    }

    @Test("An old number she does not touch is never read again, and a changed confirmation is still asked about")
    func untouchedOldNumber() {
        let client = makeListedClient(name: "Ana", phone: "+5511123")
        var draft = brazil.draft(for: client)
        draft.name = "Ana C."
        #expect(issues(draft, original: client).isEmpty)
        draft.confirmPhone = .typed("11912345678")
        #expect(issues(draft, original: client) == [.phoneMismatch])
    }

    @Test("Without the phone rules a typed number cannot be checked, and a stored one still saves")
    func noEngine() {
        let rules = ClientFormRules(phones: FakePhoneParsing(), regionCode: "BR")
        let typed = ClientFormDraft(
            name: "Ana", phone: PhoneFieldValue(text: "11 91234-5678", country: "BR"),
            confirmPhone: PhoneFieldValue(text: "11 91234-5678", country: "BR")
        )
        #expect(rules.issues(in: typed, now: TestClock.now, calendar: calendar) == [.phone(.engineUnavailable)])

        let client = makeListedClient(name: "Ana", phone: "+5511981234410")
        var draft = rules.draft(for: client)
        draft.name = "Ana C."
        let saved = rules.updated(client, from: draft, now: TestClock.now, calendar: calendar)
        #expect(saved?.phoneE164 == "+5511981234410")
    }

    @Test("The first problem names its field", arguments: [
        (ClientFormRules.Issue.nameMissing, ClientFormField.name), (.phoneMissing, .phone),
        (.phone(.tooLong), .phone), (.phoneMismatch, .confirmPhone), (.emailInvalid, .email),
        (.emailMismatch, .confirmEmail), (.birthday(.incomplete), .birthday)
    ])
    func fieldOfIssue(issue: ClientFormRules.Issue, field: ClientFormField) {
        #expect(ClientFormField(issue) == field)
    }
}
