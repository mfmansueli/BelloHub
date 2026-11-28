//
//  ScreenText.swift
//  BelloHubUITests
//

import UIKit
import Vision
import XCTest

/// The words drawn in a region of a screenshot, read back with Vision, each with where it sits on the screen. For what
/// the accessibility tree cannot say: a row that reads as one element (`.accessibilityElement(children: .combine)`)
/// hides where its texts are, and a text cut short keeps its whole label.
enum ScreenText {
    /// One word as Vision read it, with its frame in screen points.
    struct Word: CustomStringConvertible {
        let text: String
        /// `folded(text)`, for comparing with what the app should show.
        let folded: String
        let frame: CGRect

        var description: String {
            "\(text)@(\(Int(frame.minX)),\(Int(frame.minY)) \(Int(frame.width))x\(Int(frame.height)))"
        }
    }

    /// The words Vision reads inside `region` (screen points) of `screenshot`, in reading order (top to bottom, then
    /// leading to trailing). `languages` are Vision's ids (`"pt-BR"`, `"de-DE"`, `"en-US"`).
    @MainActor
    static func words(
        in region: CGRect, of screenshot: XCUIScreenshot, screenWidth: CGFloat, languages: [String]
    ) -> [Word] {
        guard let image = screenshot.image.cgImage, screenWidth > 0 else { return [] }
        let scale = CGFloat(image.width) / screenWidth
        let pixels = CGRect(
            x: region.minX * scale, y: region.minY * scale, width: region.width * scale, height: region.height * scale
        ).integral.intersection(CGRect(x: 0, y: 0, width: image.width, height: image.height))
        guard !pixels.isNull, !pixels.isEmpty, let crop = image.cropping(to: pixels) else { return [] }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = languages
        // Names and settings are not dictionary words; correction would "fix" them.
        request.usesLanguageCorrection = false
        do {
            try VNImageRequestHandler(cgImage: crop, options: [:]).perform([request])
        } catch {
            return []
        }
        let origin = CGPoint(x: pixels.minX / scale, y: pixels.minY / scale)
        let size = CGSize(width: pixels.width / scale, height: pixels.height / scale)
        var words: [Word] = []
        for observation in request.results ?? [] {
            guard let candidate = observation.topCandidates(1).first else { continue }
            let string = candidate.string
            for token in string.split(whereSeparator: \.isWhitespace) {
                let box = (try? candidate.boundingBox(for: token.startIndex..<token.endIndex))?.boundingBox
                    ?? observation.boundingBox
                // Vision's boxes are normalized with the origin at the bottom left.
                let frame = CGRect(
                    x: origin.x + box.minX * size.width, y: origin.y + (1 - box.maxY) * size.height,
                    width: box.width * size.width, height: box.height * size.height
                )
                words.append(Word(text: String(token), folded: folded(String(token)), frame: frame))
            }
        }
        return words.sorted { lhs, rhs in
            abs(lhs.frame.midY - rhs.frame.midY) < 6 ? lhs.frame.minX < rhs.frame.minX : lhs.frame.midY < rhs.frame.midY
        }
    }

    /// Lowercased, without accents and without anything but letters and digits, so OCR spacing and punctuation do not
    /// matter.
    static func folded(_ text: String) -> String {
        String(text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .filter { $0.isLetter || $0.isNumber })
    }

    /// The folded words of a text, in order, without the empty ones (a lone "·").
    static func tokens(_ text: String) -> [String] {
        text.split(whereSeparator: { $0.isWhitespace || $0 == "," || $0 == "·" }).map { folded(String($0)) }
            .filter { !$0.isEmpty }
    }

    /// How many lines of text `words` sit on: words whose middles are within half a line of each other share one.
    static func lineCount(_ words: [Word]) -> Int {
        var lines: [CGFloat] = []
        for word in words.sorted(by: { $0.frame.midY < $1.frame.midY }) {
            if let last = lines.last, abs(word.frame.midY - last) < max(6, word.frame.height / 2) { continue }
            lines.append(word.frame.midY)
        }
        return lines.count
    }
}
