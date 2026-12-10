//
//  MailboxService+Answers.swift
//  BelloHub
//

import Foundation

/// Her answers to what arrived: she handled it, gave up on it, or chose its client. A handled item leaves the inbox at
/// once and the server through the queue; `onRefused` hears it when the server refuses the acknowledgement for good
/// (the item comes back with the next sync), so Alerts says so (TS-04, I19, I23, I28).
extension MailboxService {
    /// She dealt with a check-in or a data request: it leaves the inbox and the server.
    /// `onRefused` hears it when the server refuses the acknowledgement for good (TS-04, I19, I28).
    func markHandled(messageID: String, onRefused: (@MainActor () -> Void)? = nil) {
        noteAnswered(messageID: messageID)
        messages.removeAll { $0.id == messageID }
        acknowledge(messageID, onRefused: onRefused)
    }

    /// She gave up on an item that does not open, or that matched nobody: it leaves the list. One that opened leaves
    /// the server too; one that did not open stays there for her other iPhone, which may hold its key (D201), and
    /// expires with its TTL.
    func dismissUndecryptable(id: String, onRefused: (@MainActor () -> Void)? = nil) {
        let entry = undecryptable.first { $0.id == id }
        undecryptable.removeAll { $0.id == id }
        guard entry?.reason.opened ?? true else { return setAsideItem(id) }
        persist()
        acknowledge(id, onRefused: onRefused)
    }

    /// Hidden on this iPhone and left on the server (D201).
    func setAsideItem(_ itemID: String) {
        if !setAside.contains(itemID) { setAside.append(itemID) }
        persist()
    }

    private func acknowledge(_ itemID: String, onRefused: (@MainActor () -> Void)?) {
        let action = queue.enqueue(.acknowledgeMailboxItem(itemId: itemID))
        if let onRefused { refusalHandlers[action.id] = onRefused }
    }

    /// She chose the client of a check-in or a request (or confirmed who it looked like, D82). In memory. False when
    /// the item is no longer there (it was handled or the mailbox was closed meanwhile), so Alerts can say so.
    @discardableResult
    func assign(messageID: String, to clientID: UUID) -> Bool {
        guard let index = messages.firstIndex(where: { $0.id == messageID }) else { return false }
        messages[index].apply(MailboxClientFinding(match: MailboxClientMatch(clientID: clientID)))
        return true
    }
}
