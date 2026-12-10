//
//  FileNameNormalizationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// The other Unicode names of a file (owner's forms, 2026-12-09: named on a Mac with a combining accent, stored on
/// his iPhone with the one-character accent).
@Suite("FileNameNormalization")
struct FileNameNormalizationTests {
    private let decomposed = "/iCloud/02_Peeling formula\u{301}rio.pdf"
    private let composed = "/iCloud/02_Peeling formul\u{E1}rio.pdf"

    @Test("A name written the Mac's way gives the one-character accent")
    func decomposedGivesComposed() {
        let found = FileNameNormalization.alternatives(of: decomposed)
        #expect(found.map { Array($0.utf8) } == [Array(composed.utf8)])
    }

    @Test("A name with the one-character accent gives the Mac's way")
    func composedGivesDecomposed() {
        let found = FileNameNormalization.alternatives(of: composed)
        #expect(found.map { Array($0.utf8) } == [Array(decomposed.utf8)])
    }

    @Test("A name with no accent has no other name")
    func plainNameHasNone() {
        #expect(FileNameNormalization.alternatives(of: "/iCloud/Fatture Partita Iva.pdf").isEmpty)
    }
}
