//
//  MailboxService+DataRequests.swift
//  BelloHub
//

import Foundation

/// JOURNEY-01: a client's copy or deletion request, from the card to "handled": the steps she took (export, deletion,
/// the chat to tell the client), when it came, and the log of answered requests on Privacy. Dates and ids only.
extension MailboxService {
    /// She took a step on the request's card.
    func noteDataRequest(_ step: DataRequestProgress.Step, itemID: String) {
        var progress = dataRequests[itemID] ?? DataRequestProgress()
        progress.note(step, at: currentDate())
        dataRequests[itemID] = progress
        persist()
    }

    /// She deleted the client from the request's card; `serverActions` are the queued server deletions (D74).
    /// `typedPhoneOnFile`: the number the client typed was her number on file (SEC-04), so Tell can still use it.
    func noteDeletion(itemID: String, serverActions: [UUID], typedPhoneOnFile: Bool = false) {
        var progress = dataRequests[itemID] ?? DataRequestProgress()
        progress.noteDeletion(at: currentDate(), serverActions: serverActions, typedPhoneOnFile: typedPhoneOnFile)
        dataRequests[itemID] = progress
        persist()
    }

    /// D74: deleted on this iPhone, the server deletion still waiting in the outbound queue.
    func deletionWaits(itemID: String) -> Bool {
        dataRequests[itemID]?.deletionWaits(pending: pendingWriteIDs) ?? false
    }

    /// D74: where the deletion of a request is (not deleted, waiting, refused by the server, confirmed).
    func deletion(itemID: String) -> DataRequestProgress.Deletion {
        dataRequests[itemID]?.deletion(pending: pendingWriteIDs) ?? .notDeleted
    }

    /// D74: she tries again after the server refused the deletion: the refused actions go back in the queue (same
    /// ids), and the card waits for the server again.
    func retryDeletion(itemID: String) {
        guard var progress = dataRequests[itemID], let failed = progress.failedDeletionIDs else { return }
        progress.noteRetried(queue.retryRefused(ids: Set(failed)))
        dataRequests[itemID] = progress
        persist()
    }

    /// The queue dropped an action. A server deletion of a data request the server refused for good is kept, and its
    /// request learns it failed (D74), so the card never reads "Data deleted" while the server still has her.
    func didFinish(_ action: OutboundAction, _ outcome: OutboundOutcome) {
        if let refused = refusalHandlers.removeValue(forKey: action.id), case .failed = outcome {
            // TS-04: an acknowledgement refused for good; the item comes back with the next sync.
            refused()
            syncNow()
            return
        }
        guard case .failed = outcome, case .deleteClientServerData = action.kind,
              let itemID = dataRequests.first(where: { $0.value.serverDeletionIDs?.contains(action.id) == true })?.key,
              var progress = dataRequests[itemID] else { return }
        progress.noteDeletionFailed(action.id)
        dataRequests[itemID] = progress
        queue.keepRefused(action)
        persist()
    }

    /// The server writes still waiting in the queue (observed) (D74).
    var pendingWriteIDs: Set<UUID> { Set(queue.pending.map(\.id)) }

    /// "Tell {name}" is offered: after the export of a copy, or once the server confirmed a deletion (D74).
    func canTell(itemID: String, isDeletion: Bool) -> Bool {
        dataRequests[itemID]?.canTell(isDeletion: isDeletion, pending: pendingWriteIDs) ?? false
    }

    /// When the client sent it (her page's time when known, else when the server got it): the deadline counts from it.
    func receivedAt(itemID: String) -> Date? {
        messages.first { $0.id == itemID }.map { $0.submittedAt ?? $0.receivedAt }
    }

    /// Called as she marks a message handled: a data request goes into the answered log, its steps are let go.
    func noteAnswered(messageID: String) {
        guard let message = messages.first(where: { $0.id == messageID }),
              case .dataRequest(let request, _, _, _) = message.content else { return }
        answeredRequests.append(AnsweredDataRequest(
            id: messageID, isDeletion: request == "delete", receivedAt: message.submittedAt ?? message.receivedAt,
            answeredAt: currentDate()
        ))
        // A refused deletion she let go with the request is not kept for a retry any more.
        if let ids = dataRequests[messageID]?.serverDeletionIDs { queue.discardRefused(ids: Set(ids)) }
        dataRequests[messageID] = nil
        persist()
    }
}
