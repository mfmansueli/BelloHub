//
//  PostTextFit.swift
//  BelloHub
//

import UIKit

/// The largest size at which a text fits its place whole: every word on one line, the lines within the height. A
/// procedure's name is hers and can be any length ("Gesichtstiefenreinigung"), and it is published, so it is never cut
/// and never broken inside a word. Measured with TextKit, without a view, so it is tested on real names.
enum PostTextFit {
    /// SwiftUI and TextKit round differently, and the optical size of Fraunces changes widths a little.
    static let safety: CGFloat = 0.95

    static func size(
        for text: String, in room: CGSize, sizes: [CGFloat], maxLines: Int, font: (CGFloat) -> UIFont
    ) -> CGFloat {
        sizes.first { fits(text, in: room, font: font($0), maxLines: maxLines) } ?? sizes.last ?? 0
    }

    static func fits(_ text: String, in room: CGSize, font: UIFont, maxLines: Int) -> Bool {
        let width = room.width * safety
        let words = text.split(whereSeparator: \.isWhitespace).map(String.init)
        guard words.allSatisfy({ oneLine($0, font: font).width <= width }) else { return false }
        let line = oneLine(text, font: font).height
        let box = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil
        )
        return box.height <= min(room.height, line * (CGFloat(maxLines) + 0.5))
    }

    private static func oneLine(_ text: String, font: UIFont) -> CGSize {
        (text as NSString).size(withAttributes: [.font: font])
    }
}
