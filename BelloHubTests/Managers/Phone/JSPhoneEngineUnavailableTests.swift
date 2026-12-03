//
//  JSPhoneEngineUnavailableTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import os
import Testing

/// The engine's files are missing or broken: every call answers, nothing is blocked and no text is lost.
@Suite("JSPhoneEngine without its files")
struct JSPhoneEngineUnavailableTests {
    private final class BundleToken {}

    private static let broken: [JSPhoneEngine] = [
        JSPhoneEngine { nil },
        JSPhoneEngine { PhoneEngineFiles(script: "not a program (", data: "{}") },
        JSPhoneEngine { PhoneEngineFiles(script: "var other = 1", data: "{}") },
        // The right program with the data of another version.
        JSPhoneEngine { PhoneEngineFiles.bundled().map { PhoneEngineFiles(script: $0.script, data: "{}") } }
    ]

    @Test("The app's bundle has the files, and another bundle does not")
    func files() {
        #expect(PhoneEngineFiles.bundled() != nil)
        #expect(PhoneEngineFiles.bundled(in: Bundle(for: BundleToken.self)) == nil)
    }

    @Test("It says it cannot check, and shows the text", arguments: broken.indices)
    func answers(index: Int) {
        let engine = Self.broken[index]

        #expect(engine.versions() == nil && engine.countries().isEmpty)
        #expect(engine.parse("11 91234-5678", country: "BR", purpose: .client)
            == .failure(PhoneParseFailure(.engineUnavailable)))
        #expect(engine.format("+5511912345678") == nil && engine.example(country: "BR", line: .mobile) == nil)
        let entry = PhoneEntry("11 91234-5678", country: "BR")
        #expect(engine.same(entry, entry, purpose: .client) == .engineUnavailable)
        let edited = engine.edit(PhoneEditRequest(
            text: "11 9", start: 4, end: 4, replacement: "1", action: .insert, country: "BR", chosen: true
        ))
        #expect(edited.text == "11 91" && edited.start == 5 && edited.country == "BR" && edited.chosen)
    }

    @Test("A load that failed is tried again by the next call, but not by each call of a long list")
    func triesAgain() {
        let start = ContinuousClock.now
        let state = OSAllocatedUnfairLock(initialState: (loads: 0, works: false, now: start))
        let engine = JSPhoneEngine(
            files: {
                let works = state.withLock { state in
                    state.loads += 1
                    return state.works
                }
                return works ? PhoneEngineFiles.bundled() : nil
            },
            now: { state.withLock { $0.now } }
        )
        func parse() -> String? {
            try? engine.parse("11 91234-5678", country: "BR", purpose: .client).get().e164
        }

        for _ in 0..<50 { #expect(parse() == nil) }
        #expect(state.withLock { $0.loads } == 1, "an import of many rows does not load again for each one")

        state.withLock { state in
            state.works = true
            state.now += JSPhoneEngine.pauseAfterFailure
        }
        #expect(parse() == "+5511912345678", "Try again does load it")
        #expect(parse() == "+5511912345678")
        #expect(state.withLock { $0.loads } == 2, "once it is there it stays")
    }

    @Test("A stored number is shown with its plus, its code and groups of three; links still know its shape")
    func formatter() {
        let formatter = PhoneFormatter(phones: JSPhoneEngine { nil })

        #expect(formatter.international("+5511912345678") == "+55 119 123 456 78")
        #expect(formatter.national("+31612345678") == "612 345 678")
        #expect(formatter.international("as typed") == "as typed" && formatter.international("").isEmpty)
        #expect(PhoneShape.isCanonical("+5511912345678"))
    }
}
