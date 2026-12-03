//
//  QuickReplyWordsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// She reads and types the words of a message in her language; the message keeps the same tokens in every language.
@Suite("QuickReplyWords")
struct QuickReplyWordsTests {
    private let portuguese = AppLocalization.ptBR.locale

    @Test("A message shows its words in her language and keeps the tokens")
    func portugueseWords() {
        let stored = "Oi, {name}! Seu {service} é em {date}, às {time}. {link}"
        let shown = QuickReplyWords.shown(stored, in: portuguese)
        #expect(shown == "Oi, {Nome}! Seu {Serviço} é em {Data}, às {Hora}. {Seu link}")
        #expect(QuickReplyWords.stored(shown, in: portuguese) == stored)
    }

    @Test("Every word has its own name in every language, with no brace and never another word's token",
          arguments: AppLocalization.allCases)
    func labels(localization: AppLocalization) {
        let labels = QuickReplyVariable.allCases.map { $0.label(in: localization.locale) }
        #expect(Set(labels.map { $0.lowercased() }).count == labels.count, "\(localization.rawValue): \(labels)")
        for (variable, label) in zip(QuickReplyVariable.allCases, labels) {
            #expect(!label.isEmpty && !label.contains(where: { "{}.\n".contains($0) }), "\(localization.rawValue)")
            let taken = QuickReplyVariable(rawValue: label.lowercased())
            #expect(taken == nil || taken == variable, "\(localization.rawValue): \(label) is the token of another")
        }
    }

    @Test("Every ready-made message comes back exactly as it was, whatever language she reads it in",
          arguments: AppLocalization.allCases)
    func roundTrip(localization: AppLocalization) {
        for builtIn in BuiltInQuickReply.allCases {
            for language in [localization, .ptBR, .en] {
                let stored = builtIn.text(in: language)
                let shown = QuickReplyWords.shown(stored, in: localization.locale)
                #expect(QuickReplyWords.stored(shown, in: localization.locale) == stored)
                #expect(QuickReplyRenderer.words(in: stored).allSatisfy { word in
                    let same = QuickReplyVariable(rawValue: word)?.label(in: localization.locale) == word
                    return same || !shown.contains("{\(word)}")
                }, "\(localization.rawValue) \(builtIn): \(shown)")
            }
        }
    }

    @Test("What she types by hand is recognized: capitals, accents, spaces and the English token", arguments: [
        ("{nome}", "{name}"), ("{SERVICO}", "{service}"), ("{ Seu link }", "{link}"), ("{name}", "{name}"),
        ("{Name}", "{name}"), ("{apelido}", "{apelido}"), ("{1} {} {", "{1} {} {")
    ])
    func typed(typed: String, stored: String) {
        #expect(QuickReplyWords.stored(typed, in: portuguese) == stored)
    }

    @Test("A word the app does not know stays as she wrote it")
    func unknown() {
        #expect(QuickReplyWords.shown("{apelido}", in: portuguese) == "{apelido}")
    }
}
