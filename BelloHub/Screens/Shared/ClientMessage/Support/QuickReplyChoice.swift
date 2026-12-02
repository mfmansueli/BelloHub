//
//  QuickReplyChoice.swift
//  BelloHub
//

import Foundation

/// The rules of the quick-reply list the message sheets push (D108): the line under each reply's name, and which reply
/// "New reply" just made, so it comes back chosen. Pure.
enum QuickReplyChoice {
    /// The longest line under a reply's name: about two lines of the list at the default text size, enough to tell
    /// replies with similar names apart.
    static let previewLength = 80

    /// The start of `text` on one line: line breaks and runs of spaces become one space, cut with an ellipsis past
    /// `previewLength`. The caller passes the words in curly braces in her language (`QuickReplyWords`).
    static func preview(_ text: String) -> String {
        let line = text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard line.count > previewLength else { return line }
        let cut = line.prefix(previewLength).trimmingCharacters(in: .whitespaces)
        return "\(cut)…"
    }

    /// The reply in `replies` that was not there before the editor opened: the one she just saved. Nil when she
    /// closed it without saving. Should several be new, the last in her order wins, as the editor adds at the end.
    static func newReply(in replies: [QuickReply], before: Set<UUID>) -> QuickReply? {
        replies.filter { !before.contains($0.id) }.max { $0.position < $1.position }
    }
}
