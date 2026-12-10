//
//  SignatureStrokes.swift
//  BelloHub
//

import SwiftUI

/// The client's strokes on the signature pad (F9e-assinar), in pad units (0 to 1 on each side), so the drawing keeps
/// its shape whatever size the pad has (the web pad does the same, W7-assinar). With no IO; the PNG is drawn by
/// `SignatureImageRenderer`.
struct SignatureStrokes: Equatable, Sendable {
    /// Less ink than this (in pad widths) is a stray touch, not a signature.
    static let minimumLength: CGFloat = 0.05

    private(set) var strokes: [[CGPoint]] = []

    /// Enough was drawn for "Done".
    var hasInk: Bool { length >= Self.minimumLength }

    /// How long the strokes are, in pad widths.
    var length: CGFloat {
        strokes.reduce(0) { total, stroke in
            zip(stroke, stroke.dropFirst()).reduce(total) { sum, pair in
                sum + hypot(pair.1.x - pair.0.x, (pair.1.y - pair.0.y) / SignatureImageRenderer.aspectRatio)
            }
        }
    }

    /// A finger at `point` on a pad of `size`: a new stroke when it just touched down.
    mutating func add(_ point: CGPoint, in size: CGSize, startsStroke: Bool) {
        guard size.width > 0, size.height > 0 else { return }
        let unit = CGPoint(x: min(max(point.x / size.width, 0), 1), y: min(max(point.y / size.height, 0), 1))
        if startsStroke || strokes.isEmpty {
            strokes.append([unit])
        } else {
            strokes[strokes.count - 1].append(unit)
        }
    }

    mutating func clear() {
        strokes = []
    }

    /// The strokes drawn on a pad of `size`.
    func path(in size: CGSize) -> Path {
        var path = Path()
        for stroke in strokes {
            guard let first = stroke.first else { continue }
            path.move(to: CGPoint(x: first.x * size.width, y: first.y * size.height))
            for point in stroke.dropFirst() {
                path.addLine(to: CGPoint(x: point.x * size.width, y: point.y * size.height))
            }
        }
        return path
    }
}
