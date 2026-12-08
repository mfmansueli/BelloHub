//
//  FormLayoutPending.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// What the parser is reading now (form import fidelity): a question, a label, a paragraph or a block for the
/// professional, with its lines and everything that answers it, until the next one starts.
struct FormLayoutPending {
    enum Role: Equatable {
        /// Numbered, or asking with "?".
        case question
        /// A short line ending in ":" ("Full name:", "Remarks:").
        case label
        /// Sentences: the client's instructions, a declaration.
        case paragraph
        /// "For office use", "Preenchimento profissional": hers, never the client's (C6).
        case professional
    }

    var role: Role
    var lines: [String]
    /// 1-based, the element it started on.
    let line: Int
    /// 0-based.
    let page: Int
    var firstFrame: CGRect
    var lastFrame: CGRect
    var lastPage: Int
    let fontSize: Double
    /// The fields of a fillable PDF that answer it.
    var fields: [FormLayout.Widget] = []
    var options: [String] = []
    var isRadio = false
    /// Where the options were read when not under the question: a table's header.
    var optionsSource: String?
    var group: String?
    var asksDetails = false
    /// The empty space under it on a flat page (points): a line, a box, nothing.
    var gapBelow: CGFloat?
    /// The gap was measured to the page's end: nothing under it on that page.
    var gapReachesPageEnd = false
    /// Fill-in lines under it ("______").
    var blankLines = 0
    var isForProfessional = false
    /// The least sure of Vision's confidences over its lines; 1 for text read as text.
    var confidence = 1.0

    init(role: Role, text: String, line: Int, page: Int, frame: CGRect, fontSize: Double) {
        self.role = role
        lines = [text]
        self.line = line
        self.page = page
        firstFrame = frame
        lastFrame = frame
        lastPage = page
        self.fontSize = fontSize
    }

    var text: String { FormLayoutText.joined(lines) }

    /// Nothing answers it yet: no field, no options, no "Details".
    var isOpen: Bool { fields.isEmpty && options.isEmpty && !asksDetails }

    mutating func extend(with text: String, frame: CGRect, page: Int) {
        lines.append(text)
        lastFrame = frame
        lastPage = page
        gapBelow = nil
    }

    mutating func addOptions(_ words: [String], frame: CGRect, page: Int) {
        options += words.flatMap(FormLayoutText.withoutMisreadBoxes)
            .filter { $0.contains(where: \.isLetter) || $0.contains(where: \.isNumber) }
        lastFrame = frame
        lastPage = page
    }

    /// The space for the answer, as a share of the text's size: under 1.6 nothing, from 3.6 a box.
    var answerLines: Double {
        guard let gapBelow, fontSize > 0 else { return 0 }
        return Double(gapBelow) / fontSize
    }
}
