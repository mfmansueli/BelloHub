//
//  ImportPhoneRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ImportPhoneRules")
struct ImportPhoneRulesTests {
    private func pick(
        _ numbers: [ImportPhoneNumber], region: String = "BR", phones: any PhoneParsing = JSPhoneEngine.shared
    ) throws -> ImportPhoneRules.Pick {
        let catalog = try RegionCatalogTests.bundled()
        let preset = try #require(catalog.preset(for: region))
        let normalizer = PhoneNormalizer(phones: phones)
        return ImportPhoneRules.pick(from: numbers, normalizer: normalizer, region: preset)
    }

    @Test("No numbers, or only blank ones, is no phone")
    func none() throws {
        #expect(try pick([]) == .none)
        #expect(try pick([ImportPhoneNumber(""), ImportPhoneNumber("  \n")]) == .none)
    }

    @Test("The first mobile number wins over an earlier landline")
    func mobileWins() throws {
        let numbers = [ImportPhoneNumber("(11) 3333-4444"), ImportPhoneNumber("(11) 98765-4321", isMobile: true)]

        #expect(try pick(numbers) == .valid("+5511987654321"))
    }

    @Test("With no mobile label the first valid number wins")
    func firstValidWins() throws {
        #expect(try pick([ImportPhoneNumber("(11) 98765-4321"), ImportPhoneNumber("(21) 99888-7766")])
            == .valid("+5511987654321"))
    }

    @Test("Numbers that are not numbers are invalid, but one valid number is enough")
    func invalidAndValid() throws {
        #expect(try pick([ImportPhoneNumber("123")]) == .invalid(.invalidPhone))
        #expect(try pick([ImportPhoneNumber("123"), ImportPhoneNumber("(11) 98765-4321")]) == .valid("+5511987654321"))
        #expect(try pick([ImportPhoneNumber("casa"), ImportPhoneNumber("(11) 98765-4321")]) == .valid("+5511987654321"),
                "a word is no number, so nothing is lost with it")
    }

    // MARK: - Never joined, dropped or repaired

    @Test("A number with an extension, a pause or words is refused whole", arguments: [
        "(11) 3123-4567 ramal 9", "11 3123-4567,9", "11 3123-4567,,9", "11 3123-4567;9", "11 98765-4321 x5",
        "11 98765-4321 ext 5", "cel 11 98765-4321", "+55 abc 11 91234-5678", "tel:+551131234567;ext=9"
    ])
    func extraText(raw: String) throws {
        #expect(try pick([ImportPhoneNumber(raw)]) == .invalid(.phoneExtraText))
        #expect(try pick([ImportPhoneNumber(raw, isMobile: true), ImportPhoneNumber("(21) 99888-7766")])
            == .invalid(.phoneExtraText), "another number of the contact never stands in for it")
    }

    @Test("A valid mobile wins over a landline with an extension, which was never the one she wants")
    func mobileBeatsLandlineWithExtension() throws {
        let numbers = [ImportPhoneNumber("3123-4567 ramal 9"), ImportPhoneNumber("(11) 98765-4321", isMobile: true)]
        #expect(try pick(numbers) == .valid("+5511987654321"))
    }

    @Test("A number a spreadsheet turned into a quantity is refused with its own reason", arguments: [
        ("5.51199E+12", "BR"), ("5,51199E+12", "BR"), ("1.1987654321E10", "BR"), ("11987654321.0", "BR"),
        ("0212345678.0", "IT"), ("0301234567.0", "DE"), ("٥٫٥١١٩E+١٢", "AE")
    ])
    func spreadsheetDamage(raw: String, region: String) throws {
        #expect(try pick([ImportPhoneNumber(raw)], region: region) == .invalid(.phoneSpreadsheet))
    }

    @Test("A zero the spreadsheet lost is not put back")
    func lostZero() throws {
        #expect(try pick([ImportPhoneNumber("212345678")], region: "IT") == .invalid(.invalidPhone))
    }

    @Test("Without the phone rules the row waits, and says the number was not checked")
    func noEngine() throws {
        #expect(try pick([ImportPhoneNumber("(11) 98765-4321")], phones: FakePhoneParsing())
            == .invalid(.phoneNotChecked))
    }

    @Test("Marks, a fullwidth plus and other digits keep the number they had", arguments: [
        "\u{2066}+33 6 12 34 56 78\u{2069}", "\u{FF0B}33 6 12 34 56 78", "tel:+33-6-12-34-56-78", "+٣٣ ٦ ١٢ ٣٤ ٥٦ ٧٨"
    ])
    func french(raw: String) throws {
        #expect(try pick([ImportPhoneNumber(raw)]) == .valid("+33612345678"))
    }

    // MARK: - Cells

    @Test("A cell with several numbers is split on slashes, semicolons, bars, commas and line breaks")
    func splitCells() {
        let cell = "11 98765-4321 / 21 99888-7766; 31 98877-6655 | 41 3333-4444, 51 2222-3333\n61 1111-2222"

        let numbers = ImportPhoneRules.numbers(inCell: cell).map { $0.raw.trimmingCharacters(in: .whitespaces) }

        #expect(numbers == [
            "11 98765-4321", "21 99888-7766", "31 98877-6655", "41 3333-4444", "51 2222-3333", "61 1111-2222"
        ])
    }

    @Test("A number written with its own punctuation stays one number")
    func punctuationStays() {
        #expect(ImportPhoneRules.numbers(inCell: "+55 (11) 98765-4321").count == 1)
        #expect(ImportPhoneRules.numbers(inCell: "").isEmpty)
    }

    @Test("A few digits after a comma or a semicolon stay with their number", arguments: [
        "11 3123-4567,9", "11 3123-4567;9", "11 3123-4567, ramal 12", "11 3123-4567,,9", "11 3123-4567, ,9",
        "11 3123-4567,\n9", "11 3123-4567,٩"
    ])
    func extensionStays(cell: String) {
        #expect(ImportPhoneRules.numbers(inCell: cell) == [ImportPhoneNumber(cell)])
    }

    @Test("Five digits or more after a comma, or any after a slash, are a number of their own")
    func separateNumbers() {
        #expect(ImportPhoneRules.numbers(inCell: "11 3123-4567,12345").count == 2)
        #expect(ImportPhoneRules.numbers(inCell: "11 3123-4567/68").count == 2)
        #expect(ImportPhoneRules.numbers(inCell: "9,11 3123-4567").count == 2, "nothing before it to stay with")
        #expect(ImportPhoneRules.numbers(inCell: "11 3123-4567,").count == 1)
        #expect(ImportPhoneRules.numbers(inCell: " ; , ").isEmpty)
    }

    @Test("A damaged number is not cut at its decimal comma")
    func scientificCell() {
        #expect(ImportPhoneRules.numbers(inCell: "5,51199E+12") == [ImportPhoneNumber("5,51199E+12")])
    }

    @Test("A Windows line break between numbers is a separator too")
    func crlf() {
        #expect(ImportPhoneRules.numbers(inCell: "11 98765-4321\r\n21 99888-7766").count == 2)
    }

    // MARK: - Looks like a phone

    @Test("What looks like a phone number", arguments: [
        "+55 11 98765-4321", "(11) 98765-4321", "11987654321", "912 345 678", "+1 (415) 555-2671", "0412 345 678",
        "٠٥٠ ١٢٣ ٤٥٦٧", "९८७६५ ४३२१०", "5.51199E+12", "5,51199E+12", "11987654321.0"
    ])
    func looksLikePhone(value: String) {
        #expect(ImportPhoneRules.looksLikePhone(value))
    }

    @Test("What does not",
          arguments: ["", "Ana Costa", "ana@example.com", "123", "1234567890123456", "12/03/2026x", "Rua 7", "2E3",
                      "1E+99"])
    func doesNotLookLikePhone(value: String) {
        #expect(!ImportPhoneRules.looksLikePhone(value))
    }
}
