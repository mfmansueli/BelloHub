//
//  PhoneNormalizerTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("PhoneNormalizer")
struct PhoneNormalizerTests {
    private let normalizer = PhoneNormalizer(phones: JSPhoneEngine.shared)

    struct Case: Sendable {
        let region: String
        let input: String
        let expected: String
    }

    /// Numbers written the way people in each preset country write them (trunk prefix, spaces, dashes).
    static let nationalCases: [Case] = [
        Case(region: "BR", input: "(11) 91234-5678", expected: "+5511912345678"),
        Case(region: "BR", input: "11912345678", expected: "+5511912345678"),
        Case(region: "BR", input: "011 91234-5678", expected: "+5511912345678"),
        Case(region: "BR", input: "(21) 2345-6789", expected: "+552123456789"),
        Case(region: "PT", input: "912 345 678", expected: "+351912345678"),
        Case(region: "ES", input: "612 34 56 78", expected: "+34612345678"),
        Case(region: "MX", input: "55 1234 5678", expected: "+525512345678"),
        Case(region: "US", input: "(415) 555-2671", expected: "+14155552671"),
        Case(region: "AR", input: "011 1234-5678", expected: "+541112345678"),
        Case(region: "CO", input: "310 123 4567", expected: "+573101234567"),
        Case(region: "CL", input: "9 8765 4321", expected: "+56987654321"),
        Case(region: "PE", input: "912 345 678", expected: "+51912345678"),
        Case(region: "IT", input: "312 345 6789", expected: "+393123456789"),
        Case(region: "FR", input: "06 12 34 56 78", expected: "+33612345678"),
        Case(region: "DE", input: "01512 3456789", expected: "+4915123456789"),
        Case(region: "AT", input: "0664 1234567", expected: "+436641234567"),
        Case(region: "CH", input: "078 123 45 67", expected: "+41781234567"),
        Case(region: "GB", input: "07400 123456", expected: "+447400123456"),
        Case(region: "IE", input: "083 123 4567", expected: "+353831234567"),
        Case(region: "AU", input: "0412 345 678", expected: "+61412345678"),
        Case(region: "NZ", input: "021 123 4567", expected: "+64211234567"),
        Case(region: "ZA", input: "082 123 4567", expected: "+27821234567"),
        Case(region: "IN", input: "98765 43210", expected: "+919876543210"),
        Case(region: "TR", input: "0532 123 45 67", expected: "+905321234567"),
        Case(region: "ID", input: "0812-3456-7890", expected: "+6281234567890"),
        Case(region: "SA", input: "05 1234 5678", expected: "+966512345678"),
        Case(region: "AE", input: "050 123 4567", expected: "+971501234567")
    ]

    @Test("National numbers from every preset normalize to E.164", arguments: nationalCases)
    func nationalNumbers(testCase: Case) {
        #expect(normalizer.normalize(testCase.input, country: testCase.region) == .success(testCase.expected),
                "\(testCase.region): \(testCase.input)")
    }

    @Test("A number with its own country code ignores the country, with a plus or with that country's 00",
          arguments: ["+55 11 91234-5678", "0055 11 91234-5678", "+55 (11) 91234-5678", "+5511912345678"])
    func internationalNumbers(input: String) {
        #expect(normalizer.normalize(input, country: "ES") == .success("+5511912345678"))
    }

    @Test("A trunk prefix typed after the country code is dropped (+44 07400 123456)")
    func trunkAfterCountryCode() {
        #expect(normalizer.normalize("+44 07400 123456", country: "BR") == .success("+447400123456"))
    }

    @Test("Arabic-Indic, Extended Arabic-Indic and Devanagari digits are accepted")
    func otherDigitSystems() {
        #expect(normalizer.normalize("٠٥٠ ١٢٣ ٤٥٦٧", country: "AE") == .success("+971501234567"))
        #expect(normalizer.normalize("९८७६५ ४३२१०", country: "IN") == .success("+919876543210"))
        #expect(normalizer.normalize("۰۵ ۱۲۳۴ ۵۶۷۸", country: "SA") == .success("+966512345678"))
        #expect(normalizer.normalize("+٩٦٦ ٥ ١٢٣٤ ٥٦٧٨", country: "AE") == .success("+966512345678"))
    }

    @Test("Bad input is rejected with a reason, never silently accepted", arguments: [
        ("", PhoneFailureReason.empty), ("   ", .empty), ("abc", .unsupportedText), ("12345", .incomplete),
        ("+55 11 91", .incomplete), ("(11) 9123-456", .incomplete), ("(11) 9123-45678-99", .tooLong),
        ("+5511912345678901234", .tooLong), ("(11) 3123-4567 ramal 9", .extension),
        ("+999 12345678", .unknownCallingCode), ("0011912345678", .ambiguousPrefix)
    ])
    func rejections(input: String, reason: PhoneFailureReason) {
        #expect(normalizer.normalize(input, country: "BR") == .failure(reason))
    }

    @Test("A country with no preset is read by its own rules")
    func otherCountry() {
        #expect(normalizer.normalize("+31 6 12345678", country: "BR") == .success("+31612345678"))
        #expect(normalizer.normalize("06 12345678", country: "NL") == .success("+31612345678"))
    }

    @Test("With no known country only a number with its own code passes", arguments: [nil, "ZZ", "br"])
    func noCountry(country: String?) {
        #expect(normalizer.normalize("11 91234-5678", country: country) == .failure(.noCountry))
        #expect(normalizer.normalize("+55 11 91234-5678", country: country) == .success("+5511912345678"))
    }

    @Test("A toll-free line can be her own WhatsApp for clients, but not a client's phone")
    func purposes() {
        #expect(normalizer.normalize("0800 123 4567", country: "BR", purpose: .business) == .success("+558001234567"))
        #expect(normalizer.normalize("0800 123 4567", country: "BR") == .failure(.notAContactType))
    }
}
