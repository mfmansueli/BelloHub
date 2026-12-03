//
//  MailboxMessagePhoneTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The name and phone of a data request are free text from outside: what is drawn must be what is compared.
@Suite("MailboxMessage (phone of a data request)")
struct MailboxMessagePhoneTests {
    private func request(name: String = "Ana", phone: String) throws -> (name: String, phone: String) {
        let body = ["schema": "1", "request": "delete", "name": name, "phone": phone]
        let message = try #require(MailboxMessage.decode(
            JSONSerialization.data(withJSONObject: body), kind: .datarequest, id: "a", bookingId: "b",
            receivedAt: TestClock.now
        ))
        guard case .dataRequest(_, let name, let phone, _) = message.content else {
            throw VaultRepositoryError.unavailable
        }
        return (name, phone)
    }

    @Test("Marks that turn the digits around are not kept, and the number is the same one", arguments: [
        "\u{202E}+5511912345678", "+55119\u{202E}12345678\u{202C}", "\u{2067}+5511912345678\u{2069}",
        "\u{61C}+55\u{200F}11912345678"
    ])
    func directionMarks(typed: String) throws {
        let phone = try request(phone: typed).phone
        #expect(phone == "+5511912345678")
        #expect(PhoneMatcher.app.canonical(phone) == PhoneMatcher.app.canonical(typed))
    }

    @Test("A name cannot turn the number after it around, and keeps the joiners its script needs")
    func name() throws {
        #expect(try request(name: "Ana\u{2069}\u{202E}", phone: "+5511912345678").name == "Ana")
        #expect(try request(name: "क्‍ष", phone: "").name == "क्‍ष")
    }

    @Test("A very long text is cut, and what is left is no number")
    func longText() throws {
        let phone = try request(phone: "+5511912345678" + String(repeating: " ", count: 100) + "9").phone
        #expect(phone.utf16.count <= MailboxMessage.phoneLimit + 1 && phone.hasSuffix("…"))
        #expect(PhoneMatcher.app.canonical(phone) == nil)
        let pairs = try request(phone: String(repeating: "😀", count: 40)).phone
        #expect(pairs.utf16.count <= MailboxMessage.phoneLimit + 1)
        let whole = String(repeating: "1", count: MailboxMessage.phoneLimit)
        #expect(try request(phone: whole).phone == whole)
    }
}
