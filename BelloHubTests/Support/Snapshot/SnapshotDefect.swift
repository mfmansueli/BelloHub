//
//  SnapshotDefect.swift
//  BelloHubTests
//

import CoreGraphics

/// A layout problem the snapshot harness found in one drawing of a component.
struct SnapshotDefect: Sendable, Equatable {
    enum Kind: Sendable, Equatable {
        /// SwiftUI cut the text with an ellipsis.
        case truncated
        /// A line break split this word ("Termin|erinnerung"), which a line of the component's width would hold: the
        /// layout squeezes the text (an icon column, a button beside it).
        case brokenWord(String)
        /// A line break split this word, which is wider than the whole component at this size: no layout holds it,
        /// so its words decide (a shorter word, or a soft hyphen the translator places).
        case wordTooLong(String, CGFloat)
        /// The text's lines cross another text's (named).
        case overlap(String)
        /// The text reaches past the component's width, so the screen's edge or the card's clip cuts it.
        case outsideWidth
        /// The component asks for more than the width it is given (a fixed-size row, a long unbreakable word).
        case widerThanWidth(CGFloat)

        /// The kind without its details, which group the same problem across languages.
        var tag: String {
            switch self {
            case .truncated: "truncated"
            case .brokenWord: "brokenWord"
            case .wordTooLong: "wordTooLong"
            case .overlap: "overlap"
            case .outsideWidth: "outsideWidth"
            case .widerThanWidth: "widerThanWidth"
            }
        }
    }

    let kind: Kind
    /// The text it is about (`SnapshotText.name`), or "the component".
    let subject: String
    /// The texts it is about, by their place (`SnapshotText.index`): the same place in every language is the same
    /// problem. Empty for the component as a whole.
    let indices: [Int]
    /// Where it is, in the component's coordinates, for the failure image.
    let rects: [CGRect]

    /// What a finding says, without the cell it was seen in.
    var message: String {
        switch kind {
        case .truncated: "\(subject) is cut off with an ellipsis"
        case .brokenWord(let word): "a line break cuts the word \(word) in \(subject)"
        case .wordTooLong(let word, let width):
            "the word \(word) (\(Int(width.rounded(.up))) pt) is wider than the component, so a line break cuts it in "
                + "\(subject)"
        case .overlap(let other): "\(subject) overlaps \(other)"
        case .outsideWidth: "\(subject) reaches past the edge"
        case .widerThanWidth(let width): "\(subject) needs \(Int(width.rounded(.up))) pt, wider than it is given"
        }
    }

    /// The same problem in another cell has the same key.
    var key: String {
        "\(kind.tag)|\(indices.map(String.init).joined(separator: ","))"
    }
}
