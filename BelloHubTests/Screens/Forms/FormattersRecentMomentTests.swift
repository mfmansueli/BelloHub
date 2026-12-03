//
//  FormattersRecentMomentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Formatters: recent moment")
struct FormattersRecentMomentTests {
    /// 2027-01-15 12:00 in São Paulo.
    private let now = Date(timeIntervalSince1970: 1_800_025_200)

    private func formatters(_ locale: String, zone: String = "America/Sao_Paulo") throws -> Formatters {
        Formatters(
            locale: Locale(identifier: locale), timeZone: try #require(TimeZone(identifier: zone)), currencyCode: "BRL"
        )
    }

    @Test("Today and yesterday are said in words, any other day as a date")
    func words() throws {
        let formatters = try formatters("pt-BR")
        #expect(formatters.recentMoment(now.addingTimeInterval(-3_600), now: now) == "Hoje, 11:00")
        #expect(formatters.recentMoment(now.addingTimeInterval(-86_400), now: now) == "Ontem, 12:00")
        #expect(!formatters.recentMoment(now.addingTimeInterval(-3 * 86_400), now: now).contains("Hoje"))
        #expect(formatters.recentMoment(now.addingTimeInterval(-3 * 86_400), now: now).hasSuffix(", 12:00"))
    }

    @Test("Inside a sentence the word starts small")
    func midSentence() throws {
        #expect(try formatters("pt-BR").recentMoment(now, now: now, midSentence: true) == "hoje, 12:00")
    }

    @Test("Alone in a sentence: today in small letters, any other day as a date, yesterday too")
    func todayOrDate() throws {
        let formatters = try formatters("pt-BR")
        let yesterday = now.addingTimeInterval(-86_400)
        #expect(formatters.todayOrRecentDate(now, now: now) == "hoje")
        #expect(formatters.todayOrRecentDate(yesterday, now: now) == formatters.recentDate(yesterday, now: now))
    }

    @Test("The day is the business one: the same instant is today in one zone and yesterday in another")
    func businessZone() throws {
        let instant = now.addingTimeInterval(-13 * 3_600)
        #expect(try formatters("pt-BR").recentMoment(instant, now: now) == "Ontem, 23:00")
        #expect(try formatters("pt-BR", zone: "Europe/Rome").recentMoment(instant, now: now) == "Hoje, 03:00")
    }

    @Test("Every language has its own word for today", arguments: AppLocalization.allCases)
    func everyLanguage(localization: AppLocalization) throws {
        let formatters = try formatters(localization.rawValue)
        let today = formatters.recentMoment(now, now: now)
        let older = formatters.recentMoment(now.addingTimeInterval(-3 * 86_400), now: now)
        #expect(today != formatters.recentDate(now, now: now) + ", " + formatters.time(now))
        #expect(older == formatters.recentDate(now.addingTimeInterval(-3 * 86_400), now: now) + ", "
            + formatters.time(now.addingTimeInterval(-3 * 86_400)))
    }
}
