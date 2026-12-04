//
//  SnapshotHarnessTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The snapshot harness finds what it is for, on views made to fail, and reads the texts it checks the way they are
/// drawn: in the cell's language, mirrored in Arabic, without the hidden copies.
@MainActor
@Suite("Snapshot harness")
struct SnapshotHarnessTests {
    private static let english = SnapshotConfiguration(
        localization: .en, theme: .light, typeSize: .large, screenWidth: 375
    )

    @Test("A one-line text too long for its width is found cut")
    func truncated() throws {
        let sentence = "A sentence far too long to fit on one line of the smallest iPhone"
        let capture = draw(Text(verbatim: sentence).lineLimit(1))
        let text = try #require(capture.texts.first)
        #expect(text.isTruncated)
        #expect(defects(capture).map(\.kind) == [.truncated])
    }

    @Test("A text that wraps is fine, and its words are read back")
    func wraps() throws {
        let words = "Words that wrap onto more lines are fine when the width is narrow"
        let capture = draw(Text(verbatim: words).frame(width: 140))
        let text = try #require(capture.texts.first)
        #expect(text.lines.count > 1)
        #expect(text.string == words)
        #expect(defects(capture).isEmpty)
    }

    @Test("A word wider than its width is found split by a line break")
    func brokenWord() throws {
        let word = Text(verbatim: "Terminerinnerungen").font(Typography.title)
        let capture = draw(word.frame(width: 120))
        let text = try #require(capture.texts.first)
        let broken = try #require(text.brokenWords.first)
        #expect(broken.word.replacingOccurrences(of: "|", with: "") == "Terminerinnerungen")
        // Wider than 120 pt in the title font, but not than the 335 pt card: a layout could hold it.
        #expect(broken.width > 120 && broken.width < capture.width)
        #expect(defects(capture).contains { $0.kind.tag == "brokenWord" })
    }

    /// Why a word too long for its line needs a shorter word and not a soft hyphen: SwiftUI's `Text` does not
    /// hyphenate, so it ignores U+00AD and still cuts the word wherever the line ends.
    @Test("A soft hyphen does not make SwiftUI break there: the word is still cut")
    func softHyphen() throws {
        let word = Text(verbatim: "Termin\u{00AD}erinnerungen").font(Typography.title)
        let text = try #require(draw(word.frame(width: 200)).texts.first)
        #expect(text.lines.count == 2)
        #expect(!text.brokenWords.isEmpty)
        #expect(!text.brokenWords.contains { $0.word.hasPrefix("Termin|") })
    }

    @Test("Two texts drawn over each other overlap")
    func overlap() {
        let capture = draw(ZStack { Text(verbatim: "First words"); Text(verbatim: "Other words") })
        #expect(defects(capture).map(\.kind) == [.overlap("“Other words”")])
    }

    @Test("A hidden copy publishes a layout but draws nothing, so it is set aside")
    func hiddenCopy() {
        let view = ZStack { Text(verbatim: "Shown"); Text(verbatim: "Shown and more").hidden() }
        let capture = draw(view)
        #expect(capture.texts.count == 2)
        #expect(!defects(capture).isEmpty)
        let bare = SnapshotRenderer.capture(
            AnyView(view), in: Self.english, inset: Spacing.gutter, drawsImage: true, hidesText: true
        )
        #expect(SnapshotRenderer.invisibleTexts(in: capture, bare: bare) == [1])
    }

    @Test("A row that will not shrink is found wider than its width")
    func widerThanWidth() {
        let capture = draw(Text(verbatim: "A row of words that refuses to wrap at all on a phone").fixedSize())
        let tags = defects(capture).map(\.kind.tag)
        #expect(tags.contains("widerThanWidth"))
        #expect(tags.contains("outsideWidth"))
    }

    @Test("Catalog keys and catalog strings come in the cell's language")
    func localized() throws {
        let german = SnapshotConfiguration(localization: .de, theme: .light, typeSize: .large, screenWidth: 375)
        let expected = SnapshotContext(configuration: german).string("plan.legal.billing")
        let english = SnapshotContext(configuration: Self.english).string("plan.legal.billing")
        let capture = draw(Text("plan.legal.billing"), in: german)
        #expect(try #require(capture.texts.first).string == expected)
        #expect(expected != english)
    }

    @Test("Right to left, a leading text is read at the right edge")
    func rightToLeft() throws {
        let arabic = SnapshotConfiguration(localization: .ar, theme: .light, typeSize: .large, screenWidth: 375)
        let capture = draw(Text(verbatim: "abc").frame(maxWidth: .infinity, alignment: .leading), in: arabic)
        let frame = try #require(capture.texts.first).frame
        #expect(abs(frame.maxX - capture.width) < 2, "\(frame) in \(capture.width)")
    }

    private static let arabicWords = "موعد في الجمعة، 2 أكتوبر. تكون التذكيرات جاهزة من مساء اليوم السابق."

    @Test("Right to left, a text that wraps inside the width is no defect, at every text size")
    func wrapsRightToLeft() throws {
        for typeSize in SnapshotSweep.typeSizes {
            let arabic = SnapshotConfiguration(localization: .ar, theme: .light, typeSize: typeSize, screenWidth: 375)
            let words = Text(verbatim: Self.arabicWords + " " + Self.arabicWords).font(Typography.body)
                .frame(maxWidth: .infinity, alignment: .leading)
            let capture = draw(words, in: arabic)
            let text = try #require(capture.texts.first)
            #expect(text.lines.count > 1)
            #expect(abs(text.frame.maxX - capture.width) < 2, "\(text.frame) in \(capture.width)")
            #expect(defects(capture).isEmpty)
        }
    }

    @Test("Right to left, a wrapped text that really hangs out is found")
    func hangsOutRightToLeft() throws {
        let arabic = SnapshotConfiguration(localization: .ar, theme: .light, typeSize: .large, screenWidth: 375)
        let words = Text(verbatim: Self.arabicWords + " " + Self.arabicWords).font(Typography.body)
            .frame(width: 375 - 2 * Spacing.gutter + 2 * Spacing.md, alignment: .leading)
        let capture = draw(words, in: arabic)
        #expect(try #require(capture.texts.first).lines.count > 1)
        #expect(defects(capture).contains { $0.kind == .outsideWidth })
    }

    @Test("The text size of the cell reaches the fonts")
    func typeSize() throws {
        let large = SnapshotConfiguration(localization: .en, theme: .light, typeSize: .accessibility3, screenWidth: 375)
        let small = try #require(draw(Text(verbatim: "Aa").font(Typography.body)).texts.first).frame.height
        let big = try #require(draw(Text(verbatim: "Aa").font(Typography.body), in: large).texts.first).frame.height
        #expect(big > small * 1.8)
    }

    // MARK: - Helpers

    private func draw(
        _ view: some View, in configuration: SnapshotConfiguration = english
    ) -> SnapshotRenderer.Capture {
        FontRegistry.registerAll()
        return SnapshotRenderer.capture(AnyView(view), in: configuration, inset: Spacing.gutter, drawsImage: true)
    }

    private func defects(_ capture: SnapshotRenderer.Capture) -> [SnapshotDefect] {
        SnapshotLayoutCheck.defects(texts: capture.texts, contentSize: capture.contentSize, width: capture.width)
    }
}
