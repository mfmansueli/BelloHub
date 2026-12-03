//
//  RecordChangeWordingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RecordChangeWording")
struct RecordChangeWordingTests {
    private let now = TestClock.now

    private func formatters(_ locale: String) -> Formatters {
        Formatters(locale: Locale(identifier: locale), timeZone: TestClock.saoPaulo, currencyCode: "BRL")
    }

    private func detail(_ change: RecordChange, _ locale: String = "en") -> String {
        BidiIsolate.strip(RecordChangeWording.detail(change, formatters: formatters(locale), now: now))
    }

    @Test("The title names the client, the detail says from what to what, then the answer's day")
    func asDrawn() {
        let change = makeChange(
            name: "Rotina em casa", from: "Sabonete suave e protetor solar todo dia",
            to: "Sabonete suave; protetor solar quase nunca", at: now, isFromAnswer: true
        )
        let locale = Locale(identifier: "pt-BR")
        #expect(BidiIsolate.strip(RecordChangeWording.title(change, firstName: "Marina", locale: locale))
            == "Sobre Marina mudou")
        #expect(detail(change, "pt-BR") == "Rotina em casa, de “Sabonete suave e protetor solar todo dia” para "
            + "“Sabonete suave; protetor solar quase nunca” · resposta de hoje")
    }

    @Test("A field of the visits is not About: the title says so")
    func betweenVisits() {
        var change = makeChange(at: now)
        change.visitID = UUID()
        let title = RecordChangeWording.title(change, firstName: "Marina", locale: Locale(identifier: "en"))
        #expect(title == "Changed between visits")
    }

    @Test("A change that came from no answer ends with its day; another day is a short date, never yesterday")
    func days() {
        let yesterday = TestClock.days(-1)
        let day = formatters("en").recentDate(yesterday, now: now)
        #expect(detail(makeChange(at: yesterday))
            == "Home routine, from “Gentle soap” to “Gentle soap; sunscreen” · \(day)")
        #expect(detail(makeChange(at: now)).hasSuffix(" · today"))
        #expect(detail(makeChange(at: yesterday, isFromAnswer: true)).hasSuffix(" · from an answer, \(day)"))
    }

    @Test("A field that had nothing starts from empty, with no empty quotes")
    func fromEmpty() {
        #expect(detail(makeChange(from: "", to: "SPF", at: now, isFromAnswer: true))
            == "Home routine, from empty to “SPF” · from an answer, today")
    }

    @Test("VoiceOver reads the whole sentence with no quotes, dot or isolate marks, in every language",
          arguments: AppLocalization.allCases)
    func spoken(localization: AppLocalization) {
        let formatters = formatters(localization.rawValue)
        for from in ["Gentle soap", ""] {
            let spoken = RecordChangeWording.spoken(
                makeChange(from: from, to: "SPF", at: now, isFromAnswer: true), firstName: "Marina",
                formatters: formatters, now: now
            )
            for part in ["Marina", "Home routine", from, "SPF"] where !part.isEmpty {
                #expect(spoken.contains(part))
            }
            #expect(!spoken.contains { "“”„«»·→\u{2066}\u{2068}\u{2069}".contains($0) })
        }
    }

    @Test("The spoken sentence in English")
    func spokenEnglish() {
        let spoken = RecordChangeWording.spoken(
            makeChange(at: now, isFromAnswer: true), firstName: "Marina", formatters: formatters("en"), now: now
        )
        #expect(spoken == "About Marina changed, Home routine, from Gentle soap to Gentle soap; sunscreen, "
            + "from an answer, today")
    }
}
