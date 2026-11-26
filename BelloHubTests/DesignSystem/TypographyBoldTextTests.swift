//
//  TypographyBoldTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// Bold Text with the bundled fonts (D34, accessibility-excellence.md section 2.2): the system bolds only San
/// Francisco, so `TypographyToken` steps the weight itself.
@Suite("Typography with Bold Text")
struct TypographyBoldTextTests {
    @Test("Bold Text steps every weight one notch up, as the system does",
          arguments: [(Font.Weight.regular, Font.Weight.semibold), (.medium, .semibold), (.semibold, .bold),
                      (.bold, .heavy), (.light, .medium), (.heavy, .black), (.black, .black)])
    func weightLadder(from weight: Font.Weight, to expected: Font.Weight) {
        #expect(TypographyToken.boldTextWeight(for: weight) == expected)
    }

    @Test("Interface text becomes semibold, strong text bold and Fraunces headings semibold")
    func resolvedFonts() {
        let sans = FontRegistry.sansFamily
        let serif = FontRegistry.serifFamily

        #expect(Typography.body.font(legibilityWeight: .bold)
            == Font.custom(sans, size: 17, relativeTo: .body).weight(.semibold))
        #expect(Typography.bodyStrong.font(legibilityWeight: .bold)
            == Font.custom(sans, size: 17, relativeTo: .body).weight(.bold))
        #expect(Typography.title.font(legibilityWeight: .bold)
            == Font.custom(serif, size: 28, relativeTo: .title).weight(.semibold))
    }

    @Test("Without Bold Text every token keeps its own weight")
    func regularLegibility() {
        for token in [Typography.body, Typography.bodyStrong, Typography.caption, Typography.screenTitle] {
            #expect(token.font(legibilityWeight: .regular) == token.font())
            #expect(token.font(legibilityWeight: nil) == token.font())
        }
    }

    @Test("A token changed in place keeps the change under Bold Text")
    func derivedTokens() {
        let mono = Typography.title.monospacedDigit()
        #expect(mono.monospacedDigits)
        #expect(mono.font(legibilityWeight: .bold) != Typography.title.font(legibilityWeight: .bold))
        #expect(Typography.meta.weight(.semibold) == Typography.metaStrong)
    }

    @Test("Text drawn with a token really is heavier with Bold Text on")
    @MainActor
    func renderedTextIsHeavier() throws {
        FontRegistry.registerAll()
        let regular = try #require(inkCoverage(Self.sample(bold: false)))
        let bold = try #require(inkCoverage(Self.sample(bold: true)))

        // Semibold DM Sans covers about a quarter more pixels than regular; 10 % is a margin for antialiasing.
        #expect(bold > regular * 1.1, "Bold Text did not make the text heavier: \(regular) vs \(bold)")
    }

    @MainActor
    private static func sample(bold: Bool) -> some View {
        Text(verbatim: "Hamburgefonstiv 0123")
            .font(Typography.body)
            .foregroundStyle(Color.black)
            .frame(width: 320, height: 40)
            .background(Color.white)
            .transformEnvironment(\.legibilityWeight) { if bold { $0 = .bold } }
            .environment(\.dynamicTypeSize, .large)
    }

    /// How many pixels of the rendering are dark.
    @MainActor
    private func inkCoverage(_ view: some View) -> Double? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        guard let image = renderer.cgImage, let data = image.dataProvider?.data as Data? else { return nil }
        let bytesPerPixel = image.bitsPerPixel / 8
        var dark = 0
        for offset in stride(from: 0, to: data.count, by: bytesPerPixel) where data[offset] < 128 { dark += 1 }
        return Double(dark)
    }
}
