//
//  VisionLayoutReader.swift
//  BelloHub
//

import CoreGraphics
import Foundation
import ImageIO
import Vision

/// A picture of a page as a `FormLayout.Page` (form import fidelity, C8): Vision on the iPhone, in whatever language
/// the page is written (automatic detection, Arabic and Hindi included). Each recognized line is a run with Vision's
/// confidence; runs on the same row make one line, read left to right, or right to left when the row is in a
/// right-to-left script. Coordinates are scaled to `pageSize` (points, from the top left).
///
/// The line reader (`RecognizeTextRequest`) is the app's (D213). iOS 26's document reader (`RecognizeDocumentsRequest`)
/// was measured against it on the iPhone 15 Pro over the corpus's three pictures (2026-12-07): the same words and the
/// same scores, in about the same time alone and twice the time together, with far more lines it calls unsure (46
/// against 13 on the 13-page scan), which would keep the model from checking lines it reads fine. It stays here, behind
/// `Strategy`, so the corpus can measure it again on a newer iOS.
nonisolated struct VisionLayoutReader {
    /// Which of Vision's readers read the page. `text` is the app's; the others are there to be measured (the corpus
    /// on the device, `FormImportCorpusAITests`).
    enum Strategy: String, Sendable, CaseIterable {
        /// The line reader alone (the path before iOS 26's document reader).
        case text
        /// The document reader alone.
        case documents
        /// The document reader, then what only the line reader found.
        case combined
    }

    var strategy: Strategy = .text

    func page(from image: Data, pageSize: CGSize) async throws(FormTextReadError) -> FormLayout.Page {
        var runs: [FormLayout.Run] = []
        if strategy != .text {
            runs = await documentRuns(image, pageSize: pageSize)
        }
        if strategy != .documents || runs.isEmpty {
            do {
                let lines = try await lineRuns(image, pageSize: pageSize)
                runs += Self.missing(lines, from: runs)
            } catch where runs.isEmpty {
                throw .unreadable
            } catch {
                // The document reader read the page: the line reader only ever adds to it.
            }
        }
        return FormLayout.Page(size: pageSize, lines: Self.lines(from: runs))
    }

    // MARK: - Readers

    /// The document reader's lines, paragraph after paragraph; nothing when it cannot read the picture.
    private func documentRuns(_ image: Data, pageSize: CGSize) async -> [FormLayout.Run] {
        var request = RecognizeDocumentsRequest()
        request.textRecognitionOptions.automaticallyDetectLanguage = true
        request.textRecognitionOptions.useLanguageCorrection = true
        request.barcodeDetectionOptions.enabled = false
        guard let observations = try? await request.perform(on: image) else { return [] }
        return observations.flatMap { observation in
            observation.document.text.lines.compactMap { Self.run(of: $0, pageSize: pageSize) }
        }
    }

    /// The line reader over the picture in `bands`. On a whole page of form print it skipped most lines of a clean
    /// page and kept a few, a different few on each run (the acne scan lost whole questions on the simulator and on the
    /// Mac, 2026-12-08); each half read alone gives every line. A picture with a turned orientation is read whole.
    private func lineRuns(_ image: Data, pageSize: CGSize) async throws -> [FormLayout.Run] {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.automaticallyDetectsLanguage = true
        guard let source = CGImageSourceCreateWithData(image as CFData, nil),
              let picture = CGImageSourceCreateImageAtIndex(source, 0, nil),
              Self.isUpright(source) else {
            return try await request.perform(on: image).compactMap { Self.run(of: $0, pageSize: pageSize) }
        }
        var runs: [FormLayout.Run] = []
        for band in Self.bands(width: picture.width, height: picture.height) {
            let height = Double(picture.height)
            let rect = CGRect(x: 0, y: (band.top * height).rounded(), width: Double(picture.width),
                              height: ((band.bottom - band.top) * height).rounded())
            guard let part = picture.cropping(to: rect) else { continue }
            runs += try await request.perform(on: part).compactMap { Self.run(of: $0, pageSize: pageSize, band: band) }
        }
        return runs
    }

    private static func isUpright(_ source: CGImageSource) -> Bool {
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        let orientation = properties?[kCGImagePropertyOrientation] as? UInt32
        return orientation == nil || orientation == CGImagePropertyOrientation.up.rawValue
    }

    private static func run(
        of observation: RecognizedTextObservation, pageSize: CGSize, band: Band = .whole
    ) -> FormLayout.Run? {
        let candidates = observation.topCandidates(Self.candidates)
        guard let candidate = candidates.first else { return nil }
        let text = candidate.string.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return nil }
        let alternatives = candidates.dropFirst()
            .map { $0.string.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && $0 != text }
        let box = observation.boundingBox.cgRect
        let span = band.bottom - band.top
        let frame = CGRect(
            x: box.minX * pageSize.width, y: (band.top + (1 - box.maxY) * span) * pageSize.height,
            width: box.width * pageSize.width, height: box.height * span * pageSize.height
        )
        guard band.keeps(middle: frame.midY / pageSize.height) else { return nil }
        return FormLayout.Run(
            text: text, frame: frame, confidence: Double(candidate.confidence), alternatives: alternatives
        )
    }

    /// Vision's readings kept per line: the first is the text; the others are the fixes a consent offers (F5c).
    static let candidates = 3

    // MARK: - Pure

    /// A horizontal band of the picture, `top` to `bottom` as shares of its height. It keeps the lines whose middle
    /// lies from `from` up to `to`: bands overlap by far more than a line, so a line near the seam is read whole by
    /// both and kept once, by the band that owns its middle.
    struct Band: Equatable {
        var top: Double
        var bottom: Double
        var from: Double
        var to: Double

        static let whole = Band(top: 0, bottom: 1, from: 0, to: 1)

        func keeps(middle: Double) -> Bool {
            middle >= from && (middle < to || to == 1)
        }
    }

    /// A page taller than wide is read as two overlapping halves (the seam in the middle of the overlap); anything
    /// squarer is read whole.
    static func bands(width: Int, height: Int) -> [Band] {
        guard Double(height) > Double(width) * 1.2 else { return [.whole] }
        return [Band(top: 0, bottom: 0.75, from: 0, to: 0.59375), Band(top: 0.4375, bottom: 1, from: 0.59375, to: 1)]
    }

    /// The runs of `found` that cover no run already `read`: at most half of a run's area may lie under one read,
    /// so a line both readers saw is kept once and a line only one saw is kept.
    static func missing(_ found: [FormLayout.Run], from read: [FormLayout.Run]) -> [FormLayout.Run] {
        found.filter { run in
            let area = run.frame.width * run.frame.height
            guard area > 0 else { return false }
            return !read.contains { kept in
                let overlap = kept.frame.intersection(run.frame)
                return !overlap.isNull && overlap.width * overlap.height >= area / 2
            }
        }
    }

    /// Runs whose middles are within half a line of each other make one line, unless a wide gap parts them: two
    /// columns side by side stay two lines, so the page's columns can be found (`FormLayoutOrder` joins a table's
    /// row again inside its column).
    static func lines(from runs: [FormLayout.Run]) -> [FormLayout.Line] {
        var rows: [[FormLayout.Run]] = []
        for run in runs.sorted(by: { $0.frame.midY < $1.frame.midY }) {
            if let last = rows.last?.last,
               abs(last.frame.midY - run.frame.midY) < min(last.frame.height, run.frame.height) / 2 {
                rows[rows.count - 1].append(run)
            } else {
                rows.append([run])
            }
        }
        return rows.flatMap(segments).map { row in
            let rightToLeft = row.contains { FormLayoutText.isRightToLeft($0.text) }
            let ordered = row.sorted { rightToLeft ? $0.frame.maxX > $1.frame.maxX : $0.frame.minX < $1.frame.minX }
            let frame = ordered.dropFirst().reduce(ordered[0].frame) { $0.union($1.frame) }
            let size = ordered.map { Double($0.frame.height) }.max() ?? 10
            return FormLayout.Line(
                text: ordered.map(\.text).joined(separator: " "), frame: frame, runs: ordered, fontSize: size
            )
        }
    }

    /// A row cut where the gap between two runs is wider than six times the row's height: wider than the gaps between
    /// a row's options, as wide as the space between two columns.
    private static func segments(_ row: [FormLayout.Run]) -> [[FormLayout.Run]] {
        let sorted = row.sorted { $0.frame.minX < $1.frame.minX }
        let height = sorted.map(\.frame.height).max() ?? 10
        var parts: [[FormLayout.Run]] = []
        for run in sorted {
            if let last = parts.last?.last, run.frame.minX - last.frame.maxX <= height * 6 {
                parts[parts.count - 1].append(run)
            } else {
                parts.append([run])
            }
        }
        return parts
    }
}
