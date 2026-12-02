//
//  PostTextFitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing
import UIKit

@MainActor
@Suite("PostTextFit")
struct PostTextFitTests {
    private nonisolated static let names = [
        "Limpeza de pele profunda", "Micropigmentação de sobrancelhas fio a fio com retoque",
        "Gesichtstiefenreinigung", "Dermaplaning-Gesichtsbehandlung mit Feuchtigkeitsmaske",
        "Wimpernverlängerungsauffüllbehandlung", "تنظيف عميق للبشرة", "गहरी चेहरे की सफ़ाई"
    ]

    @Test("A name of any language takes a size at which it fits whole, in every format", arguments: names)
    func names(name: String) {
        FontRegistry.registerAll()
        for format in PostFormat.allCases {
            for template in PostTemplate.allCases {
                let room = PostLayout.make(template, format: format, photoCount: 4).title.size
                let size = PostTextFit.size(
                    for: name, in: room, sizes: PostTypography.titleSizes, maxLines: 3,
                    font: PostTypography.measuredTitle
                )
                #expect(PostTextFit.fits(
                    name, in: room, font: PostTypography.measuredTitle(size), maxLines: 3
                ), "\(name) at \(size) in \(room)")
            }
        }
    }

    @Test("A word wider than its place does not fit, however tall the place is")
    func wideWord() {
        FontRegistry.registerAll()
        let font = PostTypography.measuredTitle(80)
        let room = CGSize(width: 300, height: 2_000)
        #expect(!PostTextFit.fits("Gesichtstiefenreinigung", in: room, font: font, maxLines: 9))
    }

    @Test("A short name takes the largest size")
    func short() {
        FontRegistry.registerAll()
        let size = PostTextFit.size(
            for: "Peeling", in: CGSize(width: 952, height: 232), sizes: PostTypography.titleSizes, maxLines: 3,
            font: PostTypography.measuredTitle
        )
        #expect(size == PostTypography.titleSizes[0])
    }

    @Test("The measured fonts are the bundled ones")
    func fonts() {
        FontRegistry.registerAll()
        #expect(PostTypography.measuredTitle(40).familyName == FontRegistry.serifFamily)
        #expect(PostTypography.measuredText(40).familyName == FontRegistry.sansFamily)
    }
}
