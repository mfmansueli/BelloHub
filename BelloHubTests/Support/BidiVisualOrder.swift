//
//  BidiVisualOrder.swift
//  BelloHubTests
//

import CoreText
import Foundation

/// The characters of a line in the order CoreText draws them, left to right, in a right-to-left paragraph (an Arabic
/// screen), with the invisible direction marks left out. A test reads what the eye sees: "R$ ٢٤٠", never "$R ٢٤٠"
/// (w5-waiting review). Glyphs are taken one per character, which holds for the Latin, digit and symbol runs a test
/// looks for.
enum BidiVisualOrder {
    private static let marks: Set<Unicode.Scalar> = [
        "\u{200E}", "\u{200F}", "\u{2066}", "\u{2067}", "\u{2068}", "\u{2069}"
    ]

    static func rightToLeftLine(_ text: String) -> String {
        var direction = CTWritingDirection.rightToLeft
        let style = withUnsafeBytes(of: &direction) { bytes in
            var setting = CTParagraphStyleSetting(
                spec: .baseWritingDirection, valueSize: MemoryLayout<CTWritingDirection>.size,
                value: bytes.baseAddress!
            )
            return CTParagraphStyleCreate(&setting, 1)
        }
        let attributed = NSAttributedString(
            string: text, attributes: [NSAttributedString.Key(kCTParagraphStyleAttributeName as String): style]
        )
        let line = CTLineCreateWithAttributedString(attributed)
        let utf16 = text as NSString
        var drawn = ""
        for run in CTLineGetGlyphRuns(line) as? [CTRun] ?? [] {
            let count = CTRunGetGlyphCount(run)
            var indices = [CFIndex](repeating: 0, count: count)
            CTRunGetStringIndices(run, CFRange(location: 0, length: count), &indices)
            for index in indices {
                drawn += utf16.substring(with: utf16.rangeOfComposedCharacterSequence(at: index))
            }
        }
        return String(String.UnicodeScalarView(drawn.unicodeScalars.filter { !marks.contains($0) }))
    }
}
