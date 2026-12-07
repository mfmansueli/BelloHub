//
//  VisionLayoutReader.swift
//  BelloHub
//

import CoreGraphics
import Foundation
import Vision

/// A picture of a page as a `FormLayout.Page` (form import fidelity, C8): Vision's text recognition, on the iPhone, in
/// whatever language the page is written (automatic detection, Arabic and Hindi included). Each recognized piece is a
/// run; pieces on the same row make one line, read left to right, or right to left when the row is in a right-to-left
/// script. Coordinates are scaled to `pageSize` (points, from the top left).
nonisolated struct VisionLayoutReader {
    func page(from image: Data, pageSize: CGSize) async throws(FormTextReadError) -> FormLayout.Page {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.automaticallyDetectsLanguage = true
        let observations: [RecognizedTextObservation]
        do {
            observations = try await request.perform(on: image)
        } catch {
            throw .unreadable
        }
        let runs: [FormLayout.Run] = observations.compactMap { observation in
            guard let text = observation.topCandidates(1).first?.string.trimmingCharacters(in: .whitespaces),
                  !text.isEmpty else { return nil }
            let box = observation.boundingBox.cgRect
            let frame = CGRect(
                x: box.minX * pageSize.width, y: (1 - box.maxY) * pageSize.height,
                width: box.width * pageSize.width, height: box.height * pageSize.height
            )
            return FormLayout.Run(text: text, frame: frame)
        }
        return FormLayout.Page(size: pageSize, lines: Self.lines(from: runs))
    }

    /// Runs whose middles are within half a line of each other make one line.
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
        return rows.map { row in
            let rightToLeft = row.contains { FormLayoutText.isRightToLeft($0.text) }
            let ordered = row.sorted { rightToLeft ? $0.frame.maxX > $1.frame.maxX : $0.frame.minX < $1.frame.minX }
            let frame = ordered.dropFirst().reduce(ordered[0].frame) { $0.union($1.frame) }
            let size = ordered.map { Double($0.frame.height) }.max() ?? 10
            return FormLayout.Line(
                text: ordered.map(\.text).joined(separator: " "), frame: frame, runs: ordered, fontSize: size
            )
        }
    }
}
