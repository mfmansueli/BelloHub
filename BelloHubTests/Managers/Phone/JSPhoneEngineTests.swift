//
//  JSPhoneEngineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Every row of the shared fixtures through the engine as the app runs it. Each test is one kind of row, and a failure
/// names the row.
@Suite("JSPhoneEngine, shared fixtures")
struct JSPhoneEngineTests {
    private let engine = JSPhoneEngine.shared

    @Test("The fixtures are of this engine, and the code list is of the same metadata")
    func versions() throws {
        let file = try PhoneFixtureFile.load()

        #expect(engine.versions()
            == PhoneEngineVersions(engine: file.engine, metadata: file.metadata, rules: file.rules))
        #expect(PhoneCallingCodes.metadataVersion == file.metadata)
        #expect(file.cases.count > 1_000)
        let known: Set = ["identity", "plan", "equal", "structure", "asYouType", "editing"]
        #expect(Set(file.cases.map(\.kind)) == known, "a new kind of row needs a test here")
    }

    @Test("What is typed is read as the same number on every side, or refused", arguments: ["identity", "plan"])
    func parse(kind: String) throws {
        let noCountry = try PhoneFixtureFile.idsWithNoCountry()
        for row in try PhoneFixtureFile.rows(kind) {
            let input = try #require(row.input)
            switch engine.parse(input, country: row.region, purpose: row.purpose) {
            case .success(let number):
                #expect(row.ok == true && number.e164 == row.e164, "\(row.id)")
                if row.country != nil || noCountry.contains(row.id) {
                    #expect(number.country == row.country, "\(row.id)")
                }
                if let numberKind = row.numberKind { #expect(number.kind.rawValue == numberKind, "\(row.id)") }
                if let national = row.national { #expect(number.national == national, "\(row.id)") }
                if let international = row.international {
                    #expect(number.international == international, "\(row.id)")
                }
            case .failure(let failure):
                #expect(row.ok == false, "\(row.id) was refused: \(failure.reason)")
                if let reason = row.reason { #expect(failure.reason.rawValue == reason, "\(row.id)") }
            }
        }
    }

    @Test("Two texts are the same number only when both are read as it")
    func equal() throws {
        for row in try PhoneFixtureFile.rows("equal") {
            let (first, second) = (try #require(row.first), try #require(row.second))
            let answer = engine.same(
                PhoneEntry(try #require(first[0]), country: first[1]),
                PhoneEntry(try #require(second[0]), country: second[1]), purpose: row.purpose
            )
            #expect(answer == row.result, "\(row.id)")
        }
    }

    @Test("A number typed digit by digit shows the grouping of its country")
    func asYouType() throws {
        for row in try PhoneFixtureFile.rows("asYouType") {
            for step in try #require(row.steps) {
                var text = ""
                for character in step[0] {
                    text = engine.edit(PhoneEditRequest(
                        text: text, start: text.utf16.count, end: text.utf16.count, replacement: String(character),
                        action: .insert, country: row.region, chosen: true
                    )).text
                }
                #expect(text == step[1], "\(row.id)")
            }
        }
    }

    @Test("Every edit leaves the text, the caret and the country where they should be")
    func editing() throws {
        for row in try PhoneFixtureFile.rows("editing") {
            let before = PhoneMarkedText(try #require(row.before))
            // Two steps: one `#require` inside another does not compile.
            let actionName = try #require(row.action)
            let action = try #require(PhoneEditAction(rawValue: actionName))
            let replacement = try #require(row.replacement)
            let whole = action == .replaceAll ? PhoneMarkedText(replacement) : nil
            let answer = engine.edit(PhoneEditRequest(
                text: before.text, start: whole?.start ?? before.start, end: whole?.end ?? before.end,
                replacement: whole?.text ?? replacement, action: action, country: row.country,
                chosen: try #require(row.chosen as Bool?), suggested: row.suggested
            ))
            #expect(PhoneMarkedText(text: answer.text, start: answer.start, end: answer.end)
                == PhoneMarkedText(try #require(row.after)), "\(row.id)")
            #expect(answer.country == row.countryAfter && answer.chosen == row.chosenAfter, "\(row.id)")
            #expect(answer.isInternational == row.isInternational, "\(row.id)")
        }
    }

    @Test("The countries are the metadata's, each with an assigned code, and every preset is one of them")
    func countries() throws {
        let countries = engine.countries()

        #expect(countries.count == 245 && Set(countries.map(\.code)).count == 245)
        #expect(countries.allSatisfy { PhoneCallingCodes.geographic.contains($0.callingCode) })
        for preset in try RegionCatalogTests.bundled().presets {
            #expect(countries.contains(PhoneCountry(code: preset.code, callingCode: preset.callingCode)))
        }
    }

    @Test("The example of every preset is a number of that country")
    func examples() throws {
        for preset in try RegionCatalogTests.bundled().presets {
            for line in PhoneLine.allCases {
                let example = try #require(engine.example(country: preset.code, line: line))
                let number = try engine.parse(example, country: preset.code, purpose: .client).get()
                #expect(number.callingCode == preset.callingCode, "\(preset.code)")
            }
        }
        #expect(engine.example(country: "ZZ", line: .mobile) == nil)
    }

    @Test("A shared code names no country by itself, and a wrong shape has no display")
    func format() {
        #expect(engine.format("+5511912345678")?.country == "BR")
        #expect(engine.format("+447700900123")?.country == nil)
        for wrong in ["", "+", "+0123456789", "+99912345678", "+55119123456789012", "11 91234-5678"] {
            #expect(engine.format(wrong) == nil, "\(wrong)")
        }
    }

    // MARK: - Many at once

    @Test("Many tasks at once get the right answers")
    func concurrency() async {
        await withTaskGroup(of: Bool.self) { group in
            for index in 0..<300 {
                let digits = String(format: "%04d", index)
                group.addTask { [engine] in
                    let parsed = engine.parse("(11) 9\(digits)-\(digits)", country: "BR", purpose: .client)
                    let shown = engine.format("+55119\(digits)\(digits)")
                    let edited = engine.edit(PhoneEditRequest(
                        text: "119\(digits)", start: 7, end: 7, replacement: digits, action: .insert, country: "BR",
                        chosen: true
                    ))
                    return (try? parsed.get().e164) == "+55119\(digits)\(digits)"
                        && shown?.national == "(11) 9\(digits)-\(digits)"
                        && edited.text == "(11) 9\(digits)-\(digits)"
                }
            }
            for await isRight in group { #expect(isRight) }
        }
    }

    @Test("Engines made at the same time do not mix")
    func separateEngines() async {
        await withTaskGroup(of: PhoneEngineVersions?.self) { group in
            for _ in 0..<4 { group.addTask { JSPhoneEngine().versions() } }
            for await versions in group { #expect(versions == engine.versions()) }
        }
    }

    // MARK: - Time

    /// A wide limit: the simulator runs a Debug build beside the rest of the suite. The iPhone's limits (D154) are
    /// measured with `-uiPhoneEngineMeasure`.
    @Test("1,000 different numbers are formatted in under two seconds of CPU time", arguments: ["+55119", "+1415"])
    func thousandFormats(start: String) {
        _ = engine.versions()
        let length = start == "+1415" ? 7 : 8
        let numbers = (0..<1_000).map { start + String(format: "%0\(length)d", 2_000_000 + $0) }

        var shown: [PhoneDisplay?] = []
        let elapsed = CPUTime.measure { shown = numbers.map(engine.format) }

        #expect(shown.allSatisfy { $0 != nil })
        #expect(elapsed < .seconds(2), "took \(elapsed)")
    }

    @Test("A huge paste is refused at once and kept in the field")
    func hugePaste() {
        let huge = String(repeating: "1234567890", count: 10_000)

        var refused: PhoneFailureReason?
        let elapsed = CPUTime.measure {
            if case .failure(let failure) = engine.parse(huge, country: "BR", purpose: .client) {
                refused = failure.reason
            }
        }

        #expect(refused == .inputTooLong)
        #expect(elapsed < .milliseconds(200), "took \(elapsed)")
        let edited = engine.edit(PhoneEditRequest(
            text: "", start: 0, end: 0, replacement: huge, action: .paste, country: "BR", chosen: false
        ))
        #expect(edited.text == huge)
    }
}
