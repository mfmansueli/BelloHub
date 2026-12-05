//
//  RecoveryWordsPresentationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RecoveryWordsPresentation")
struct RecoveryWordsPresentationTests {
    private static let localizations = AppLocalization.allCases.map(\.rawValue)

    @Test("A masked word is said to be hidden, never as dots, in every localization", arguments: localizations)
    func maskedWordIsSpoken(id: String) throws {
        let locale = Locale(identifier: id)
        let cells = RecoveryWordsPresentation.cells(nil)

        #expect(cells.count == RecoveryPhrase.wordCount)
        let spoken = cells.map { $0.spokenText(in: locale) }
        #expect(Set(spoken).count == cells.count, "each word says its place: \(spoken)")
        for label in spoken {
            #expect(!label.contains("•") && !label.contains("·"), "\(id): \(label)")
            #expect(!label.contains("recoveryKey."), "\(id): \(label) has no translation")
        }
    }

    @Test("A revealed word is read with its number")
    func revealedWordIsSpoken() {
        let cell = RecoveryWordsPresentation.Cell(position: 3, text: "mountain", isMasked: false)

        #expect(cell.spokenText(in: Locale(identifier: "en")) == "3, mountain")
    }
}
