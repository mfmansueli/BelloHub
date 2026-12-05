//
//  QuickReplyRendererTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("QuickReplyRenderer")
struct QuickReplyRendererTests {
    /// Thursday 2026-10-01 at 15:00 in São Paulo.
    private let visit = TestClock.date("2026-10-01 15:00")

    private func formatters(_ localeID: String = "en_US") -> Formatters {
        Formatters(locale: Locale(identifier: localeID), timeZone: TestClock.saoPaulo, currencyCode: "BRL")
    }

    private var values: QuickReplyValues {
        QuickReplyValues(name: "Ana", service: "Glow Facial", startsAt: visit, link: "https://bellohub.app/maria")
    }

    @Test("Every word is filled in, with the locale's date and time")
    func fillsEveryWord() {
        let text = "Hi {name}! Your {service} is on {date} at {time}. Change it: {link}"
        let result = QuickReplyRenderer.render(text, values: values, formatters: formatters())
        // The 12-hour clock puts a narrow no-break space before PM; compare with a plain one.
        #expect(result.replacingOccurrences(of: "\u{202F}", with: " ")
            == "Hi Ana! Your Glow Facial is on Thursday, October 1 at 3:00 PM. Change it:\nhttps://bellohub.app/maria")
    }

    @Test("The link stands on its own line, whatever the text around it, so the chat makes it a link")
    func linkOnItsOwnLine() {
        let glued = QuickReplyRenderer.render(
            "Reply YES to confirm or use {link} to change it.", values: values, formatters: formatters()
        )
        #expect(glued == "Reply YES to confirm or use\nhttps://bellohub.app/maria\nto change it.")
        let last = QuickReplyRenderer.render("Book here: {link}.", values: values, formatters: formatters())
        #expect(last == "Book here:\nhttps://bellohub.app/maria")
        let alone = QuickReplyRenderer.render("Book here:\n{link}\nSee you!", values: values, formatters: formatters())
        #expect(alone == "Book here:\nhttps://bellohub.app/maria\nSee you!")
    }

    @Test("Dates and times follow the business locale", arguments: [
        ("pt_BR", "quinta-feira, 1 de outubro", "15:00"),
        ("de_DE", "Donnerstag, 1. Oktober", "15:00"),
        ("es_ES", "jueves, 1 de octubre", "15:00"),
        ("en_GB", "Thursday 1 October", "15:00")
    ])
    func localeDatesAndTimes(localeID: String, date: String, time: String) {
        let result = QuickReplyRenderer.render("{date}|{time}", values: values, formatters: formatters(localeID))
        #expect(result == "\(date)|\(time)")
    }

    @Test("The same word can appear twice")
    func repeats() {
        #expect(QuickReplyRenderer.render("{name} and {name}", values: values, formatters: formatters())
            == "Ana and Ana")
    }

    @Test("A word with no value is left as written, so she sees the gap")
    func missingValues() {
        let partial = QuickReplyValues(name: "Ana")
        let result = QuickReplyRenderer.render("Hi {name}, {service} at {time}: {link}", values: partial,
            formatters: formatters())
        #expect(result == "Hi Ana, {service} at {time}: {link}")
    }

    @Test("Unknown words and stray braces are sent as written")
    func unknownWords() {
        let text = "Hi {name}! {unknown} { name } {1} {}"
        #expect(QuickReplyRenderer.render(text, values: values, formatters: formatters())
            == "Hi Ana! {unknown} { name } {1} {}")
    }

    @Test("A value that contains a word in braces is not filled in again")
    func noRecursion() {
        let tricky = QuickReplyValues(name: "{service}", service: "Glow Facial")
        #expect(QuickReplyRenderer.render("Hi {name}", values: tricky, formatters: formatters()) == "Hi {service}")
    }

    @Test("Text without words comes back unchanged, including line breaks and emoji")
    func plainText() {
        let text = "Hello 🌸\nSee you soon."
        #expect(QuickReplyRenderer.render(text, values: values, formatters: formatters()) == text)
        #expect(QuickReplyRenderer.render("", values: values, formatters: formatters()).isEmpty)
    }

    @Test("In a right-to-left language every filled value is isolated")
    func bidi() {
        let result = QuickReplyRenderer.render(
            "{name} {service} {date} {time} {link}", values: values, formatters: formatters("ar_SA"), isolates: true
        )
        #expect(result.contains("\u{2068}Ana\u{2069}"))
        #expect(result.contains("\u{2068}Glow Facial\u{2069}"))
        // The link is never isolated: it stands on its own line (ClientLinkText).
        #expect(result.contains("\nhttps://bellohub.app/maria"))
        #expect(!result.contains("\u{2066}https://"))
        #expect(result.contains("\u{2066}"))
        let plain = QuickReplyRenderer.render("{name}", values: values, formatters: formatters("ar_SA"))
        #expect(plain == "Ana")
    }

    @Test("The words in a message are listed once each, known or not")
    func wordsInText() {
        let text = "{name} {foo} {name} {link} {bar}"
        #expect(QuickReplyRenderer.words(in: text) == ["name", "foo", "link", "bar"])
        #expect(QuickReplyRenderer.unknownWords(in: text) == ["foo", "bar"])
        #expect(QuickReplyRenderer.unknownWords(in: "Hi {name} {service} {date} {time} {link}").isEmpty)
    }

    @Test("A word it does not know is reported in any alphabet; signs in braces are not words")
    func unknownInAnyAlphabet() {
        #expect(QuickReplyRenderer.unknownWords(in: "{apelido da cliente} {الاسم} {1} { :) } {} {name}")
            == ["apelido da cliente", "الاسم"])
    }

    @Test("The variables are the ones the prototype lists, written in braces")
    func variables() {
        #expect(QuickReplyVariable.allCases.map(\.token)
            == ["{name}", "{service}", "{date}", "{time}", "{link}", "{address}", "{business}", "{aftercare}"])
    }

    // MARK: - {business}

    @Test("Her messages sign with her business, and with no name known the sign-off goes with its line")
    func business() {
        var signed = values
        signed.business = "Maria Beauty"
        let template = "Hi {name}!\n\nThank you,\n{business}"
        #expect(QuickReplyRenderer.render(template, values: signed, formatters: formatters())
            == "Hi Ana!\n\nThank you,\nMaria Beauty")
        for none in [nil, "", "  "] {
            signed.business = none
            #expect(QuickReplyRenderer.render(template, values: signed, formatters: formatters())
                == "Hi Ana!\n\nThank you,")
        }
    }

    // MARK: - {address}

    private let addressBlock =
        "Rua Augusta 1200\nSão Paulo 01304-001\nhttps://www.google.com/maps/search/?api=1&query=x"

    @Test("The address block stands on lines of its own")
    func addressOnItsOwnLines() {
        var withAddress = values
        withAddress.address = addressBlock
        let result = QuickReplyRenderer.render(
            "Hi {name}! See you {date}. {address} Reply YES.", values: withAddress, formatters: formatters()
        )
        #expect(result == "Hi Ana! See you Thursday, October 1.\n\(addressBlock)\nReply YES.")
    }

    @Test("Without an address the word disappears with its line, never left as written")
    func noAddress() {
        let template = "Hi {name}!\n{address}\nReply YES.\n{link}"
        #expect(QuickReplyRenderer.render(template, values: values, formatters: formatters())
            == "Hi Ana!\nReply YES.\nhttps://bellohub.app/maria")
        #expect(QuickReplyRenderer.render("Come to {address} soon", values: values, formatters: formatters())
            == "Come to soon")
        #expect(QuickReplyRenderer.withoutAddress("No word here.") == "No word here.")
    }

    // MARK: - No link (SET-08)

    @Test("Without a link, {link} goes with the words that only lead to it, and the rest stays")
    func withoutLink() {
        #expect(QuickReplyRenderer.withoutLink("Hi {name}! Book here:\n{link}\nSee you!") == "Hi {name}!\nSee you!")
        #expect(QuickReplyRenderer.withoutLink("Hi {name}, how are you? Tell me in one tap: {link}")
            == "Hi {name}, how are you?")
        #expect(QuickReplyRenderer.withoutLink("Hi {name}! Want me to save a time? {link}")
            == "Hi {name}! Want me to save a time?")
        #expect(QuickReplyRenderer.withoutLink("Please use your exclusive link:\n{link}\n\nThanks!") == "Thanks!")
        #expect(QuickReplyRenderer.withoutLink("مرحبًا {name}! للحجز:\n{link}") == "مرحبًا {name}!")
        #expect(QuickReplyRenderer.withoutLink("Hi {name}") == "Hi {name}", "no link, nothing changes")
    }

    @Test("Every built-in reply without a link keeps its greeting and never shows {link}",
          arguments: AppLocalization.allCases)
    func builtInsWithoutLink(localization: AppLocalization) {
        for reply in BuiltInQuickReply.allCases {
            let text = QuickReplyRenderer.withoutLink(reply.text(in: localization))
            #expect(!text.contains("{link}"), "\(localization.rawValue) \(reply.rawValue)")
            #expect(text.contains("{name}"), "\(localization.rawValue) \(reply.rawValue): \(text)")
        }
    }
}
