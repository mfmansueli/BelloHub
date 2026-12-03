//
//  PublishWhatsAppPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "WhatsApp for clients" (D62-1, `publishProfile.profile.whatsappE164`): her choice, her sign-in phone until she
/// chose, or nothing when she chose to show none.
@Suite("PublishPayloads: WhatsApp for clients")
struct PublishWhatsAppPayloadTests {
    private func sent(stored: String?, signIn: String?) -> String? {
        var inputs = makePublishInputs()
        inputs.setup.clientWhatsAppE164 = stored
        inputs.signInPhoneE164 = signIn
        return PublishPayloads.profile(inputs, now: TestClock.now).profile.whatsappE164
    }

    @Test("Until she chose, her sign-in phone is the number clients write to")
    func signInStandsIn() {
        #expect(sent(stored: nil, signIn: "+5511981234410") == "+5511981234410")
        #expect(sent(stored: nil, signIn: nil) == nil, "an Apple sign-in has no phone: nothing to show")
    }

    @Test("Her chosen number wins; an empty choice shows none")
    func herChoice() {
        #expect(sent(stored: "+351912345678", signIn: "+5511981234410") == "+351912345678")
        #expect(sent(stored: "", signIn: "+5511981234410") == nil)
    }

    @Test("A number the server would refuse is not sent",
          arguments: ["5511981234410", "+12", "+55 11 98123", "+5511a8123441", "+0123456789", "+99912345678",
                      "+٥٥١١٩٨١٢٣٤٤١٠", "+5511981234410\n"])
    func invalid(number: String) {
        #expect(sent(stored: number, signIn: nil) == nil)
    }

    @Test("The page shows what the links open: one rule", arguments: [
        "+5511981234410", "+0123456789", "+99912345678", "+8109012345678", "+55 11 98123-4410", "5511981234410"
    ])
    func sameRuleAsLinks(number: String) {
        #expect(ClientWhatsApp.canPublish(number) == (MessageLinks.digits(ofE164: number) != nil))
        #expect((sent(stored: number, signIn: nil) != nil) == ClientWhatsApp.canPublish(number))
    }

    @Test("A number that is not sent makes the same request every time, so nothing is published again and again")
    func noLoop() throws {
        var inputs = makePublishInputs()
        inputs.setup.clientWhatsAppE164 = "+0123456789"
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let first = try encoder.encode(PublishPayloads.profile(inputs, now: TestClock.now))
        #expect(try encoder.encode(PublishPayloads.profile(inputs, now: TestClock.now)) == first)
        #expect(inputs.setup.clientWhatsAppE164 == "+0123456789", "what she saved is not touched")
    }

    @Test("The prefill is her choice, else her sign-in phone, and empty after she chose none")
    func prefill() {
        #expect(ClientWhatsApp.prefill(stored: nil, signInPhone: "+5511981234410") == "+5511981234410")
        #expect(ClientWhatsApp.prefill(stored: "+351912345678", signInPhone: "+5511981234410") == "+351912345678")
        #expect(ClientWhatsApp.prefill(stored: "", signInPhone: "+5511981234410").isEmpty)
    }

    @Test("The field goes into the request only when there is a number")
    func encoding() throws {
        var inputs = makePublishInputs()
        inputs.setup.clientWhatsAppE164 = ""
        let none = try JSONEncoder().encode(PublishPayloads.profile(inputs, now: TestClock.now))
        #expect(String(bytes: none, encoding: .utf8)?.contains("whatsappE164") == false)
        inputs.setup.clientWhatsAppE164 = "+5511981234410"
        let some = try JSONEncoder().encode(PublishPayloads.profile(inputs, now: TestClock.now))
        #expect(String(bytes: some, encoding: .utf8)?.contains("\"whatsappE164\":\"+5511981234410\"") == true)
    }
}
