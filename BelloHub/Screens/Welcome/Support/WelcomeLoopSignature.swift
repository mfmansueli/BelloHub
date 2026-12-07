//
//  WelcomeLoopSignature.swift
//  BelloHub
//

import CoreGraphics

/// The client's signature in the welcome loop: one cursive stroke in a 194 x 46 box whose x always moves forward, so
/// the ink can be revealed from the leading edge while the finger draws it, and the finger follows the same stroke.
/// The canvas's SVG path, written as its cubic pieces.
enum WelcomeLoopSignature {
    static let size = CGSize(width: 194, height: 46)
    static let start = CGPoint(x: 6, y: 34)

    /// One cubic piece of the stroke.
    struct Piece: Sendable {
        let control1: CGPoint
        let control2: CGPoint
        let end: CGPoint

        init(_ control1: CGPoint, _ control2: CGPoint, _ end: CGPoint) {
            (self.control1, self.control2, self.end) = (control1, control2, end)
        }
    }

    static let pieces: [Piece] = [
        Piece(CGPoint(x: 12, y: 14), CGPoint(x: 22, y: 8), CGPoint(x: 24, y: 24)),
        Piece(CGPoint(x: 26, y: 40), CGPoint(x: 20, y: 44), CGPoint(x: 32, y: 34)),
        Piece(CGPoint(x: 44, y: 24), CGPoint(x: 44, y: 12), CGPoint(x: 52, y: 22)),
        Piece(CGPoint(x: 60, y: 32), CGPoint(x: 54, y: 40), CGPoint(x: 64, y: 32)),
        Piece(CGPoint(x: 72, y: 26), CGPoint(x: 76, y: 18), CGPoint(x: 84, y: 26)),
        Piece(CGPoint(x: 92, y: 34), CGPoint(x: 92, y: 40), CGPoint(x: 102, y: 30)),
        Piece(CGPoint(x: 110, y: 22), CGPoint(x: 118, y: 20), CGPoint(x: 126, y: 28)),
        Piece(CGPoint(x: 134, y: 36), CGPoint(x: 138, y: 38), CGPoint(x: 150, y: 26)),
        Piece(CGPoint(x: 160, y: 16), CGPoint(x: 172, y: 22), CGPoint(x: 188, y: 14))
    ]

    /// `count` points spread evenly along the stroke's length, the last at its end: where the finger is as it signs.
    static func points(count: Int) -> [CGPoint] {
        let line = polyline(samplesPerPiece: 48)
        var lengths: [CGFloat] = [0]
        for (from, to) in zip(line, line.dropFirst()) {
            lengths.append((lengths.last ?? 0) + hypot(to.x - from.x, to.y - from.y))
        }
        guard let total = lengths.last, total > 0, count > 0 else { return [] }
        return (1...count).map { step in
            let wanted = total * CGFloat(step) / CGFloat(count)
            let index = lengths.firstIndex { $0 >= wanted } ?? lengths.count - 1
            guard index > 0 else { return line[0] }
            let span = lengths[index] - lengths[index - 1]
            let part = span > 0 ? (wanted - lengths[index - 1]) / span : 0
            let from = line[index - 1], to = line[index]
            return CGPoint(x: from.x + (to.x - from.x) * part, y: from.y + (to.y - from.y) * part)
        }
    }

    private static func polyline(samplesPerPiece: Int) -> [CGPoint] {
        var line = [start]
        var from = start
        for piece in pieces {
            for step in 1...samplesPerPiece {
                let along = CGFloat(step) / CGFloat(samplesPerPiece)
                let rest = 1 - along
                let weights = [
                    rest * rest * rest, 3 * rest * rest * along, 3 * rest * along * along, along * along * along
                ]
                let xs = [from.x, piece.control1.x, piece.control2.x, piece.end.x]
                let ys = [from.y, piece.control1.y, piece.control2.y, piece.end.y]
                line.append(CGPoint(
                    x: zip(weights, xs).reduce(0) { $0 + $1.0 * $1.1 },
                    y: zip(weights, ys).reduce(0) { $0 + $1.0 * $1.1 }
                ))
            }
            from = piece.end
        }
        return line
    }
}
