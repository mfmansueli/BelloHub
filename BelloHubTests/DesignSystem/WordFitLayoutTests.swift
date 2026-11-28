//
//  WordFitLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The profession grid (D115) keeps two columns while every word of every card fits a column whole: a card asks for its
/// longest word, never its whole line, and a word that cannot fit still sends the grid to one column.
@MainActor
@Suite("WordFitLayout")
struct WordFitLayoutTests {
    private func label(_ words: [CGFloat], lineHeight: CGFloat = 20) -> some View {
        WordFitLayout {
            Color.clear.frame(height: lineHeight)
            ForEach(Array(words.enumerated()), id: \.offset) { _, width in
                Color.clear.frame(width: width, height: lineHeight)
            }
        }
    }

    private func idealWidth(of view: some View) -> CGFloat {
        UIHostingController(rootView: view.fixedSize()).sizeThatFits(in: CGSize(width: 1000, height: 1000)).width
    }

    @Test("The ideal width is the widest word, rounded up")
    func widestWord() {
        #expect(WordFitLayout.widestWord([40, 60.2, 12]) == 61)
        #expect(WordFitLayout.widestWord([]) == 0)
        #expect(idealWidth(of: label([40, 90, 12])) == 90)
    }

    @Test("Words are split where a line may break")
    func words() {
        #expect(WordFitLayout.words(of: "Tatuagem / Micropigmentação") == ["Tatuagem", "/", "Micropigmentação"])
        #expect(WordFitLayout.words(of: "Barber") == ["Barber"])
    }

    @Test("In a grid: two columns while the widest word fits a column, one when it does not")
    func gridColumns() {
        func grid(_ widest: CGFloat) -> some View {
            FittingGrid(spacing: 8) { label([widest, 30]); label([50]) }
        }
        #expect(height(of: grid(140)) == 20, "146 pt columns hold a 140 pt word: one row")
        #expect(height(of: grid(200)) == 48, "a 200 pt word cannot fit a column: one card per row")
    }

    private func height(of view: some View) -> CGFloat {
        UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 300, height: CGFloat.infinity)).height
    }
}
